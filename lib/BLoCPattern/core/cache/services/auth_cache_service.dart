import 'package:green_connect/BLoCPattern/core/cache/services/base_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_response.dart';
import 'package:green_connect/BLoCPattern/core/storage/token_storage.dart';
import 'package:green_connect/BLoCPattern/core/storage/token_storage_factory.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:convert' show jsonEncode, jsonDecode;

/// 🔐 Auth Cache Service
/// Quản lý lưu trữ dữ liệu xác thực: user, tokens, roles
/// Giai đoạn 2: Lưu trữ bền vững (persistence) cho Web và Mobile
///
/// ⭐ SINGLETON PATTERN: Đảm bảo chỉ có 1 instance duy nhất trong toàn app
class AuthCacheService extends BaseCacheService<Map<String, dynamic>> {
  late final TokenStorage _tokenStorage;

  // 🔒 Singleton instance
  static final AuthCacheService _instance = AuthCacheService._internal();

  // 🏭 Factory constructor trả về singleton instance
  factory AuthCacheService() {
    return _instance;
  }

  // 🔨 Private constructor chỉ được gọi 1 lần
  AuthCacheService._internal() : super(policy: CachePolicy.userProfile) {
    _tokenStorage = TokenStorageFactory.create();
    print('🔑 [AuthCacheService] Singleton instance created');
  }

  /// Generate cache key từ params
  @override
  String generateKey(Map<String, dynamic> params) {
    final keyType = params['type'] ?? 'login_data';
    return 'auth:$keyType';
  }

  /// Lưu dữ liệu đăng nhập vào cache
  ///
  /// ✅ ĐỒNG BỘ: Lưu token vào SecureStorage (Web/Mobile)
  /// ✅ Lưu cả LoginResponse để khôi phục user data
  Future<void> saveLoginData(LoginResponse loginResponse) async {
    print('💾 [AuthCacheService] START saveLoginData');

    try {
      print(
        '   🔑 Access Token: ${loginResponse.data.accessToken.substring(0, 30)}...',
      );
      print(
        '   🔄 Refresh Token: ${loginResponse.data.refreshToken.substring(0, 30)}...',
      );

      // ✅ Lưu token vào SecureStorage (đã có await đầy đủ)
      print('   📍 Step 1: Saving access token...');
      await _tokenStorage.saveAccessToken(loginResponse.data.accessToken);
      print('   ✅ Access token saved');

      print('   📍 Step 2: Saving refresh token...');
      await _tokenStorage.saveRefreshToken(loginResponse.data.refreshToken);
      print('   ✅ Refresh token saved');

      print('   📍 Step 3: Saving userId...');
      await _tokenStorage.saveUserId(loginResponse.data.userId);
      print('   ✅ UserId saved');

      print('   📍 Step 4: Saving device info...');
      final deviceInfo = await _getDeviceInfo();
      await _tokenStorage.saveDeviceInfo(deviceInfo);
      print('   ✅ Device info saved: $deviceInfo');

      // ✅ Lưu toàn bộ LoginResponse để khôi phục user data
      print('   📍 Step 5: Saving LoginResponse JSON...');
      final jsonString = jsonEncode(loginResponse.toJson());
      await _tokenStorage.saveLoginResponseJson(jsonString);
      print('   ✅ LoginResponse JSON saved');

      // ✅ Verify token đã được lưu
      print('   📍 Step 6: Verifying saved token...');
      final savedToken = await _tokenStorage.getAccessToken();
      if (savedToken == loginResponse.data.accessToken) {
        print('   ✅ Token verification SUCCESS!');
      } else {
        print('   ⚠️ Token verification FAILED!');
        print(
          '      Expected: ${loginResponse.data.accessToken.substring(0, 30)}...',
        );
        print('      Got: ${savedToken?.substring(0, 30) ?? "null"}');
      }

      print('✅ [AuthCacheService] COMPLETED saveLoginData successfully!');
    } catch (e, stackTrace) {
      print('❌ [AuthCacheService] FAILED at saveLoginData!');
      print('   Error: $e');
      print('   Type: ${e.runtimeType}');
      print('   Stack trace: $stackTrace');
      rethrow; // ✅ Ném lỗi ra để caller biết có lỗi
    }
  }

  /// Lấy device info để tracking
  Future<String> _getDeviceInfo() async {
    try {
      if (kIsWeb) {
        return 'Web Browser';
      } else {
        // Mobile: sẽ implement chi tiết hơn sau khi thêm device_info_plus package
        return 'Mobile Device';
      }
    } catch (e) {
      return 'Unknown Device';
    }
  }

  /// 💰 Cập nhật loyalty points và total payment amount trong cache
  ///
  /// Được gọi sau khi đặt hàng thành công để cập nhật cache bền vững
  Future<void> updateLoyaltyInfo({
    required double loyaltyPoints,
    required double totalPaymentAmount,
  }) async {
    try {
      print('💰 [AuthCacheService] Updating loyalty info in cache');

      // Lấy LoginResponse hiện tại từ storage
      final loginData = await getLoginData();
      if (loginData == null) {
        print(
          '⚠️ [AuthCacheService] No login data found, cannot update loyalty info',
        );
        return;
      }

      // Cập nhật user với loyalty info mới
      final updatedUser = loginData.data.user.copyWith(
        loyaltyPoints: loyaltyPoints,
        totalPaymentAmount: totalPaymentAmount,
      );

      // Tạo LoginData mới với user đã cập nhật
      final updatedData = LoginData(
        userId: loginData.data.userId,
        accessToken: loginData.data.accessToken,
        accessTokenExpiresIn: loginData.data.accessTokenExpiresIn,
        refreshToken: loginData.data.refreshToken,
        refreshTokenExpiresIn: loginData.data.refreshTokenExpiresIn,
        tokenType: loginData.data.tokenType,
        issuedAt: loginData.data.issuedAt,
        user: updatedUser,
        addresses: loginData.data.addresses,
        favorites: loginData.data.favorites,
      );

      // Tạo LoginResponse mới
      final updatedLoginData = LoginResponse(
        code: loginData.code,
        message: loginData.message,
        data: updatedData,
      );

      // Lưu lại vào storage
      final jsonString = jsonEncode(updatedLoginData.toJson());
      await _tokenStorage.saveLoginResponseJson(jsonString);

      print('✅ [AuthCacheService] Loyalty info updated in cache');
      print('   Loyalty Points: $loyaltyPoints');
      print('   Total Payment: $totalPaymentAmount');
    } catch (e) {
      print('❌ [AuthCacheService] Error updating loyalty info: $e');
      rethrow;
    }
  }

  /// Lấy dữ liệu đăng nhập từ SecureStorage
  ///
  /// ✅ Đọc LoginResponse JSON từ SecureStorage
  /// ⚠️ Trả về null nếu không có token hoặc có lỗi
  Future<LoginResponse?> getLoginData() async {
    try {
      // Lấy LoginResponse JSON từ SecureStorage
      final jsonString = await _tokenStorage.getLoginResponseJson();
      if (jsonString == null || jsonString.isEmpty) {
        print('⚠️ [AuthCacheService] No LoginResponse JSON in SecureStorage');
        return null;
      }

      // Parse JSON string thành LoginResponse
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return LoginResponse.fromJson(json);
    } catch (e) {
      print('❌ [AuthCacheService] Error getting login data: $e');
      return null;
    }
  }

  /// Lấy User ID từ cache
  Future<String?> getUserId() async {
    try {
      final cached = await get({
        'type': 'login_data',
      }, (data) => data as Map<String, dynamic>);
      return cached?['userId'] as String?;
    } catch (e) {
      print('❌ Error getting user ID: $e');
      return null;
    }
  }

  /// Lấy Email từ cache
  Future<String?> getEmail() async {
    try {
      final cached = await get({
        'type': 'login_data',
      }, (data) => data as Map<String, dynamic>);
      return cached?['email'] as String?;
    } catch (e) {
      print('❌ Error getting email: $e');
      return null;
    }
  }

  /// Lấy danh sách roles từ cache
  Future<List<String>> getRoles() async {
    try {
      final cached = await get({
        'type': 'login_data',
      }, (data) => data as Map<String, dynamic>);
      final roles = cached?['roles'] as List?;
      return roles?.cast<String>() ?? [];
    } catch (e) {
      print('❌ Error getting roles: $e');
      return [];
    }
  }

  /// Lấy Primary Role từ cache
  Future<String?> getPrimaryRole() async {
    try {
      final cached = await get({
        'type': 'login_data',
      }, (data) => data as Map<String, dynamic>);
      return cached?['primaryRole'] as String?;
    } catch (e) {
      print('❌ Error getting primary role: $e');
      return null;
    }
  }

  /// Kiểm tra xem là Admin không
  Future<bool> isAdmin() async {
    final role = await getPrimaryRole();
    return role == 'ADMIN';
  }

  /// Kiểm tra xem là Staff không
  Future<bool> isStaff() async {
    final role = await getPrimaryRole();
    return role == 'STAFF';
  }

  /// Lấy Avatar URL từ cache
  Future<String?> getAvatarUrl() async {
    try {
      final cached = await get({
        'type': 'login_data',
      }, (data) => data as Map<String, dynamic>);
      final url = cached?['avatarUrl'] as String?;
      return url?.isNotEmpty == true ? url : null;
    } catch (e) {
      print('❌ Error getting avatar URL: $e');
      return null;
    }
  }

  /// Lấy Full Name từ cache
  Future<String?> getFullName() async {
    try {
      final cached = await get({
        'type': 'login_data',
      }, (data) => data as Map<String, dynamic>);
      return cached?['fullName'] as String?;
    } catch (e) {
      print('❌ Error getting full name: $e');
      return null;
    }
  }

  /// Lấy Access Token từ cache
  Future<String?> getAccessToken() async {
    try {
      final loginData = await getLoginData();
      return loginData?.data.accessToken;
    } catch (e) {
      print('❌ Error getting access token: $e');
      return null;
    }
  }

  /// Xóa toàn bộ dữ liệu đăng nhập
  ///
  /// Giai đoạn 2: Xóa cả persistent storage
  Future<void> clearLoginData() async {
    try {
      print('🗑️ [AuthCacheService] Clearing login data...');

      // ✅ Chỉ cần xóa SecureStorage (Web + Mobile đều dùng)
      // Không gọi delete() vì nó cần CacheManager (Hive) mà Web không dùng
      await _tokenStorage.clearAll();

      print('✅ Login data cleared from SecureStorage');
    } catch (e) {
      print('❌ Error clearing login data: $e');
      rethrow; // Throw lại để logout handler biết có lỗi
    }
  }

  /// ✨ Giai đoạn 2: Kiểm tra có session được lưu không
  Future<bool> hasStoredSession() async {
    try {
      return await _tokenStorage.hasTokens();
    } catch (e) {
      print('❌ Error checking stored session: $e');
      return false;
    }
  }

  /// ✨ Giai đoạn 2: Lấy access token từ persistent storage
  Future<String?> getStoredAccessToken() async {
    try {
      return await _tokenStorage.getAccessToken();
    } catch (e) {
      print('❌ Error getting stored access token: $e');
      return null;
    }
  }

  /// ✨ Giai đoạn 2: Lấy refresh token từ persistent storage
  Future<String?> getStoredRefreshToken() async {
    try {
      return await _tokenStorage.getRefreshToken();
    } catch (e) {
      print('❌ Error getting stored refresh token: $e');
      return null;
    }
  }

  /// ✨ Giai đoạn 2: Lấy user ID từ persistent storage
  Future<String?> getStoredUserId() async {
    try {
      return await _tokenStorage.getUserId();
    } catch (e) {
      print('❌ Error getting stored user ID: $e');
      return null;
    }
  }

  /// ✨ Giai đoạn 2: Lấy device info từ persistent storage
  Future<String?> getStoredDeviceInfo() async {
    try {
      return await _tokenStorage.getDeviceInfo();
    } catch (e) {
      print('❌ Error getting stored device info: $e');
      return null;
    }
  }

  /// 🔔 Lưu FCM token vào Secure Storage
  ///
  /// Được gọi sau khi lấy FCM token từ Firebase
  Future<void> saveFcmToken(String fcmToken) async {
    try {
      print('🔔 [AuthCacheService] Saving FCM token...');
      await _tokenStorage.saveFcmToken(fcmToken);
      print('✅ [AuthCacheService] FCM token saved');
    } catch (e) {
      print('❌ [AuthCacheService] Error saving FCM token: $e');
      rethrow;
    }
  }

  /// 🔔 Lấy FCM token từ Secure Storage
  Future<String?> getStoredFcmToken() async {
    try {
      return await _tokenStorage.getFcmToken();
    } catch (e) {
      print('❌ Error getting stored FCM token: $e');
      return null;
    }
  }

  /// 📱 Lưu device type vào Secure Storage
  Future<void> saveDeviceType(String deviceType) async {
    try {
      print('📱 [AuthCacheService] Saving device type: $deviceType');
      await _tokenStorage.saveDeviceType(deviceType);
      print('✅ [AuthCacheService] Device type saved');
    } catch (e) {
      print('❌ [AuthCacheService] Error saving device type: $e');
      rethrow;
    }
  }

  /// 📱 Lấy device type từ Secure Storage
  Future<String?> getStoredDeviceType() async {
    try {
      return await _tokenStorage.getDeviceType();
    } catch (e) {
      print('❌ Error getting stored device type: $e');
      return null;
    }
  }

  /// 🔧 Getter để truy cập TokenStorage (dùng cho TokenInterceptor)
  TokenStorage get tokenStorage => _tokenStorage;

  /// Implement clearAll abstract method
  @override
  Future<void> clearAll() async {
    await clearByPattern('auth:');
    await _tokenStorage.clearAll();
  }
}
