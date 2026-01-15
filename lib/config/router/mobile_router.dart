// Router cho Mobile Platform
// Tất cả screens mobile nằm trong thư mục features/mobilePlaform/
import 'package:flutter/material.dart';
import '../../features/mobilePlaform/0_auth/screens/screen_auth_mobile.dart';
import '../../features/mobilePlaform/1_home/screens/home_screen_mobile.dart';
import '../../features/mobilePlaform/13_account/screens/profile_screen_mobile.dart';
import '../../features/mobilePlaform/14_find/screens/find_screen_mobile.dart';
import '../../features/mobilePlaform/15_categories/screens/categories_screen_mobile.dart';
import '../../features/mobilePlaform/15_product_detail/screens/product_detail_screen_mobile.dart';
import '../../features/mobilePlaform/16_checkout/screens/checkout_screen_mobile.dart';

class MobileRouter {
  // Mobile Routes
  static const String auth = '/auth';
  static const String home = '/';
  static const String profile = '/profile';
  static const String find = '/find';
  static const String category = '/category';
  static const String productDetail = '/product-detail';
  static const String checkout = '/checkout';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case auth:
        return MaterialPageRoute(
          builder: (_) => const ScreenAuthMobile(),
          settings: settings,
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreenMobile(),
          settings: settings,
        );

      case profile:
        final args = settings.arguments as Map<String, dynamic>?;
        final tabIndex = args?['tab'] as int? ?? 0;
        return MaterialPageRoute(
          builder: (_) => ProfileScreen(initialTabIndex: tabIndex),
          settings: settings,
        );

      case find:
        final args = settings.arguments as Map<String, dynamic>?;
        final searchQuery = args?['query'] as String?;
        return MaterialPageRoute(
          builder: (_) => FindScreenMobile(searchQuery: searchQuery ?? ''),
          settings: settings,
        );

      case category:
        final args = settings.arguments as Map<String, dynamic>?;
        final categoryName = args?['categoryName'] as String?;
        return MaterialPageRoute(
          builder: (_) => CategoriesScreenMobile(categoryName: categoryName),
          settings: settings,
        );

      case productDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        final productId = args?['productId'] as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => ProductDetailScreenMobile(productId: productId),
          settings: settings,
        );

      case checkout:
        return MaterialPageRoute(
          builder: (_) => const CheckOutScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Không tìm thấy trang')),
            body: Center(child: Text('Không tìm thấy trang: ${settings.name}')),
          ),
          settings: settings,
        );
    }
  }
}
