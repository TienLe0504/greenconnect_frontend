import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'token_storage.dart';

/// 🔒 Secure Storage Implementation for Mobile
/// Sử dụng flutter_secure_storage để lưu token an toàn trên mobile
class SecureTokenStorage implements TokenStorage {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _deviceInfoKey = 'device_info';
  static const String _userIdKey = 'user_id';
  static const String _loginResponseKey = 'login_response_json';
  static const String _fcmTokenKey = 'fcm_token';
  static const String _deviceTypeKey = 'device_type';

  final FlutterSecureStorage _storage;

  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  @override
  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _accessTokenKey, value: token);
  }

  @override
  Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  @override
  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  @override
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  @override
  Future<void> saveDeviceInfo(String deviceInfo) async {
    await _storage.write(key: _deviceInfoKey, value: deviceInfo);
  }

  @override
  Future<String?> getDeviceInfo() async {
    return await _storage.read(key: _deviceInfoKey);
  }

  @override
  Future<void> saveUserId(String userId) async {
    await _storage.write(key: _userIdKey, value: userId);
  }

  @override
  Future<String?> getUserId() async {
    return await _storage.read(key: _userIdKey);
  }

  @override
  Future<void> saveLoginResponseJson(String jsonString) async {
    await _storage.write(key: _loginResponseKey, value: jsonString);
  }

  @override
  Future<String?> getLoginResponseJson() async {
    return await _storage.read(key: _loginResponseKey);
  }

  @override
  Future<void> saveFcmToken(String fcmToken) async {
    await _storage.write(key: _fcmTokenKey, value: fcmToken);
  }

  @override
  Future<String?> getFcmToken() async {
    return await _storage.read(key: _fcmTokenKey);
  }

  @override
  Future<void> saveDeviceType(String deviceType) async {
    await _storage.write(key: _deviceTypeKey, value: deviceType);
  }

  @override
  Future<String?> getDeviceType() async {
    return await _storage.read(key: _deviceTypeKey);
  }

  @override
  Future<void> clearAll() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _deviceInfoKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _loginResponseKey);
    await _storage.delete(key: _fcmTokenKey);
    await _storage.delete(key: _deviceTypeKey);
  }

  @override
  Future<bool> hasTokens() async {
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();
    return accessToken != null && refreshToken != null;
  }
}
