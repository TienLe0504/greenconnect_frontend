import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';

/// 🔐 Helper để kiểm tra vai trò người dùng
///
/// Dùng để phân biệt CUSTOMER và ADMIN ở tầng UI
class RoleChecker {
  /// ✅ Kiểm tra xem người dùng hiện tại có phải là CUSTOMER không
  ///
  /// Trả về `true` nếu:
  /// - Đã đăng nhập (AuthAuthenticated)
  /// - Vai trò là "CUSTOMER"
  ///
  /// Trả về `false` nếu:
  /// - Chưa đăng nhập
  /// - Vai trò là "ADMIN" hoặc vai trò khác
  static bool isCustomer(AuthState authState) {
    if (authState is! AuthAuthenticated) {
      return false;
    }

    final role = authState.user.primaryRole.toUpperCase();
    return role == 'CUSTOMER';
  }

  /// ✅ Kiểm tra xem người dùng hiện tại có phải là ADMIN không
  /// Bao gồm các vai trò: ADMIN, ORDER_MANAGER, PRODUCT_MANAGER, MARKETING_MANAGER, CUSTOMER_SUPPORT
  static bool isAdmin(AuthState authState) {
    if (authState is! AuthAuthenticated) {
      return false;
    }

    final role = authState.user.primaryRole.toUpperCase();
    return role == 'ADMIN' ||
        role == 'ORDER_MANAGER' ||
        role == 'PRODUCT_MANAGER' ||
        role == 'MARKETING_MANAGER' ||
        role == 'CUSTOMER_SUPPORT';
  }

  /// ✅ Kiểm tra xem có đang đăng nhập không (bất kể vai trò)
  static bool isAuthenticated(AuthState authState) {
    return authState is AuthAuthenticated;
  }
}
