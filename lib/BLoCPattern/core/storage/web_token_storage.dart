import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'token_storage.dart';

/// 🌐 Secure Storage Implementation for Web
/// Sử dụng flutter_secure_storage để lưu token an toàn trên web
/// ✅ Token tồn tại lâu dài, không bị mất khi reload/đóng tab
/// ✅ Tương thích với Mobile (SecureTokenStorage)
class WebTokenStorage implements TokenStorage {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _deviceInfoKey = 'device_info';
  static const String _userIdKey = 'user_id';
  static const String _loginResponseKey = 'login_response_json';
  static const String _fcmTokenKey = 'fcm_token';
  static const String _deviceTypeKey = 'device_type';

  final FlutterSecureStorage _storage;

  WebTokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            webOptions: WebOptions(
              dbName: 'green_connect_auth',
              publicKey: 'green_connect_public_key',
            ),
          );

  @override
  Future<void> saveAccessToken(String token) async {
    try {
      await _storage.write(key: _accessTokenKey, value: token);
      print('💾 [WebTokenStorage] Access token saved to SecureStorage');
    } catch (e) {
      print('❌ [WebTokenStorage] Error saving access token: $e');
      rethrow;
    }
  }

  @override
  Future<String?> getAccessToken() async {
    try {
      final token = await _storage.read(key: _accessTokenKey);
      print(
        '🔍 [WebTokenStorage] Getting access token: ${token != null ? "Found (${token.substring(0, 20)}...)" : "Not found"}',
      );
      return token;
    } catch (e) {
      print('❌ [WebTokenStorage] Error getting access token: $e');
      return null;
    }
  }

  @override
  Future<void> saveRefreshToken(String token) async {
    try {
      await _storage.write(key: _refreshTokenKey, value: token);
      print('💾 [WebTokenStorage] Refresh token saved to SecureStorage');
    } catch (e) {
      print('❌ [WebTokenStorage] Error saving refresh token: $e');
      rethrow;
    }
  }

  @override
  Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: _refreshTokenKey);
    } catch (e) {
      print('❌ [WebTokenStorage] Error getting refresh token: $e');
      return null;
    }
  }

  @override
  Future<void> saveDeviceInfo(String deviceInfo) async {
    try {
      await _storage.write(key: _deviceInfoKey, value: deviceInfo);
      print('💾 [WebTokenStorage] Device info saved to SecureStorage');
    } catch (e) {
      print('❌ [WebTokenStorage] Error saving device info: $e');
      rethrow;
    }
  }

  @override
  Future<String?> getDeviceInfo() async {
    try {
      return await _storage.read(key: _deviceInfoKey);
    } catch (e) {
      print('❌ [WebTokenStorage] Error getting device info: $e');
      return null;
    }
  }

  @override
  Future<void> saveUserId(String userId) async {
    try {
      await _storage.write(key: _userIdKey, value: userId);
      print('💾 [WebTokenStorage] UserId saved to SecureStorage');
    } catch (e) {
      print('❌ [WebTokenStorage] Error saving userId: $e');
      rethrow;
    }
  }

  @override
  Future<String?> getUserId() async {
    try {
      return await _storage.read(key: _userIdKey);
    } catch (e) {
      print('❌ [WebTokenStorage] Error getting userId: $e');
      return null;
    }
  }

  @override
  Future<void> saveLoginResponseJson(String jsonString) async {
    try {
      await _storage.write(key: _loginResponseKey, value: jsonString);
      print('💾 [WebTokenStorage] LoginResponse JSON saved to SecureStorage');
    } catch (e) {
      print('❌ [WebTokenStorage] Error saving LoginResponse JSON: $e');
      rethrow;
    }
  }

  @override
  Future<String?> getLoginResponseJson() async {
    try {
      return await _storage.read(key: _loginResponseKey);
    } catch (e) {
      print('❌ [WebTokenStorage] Error getting LoginResponse JSON: $e');
      return null;
    }
  }

  @override
  Future<void> saveFcmToken(String fcmToken) async {
    try {
      await _storage.write(key: _fcmTokenKey, value: fcmToken);
      print('💾 [WebTokenStorage] FCM token saved to SecureStorage');
    } catch (e) {
      print('❌ [WebTokenStorage] Error saving FCM token: $e');
      rethrow;
    }
  }

  @override
  Future<String?> getFcmToken() async {
    try {
      return await _storage.read(key: _fcmTokenKey);
    } catch (e) {
      print('❌ [WebTokenStorage] Error getting FCM token: $e');
      return null;
    }
  }

  @override
  Future<void> saveDeviceType(String deviceType) async {
    try {
      await _storage.write(key: _deviceTypeKey, value: deviceType);
      print('💾 [WebTokenStorage] Device type saved to SecureStorage');
    } catch (e) {
      print('❌ [WebTokenStorage] Error saving device type: $e');
      rethrow;
    }
  }

  @override
  Future<String?> getDeviceType() async {
    try {
      return await _storage.read(key: _deviceTypeKey);
    } catch (e) {
      print('❌ [WebTokenStorage] Error getting device type: $e');
      return null;
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await _storage.delete(key: _accessTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _deviceInfoKey);
      await _storage.delete(key: _userIdKey);
      await _storage.delete(key: _loginResponseKey);
      await _storage.delete(key: _fcmTokenKey);
      await _storage.delete(key: _deviceTypeKey);
      print('🧹 [WebTokenStorage] All tokens cleared from SecureStorage');
    } catch (e) {
      print('❌ [WebTokenStorage] Error clearing tokens: $e');
      rethrow;
    }
  }

  @override
  Future<bool> hasTokens() async {
    try {
      final accessToken = await getAccessToken();
      final refreshToken = await getRefreshToken();
      return accessToken != null &&
          accessToken.isNotEmpty &&
          refreshToken != null &&
          refreshToken.isNotEmpty;
    } catch (e) {
      print('❌ [WebTokenStorage] Error checking tokens: $e');
      return false;
    }
  }
}
