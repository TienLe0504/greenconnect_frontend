import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:green_connect/BLoCPattern/core/responses/user/user_response.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';

/// 💾 Profile Cache Service
/// Lưu và lấy thông tin profile user từ cache
class ProfileCacheService {
  final FlutterSecureStorage _storage;
  final LoggerService _logger = LoggerService();

  // Cache keys
  static const String _profileKey = 'user_profile';
  static const String _profileCacheTimeKey = 'user_profile_cache_time';

  ProfileCacheService({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
          );

  /// 💾 Lưu profile vào cache
  Future<void> saveProfile(UserResponse profile) async {
    try {
      _logger.info('💾 [ProfileCache] Đang lưu profile vào cache', 'PROFILE');
      _logger.debug('   Email: ${profile.email}', 'PROFILE');
      _logger.debug('   ID: ${profile.id}', 'PROFILE');

      // Convert profile to JSON
      final profileJson = jsonEncode(profile.toJson());

      // Lưu profile
      await _storage.write(key: _profileKey, value: profileJson);

      // Lưu thời gian cache
      final cacheTime = DateTime.now().toIso8601String();
      await _storage.write(key: _profileCacheTimeKey, value: cacheTime);

      _logger.success('✅ Lưu profile vào cache thành công', 'PROFILE');
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Lỗi khi lưu profile vào cache',
        e,
        stackTrace,
        'PROFILE',
      );
      rethrow;
    }
  }

  /// 📥 Lấy profile từ cache
  Future<UserResponse?> getProfile() async {
    try {
      _logger.info('📥 [ProfileCache] Đang lấy profile từ cache', 'PROFILE');

      // Đọc profile JSON
      final profileJson = await _storage.read(key: _profileKey);

      if (profileJson == null) {
        _logger.info('ℹ️ Không có profile trong cache', 'PROFILE');
        return null;
      }

      // Parse JSON
      final profileMap = jsonDecode(profileJson) as Map<String, dynamic>;
      final profile = UserResponse.fromJson(profileMap);

      _logger.success('✅ Lấy profile từ cache thành công', 'PROFILE');
      _logger.debug('   Email: ${profile.email}', 'PROFILE');
      _logger.debug('   ID: ${profile.id}', 'PROFILE');

      return profile;
    } catch (e, stackTrace) {
      _logger.error('❌ Lỗi khi lấy profile từ cache', e, stackTrace, 'PROFILE');
      return null;
    }
  }

  /// 🕐 Lấy thời gian cache
  Future<DateTime?> getCacheTime() async {
    try {
      final cacheTimeStr = await _storage.read(key: _profileCacheTimeKey);
      if (cacheTimeStr == null) return null;

      return DateTime.parse(cacheTimeStr);
    } catch (e) {
      _logger.error('❌ Lỗi khi lấy cache time', e, null, 'PROFILE');
      return null;
    }
  }

  /// 🗑️ Xóa profile cache
  Future<void> clearProfile() async {
    try {
      _logger.info('🗑️ [ProfileCache] Đang xóa profile cache', 'PROFILE');

      await _storage.delete(key: _profileKey);
      await _storage.delete(key: _profileCacheTimeKey);

      _logger.success('✅ Xóa profile cache thành công', 'PROFILE');
    } catch (e, stackTrace) {
      _logger.error('❌ Lỗi khi xóa profile cache', e, stackTrace, 'PROFILE');
      rethrow;
    }
  }

  /// ⏰ Kiểm tra cache có hết hạn không (mặc định 5 phút)
  Future<bool> isCacheExpired({
    Duration maxAge = const Duration(minutes: 5),
  }) async {
    try {
      final cacheTime = await getCacheTime();
      if (cacheTime == null) return true;

      final now = DateTime.now();
      final age = now.difference(cacheTime);

      return age > maxAge;
    } catch (e) {
      return true; // Nếu lỗi thì coi như expired
    }
  }
}
