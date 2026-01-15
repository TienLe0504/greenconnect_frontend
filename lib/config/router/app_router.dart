// Quản lý tất cả các tuyến đường (routes) của ứng dụng.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/13_account/profile_screen.dart';
import 'package:green_connect/features/1_home/screens/home_screen.dart';
import 'package:green_connect/features/14_Find/Screen/FindScreen.dart';
import 'package:green_connect/features/15_Page_categories.dart/screen/CategoriesScreen.dart';
import 'package:green_connect/features/15_ProductDetail/ProductDetailScreen.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/screens/product_detail_screen_mobile.dart';
import 'package:green_connect/features/mobilePlaform/15_categories/screens/categories_screen_mobile.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/features/18_payment/screens/payment_screen.dart';
import 'package:green_connect/features/13_account/Profile/form_support/screens/support_request_list_screen.dart';

class AppRouter {
  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String testProductWidgets = '/test-product-widgets';
  static const String testResponsiveContainer = '/test-responsive-container';

  // ✅ Profile routes (RESTful style)
  static const String profile = '/profile';
  static const String profileMe =
      '/profile/me'; // Hồ sơ của tôi (default = tab 5: settings)
  static const String profileOrders =
      '/profile/orders'; // Đơn hàng của bạn (tab 0)
  static const String profileSaved =
      '/profile/saved'; // Sản phẩm đã lưu (tab 1)
  static const String profileBuyAgain = '/profile/buy-again'; // Mua lại (tab 2)
  static const String profilePoints =
      '/profile/points'; // Điểm GreenConnect (tab 3)
  static const String profileVouchers =
      '/profile/vouchers'; // Phiếu giảm giá (tab 4)
  static const String profileSettings = '/profile/settings'; // Cài đặt (tab 5)
  static const String profileSupport =
      '/profile/support'; // Trung tâm hỗ trợ (tab 6)

  static const String supportCenter = '/support-center';
  static const String find = '/find';
  static const String category = '/category';
  static const String productDetail = '/product-detail';
  static const String checkout = '/checkout';
  static const String payment = '/payment';

  // ❌ Bỏ hàm _noAnimationRoute không cần thiết cho web
  // static Route<dynamic> _noAnimationRoute(Widget page) { ... }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    // ✅ Sử dụng MaterialPageRoute để URL trên trình duyệt được cập nhật
    // 🔴 QUAN TRỌNG: Luôn đảm bảo settings: settings được truyền vào tất cả routes

    // ✅ Extract tab index từ route path (/profile/orders, /profile/settings, etc.)
    int _extractTabIndexFromPath(String? routeName) {
      if (routeName == null) return 0;

      // Map route names to tab indices
      const routeToTabMap = {
        '/profile/orders': 0, // Đơn hàng của bạn
        '/profile/saved': 1, // Sản phẩm đã lưu
        '/profile/buy-again': 2, // Mua lại
        '/profile/points': 3, // Điểm GreenConnect
        '/profile/vouchers': 4, // Phiếu giảm giá
        '/profile': 5, // Cài đặt (default)
        '/profile/me': 5, // Cài đặt (profile info)
        '/profile/settings': 5, // Cài đặt
        '/profile/support': 6, // Trung tâm hỗ trợ
      };

      return routeToTabMap[routeName] ?? 5; // Default to settings tab
    }

    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings, // ✅ LỰC ĐỊNH CÓ SETTING
        );

      case profile:
      case profileMe:
      case profileOrders:
      case profileSaved:
      case profileBuyAgain:
      case profilePoints:
      case profileVouchers:
      case profileSettings:
      case profileSupport:
        final args = settings.arguments as Map<String, dynamic>?;
        final tabIndex =
            args?['tab'] as int? ?? _extractTabIndexFromPath(settings.name);
        return MaterialPageRoute(
          builder: (_) => ProfileScreen(initialTabIndex: tabIndex),
          settings: settings,
        );

      case supportCenter:
        return MaterialPageRoute(
          builder: (_) => const SupportRequestListScreen(),
          settings: settings,
        );

      case find:
        final args = settings.arguments as Map<String, dynamic>?;
        final searchQuery = args?['query'] as String?;
        return MaterialPageRoute(
          builder: (_) => FindScreen(searchQuery: searchQuery),
          settings: settings,
        );

      case category:
        final args = settings.arguments as Map<String, dynamic>?;
        final categoryName = args?['categoryName'] as String?;
        final isMobile = args?['isMobile'] as bool? ?? false;

        return MaterialPageRoute(
          builder: (_) => isMobile
              ? CategoriesScreenMobile(categoryName: categoryName)
              : CategoriesScreen(categoryName: categoryName),
          settings: settings,
        );

      case productDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        final productId = args?['productId'] as String? ?? '';
        final isMobile = args?['isMobile'] as bool? ?? false;

        // ✅ Phân biệt mobile và web/desktop
        return MaterialPageRoute(
          builder: (_) => isMobile
              ? ProductDetailScreenMobile(productId: productId)
              : ProductDetailScreen(productId: productId),
          settings: settings,
        );

      case checkout:
        return MaterialPageRoute(
          builder: (_) => const CheckOutScreen(),
          settings: settings,
        );

      case payment:
        final args = settings.arguments as Map<String, dynamic>?;
        final cartItems = args?['cartItems'] as List?;

        final itemsToUse = (cartItems != null && cartItems.isNotEmpty)
            ? cartItems
            : [
                {
                  'id': 'test1',
                  'name': 'Cà chua tươi',
                  'imageUrl': 'assets/images/tomato.png',
                  'originalPrice': 25000.0,
                  'finalPrice': 25000.0,
                  'quantity': 2,
                },
                {
                  'id': 'test2',
                  'name': 'Bắp cải xanh',
                  'imageUrl': 'assets/images/cabbage.png',
                  'originalPrice': 35000.0,
                  'finalPrice': 30000.0,
                  'quantity': 1,
                },
              ];

        return MaterialPageRoute(
          builder: (context) {
            // ✅ Lấy loyaltyPoints từ AuthCubit
            final authState = context.read<AuthCubit>().state;
            int loyaltyPoints = 0;
            if (authState is AuthAuthenticated) {
              loyaltyPoints = authState.user.loyaltyPoints.toInt();
            }

            return PaymentScreen(
              cartItems: itemsToUse,
              availablePoints: loyaltyPoints,
            );
          },
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Không tìm thấy trang: ${settings.name}')),
          ),
          settings: settings,
        );
    }
  }
}
