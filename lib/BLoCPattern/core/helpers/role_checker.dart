import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/auth/user_role.dart';

/// 🎭 Helper class để kiểm tra role của user
///
/// Mục đích: Phân tách logic hiển thị thông tin user giữa Customer và Admin
/// - Tại trang Customer: Chỉ hiển thị thông tin nếu user là CUSTOMER
/// - Tại trang Admin (/manage): Chỉ hiển thị thông tin nếu user là ADMIN/STAFF
class RoleChecker {
  /// ✅ Kiểm tra xem có phải là Customer đã đăng nhập không
  ///
  /// Điều kiện:
  /// 1. AuthState phải là AuthAuthenticated (đã đăng nhập)
  /// 2. User role phải là CUSTOMER
  ///
  /// Trả về:
  /// - `true` nếu user là CUSTOMER đã đăng nhập
  /// - `false` nếu user chưa đăng nhập HOẶC không phải CUSTOMER
  static bool isAuthenticatedCustomer(AuthState authState) {
    if (authState is! AuthAuthenticated) {
      return false;
    }

    final user = authState.user;

    // Kiểm tra primary role
    if (user.primaryRole == UserRole.customer) {
      return true;
    }

    // Kiểm tra trong danh sách roles
    if (user.roles.contains(UserRole.customer)) {
      return true;
    }

    return false;
  }

  /// ✅ Kiểm tra xem có phải là Admin/Staff đã đăng nhập không
  ///
  /// Điều kiện:
  /// 1. AuthState phải là AuthAuthenticated (đã đăng nhập)
  /// 2. User role phải là ADMIN hoặc STAFF
  ///
  /// Trả về:
  /// - `true` nếu user là ADMIN/STAFF đã đăng nhập
  /// - `false` nếu user chưa đăng nhập HOẶC không phải ADMIN/STAFF
  static bool isAuthenticatedAdmin(AuthState authState) {
    if (authState is! AuthAuthenticated) {
      return false;
    }

    final user = authState.user;

    // Kiểm tra primary role
    if (user.primaryRole == UserRole.admin ||
        user.primaryRole == UserRole.orderManager ||
        user.primaryRole == UserRole.productManager ||
        user.primaryRole == UserRole.marketingManager ||
        user.primaryRole == UserRole.customerSupport) {
      return true;
    }

    // Kiểm tra trong danh sách roles
    if (user.roles.contains(UserRole.admin) ||
        user.roles.contains(UserRole.orderManager) ||
        user.roles.contains(UserRole.productManager) ||
        user.roles.contains(UserRole.marketingManager) ||
        user.roles.contains(UserRole.customerSupport)) {
      return true;
    }

    return false;
  }

  /// 📋 Lấy display name từ AuthState (cho mục đích debug/logging)
  static String? getDisplayName(AuthState authState) {
    if (authState is! AuthAuthenticated) {
      return null;
    }

    final user = authState.user;
    return user.fullName.isNotEmpty ? user.fullName : user.email;
  }

  /// 🎭 Lấy role hiện tại (cho mục đích debug/logging)
  static String? getCurrentRole(AuthState authState) {
    if (authState is! AuthAuthenticated) {
      return null;
    }

    return authState.user.primaryRole;
  }
}
