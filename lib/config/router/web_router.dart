// lib/config/router/web_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/auth/auth_notifier.dart';
import 'package:green_connect/BLoCPattern/core/auth/user_role.dart';
import 'package:green_connect/features/13_account/profile_screen.dart';
import 'package:green_connect/features/1_home/screens/home_screen.dart';
import 'package:green_connect/features/14_Find/Screen/FindScreen.dart';
import 'package:green_connect/features/15_Page_categories.dart/screen/CategoriesScreen.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/screen/CampaignsScreen.dart';
import 'package:green_connect/features/15_ProductDetail/ProductDetailScreen.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/features/18_payment/screens/payment_screen.dart';
import 'package:green_connect/features/18_payment/screens/order_success_screen.dart';
import 'package:green_connect/features/18_payment/screens/payment_result_screen.dart';
import 'package:green_connect/features/13_account/Profile/form_support/screens/support_request_list_screen.dart';

// 🛡️ Route Guard - Kiểm tra quyền truy cập
import 'package:green_connect/BLoCPattern/core/auth/route_guard.dart';

// ✅ Admin Dashboard
import 'package:green_connect/manage/dashboard/screens/admin_dashboard_screen.dart';
import 'package:green_connect/manage/manage_report/manage_report_screen.dart';
import 'package:green_connect/manage/notify/notify_list_screen.dart';
import 'package:green_connect/manage/products/screens/product_add.dart';
import 'package:green_connect/manage/products/screens/product_edit.dart';
// ✅ Products Management
import 'package:green_connect/manage/products/screens/products_list_screen.dart';

import 'package:green_connect/manage/products/models/product_models.dart';
// ✅ Orders Management
import 'package:green_connect/manage/orders/manage_order_screen.dart';
import 'package:green_connect/manage/orders/order_detail_screen.dart';
// ✅ Requests Management
import 'package:green_connect/manage/request/list_request_screen.dart';
import 'package:green_connect/manage/request/request_detail_screen.dart';
// ✅ Messages Management
import 'package:green_connect/manage/message/adim_message_screen.dart';
// ✅ Vouchers Management
import 'package:green_connect/manage/voucher/voucher_list_screen.dart';
import 'package:green_connect/manage/voucher/add_voucher.dart';
import 'package:green_connect/manage/voucher/edit_voucher.dart';
// ✅ Promotions Management
import 'package:green_connect/manage/promotion/promotions_list_screen.dart';
import 'package:green_connect/manage/promotion/promotion_add.dart';
import 'package:green_connect/manage/promotion/promotion_edit.dart';
// ✅ Categories Management
import 'package:green_connect/manage/category/list_category.dart';
import 'package:green_connect/manage/category/category_add.dart';
import 'package:green_connect/manage/category/category_edit.dart';
// ✅ Suppliers Management
import 'package:green_connect/manage/supplier/list_supplier.dart';
import 'package:green_connect/manage/supplier/supplier_add.dart';
import 'package:green_connect/manage/supplier/supplier_edit.dart';
// ✅ Settings Management
import 'package:green_connect/manage/manage_setting.dart/settings_screen.dart';

// ✅ Reviews Management
import 'package:green_connect/manage/reviews/screens/admin_review_screen.dart';
import 'package:green_connect/manage/user/screen/admin_user_screen.dart';
import 'package:green_connect/manage/user/screen/admin_user_view_screen.dart';
import 'package:green_connect/manage/user/screen/admin_add_user_screen.dart';
import 'package:green_connect/manage/user/screen/admin_customer_screen_new.dart';
import 'package:green_connect/manage/user/screen/admin_customer_view_screen_new.dart';
import 'package:green_connect/manage/user/screen/admin_staff_screen.dart';
import 'package:green_connect/manage/user/screen/admin_staff_view_screen.dart';
// ✅ Admin Profile & Auth
import 'package:green_connect/manage/profile/profile_screen.dart';
import 'package:green_connect/manage/profile/forgot_passwword_admin.dart';
import 'package:green_connect/manage/loginAdmin/loginAdmin.dart';
import 'package:green_connect/manage/loginAdmin/authenticated.dart';
import 'package:green_connect/manage/loginAdmin/activeAccount.dart';
import 'package:green_connect/manage/loginAdmin/DialogUpdateProfile.dart';
import 'package:green_connect/manage/loginAdmin/qr_screen.dart';
import 'package:green_connect/manage/loginAdmin/otp_screen.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_initial_response.dart';

// ✅ NEW: Analytical Report Screen
import 'package:green_connect/manage/analytical_report/manage_analytical_report_screen.dart';

class WebRouter {
  // 🔑 Global Navigator Key cho FCMService (Web)
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // 🔔 Global ScaffoldMessenger Key cho FCMService SnackBar
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  // 🔍 Getter để lấy trang mặc định theo role
  static String getDefaultManagementRoute() {
    return AuthNotifier.instance.getDefaultRoute();
  }

  // ✅ Ánh xạ giữa TÊN TAB và INDEX cho ProfileCombination
  static const Map<String, int> profileTabRoutes = {
    'orders': 0,
    'saved': 1,
    'buy-again': 2,
    'points': 3,
    'vouchers': 4,
    'settings': 5,
    'support': 6,
    'notifications': 7,
  };

  /// 🛡️ Kiểm tra quyền truy cập Management routes
  static String? _checkManagementAccess(
    BuildContext context,
    GoRouterState state,
  ) {
    final authNotifier = AuthNotifier.instance;

    // ⏳ Chờ tryAutoLogin hoàn tất trước khi kiểm tra
    if (!authNotifier.isAuthReady) {
      final redirectPath = Uri.encodeComponent(state.matchedLocation);
      return '/manage/loading?redirect=$redirectPath';
    }

    if (!authNotifier.isAuthenticated) {
      return '/manage/login';
    }

    // 🚫 Kiểm tra nếu là CUSTOMER → không cho phép vào management
    if (authNotifier.userRoles.contains(UserRole.customer) &&
        authNotifier.userRoles.length == 1) {
      return '/manage/login';
    }

    // Kiểm tra role có quyền truy cập route không
    final route = state.matchedLocation;
    if (!authNotifier.canAccessRoute(route)) {
      final defaultRoute = authNotifier.getDefaultRoute();
      return defaultRoute;
    }

    return null; // Cho phép truy cập
  }

  /// 🔒 Kiểm tra auth routes (login, otp, qr, activate)
  static String? _checkAuthRoutes(BuildContext context, GoRouterState state) {
    final authNotifier = AuthNotifier.instance;

    // ⏳ Chờ tryAutoLogin hoàn tất trước khi kiểm tra
    if (!authNotifier.isAuthReady) {
      final redirectPath = Uri.encodeComponent(state.matchedLocation);
      return '/manage/loading?redirect=$redirectPath';
    }

    if (authNotifier.isAuthenticated) {
      // 🔓 Nếu là CUSTOMER → CHO PHÉP vào trang login
      if (authNotifier.userRoles.contains(UserRole.customer) &&
          authNotifier.userRoles.length == 1) {
        return null;
      }
      // ✅ Đã đăng nhập (không phải CUSTOMER) → CHẶN truy cập auth routes
      final defaultRoute = authNotifier.getDefaultRoute();
      return defaultRoute;
    }
    return null; // Cho phép truy cập trang auth
  }

  /// 👤 Kiểm tra quyền truy cập Profile routes
  static String? _checkProfileAccess(
    BuildContext context,
    GoRouterState state,
  ) {
    final authNotifier = AuthNotifier.instance;

    if (!authNotifier.isAuthReady) {
      return null; // ✅ Đợi auth ready, không redirect
    }

    if (!authNotifier.isAuthenticated) {
      return '/'; // Redirect về home page
    }
    return null; // Cho phép truy cập
  }

  // ✅ Khởi tạo GoRouter - điểm chính của hệ thống routing mới
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    refreshListenable:
        AuthNotifier.instance, // 🔥 Lắng nghe thay đổi của isAuthenticated
    routes: [
      // 🏠 Home
      GoRoute(
        path: '/',
        name: 'home',
        // ✅ Sửa: Dùng NoTransitionPage
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: HomeScreen()),
      ),

      // 🔍 Find/Search
      GoRoute(
        path: '/find',
        name: 'find',
        pageBuilder: (context, state) {
          final query = state.uri.queryParameters['q'] ?? '';
          final timestamp = state.uri.queryParameters['t'];
          return NoTransitionPage(
            child: FindScreen(searchQuery: query, timestamp: timestamp),
          );
        },
      ),

      // 🌿 Category
      GoRoute(
        path: '/category',
        name: 'category',
        // ✅ Sửa: Dùng NoTransitionPage
        pageBuilder: (context, state) {
          final categoryName = state.uri.queryParameters['name'];
          final categoryId = state.uri.queryParameters['id'];
          return NoTransitionPage(
            child: CategoriesScreen(
              categoryName: categoryName,
              categoryId: categoryId,
            ),
          );
        },
      ),

      // 🎯 Filter Products / Campaigns
      GoRoute(
        path: '/products/filter',
        name: 'products-filter',
        // ✅ Sửa: Dùng NoTransitionPage
        pageBuilder: (context, state) {
          final params = state.uri.queryParameters;
          final title = params['title'];
          final isNew = params['isNew'] == 'true' ? true : null;
          final isBestSeller = params['isBestSeller'] == 'true' ? true : null;
          final isOnSale = params['isOnSale'] == 'true' ? true : null;
          final isFeatured = params['isFeatured'] == 'true' ? true : null;
          final isHighRating = params['isHighRating'] == 'true' ? true : null;
          final campaignSlug = params['slug'];

          return NoTransitionPage(
            child: CampaignsScreen(
              title: title,
              isNew: isNew,
              isBestSeller: isBestSeller,
              isOnSale: isOnSale,
              isFeatured: isFeatured,
              isHighRating: isHighRating,
              campaignSlug: campaignSlug,
            ),
          );
        },
      ),

      // 🛍️ Product Detail
      GoRoute(
        path: '/product-detail/:id',
        name: 'product-detail',
        pageBuilder: (context, state) {
          final productId = state.pathParameters['id'] ?? '';
          return NoTransitionPage(
            child: ProductDetailScreen(productId: productId),
          );
        },
      ),

      // 🛒 Checkout
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: CheckOutScreen()),
      ),

      // 💳 Payment
      GoRoute(
        path: '/payment',
        name: 'payment',
        pageBuilder: (context, state) {
          final cartItems = state.extra as List<dynamic>? ?? [];
          final authState = context.read<AuthCubit>().state;
          int loyaltyPoints = 0;
          if (authState is AuthAuthenticated) {
            loyaltyPoints = authState.user.loyaltyPoints.toInt();
          }
          return NoTransitionPage(
            child: PaymentScreen(
              cartItems: cartItems,
              availablePoints: loyaltyPoints,
            ),
          );
        },
      ),

      // ✅ Order Success
      GoRoute(
        path: '/order-success',
        name: 'order-success',
        pageBuilder: (context, state) {
          final orderData = state.extra as Map<String, dynamic>? ?? {};
          return NoTransitionPage(
            child: OrderSuccessScreen(orderData: orderData),
          );
        },
      ),

      // 💳 Payment Result (VNPay Return URL)
      GoRoute(
        path: '/payment-result',
        name: 'payment-result',
        pageBuilder: (context, state) {
          final queryParams = state.uri.queryParameters;
          final orderCode = queryParams['vnp_TxnRef'];
          final orderId = queryParams['orderId'];
          return NoTransitionPage(
            child: PaymentResultScreen(orderId: orderId, orderCode: orderCode),
          );
        },
      ),

      // 📞 Support Request Form
      GoRoute(
        path: '/profile/support/form_request',
        name: 'support-form',
        redirect: _checkProfileAccess,
        pageBuilder: (context, state) {
          final orderCode = state.uri.queryParameters['orderCode'];
          final requestType = state.uri.queryParameters['requestType'];
          final paymentMethod = state.uri.queryParameters['paymentMethod'];

          return NoTransitionPage(
            child: SupportRequestListScreen(
              initialOrderCode: orderCode,
              initialRequestType: requestType,
              initialPaymentMethod: paymentMethod,
            ),
          );
        },
      ),

      // 🔔 Notifications Page
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        redirect: _checkProfileAccess,
        pageBuilder: (context, state) {
          return const NoTransitionPage(
            child: ProfileScreen(initialTabIndex: 7),
          );
        },
      ),

      // 👤 Profile với nested routes
      GoRoute(
        path: '/profile/:tab',
        name: 'profile',
        redirect: _checkProfileAccess,
        pageBuilder: (context, state) {
          final tab = state.pathParameters['tab'] ?? 'settings';
          final initialTabIndex = profileTabRoutes[tab] ?? 5;
          return NoTransitionPage(
            child: ProfileScreen(initialTabIndex: initialTabIndex),
          );
        },
      ),

      // Redirect /profile → /profile/settings
      GoRoute(
        path: '/profile',
        redirect: (context, state) {
          final accessCheck = _checkProfileAccess(context, state);
          if (accessCheck != null) {
            return accessCheck;
          }
          return '/profile/settings';
        },
      ),

      // ============ ADMIN PANEL ROUTES ============

      // ⏳ Loading Screen
      GoRoute(
        path: '/manage/loading',
        name: 'admin-loading',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: _AuthLoadingScreen()),
      ),

      // 📊 Admin Dashboard
      GoRoute(
        path: '/manage/dashboard',
        name: 'admin-dashboard',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AdminDashboardScreen()),
      ),

      // 👨‍👩‍👧‍👦 Quản lý Khách hàng
      GoRoute(
        path: '/manage/customers',
        name: 'admin-customers',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AdminCustomerScreen()),
        routes: [
          // Chi tiết khách hàng
          GoRoute(
            path: ':id',
            name: 'admin-customer-view',
            pageBuilder: (context, state) {
              final userId = state.pathParameters['id'] ?? '';
              return NoTransitionPage(
                child: AdminCustomerViewScreen(userId: userId),
              );
            },
          ),
        ],
      ),

      // 👨‍💼 Quản lý Nhân viên
      GoRoute(
        path: '/manage/staff',
        name: 'admin-staff',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AdminStaffScreen()),
        routes: [
          // Mời nhân viên mới
          GoRoute(
            path: 'add',
            name: 'admin-staff-add',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AdminAddUserScreen()),
          ),
          // Chi tiết nhân viên
          GoRoute(
            path: ':id',
            name: 'admin-staff-view',
            pageBuilder: (context, state) {
              final userId = state.pathParameters['id'] ?? '';
              return NoTransitionPage(
                child: AdminStaffViewScreen(userId: userId),
              );
            },
          ),
        ],
      ),

      // ➕ Thêm sản phẩm mới
      GoRoute(
        path: '/manage/products/add/:tab/:page',
        name: 'admin-product-add',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ProductAddScreen()),
      ),

      // ✏️ Chỉnh sửa sản phẩm
      GoRoute(
        path: '/manage/products/:id/edit/:tab/:page',
        name: 'admin-product-edit',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final productId = state.pathParameters['id'] ?? '';
          return NoTransitionPage(
            child: ProductEditScreen(productId: productId),
          );
        },
      ),

      // 📦 Quản lý sản phẩm
      GoRoute(
        path: '/manage/products/:tab/:page',
        name: 'admin-products',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final tab = state.pathParameters['tab'] ?? 'all';
          final pageStr = state.pathParameters['page'] ?? '1';
          final page = int.tryParse(pageStr) ?? 1;

          return NoTransitionPage(
            child: ProductsListScreen(initialTab: tab, initialPage: page),
          );
        },
      ),

      // Redirect /manage/products → /manage/products/all/1
      GoRoute(
        path: '/manage/products',
        redirect: (context, state) => '/manage/products/all/1',
      ),

      // ℹ️ Chi tiết đơn hàng
      GoRoute(
        path: '/manage/orders/detail/:id/:dateFilter/:statusFilter/:page',
        name: 'admin-order-detail',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '';
          final dateFilter = state.pathParameters['dateFilter'] ?? 'all';
          final statusFilter = state.pathParameters['statusFilter'] ?? 'all';
          final pageStr = state.pathParameters['page'] ?? '0';
          final page = int.tryParse(pageStr) ?? 0;

          return NoTransitionPage(
            child: OrderDetailScreen(
              orderId: orderId,
              returnDateFilter: dateFilter,
              returnStatusFilter: statusFilter,
              returnPage: page,
            ),
          );
        },
      ),

      // 🚚 Quản lý đơn hàng
      GoRoute(
        path: '/manage/orders/:dateFilter/:statusFilter/:page',
        name: 'admin-orders',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final dateFilter = state.pathParameters['dateFilter'] ?? 'all';
          final statusFilter = state.pathParameters['statusFilter'] ?? 'all';
          final pageStr = state.pathParameters['page'] ?? '0';
          final page = int.tryParse(pageStr) ?? 0;

          return NoTransitionPage(
            child: OrdersListScreen(
              initialDateFilter: dateFilter,
              initialStatusFilter: statusFilter,
              initialPage: page,
            ),
          );
        },
      ),

      // Redirect /manage/orders
      GoRoute(
        path: '/manage/orders',
        redirect: (context, state) => '/manage/orders/all/all/0',
      ),

      // ⭐ Quản lý Đánh giá
      GoRoute(
        path: '/manage/reviews',
        name: 'admin-reviews',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AdminReviewScreen()),
      ),

      // ❓ Quản lý yêu cầu hỗ trợ
      GoRoute(
        path: '/manage/requests/:filter/:page',
        name: 'admin-requests',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final filter = state.pathParameters['filter'] ?? 'all';
          final page = int.tryParse(state.pathParameters['page'] ?? '0') ?? 0;
          return NoTransitionPage(
            child: OrderRequestsListScreen(
              initialFilter: filter,
              initialPage: page,
            ),
          );
        },
      ),

      // Redirect /manage/requests
      GoRoute(
        path: '/manage/requests',
        redirect: (context, state) => '/manage/requests/all/0',
      ),

      // ℹ️ Chi tiết yêu cầu
      GoRoute(
        path: '/manage/requests/detail/:id/:tab/:page',
        name: 'admin-request-detail',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final requestId = state.pathParameters['id'] ?? '';
          final tab = state.pathParameters['tab'] ?? 'all';
          final page = int.tryParse(state.pathParameters['page'] ?? '0') ?? 0;
          return NoTransitionPage(
            child: OrderRequestDetailScreen(
              requestId: requestId,
              returnTab: tab,
              returnPage: page,
            ),
          );
        },
      ),

      // 💬 Quản lý tin nhắn
      GoRoute(
        path: '/manage/messages',
        name: 'admin-messages',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AdminMessageScreen()),
      ),

      // ❓ Placeholder (Sắp có)
      GoRoute(
        path: '/manage/support-requests',
        name: 'admin-support-requests',
        pageBuilder: (context, state) => const NoTransitionPage(
          child: Scaffold(
            body: Center(child: Text('🗣️ Quản lý yêu cầu hỗ trợ (Sắp có)')),
          ),
        ),
      ),

      // 🎟️ Quản lý voucher - Redirect
      GoRoute(
        path: '/manage/vouchers',
        name: 'admin-vouchers',
        redirect: (context, state) {
          final accessCheck = _checkManagementAccess(context, state);
          if (accessCheck != null) return accessCheck;
          return '/manage/vouchers/all/1';
        },
      ),

      // 🎟️ Quản lý voucher
      GoRoute(
        path: '/manage/vouchers/:tab/:page',
        name: 'admin-vouchers-tabbed',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final tab = state.pathParameters['tab'] ?? 'all';
          final pageStr = state.pathParameters['page'] ?? '1';
          final page = int.tryParse(pageStr) ?? 1;
          return NoTransitionPage(
            child: VouchersListScreen(initialTab: tab, initialPage: page),
          );
        },
      ),

      // 🎟️ Thêm voucher
      GoRoute(
        path: '/manage/vouchers/add/:tab/:page',
        name: 'admin-voucher-add',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: VoucherAddScreen()),
      ),

      // 🎟️ Chỉnh sửa voucher
      GoRoute(
        path: '/manage/vouchers/:id/edit/:tab/:page',
        name: 'admin-voucher-edit',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final voucherId = state.pathParameters['id'] ?? '';
          return NoTransitionPage(
            child: VoucherEditScreen(voucherId: voucherId),
          );
        },
      ),

      // 🎉 Quản lý khuyến mãi
      GoRoute(
        path: '/manage/promotions',
        name: 'admin-promotions',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final tab = state.uri.queryParameters['tab'] ?? 'all';
          final page =
              int.tryParse(state.uri.queryParameters['page'] ?? '1') ?? 1;
          return NoTransitionPage(
            child: PromotionsListScreen(initialTab: tab, initialPage: page),
          );
        },
      ),

      // 🎉 Thêm chiến dịch khuyến mãi
      GoRoute(
        path: '/manage/promotions/add/:tab/:page',
        name: 'admin-promotion-add',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final tab = state.pathParameters['tab'];
          final page = state.pathParameters['page'];
          return NoTransitionPage(
            child: PromotionAddScreen(tab: tab, page: page),
          );
        },
      ),

      // 🎉 Chỉnh sửa chiến dịch khuyến mãi
      GoRoute(
        path: '/manage/promotions/edit/:id/:tab/:page',
        name: 'admin-promotion-edit',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final promotionId = state.pathParameters['id'] ?? '';
          final tab = state.pathParameters['tab'];
          final page = state.pathParameters['page'];
          return NoTransitionPage(
            child: PromotionEditScreen(
              promotionCampaignId: promotionId,
              tab: tab,
              page: page,
            ),
          );
        },
      ),

      // 🗂️ Thêm danh mục mới
      GoRoute(
        path: '/manage/categories/add/:tab/:page',
        name: 'admin-category-add',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: CategoryAddScreen()),
      ),

      // 🗂️ Chỉnh sửa danh mục
      GoRoute(
        path: '/manage/categories/:id/edit/:tab/:page',
        name: 'admin-category-edit',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final categoryId = state.pathParameters['id'] ?? '';
          return NoTransitionPage(
            child: CategoryEditScreen(categoryId: categoryId),
          );
        },
      ),

      // 🗂️ Quản lý danh mục
      GoRoute(
        path: '/manage/categories/:tab/:page',
        name: 'admin-categories',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final tab = state.pathParameters['tab'] ?? 'all';
          final pageStr = state.pathParameters['page'] ?? '1';
          final page = int.tryParse(pageStr) ?? 1;

          return NoTransitionPage(
            child: CategoriesListScreen(initialTab: tab, initialPage: page),
          );
        },
      ),

      // Redirect /manage/categories
      GoRoute(
        path: '/manage/categories',
        redirect: (context, state) => '/manage/categories/all/1',
      ),

      // 🏭 Thêm nhà cung cấp
      GoRoute(
        path: '/manage/suppliers/add/:tab/:page',
        name: 'admin-supplier-add',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SupplierAddScreen()),
      ),

      // 🏭 Chỉnh sửa nhà cung cấp
      GoRoute(
        path: '/manage/suppliers/:id/edit/:tab/:page',
        name: 'admin-supplier-edit',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final supplierId = state.pathParameters['id'] ?? '';
          return NoTransitionPage(
            child: SupplierEditScreen(supplierId: supplierId),
          );
        },
      ),

      // 🏭 Quản lý nhà cung cấp
      GoRoute(
        path: '/manage/suppliers/:tab/:page',
        name: 'admin-suppliers',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final tab = state.pathParameters['tab'] ?? 'all';
          final pageStr = state.pathParameters['page'] ?? '1';
          final page = int.tryParse(pageStr) ?? 1;

          return NoTransitionPage(
            child: SuppliersListScreen(initialTab: tab, initialPage: page),
          );
        },
      ),

      // Redirect /manage/suppliers
      GoRoute(
        path: '/manage/suppliers',
        redirect: (context, state) => '/manage/suppliers/all/1',
      ),

      // 🔔 Quản lý thông báo
      GoRoute(
        path: '/manage/notifications/:filter/:page',
        name: 'admin-notifications-filter',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final filter = state.pathParameters['filter'] ?? 'this_month';
          final page = int.tryParse(state.pathParameters['page'] ?? '0') ?? 0;
          return NoTransitionPage(
            child: NotificationsListScreen(
              initialFilter: filter,
              initialPage: page,
            ),
          );
        },
      ),

      // 🔔 Redirect /manage/notifications
      GoRoute(
        path: '/manage/notifications',
        name: 'admin-notifications',
        redirect: (context, state) => '/manage/notifications/this_month/0',
      ),

      // 📈 Báo cáo Phân tích Mới
      GoRoute(
        path: '/manage/reports/new',
        name: 'admin-analytical-report',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ManageAnalyticalReportScreen()),
      ),

      // 📊 Quản lý báo cáo
      GoRoute(
        path: '/manage/reports',
        name: 'admin-reports',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ManageReportScreen()),
      ),

      // ⚙️ Cài đặt
      GoRoute(
        path: '/manage/settings',
        name: 'admin-settings',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SettingsScreen()),
      ),

      // 👤 Profile Admin
      GoRoute(
        path: '/manage/profile',
        name: 'admin-profile',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final showWelcomeDialog = extra?['showWelcomeDialog'] ?? false;

          if (showWelcomeDialog) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              WelcomeUpdateProfileDialog.show(context);
            });
          }

          return const NoTransitionPage(child: AdminProfileScreen());
        },
      ),

      // 🔑 Quên mật khẩu Admin
      GoRoute(
        path: '/manage/forgot-password',
        name: 'admin-forgot-password',
        redirect: _checkManagementAccess,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ForgotPasswordAdminScreen()),
      ),

      // 🔒 Đăng nhập Admin
      GoRoute(
        path: '/manage/login',
        name: 'admin-login',
        redirect: _checkAuthRoutes,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoginAdminScreen()),
      ),

      // 📱 QR Code Screen
      GoRoute(
        path: '/manage/qr',
        name: 'admin-qr',
        redirect: _checkAuthRoutes,
        pageBuilder: (context, state) {
          final loginInitialResponse = state.extra as LoginInitialResponse?;
          if (loginInitialResponse == null) {
            return const NoTransitionPage(child: LoginAdminScreen());
          }
          return NoTransitionPage(
            child: QRCodeScreen(loginInitialResponse: loginInitialResponse),
          );
        },
      ),

      // 🔢 OTP Input Screen
      GoRoute(
        path: '/manage/otp',
        name: 'admin-otp',
        redirect: _checkAuthRoutes,
        pageBuilder: (context, state) {
          final loginInitialResponse = state.extra as LoginInitialResponse?;
          if (loginInitialResponse == null) {
            return const NoTransitionPage(child: LoginAdminScreen());
          }
          return NoTransitionPage(
            child: OTPInputScreen(loginInitialResponse: loginInitialResponse),
          );
        },
      ),

      // 🔐 Xác thực 2FA Admin
      GoRoute(
        path: '/manage/authenticated',
        name: 'admin-authenticated',
        redirect: _checkAuthRoutes,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AuthenticatedScreen()),
      ),

      // ✅ Kích hoạt tài khoản
      GoRoute(
        path: '/manage/activate',
        name: 'admin-activate',
        pageBuilder: (context, state) {
          final email =
              state.uri.queryParameters['email'] ?? 'user@example.com';
          final token = state.uri.queryParameters['token'];
          return NoTransitionPage(
            child: ActiveAccountScreen(email: email, token: token),
          );
        },
      ),

      // Redirect /manage → /manage/dashboard
      GoRoute(
        path: '/manage',
        redirect: (context, state) => '/manage/dashboard',
      ),
    ],

    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('404 - Page not found: ${state.uri}')),
    ),
  );
}

/// ⏳ Loading Screen khi chờ Auth Ready
class _AuthLoadingScreen extends StatefulWidget {
  const _AuthLoadingScreen();

  @override
  State<_AuthLoadingScreen> createState() => _AuthLoadingScreenState();
}

class _AuthLoadingScreenState extends State<_AuthLoadingScreen> {
  @override
  void initState() {
    super.initState();
    // Lắng nghe AuthNotifier để redirect khi ready
    AuthNotifier.instance.addListener(_onAuthReady);
    print('⏳ [AuthLoadingScreen] Waiting for auth to be ready...');
  }

  @override
  void dispose() {
    AuthNotifier.instance.removeListener(_onAuthReady);
    super.dispose();
  }

  void _onAuthReady() {
    final authNotifier = AuthNotifier.instance;

    if (authNotifier.isAuthReady) {
      print('✅ [AuthLoadingScreen] Auth is ready, redirecting...');

      // ✅ ĐỌC redirect path từ query params
      final uri = GoRouterState.of(context).uri;
      final redirectPath = uri.queryParameters['redirect'];

      print('📍 [AuthLoadingScreen] Redirect path from query: $redirectPath');

      // Redirect về trang phù hợp
      if (authNotifier.isAuthenticated) {
        // ✅ Ưu tiên redirect path nếu có và có quyền truy cập
        if (redirectPath != null && redirectPath.isNotEmpty) {
          final decodedPath = Uri.decodeComponent(redirectPath);
          print('🔍 [AuthLoadingScreen] Checking access to: $decodedPath');

          // Kiểm tra quyền truy cập route được gửi gắm
          if (authNotifier.canAccessRoute(decodedPath)) {
            print(
              '✅ [AuthLoadingScreen] Access granted, redirecting to: $decodedPath',
            );
            context.go(decodedPath);
            return; // ✅ Dừng lại, không chạy code bên dưới
          } else {
            print('🚫 [AuthLoadingScreen] No permission for: $decodedPath');
          }
        }

        // ❌ Không có redirect path hoặc không có quyền → về trang mặc định
        final defaultRoute = authNotifier.getDefaultRoute();
        print('📍 [AuthLoadingScreen] Going to default route: $defaultRoute');
        context.go(defaultRoute);
      } else {
        print('🔒 [AuthLoadingScreen] Not authenticated, redirecting to login');
        context.go('/manage/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo/Icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.eco, size: 60, color: Color(0xFF4CAF50)),
            ),
            const SizedBox(height: 32),

            // Spinner
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
              ),
            ),
            const SizedBox(height: 24),

            // Text
            Text(
              'Đang tải...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vui lòng đợi trong giây lát',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[500],
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
