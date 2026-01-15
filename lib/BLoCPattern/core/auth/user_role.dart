/// 🎭 User Role Utilities
///
/// Định nghĩa các role và helper functions để xử lý role-based access
class UserRole {
  static const String customer = 'CUSTOMER';
  static const String admin = 'ADMIN';
  static const String orderManager = 'ORDER_MANAGER';
  static const String productManager = 'PRODUCT_MANAGER';
  static const String marketingManager = 'MARKETING_MANAGER';
  static const String customerSupport = 'CUSTOMER_SUPPORT';
  static const String shipper = 'SHIPPER';

  /// Lấy trang mặc định dựa trên role ưu tiên
  ///
  /// Thứ tự ưu tiên:
  /// 1. ADMIN → /manage/dashboard
  /// 2. ORDER_MANAGER → /manage/orders
  /// 3. PRODUCT_MANAGER → /manage/products
  /// 4. MARKETING_MANAGER → /manage/promotions
  /// 5. CUSTOMER_SUPPORT → /manage/reviews
  /// 6. Default → /manage/dashboard
  static String getDefaultRoute(List<String> roles) {
    if (roles.contains(admin)) {
      return '/manage/dashboard';
    }
    if (roles.contains(orderManager)) {
      return '/manage/orders';
    }
    if (roles.contains(productManager)) {
      return '/manage/products';
    }
    if (roles.contains(marketingManager)) {
      return '/manage/promotions';
    }
    if (roles.contains(customerSupport)) {
      return '/manage/reviews';
    }
    // Default
    return '/manage/dashboard';
  }

  /// Kiểm tra user có quyền truy cập route không
  static bool canAccessRoute(String route, List<String> userRoles) {
    // Auth routes - ai cũng truy cập được
    if (route.startsWith('/manage/login') ||
        route.startsWith('/manage/otp') ||
        route.startsWith('/manage/qr') ||
        route.startsWith('/manage/activate')) {
      return true;
    }

    // Profile - ai đã login cũng truy cập được
    if (route.startsWith('/manage/profile') ||
        route.startsWith('/manage/forgot-password')) {
      return true;
    }

    // Map route với roles được phép
    final routePermissions = <String, List<String>>{
      '/manage/dashboard': [admin],
      '/manage/customers': [admin, customerSupport],
      '/manage/staff': [admin],
      '/manage/products': [admin, productManager],
      '/manage/orders': [admin, orderManager],
      '/manage/reviews': [admin, customerSupport],
      '/manage/requests': [admin, customerSupport],
      '/manage/vouchers': [admin, marketingManager],
      '/manage/promotions': [admin, marketingManager],
      '/manage/categories': [admin, productManager],
      '/manage/suppliers': [admin, productManager],
      '/manage/notifications': [admin, customerSupport],
      '/manage/reports': [admin, customerSupport],
      '/manage/settings': [admin],
      '/manage/messages': [
        admin,
        customerSupport,
      ], // ✅ Admin và Customer Support
    };

    // Tìm route match (bao gồm cả nested routes)
    for (final entry in routePermissions.entries) {
      if (route.startsWith(entry.key)) {
        // Kiểm tra user có ít nhất 1 role được phép
        return userRoles.any((role) => entry.value.contains(role));
      }
    }

    // Nếu không match → deny (bảo mật)
    return false;
  }
}
