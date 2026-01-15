/// 🔐 Token Storage Interface
/// Interface chung cho việc lưu trữ token bền vững
abstract class TokenStorage {
  /// Lưu access token
  Future<void> saveAccessToken(String token);

  /// Lấy access token
  Future<String?> getAccessToken();

  /// Lưu refresh token
  Future<void> saveRefreshToken(String token);

  /// Lấy refresh token
  Future<String?> getRefreshToken();

  /// Lưu device info
  Future<void> saveDeviceInfo(String deviceInfo);

  /// Lấy device info
  Future<String?> getDeviceInfo();

  /// Lưu user ID
  Future<void> saveUserId(String userId);

  /// Lấy user ID
  Future<String?> getUserId();

  /// ✅ Lưu toàn bộ LoginResponse dưới dạng JSON string
  Future<void> saveLoginResponseJson(String jsonString);

  /// ✅ Lấy LoginResponse JSON string
  Future<String?> getLoginResponseJson();

  /// 🔔 Lưu FCM token
  Future<void> saveFcmToken(String fcmToken);

  /// 🔔 Lấy FCM token
  Future<String?> getFcmToken();

  /// 📱 Lưu device type (ANDROID/IOS/WEB)
  Future<void> saveDeviceType(String deviceType);

  /// 📱 Lấy device type
  Future<String?> getDeviceType();

  /// Xóa tất cả token (logout)
  Future<void> clearAll();

  /// Kiểm tra có token không
  Future<bool> hasTokens();
}
