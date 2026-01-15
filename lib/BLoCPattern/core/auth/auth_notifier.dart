import 'package:flutter/foundation.dart';
import 'package:green_connect/BLoCPattern/core/auth/user_role.dart';

/// 🔐 AuthNotifier - Quản lý trạng thái xác thực toàn cục
///
/// Đây là SINGLETON ChangeNotifier để quản lý biến `isAuthenticated` và `userRoles`.
/// GoRouter sẽ lắng nghe sự thay đổi của biến này để điều hướng tự động.
///
/// **Khi nào isAuthenticated = true:**
/// - Sau khi user xác thực OTP thành công
/// - Sau khi auto-login thành công (có token hợp lệ)
///
/// **Khi nào isAuthenticated = false:**
/// - User chủ động đăng xuất
/// - Token refresh thất bại (refreshToken hết hạn)
/// - Khởi tạo app lần đầu (mặc định)
class AuthNotifier extends ChangeNotifier {
  // Singleton pattern
  static final AuthNotifier _instance = AuthNotifier._internal();
  factory AuthNotifier() => _instance;
  static AuthNotifier get instance => _instance;

  AuthNotifier._internal();

  // Biến trạng thái xác thực toàn cục
  bool _isAuthenticated = false;
  List<String> _userRoles = [];
  bool _isAuthReady = false; // ✅ Cờ đồng bộ: đã hoàn tất tryAutoLogin chưa

  /// Getter để lấy trạng thái xác thực hiện tại
  bool get isAuthenticated => _isAuthenticated;

  /// Getter để lấy roles của user hiện tại
  List<String> get userRoles => List.unmodifiable(_userRoles);

  /// Getter để kiểm tra xem Auth đã sẵn sàng chưa
  bool get isAuthReady => _isAuthReady;

  /// Cập nhật trạng thái xác thực và roles
  ///
  /// Khi gọi hàm này, GoRouter sẽ tự động được thông báo
  /// và thực hiện điều hướng nếu cần.
  void setAuthenticated(bool value, {List<String>? roles}) {
    bool changed = false;

    if (_isAuthenticated != value) {
      _isAuthenticated = value;
      changed = true;
    }

    if (roles != null && !listEquals(_userRoles, roles)) {
      _userRoles = List.from(roles);
      changed = true;
    }

    if (changed) {
      print('🔐 [AuthNotifier] State changed:');
      print('   - isAuthenticated: $_isAuthenticated');
      print('   - roles: $_userRoles');
      notifyListeners(); // Thông báo cho GoRouter
    }
  }

  /// ✅ Đánh dấu Auth đã sẵn sàng (tryAutoLogin hoàn tất)
  void setAuthReady() {
    if (!_isAuthReady) {
      _isAuthReady = true;
      print('✅ [AuthNotifier] Auth is ready - tryAutoLogin completed');
      notifyListeners();
    }
  }

  /// Lấy trang mặc định dựa trên role
  String getDefaultRoute() {
    return UserRole.getDefaultRoute(_userRoles);
  }

  /// Kiểm tra có quyền truy cập route không
  bool canAccessRoute(String route) {
    if (!_isAuthenticated) return false;
    return UserRole.canAccessRoute(route, _userRoles);
  }

  /// Đặt lại về trạng thái ban đầu (logout)
  ///
  /// **Quan trọng:** Sau logout, giữ `isAuthReady = true` để router biết
  /// rằng quá trình auth check đã hoàn tất, tránh redirect về loading screen.
  void reset() {
    _isAuthenticated = false;
    _userRoles = [];
    // ✅ GIỮ isAuthReady = true sau logout để router redirect đúng về login
    // Không set về false vì đã hoàn tất auth check rồi
    print('🔐 [AuthNotifier] Reset to initial state (logout)');
    print('   - isAuthenticated: false');
    print('   - roles: []');
    print('   - isAuthReady: $_isAuthReady (kept true after logout)');
    notifyListeners();
  }
}
