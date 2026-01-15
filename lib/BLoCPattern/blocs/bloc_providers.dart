import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/chat/chat_cubit.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/auth_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/cart_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/product_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/product_detail_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/suppliers_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/staff/staff_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/customer/customer_reponsitory_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/profile/profile_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/campaign_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/voucher_respository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/search_history/search_history_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/orders/order_repository_impl.dart';
import 'products/products_cubit.dart';
import 'customer_products/customer_products_cubit.dart';
import 'productDetail/productDetail_cubit.dart';
import 'cart/cart_cubit.dart';
import 'auth/auth_cubit.dart';
import 'auth/auth_state.dart';
import 'favorites/favorites_cubit.dart';
import 'staff/staff_cubit.dart';
import 'customer/customer_cubit.dart';
import 'profile/profile_cubit.dart';
import 'category/cateory_cubit.dart';
import 'supplier/supplier_cubit.dart';
import 'promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_cubit.dart';
import 'sidebar_categories/sidebar_categories_cubit.dart';
import 'search_history/search_history_cubit.dart';
import 'orders/orders_cubit.dart';
import 'package:green_connect/features/13_account/Profile/form_save_product/cubit/saved_products_cubit.dart';
import 'request/request_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/request_responsitory_impl.dart';
import 'package:green_connect/features/13_account/Profile/form_support/bloc/support_request_cubit.dart';

import 'chat/conversation_list_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/conversations/chat_repository_impl.dart';

import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';

import 'notify/notify_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/notify_responsitory_impl.dart';

import 'package:green_connect/BLoCPattern/core/reports/report_cubit.dart';
import 'package:green_connect/BLoCPattern/core/reports/report_repository_impl.dart';
import 'footer/footer_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/footer/footer_repository_impl.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_cubit.dart';
import 'package:green_connect/data/repositories/impl/product_category_repository_impl.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/cubit/campaign_product_cubit.dart';

// AI Chat imports
import 'package:green_connect/features/22_chat_with_ai/cubit/ai_chat_cubit.dart';
import 'package:green_connect/features/22_chat_with_ai/request/chat_ai_responsitory_impl.dart';

// System Configuration imports
import 'system_config/system_config_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/system_config/system_config_repository_impl.dart';

/// 🔔 Global Notification Cubit instance (Singleton pattern)
final NotificationCubit _globalNotificationCubit = NotificationCubit(
  repository: NotificationRepositoryImpl(),
);

/// 🔔 Getter to access global Notification Cubit (for logout clear cache)
NotificationCubit getGlobalNotificationCubit() => _globalNotificationCubit;

/// 👤 Global Profile Cubit instance (Singleton pattern)
final ProfileCubit _globalProfileCubit = ProfileCubit(
  repository: ProfileRepositoryImpl(),
);

/// 👤 Getter to access global Profile Cubit (for logout clear cache)
ProfileCubit getGlobalProfileCubit() => _globalProfileCubit;

/// 💬 Global Conversation List Cubit instance (Singleton pattern)
final ConversationListCubit _globalConversationListCubit =
    ConversationListCubit(ChatRepositoryImpl());

/// 💬 Getter to access global Conversation List Cubit (for logout clear cache)
ConversationListCubit getGlobalConversationListCubit() =>
    _globalConversationListCubit;

/// 💬 Global Chat Cubit instance (Singleton pattern)
final ChatCubit _globalChatCubit = ChatCubit();

/// 💬 Getter to access global Chat Cubit (for logout clear cache)
ChatCubit getGlobalChatCubit() => _globalChatCubit;

/// 📦 BLoC Providers Wrapper
///
/// Provides all Cubits with their repository dependencies
/// Usage: Wrap your app with this provider
class BLoCProvidersWrapper extends StatelessWidget {
  final Widget child;

  const BLoCProvidersWrapper({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 🔑 AuthCacheService bây giờ là SINGLETON
    // Mọi nơi gọi AuthCacheService() đều nhận được CÙNG 1 instance
    // → AuthRepository, AuthCubit, RouteGuard đều dùng chung!

    return MultiBlocProvider(
      providers: [
        // 👤 Auth Cubit - AuthCacheService tự động là singleton
        BlocProvider<AuthCubit>(
          create: (_) => AuthCubit(
            authRepository: AuthRepositoryImpl(
              cacheService: AuthCacheService(),
            ),
            authCache: AuthCacheService(),
          ),
        ),

        // 💖 Favorites Cubit - Quản lý yêu thích toàn cục với Optimistic UI
        BlocProvider<FavoritesCubit>(
          create: (context) =>
              FavoritesCubit(authCubit: context.read<AuthCubit>()),
        ),

        // 💖 Saved Products Cubit - Adapter cho Saved Products page với SWR
        BlocProvider<SavedProductsCubit>(
          create: (context) => SavedProductsCubit(
            authCubit: context.read<AuthCubit>(),
            favoritesCubit: context.read<FavoritesCubit>(),
          ),
        ),

        // 👥 Staff Cubit - Quản lý nhân viên
        BlocProvider<StaffCubit>(
          create: (_) => StaffCubit(repository: StaffRepositoryImpl()),
        ),

        // 👤 Customer Cubit - Quản lý khách hàng
        BlocProvider<CustomerCubit>(
          create: (_) => CustomerCubit(repository: CustomerRepositoryImpl()),
        ),

        // 👤 Profile Cubit - Quản lý profile user với SWR (SINGLETON)
        BlocProvider<ProfileCubit>.value(value: _globalProfileCubit),

        // 👤 User Profile Cubit - Quản lý thông tin profile (avatar, name, phone) với auto-sync
        BlocProvider<UserProfileCubit>(
          create: (context) {
            final authRepository = RepositoryProvider.of<AuthRepository>(
              context,
            );
            final authCubit = context.read<AuthCubit>();

            final cubit = UserProfileCubit(
              authRepository: authRepository,
              authCubit: authCubit,
            );

            // Load user từ AuthCubit nếu đã đăng nhập
            final authState = authCubit.state;
            if (authState is AuthAuthenticated) {
              cubit.loadUserProfile(authState.user);
            }

            return cubit;
          },
        ),

        BlocProvider<ProductsCubit>(
          create: (_) => ProductsCubit(repository: ProductRepositoryImpl()),
        ),

        // 🛍️ Customer Products Cubit (PUBLIC - Latest, Best-Selling, Flash-Sale, Featured)
        BlocProvider<CustomerProductsCubit>(
          create: (_) => CustomerProductsCubit(
            repository: CustomerProductRepositoryImpl(),
          ),
          // ❌ KHÔNG load ở đây nữa - HomeScreen sẽ load trong initState()
          // → Tránh bị reset khi responsive resize
        ),

        // 🛒 Cart Cubit - Requires AuthCubit dependency
        BlocProvider<CartCubit>(
          create: (context) {
            final authCubit = context.read<AuthCubit>();
            return CartCubit(
              repository: CartRepositoryImpl(authCubit: authCubit),
              authCubit: authCubit,
            );
          },
        ),

        // 📚 Categories Cubit
        BlocProvider<CategoriesCubit>(
          create: (_) => CategoriesCubit(
            repository: CategoriesRepositoryImpl(apiClient: ApiClient()),
          ),
        ),

        // 🏪 Suppliers Cubit
        BlocProvider<SuppliersCubit>(
          create: (_) => SuppliersCubit(
            repository: SuppliersRepositoryImpl(apiClient: ApiClient()),
          ),
        ),

        // 🎟️ Vouchers Cubit
        BlocProvider<VouchersCubit>(
          create: (_) => VouchersCubit(
            repository: VoucherRepositoryImpl(apiClient: ApiClient()),
          ),
        ),

        // 🎁 Campaigns Cubit
        BlocProvider<CampaignsCubit>(
          create: (_) => CampaignsCubit(
            repository: CampaignsRepositoryImpl(apiClient: ApiClient()),
          ),
        ),

        // 🎯 Campaign Product Cubit - Quản lý sản phẩm campaigns với SWR Pattern
        BlocProvider<CampaignProductCubit>(
          create: (_) =>
              CampaignProductCubit(repository: CustomerProductRepositoryImpl()),
        ),

        BlocProvider<SidebarCategoriesCubit>(
          create: (_) {
            final cubit = SidebarCategoriesCubit(
              repository: CategoriesRepositoryImpl(apiClient: ApiClient()),
            );
            // ✅ Load categories 1 LẦN khi app start (giống CampaignsCubit)
            cubit.loadSidebarCategories();
            return cubit;
          },
        ),

        // 🔍 Search History Cubit - Quản lý lịch sử tìm kiếm
        BlocProvider<SearchHistoryCubit>(
          create: (_) => SearchHistoryCubit(
            repository: SearchHistoryRepositoryImpl(apiClient: ApiClient()),
          ),
        ),

        // 📦 Product Detail Cubit - Chi tiết sản phẩm với SWR
        BlocProvider<ProductDetailCubit>(
          create: (_) =>
              ProductDetailCubit(repository: ProductDetailRepositoryImpl()),
        ),

        // 📋 Orders Cubit - Quản lý đơn hàng
        BlocProvider<OrdersCubit>(
          create: (_) => OrdersCubit(repository: OrderRepositoryImpl()),
        ),

        // 📝 Order Request Cubit - Quản lý yêu cầu đơn hàng (hỗ trợ, hoàn tiền, tư vấn)
        BlocProvider<OrderRequestCubit>(
          create: (_) =>
              OrderRequestCubit(repository: OrderRequestRepositoryImpl()),
        ),

        // 🎭 Support Request Cubit - Adapter cho legacy UI
        BlocProvider<SupportRequestCubit>(
          create: (context) => SupportRequestCubit(
            orderRequestCubit: context.read<OrderRequestCubit>(),
          ),
        ),

        // 💬 Conversation List Cubit - Quản lý danh sách conversations (GLOBAL SINGLETON)
        // ⭐ Admin/Support: Cubit này sẽ tồn tại xuyên suốt session, không bị hủy khi chuyển tab
        BlocProvider<ConversationListCubit>(
          create: (_) => _globalConversationListCubit,
        ),

        // 💬 Chat Cubit - Quản lý chat với support (GLOBAL SINGLETON cho Customer)
        // ⭐ Customer: Cubit này sẽ tồn tại xuyên suốt session, không bị loading lại khi mở/đóng chat
        BlocProvider<ChatCubit>(create: (_) => _globalChatCubit),

        // �🔔 Notification Cubit - Quan ly thong bao he thong voi SWR Pattern (Global Singleton)
        BlocProvider<NotificationCubit>(
          create: (_) => _globalNotificationCubit,
        ),

        // 📊 Report Cubit - Quan ly bao cao phan tich voi SWR Pattern
        BlocProvider<ReportCubit>(
          create: (_) => ReportCubit(repository: ReportRepositoryImpl()),
        ),
        // 📑 Footer Cubit - Quản lý footer settings với SWR Pattern
        BlocProvider<FooterCubit>(
          create: (_) => FooterCubit(repository: FooterRepositoryImpl()),
        ),

        // 📂 Product Category Cubit - Quản lý sản phẩm theo danh mục với SWR Pattern
        BlocProvider<ProductCategoryCubit>(
          create: (_) =>
              ProductCategoryCubit(repository: ProductCategoryRepositoryImpl()),
        ),
        // 🤖 AI Chat Cubit - Quản lý chat với AI bot (Global Singleton)
        BlocProvider<AiChatCubit>(
          create: (_) => AiChatCubit(repository: AiChatRepositoryImpl()),
        ),

        // ⚙️ System Configuration Cubit - Quản lý cấu hình hệ thống (Chatbot Prompt) với SWR Pattern
        BlocProvider<SystemConfigCubit>(
          create: (_) =>
              SystemConfigCubit(repository: SystemConfigRepositoryImpl()),
        ),

        // Add more Cubits here as they are implemented:
        // - CategoriesCubit
        // - SuppliersCubit
        // - ReviewsCubit
        // - VouchersCubit
        // - PromotionsCubit
        // - AddressesCubit
        // - NotificationsCubit
        // - ConversationsCubit
      ],
      child: child,
    );
  }
}
