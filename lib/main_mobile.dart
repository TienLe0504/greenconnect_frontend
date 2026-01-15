import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'config/router/mobile_router.dart';
import 'config/theme/mobile_theme.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository.dart'; // 🔐 Use BLoCPattern AuthRepository
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository_impl.dart'; // 🔐 Use BLoCPattern AuthRepositoryImpl
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart'; // ✅ Import AuthCubit
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart'
    as bloc_pattern; // 🔐 Import AuthCubit từ BLoCPattern (aliased)
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart'
    as bloc_auth; // Import AuthState
import 'package:green_connect/features/9_Navbar/navbar/sidebar_bloc.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/bloc_providers.dart'; // 🔐 Import BLoCProvidersWrapper
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart'; // Import ProfileCubit
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart'; // 🛒 Import CartCubit
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart'; // 💖 Import FavoritesCubit
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart'; // 📦 Import CacheManager
import 'package:green_connect/BLoCPattern/core/repositories/product_review_repository.dart'; // 📝 Import ProductReviewRepository
import 'package:green_connect/presentation/product_section/cubit/product_section_cubit.dart'; // 📦 Import ProductSectionCubit
import 'package:green_connect/BLoCPattern/core/services/fcm_service.dart'; // 🔔 Import FCMService
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart'
    as bloc_notify; // 🔔 Import NotificationCubit from BLoC Pattern
import 'package:green_connect/BLoCPattern/core/repositories/notify/notify_responsitory.dart'; // 🔔 Import NotificationRepository
import 'package:green_connect/BLoCPattern/core/repositories/notify/notify_responsitory_impl.dart'; // 🔔 Import NotificationRepositoryImpl
import 'package:green_connect/BLoCPattern/blocs/chat/conversation_list_cubit.dart'; // 💬 Import ConversationListCubit
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart'; // Import User model
import 'dart:async'; // Import StreamSubscription

/// 🔑 Global Navigator Key để FCMService có thể navigate từ background/terminated
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// 🔔 TOP-LEVEL FUNCTION cho Firebase Background Message Handler
/// PHẢI là top-level function (không nằm trong class) để hoạt động khi app terminated
/// Firebase sẽ gọi function này khi nhận notification trong background/terminated state
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // ⚠️ QUAN TRỌNG: Phải khởi tạo Firebase trong background handler
  // vì khi app terminated, Firebase chưa được init
  await Firebase.initializeApp();

  print('');
  print('📬 ═══════════════════════════════════════════════════════════');
  print('📬 [BackgroundHandler] RECEIVED BACKGROUND/TERMINATED MESSAGE!');
  print('📬 [BackgroundHandler] Message ID: ${message.messageId}');
  print('📬 [BackgroundHandler] Title: ${message.notification?.title}');
  print('📬 [BackgroundHandler] Body: ${message.notification?.body}');
  print('📬 [BackgroundHandler] Data: ${message.data}');
  print('📬 ═══════════════════════════════════════════════════════════');
  print('');

  // ⚠️ LƯU Ý: Không thể access Flutter widgets/state ở đây
  // Chỉ có thể làm các tác vụ nhẹ như:
  // - Log message
  // - Lưu vào local storage (nếu cần)
  // - Gọi API (nếu cần)

  // Notification sẽ tự động hiển thị bởi hệ thống (Android/iOS)
  // Khi user tap vào notification, app sẽ mở và xử lý trong:
  // - onMessageOpenedApp (nếu app ở background)
  // - getInitialMessage (nếu app terminated)
}

void main() async {
  // ✅ Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 Initialize Firebase FIRST (required for FCM)
  try {
    await Firebase.initializeApp();
    print('✅ [main_mobile] Firebase initialized successfully');
  } catch (e) {
    print('❌ [main_mobile] Firebase init error: $e');
  }

  // 🔔 ĐĂNG KÝ BACKGROUND MESSAGE HANDLER (PHẢI gọi SAU Firebase.initializeApp)
  // Đây là handler cho push notifications khi app ở background hoặc terminated
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  print('✅ [main_mobile] Background message handler registered');

  // Cấu hình cho mobile: chỉ cho phép portrait mode
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ✅ Initialize CacheManager FIRST (for Hive cache)
  try {
    await CacheManager().init();
    print('✅ [main_mobile] CacheManager initialized successfully');
  } catch (e) {
    print('❌ [main_mobile] Failed to initialize CacheManager: $e');
  }

  // 🔔 Set navigatorKey cho FCMService TRƯỚC khi initialize
  FCMService.navigatorKey = navigatorKey;
  print('🔑 [main_mobile] NavigatorKey set for FCMService');

  // 🔔 PRE-FETCH FCM Token (nếu user đã cấp quyền)
  // Chạy ngầm để khi user bấm Login là có token ngay lập tức
  try {
    print('🚀 [main_mobile] Pre-fetching FCM token...');
    FCMService().initialize(); // Không await để không block UI
    print('✅ [main_mobile] FCM Service initialized in background');
  } catch (e) {
    print('⚠️ [main_mobile] FCM Service init warning: $e');
  }

  runApp(const MyAppMobile());
}

class MyAppMobile extends StatelessWidget {
  const MyAppMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => AuthRepositoryImpl()),
        RepositoryProvider<NotificationRepository>(
          create: (_) => NotificationRepositoryImpl(),
        ),
        RepositoryProvider<ProductReviewRepository>(
          create: (_) => ProductReviewRepository(),
        ),
      ],
      child: BLoCProvidersWrapper(
        // 🔐 BLoCProvidersWrapper phải wrap ngoài để tất cả Cubit available (bao gồm CampaignsCubit)
        // 🔔 NotificationCubit đã được provide trong BLoCProvidersWrapper (global singleton)
        child: MultiBlocProvider(
          providers: [
            BlocProvider<SidebarBloc>(create: (context) => SidebarBloc()),
            // ✅ UserProfileCubit with AuthCubit reference
            BlocProvider<UserProfileCubit>(
              create: (context) => UserProfileCubit(
                authRepository: context.read<AuthRepository>(),
                authCubit: context.read<AuthCubit>(), // ⭐ Link to AuthCubit
              ),
            ),
            // 📦 ProductSectionCubit cho Home Screen (tránh flicker skeleton)
            BlocProvider<ProductSectionCubit>(
              create: (context) => ProductSectionCubit(
                pageSize: 10, // Load 10 sản phẩm ban đầu
                loadMorePageSize: 10, // Load thêm 10 sản phẩm mỗi lần
                supportsPagination: true,
              )..loadProducts(), // Load ngay khi khởi tạo
            ),
          ],
          child: _AppInitializer(
            child: MaterialApp(
              navigatorKey:
                  navigatorKey, // 🔑 Để FCMService có thể navigate từ background
              title: 'GreenConnect Mobile',
              theme: MobileTheme.lightTheme,
              darkTheme: MobileTheme.darkTheme,
              themeMode: ThemeMode.light,
              onGenerateRoute: MobileRouter.onGenerateRoute,
              initialRoute: MobileRouter.home,
              debugShowCheckedModeBanner: false,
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

  /// 💬 Khởi tạo listeners toàn cục cho ConversationListCubit
  /// ⭐ CHỈ gọi cho user có role ADMIN hoặc CUSTOMER_SUPPORT
  Future<void> _initializeConversationListenersForAdminSupport(
    BuildContext context,
    UserModel user,
  ) async {
    final primaryRole = user.primaryRole.toUpperCase();
    final userRoles = user.roles.map((r) => r.toUpperCase()).toList();

    print('💬 [ConversationInit Mobile] Primary role: $primaryRole');
    print('💬 [ConversationInit Mobile] User roles: $userRoles');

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
        '💬 [ConversationInit Mobile] ✅ User is $effectiveRole - Initializing global listeners',
      );

      try {
        // ⏰ Delay 2 giây để đảm bảo WebSocket đã kết nối
        await Future.delayed(const Duration(seconds: 2));

        if (mounted && context.mounted) {
          // ✅ Khởi tạo listeners toàn cục
          context.read<ConversationListCubit>().initializeGlobalListeners(
            user.id,
          );
          print(
            '💬 [ConversationInit Mobile] ✅ Global listeners initialized for $effectiveRole',
          );

          // ✅ Load danh sách conversations
          context.read<ConversationListCubit>().loadConversations(
            userRole: effectiveRole,
          );
          print(
            '💬 [ConversationInit Mobile] ✅ Conversations loaded for $effectiveRole',
          );
        }
      } catch (e, stackTrace) {
        print(
          '❌ [ConversationInit Mobile] Failed to initialize global listeners: $e',
        );
        print('❌ StackTrace: $stackTrace');
      }
    } else {
      print(
        '💬 [ConversationInit Mobile] ⚠️ User is not ADMIN/CUSTOMER_SUPPORT - Skipping global listeners',
      );
    }
  }

  @override
  void initState() {
    super.initState();

    // 🚀 Giai đoạn 3: Tự động restore session khi app khởi động (giống web)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Gọi tryAutoLogin() từ AuthCubit mới (BLoCProvidersWrapper)
      try {
        final authCubit = context.read<bloc_pattern.AuthCubit>();
        authCubit.tryAutoLogin();
        print('🚀 [AppInitializer Mobile] Called tryAutoLogin() at app start');

        // 🔥 Listen to AuthState changes để load profile và cart khi authenticated
        _authSubscription = authCubit.stream.listen((authState) {
          if (authState is bloc_auth.AuthAuthenticated) {
            final user = authState.user;
            final email = user.email;
            print(
              '📞 [AppInitializer Mobile] User authenticated, loading profiles for: $email',
            );

            // ✅ Load ProfileCubit (for avatar/email display)
            context.read<ProfileCubit>().getProfileByEmail(email);

            // ✅ Load cart tự động khi user đã đăng nhập
            print(
              '🛍️ [AppInitializer Mobile] Loading cart for authenticated user',
            );
            context.read<CartCubit>().loadCart();

            // 💖 Load Favorites tự động khi user đã đăng nhập
            print(
              '💖 [AppInitializer Mobile] Initializing favorites for authenticated user',
            );
            context.read<FavoritesCubit>().initializeFromAuth();

            // ✅ Load UserProfileCubit (for headers/popups)
            context.read<UserProfileCubit>().loadUserProfile(user);
            print(
              '✅ [AppInitializer Mobile] ProfileCubit, CartCubit, FavoritesCubit, and UserProfileCubit loaded',
            );

            // 🔔 Load recent notifications ngay khi đăng nhập để hiển thị badge
            try {
              final primaryRole = user.primaryRole.toUpperCase();
              final userRoles = user.roles.map((r) => r.toUpperCase()).toList();

              print('🔔 [AppInitializer Mobile] Loading notifications...');
              print('🔔 [AppInitializer Mobile] Primary role: $primaryRole');

              final notificationCubit = context
                  .read<bloc_notify.NotificationCubit>();
              print(
                '🔔 [AppInitializer Mobile] NotificationCubit found: $notificationCubit',
              );

              if (primaryRole == 'ADMIN' ||
                  primaryRole == 'CUSTOMER_SUPPORT' ||
                  userRoles.contains('ADMIN') ||
                  userRoles.contains('CUSTOMER_SUPPORT')) {
                print(
                  '🔔 [AppInitializer Mobile] Loading recent MANAGER notifications...',
                );
                notificationCubit.loadRecentManagerNotifications();
              } else {
                print(
                  '🔔 [AppInitializer Mobile] Loading recent CUSTOMER notifications...',
                );
                // ✅ CHỈ load recent (6 items) cho bell badge - GIỐNG WEB
                // Trang notify_mobile.dart sẽ tự gọi paginated list trong initState
                notificationCubit.loadRecentCustomerNotifications();
              }
            } catch (e, stackTrace) {
              print(
                '❌ [AppInitializer Mobile] Error loading notifications: $e',
              );
              print('   StackTrace: $stackTrace');
            }

            // 💬 ⭐ BƯỚC MỚI: Khởi tạo Global Listeners cho Admin/Support
            _initializeConversationListenersForAdminSupport(context, user);
          }
        });
      } catch (e) {
        print('⚠️ [AppInitializer Mobile] Failed to call tryAutoLogin: $e');
      }

      print('🚀 [AppInitializer Mobile] Loaded test user profile at app start');

      // ✅ Customer products được load tự động trong BLoCProvidersWrapper
      // Không cần init ở đây nữa!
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
