import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'config/router/web_router.dart';
import 'config/theme/web_theme.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository.dart'; // 🔐 Use BLoCPattern AuthRepository
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository_impl.dart'; // 🔐 Use BLoCPattern AuthRepositoryImpl
import 'package:green_connect/features/9_Navbar/navbar/sidebar_bloc.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/bloc_providers.dart'; // 🔐 Import BLoCProvidersWrapper
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart'; // 🔐 Import AuthCubit
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart'
    as bloc_pattern; // 🔐 Import AuthCubit từ BLoCPattern (aliased)
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart'
    as bloc_auth; // Import AuthState
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart'; // Import ProfileCubit
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart'; // 🛒 Import CartCubit
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart'; // 💖 Import FavoritesCubit
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart'; // 📦 Import CacheManager
import 'package:green_connect/BLoCPattern/core/repositories/product_review_repository.dart'; // 📝 Import ProductReviewRepository
import 'package:green_connect/BLoCPattern/blocs/chat/conversation_list_cubit.dart'; // 💬 Import ConversationListCubit
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart'; // Import User model
import 'package:green_connect/BLoCPattern/core/services/fcm_service.dart'; // 🔔 Import FCMService
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart'; // 🔔 Import NotificationCubit

void main() async {
  // ✅ Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize CacheManager FIRST (for Hive cache)
  try {
    await CacheManager().init();
    print('✅ [main_web] CacheManager initialized successfully');
  } catch (e) {
    print('❌ [main_web] Failed to initialize CacheManager: $e');
  }

  // 🔔 Set navigatorKey cho FCMService TRƯỚC khi initialize
  FCMService.navigatorKey = WebRouter.navigatorKey;
  FCMService.scaffoldMessengerKey = WebRouter.scaffoldMessengerKey;
  print(
    '🔑 [main_web] NavigatorKey & ScaffoldMessengerKey set for FCMService (Web)',
  );

  // 🔔 PRE-FETCH FCM Token (nếu user đã cấp quyền)
  // ✅ QUAN TRỌNG: PHẢI AWAIT để Service Worker kịp khởi tạo
  try {
    print('🚀 [main_web] Initializing FCM Service...');
    await FCMService().initialize(); // ✅ AWAIT để đảm bảo Service Worker ready
    print('✅ [main_web] FCM Service initialized successfully');
  } catch (e) {
    print('⚠️ [main_web] FCM Service init warning: $e');
  }

  runApp(const MyAppWeb());
}

class MyAppWeb extends StatelessWidget {
  const MyAppWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => AuthRepositoryImpl()),
        RepositoryProvider<ProductReviewRepository>(
          create: (_) => ProductReviewRepository(),
        ),
      ],
      child: BLoCProvidersWrapper(
        // 🔐 BLoCProvidersWrapper phải wrap ngoài để AuthCubit available
        child: MultiBlocProvider(
          providers: [
            BlocProvider<SidebarBloc>(create: (context) => SidebarBloc()),
            BlocProvider<UserProfileCubit>(
              create: (context) => UserProfileCubit(
                authRepository: context.read<AuthRepository>(),
                authCubit: context.read<AuthCubit>(), // ✅ Pass AuthCubit
              ),
            ),
          ],
          child: _AppInitializer(
            // ✅ ĐỔI TỪ MaterialApp THÀNH MaterialApp.router
            child: MaterialApp.router(
              title: 'GreenConnect',
              theme: WebTheme.lightTheme,
              darkTheme: WebTheme.darkTheme,
              themeMode: ThemeMode.light,
              debugShowCheckedModeBanner: false,
              // 🔔 ScaffoldMessengerKey cho FCM SnackBar
              scaffoldMessengerKey: WebRouter.scaffoldMessengerKey,
              // ✅ DÙNG routerConfig THAY VÌ initialRoute + onGenerateRoute
              routerConfig: WebRouter.router,
              localizationsDelegates: [
                GlobalMaterialLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                FlutterQuillLocalizations.delegate,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget để khởi tạo UserProfileCubit ngay khi app start
class _AppInitializer extends StatefulWidget {
  final Widget child;

  const _AppInitializer({required this.child});

  @override
  State<_AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<_AppInitializer> {
  StreamSubscription<bloc_auth.AuthState>? _authSubscription;

  /// 🚫 Flag để tránh reload lại khi AuthCubit emit state mới (update favorites/addresses)
  /// Chỉ load profiles LẦN ĐẦU khi đăng nhập
  bool _hasInitializedForCurrentUser = false;
  String? _currentUserId;

  /// Helper method để xử lý khi user authenticated
  void _handleAuthenticatedState(
    BuildContext context,
    bloc_auth.AuthAuthenticated authState,
  ) {
    final user = authState.user;
    final email = user.email;

    // ✅ CHECK: Nếu đã initialize cho user này rồi thì skip
    // Điều này tránh reload khi chỉ update favorites/addresses trong AuthCubit
    if (_hasInitializedForCurrentUser && _currentUserId == user.id) {
      print(
        '⏭️ [AppInitializer] Already initialized for user ${user.id}, skipping reload',
      );
      return;
    }

    // Đánh dấu đã initialize
    _hasInitializedForCurrentUser = true;
    _currentUserId = user.id;

    print(
      '📞 [AppInitializer] User authenticated, loading profiles for: $email',
    );

    // ✅ Load ProfileCubit (for avatar/email display)
    context.read<ProfileCubit>().getProfileByEmail(email);

    // ✅ Load cart tự động khi user đã đăng nhập
    print('🛍️ [AppInitializer] Loading cart for authenticated user');
    context.read<CartCubit>().loadCart();

    // 💖 Load favorites MỚI NHẤT từ server (thay vì tin vào cache cũ)
    print('💖 [AppInitializer] Loading FRESH favorites from server...');
    final favoritesFromCache = user.favorites;
    print(
      '💖 [AppInitializer] Cache favorites count: ${favoritesFromCache?.length ?? 0}',
    );

    // Bước 1: Sync tạm từ cache để hiển thị nhanh (avoid blank screen)
    context.read<FavoritesCubit>().syncFromLoginResponse(favoritesFromCache);

    // Bước 2: 🔥 GỌI API để load dữ liệu mới nhất (background sync)
    print('💖 [AppInitializer] Fetching fresh favorites from API...');
    context.read<FavoritesCubit>().loadFavorites(user.id);

    // ✅ Load UserProfileCubit (for headers/popups)
    context.read<UserProfileCubit>().loadUserProfile(user);
    print(
      '✅ [AppInitializer] ProfileCubit, CartCubit, FavoritesCubit, and UserProfileCubit loaded',
    );

    // 🔔 Load recent notifications ngay khi đăng nhập để hiển thị badge
    _loadRecentNotifications(context, user);

    // 💬 ⭐ BƯỚC MỚI: Khởi tạo Global Listeners cho Admin/Support
    _initializeConversationListenersForAdminSupport(context, user);
  }

  /// 🔔 Load recent notifications dựa trên role của user
  void _loadRecentNotifications(BuildContext context, UserModel user) {
    try {
      final primaryRole = user.primaryRole.toUpperCase();
      final userRoles = user.roles.map((r) => r.toUpperCase()).toList();

      print('🔔 [AppInitializer] _loadRecentNotifications called');
      print(
        '🔔 [AppInitializer] Primary role: $primaryRole, roles: $userRoles',
      );

      final notificationCubit = context.read<NotificationCubit>();
      print('🔔 [AppInitializer] NotificationCubit found: $notificationCubit');

      // Check nếu là Admin hoặc Customer Support
      if (primaryRole == 'ADMIN' ||
          primaryRole == 'CUSTOMER_SUPPORT' ||
          userRoles.contains('ADMIN') ||
          userRoles.contains('CUSTOMER_SUPPORT')) {
        print('🔔 [AppInitializer] Loading recent MANAGER notifications...');
        notificationCubit.loadRecentManagerNotifications();
      } else {
        // Customer
        print('🔔 [AppInitializer] Loading recent CUSTOMER notifications...');
        notificationCubit.loadRecentCustomerNotifications();
      }
    } catch (e, stackTrace) {
      print('❌ [AppInitializer] Error loading notifications: $e');
      print('   StackTrace: $stackTrace');
    }
  }

  /// 💬 Khởi tạo listeners toàn cục cho ConversationListCubit
  /// ⭐ CHỈ gọi cho user có role ADMIN hoặc CUSTOMER_SUPPORT
  Future<void> _initializeConversationListenersForAdminSupport(
    BuildContext context,
    UserModel user,
  ) async {
    final primaryRole = user.primaryRole.toUpperCase();
    final userRoles = user.roles.map((r) => r.toUpperCase()).toList();

    print('💬 [ConversationInit] Primary role: $primaryRole');
    print('💬 [ConversationInit] User roles: $userRoles');

    // ✅ Kiểm tra xem user có role ADMIN hoặc CUSTOMER_SUPPORT không
    String? effectiveRole;
    if (primaryRole == 'ADMIN' || primaryRole == 'CUSTOMER_SUPPORT') {
      effectiveRole = primaryRole;
    } else if (userRoles.contains('ADMIN')) {
      effectiveRole = 'ADMIN';
    } else if (userRoles.contains('CUSTOMER_SUPPORT')) {
      effectiveRole = 'CUSTOMER_SUPPORT';
    }

    if (effectiveRole != null) {
      print(
        '🎯 [ConversationInit] Initializing GLOBAL listeners for role: $effectiveRole',
      );

      try {
        // ⭐ BƯỚC 1: Khởi tạo global listeners (connect WebSocket + subscribe support notifications)
        await context.read<ConversationListCubit>().initializeGlobalListeners(
          effectiveRole,
        );

        print('✅ [ConversationInit] Global listeners initialized successfully');

        // ⭐ BƯỚC 2: Load conversations NGAY SAU KHI LOGIN
        // Dữ liệu sẽ được load MỘT LẦN và tự động cập nhật qua WebSocket
        print('📋 [ConversationInit] Loading initial conversations...');
        await context.read<ConversationListCubit>().loadConversations(
          userRole: effectiveRole,
        );
        print('✅ [ConversationInit] Initial conversations loaded');
      } catch (e, stackTrace) {
        print('❌ [ConversationInit] Failed to initialize listeners: $e');
        print('   StackTrace: $stackTrace');
      }
    } else {
      print(
        '⏭️ [ConversationInit] User is not Admin/Support, skipping conversation listeners',
      );
      print('   Available roles: $userRoles');
    }
  }

  @override
  void initState() {
    super.initState();

    // 🚀 Giai đoạn 3: Tự động restore session khi app khởi động
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Gọi tryAutoLogin() từ AuthCubit mới (BLoCProvidersWrapper)
      try {
        final authCubit = context.read<bloc_pattern.AuthCubit>();

        // ✅ CRITICAL: Đăng ký listener để theo dõi AuthState changes
        _authSubscription = authCubit.stream.listen((authState) {
          print(
            '🔥 [AppInitializer] AuthState changed: ${authState.runtimeType}',
          );
          if (authState is bloc_auth.AuthAuthenticated) {
            print(
              '✅ [AppInitializer] Stream listener detected AuthAuthenticated',
            );
            _handleAuthenticatedState(context, authState);
          } else if (authState is bloc_auth.AuthUnauthenticated ||
              authState is bloc_auth.AuthLogoutSuccess) {
            // 🔄 Reset flag khi user logout để lần đăng nhập tiếp theo sẽ load lại
            print(
              '🔄 [AppInitializer] User logged out, resetting initialization flag',
            );
            _hasInitializedForCurrentUser = false;
            _currentUserId = null;
          }
        });

        // ✅ Check current state trước khi tryAutoLogin
        final currentState = authCubit.state;
        print(
          '🔍 [AppInitializer] Current state BEFORE tryAutoLogin: ${currentState.runtimeType}',
        );

        // 🚀 Gọi tryAutoLogin
        print('🚀 [AppInitializer] Calling tryAutoLogin...');
        authCubit.tryAutoLogin();

        // ❌ REMOVED: Không cần .then() callback vì stream listener đã handle rồi
        // Tránh duplicate calls to _handleAuthenticatedState
      } catch (e) {
        print('⚠️ [AppInitializer] Failed to call tryAutoLogin: $e');
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
