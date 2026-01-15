import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/auth/jwt_helper.dart';

/// 🛡️ Route Guard - Kiểm tra quyền truy cập cho các route
///
/// **Nguyên tắc bảo mật:**
/// - KHÔNG lấy roles từ cache (có thể bị giả mạo)
/// - BẮT BUỘC lấy roles từ access token (đã được server ký)
/// - Token còn hạn mới được tin cậy
///
/// **Quy tắc cho Management Routes:**
/// - Phải có access token
/// - Token phải còn hạn
/// - Phải có ít nhất 1 role KHÔNG phải CUSTOMER hoặc SHIPPER
class RouteGuard {
  final AuthCacheService _authCache;

  RouteGuard({AuthCacheService? authCache})
    : _authCache = authCache ?? AuthCacheService();

  /// 🔒 Kiểm tra xem user có thể truy cập Management routes không
  ///
  /// **Logic:**
  /// 1. Lấy access token từ persistent storage (đảm bảo đồng bộ với API)
  /// 2. Kiểm tra token còn hạn không
  /// 3. Decode token để lấy roles
  /// 4. Kiểm tra roles phải khác CUSTOMER và SHIPPER
  ///
  /// **Returns:**
  /// - `true`: User có quyền truy cập
  /// - `false`: User không có quyền (redirect về login)
  Future<bool> canAccessManagement() async {
    try {
      print('🛡️ [RouteGuard] Checking management access...');

      // 1️⃣ Lấy access token từ persistent storage (đồng bộ với API)
      final accessToken = await _authCache.getStoredAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        print('❌ [RouteGuard] No access token found in storage');
        print('   🔍 Storage type: ${_authCache.runtimeType}');
        return false;
      }

      print('✅ [RouteGuard] Token found: ${accessToken.substring(0, 20)}...');

      // 2️⃣ Kiểm tra token còn hạn không
      final isExpired = JwtHelper.isTokenExpired(accessToken);
      print('   ⏰ Token expired: $isExpired');

      if (isExpired) {
        print('❌ [RouteGuard] Access token expired');
        return false;
      }

      // 3️⃣ Lấy roles từ token (KHÔNG từ cache)
      final roles = JwtHelper.getRolesFromToken(accessToken);

      if (roles.isEmpty) {
        print('❌ [RouteGuard] No roles found in token');
        print('   🔍 Token payload: ${JwtHelper.decodeToken(accessToken)}');
        return false;
      }

      print('🔍 [RouteGuard] Roles from token: $roles');

      // 4️⃣ Kiểm tra roles: Phải khác CUSTOMER và SHIPPER
      final hasManagementRole = roles.any((role) {
        final upperRole = role.toUpperCase();
        final isManagement = upperRole != 'CUSTOMER' && upperRole != 'SHIPPER';
        print('   📋 Role "$role" -> isManagement: $isManagement');
        return isManagement;
      });

      if (!hasManagementRole) {
        print('❌ [RouteGuard] User only has CUSTOMER/SHIPPER roles');
        return false;
      }

      print('✅ [RouteGuard] Management access granted for roles: $roles');
      return true;
    } catch (e, stackTrace) {
      print('❌ [RouteGuard] Error checking management access: $e');
      print('Stack trace: $stackTrace');
      return false;
    }
  }

  /// 🎭 Lấy roles hiện tại của user từ token
  ///
  /// **Luồng:**
  /// 1. Lấy token từ persistent storage
  /// 2. Kiểm tra token còn hạn
  /// 3. Decode và trả về roles
  ///
  /// Returns: List<String> roles hoặc empty list
  Future<List<String>> getCurrentRoles() async {
    try {
      final accessToken = await _authCache.getStoredAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        return [];
      }

      // Kiểm tra token còn hạn
      if (JwtHelper.isTokenExpired(accessToken)) {
        print('⚠️ [RouteGuard] Token expired, cannot get roles');
        return [];
      }

      return JwtHelper.getRolesFromToken(accessToken);
    } catch (e) {
      print('❌ [RouteGuard] Error getting current roles: $e');
      return [];
    }
  }

  /// 👤 Kiểm tra user có role cụ thể không
  ///
  /// Example: `hasRole('ADMIN')`
  Future<bool> hasRole(String role) async {
    final roles = await getCurrentRoles();
    return roles.any((r) => r.toUpperCase() == role.toUpperCase());
  }

  /// 🔓 Kiểm tra user có ít nhất 1 trong các roles không
  ///
  /// Example: `hasAnyRole(['ADMIN', 'SUPPLIER'])`
  Future<bool> hasAnyRole(List<String> requiredRoles) async {
    final userRoles = await getCurrentRoles();
    final upperUserRoles = userRoles.map((r) => r.toUpperCase()).toList();

    return requiredRoles.any(
      (role) => upperUserRoles.contains(role.toUpperCase()),
    );
  }

  /// 🔒 Kiểm tra user có TẤT CẢ các roles không
  ///
  /// Example: `hasAllRoles(['ADMIN', 'SUPPLIER'])`
  Future<bool> hasAllRoles(List<String> requiredRoles) async {
    final userRoles = await getCurrentRoles();
    final upperUserRoles = userRoles.map((r) => r.toUpperCase()).toList();

    return requiredRoles.every(
      (role) => upperUserRoles.contains(role.toUpperCase()),
    );
  }

  /// 🚫 Kiểm tra user chỉ có roles CUSTOMER hoặc SHIPPER
  ///
  /// Dùng để block customer/shipper khỏi management routes
  Future<bool> isCustomerOrShipperOnly() async {
    final roles = await getCurrentRoles();

    if (roles.isEmpty) return false;

    return roles.every((role) {
      final upperRole = role.toUpperCase();
      return upperRole == 'CUSTOMER' || upperRole == 'SHIPPER';
    });
  }

  /// 🔄 Đồng bộ roles từ token vào cache (sau khi refresh token)
  ///
  /// **Mục đích:**
  /// - Sau khi refresh token, đảm bảo roles trong cache được cập nhật
  /// - Cache roles CHỈ để hiển thị UI, KHÔNG dùng cho authorization
  Future<void> syncRolesFromToken() async {
    try {
      final accessToken = await _authCache.getStoredAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        print('⚠️ [RouteGuard] No token to sync roles from');
        return;
      }

      final roles = JwtHelper.getRolesFromToken(accessToken);
      print('🔄 [RouteGuard] Synced roles from token: $roles');

      // TODO: Nếu cần, lưu roles vào cache để hiển thị UI
      // Nhưng KHÔNG BAO GIỜ dùng cached roles cho authorization
    } catch (e) {
      print('❌ [RouteGuard] Error syncing roles: $e');
    }
  }

  /// 🧹 Clear tất cả dữ liệu auth khi logout
  Future<void> clearAuth() async {
    await _authCache.clearLoginData();
    print('🧹 [RouteGuard] Auth data cleared');
  }

  /// 🔍 Debug: In thông tin chi tiết về quyền của user
  Future<void> debugPrintAuth() async {
    print('🔍 [RouteGuard] Auth Debug Info:');

    final accessToken = await _authCache.getStoredAccessToken();
    if (accessToken == null) {
      print('  ❌ No access token');
      return;
    }

    print('  ✅ Access token exists');

    final isExpired = JwtHelper.isTokenExpired(accessToken);
    print('  ⏰ Token expired: $isExpired');

    if (!isExpired) {
      final roles = JwtHelper.getRolesFromToken(accessToken);
      print('  🎭 Roles: $roles');

      final userId = JwtHelper.getUserIdFromToken(accessToken);
      print('  🆔 User ID: $userId');

      final email = JwtHelper.getEmailFromToken(accessToken);
      print('  📧 Email: $email');

      final timeRemaining = JwtHelper.getTimeRemaining(accessToken);
      print('  ⏱️ Time remaining: ${timeRemaining?.inMinutes} minutes');
    }
  }
}
