import 'package:green_connect/BLoCPattern/common/error_handler.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/profile_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/base_repository.dart';
import 'package:green_connect/BLoCPattern/core/responses/user/user_response.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';
import 'profile_repository.dart';

/// 📦 Profile Repository Implementation
/// Xử lý logic lấy thông tin profile user với cơ chế SWR
class ProfileRepositoryImpl extends BaseRepository
    implements ProfileRepository {
  final ProfileCacheService _cacheService;
  final LoggerService _logger = LoggerService();
  late final ErrorHandler _errorHandler;

  ProfileRepositoryImpl({
    ApiClient? apiClient,
    ProfileCacheService? cacheService,
  }) : _cacheService = cacheService ?? ProfileCacheService(),
       super(apiClient: apiClient) {
    _errorHandler = ErrorHandler(logger: _logger, tag: 'PROFILE');
  }

  /// 👤 Lấy profile user theo email với cơ chế SWR
  ///
  /// Luồng SWR (Stale-While-Revalidate):
  /// 1. **Stale (Cũ)**: Ngay lập tức trả về dữ liệu từ cache (nếu có)
  /// 2. **While-Revalidate**: Âm thầm gọi API server để lấy dữ liệu mới
  /// 3. **Compare**: So sánh dữ liệu server với cache
  /// 4. **Update**: Nếu khác, cập nhật cache và trả về dữ liệu mới
  ///
  /// Tham số:
  /// - `email`: Email của user cần lấy profile
  /// - `forceRefresh`: Bỏ qua cache, bắt buộc lấy từ server (mặc định: false)
  @override
  Future<UserResponse> getProfileByEmail(
    String email, {
    bool forceRefresh = false,
  }) async {
    _logger.info('👤 [Profile] Lấy profile cho email: $email', 'PROFILE');
    _logger.debug('   Force refresh: $forceRefresh', 'PROFILE');

    try {
      UserResponse? cachedProfile;

      // ============================================
      // BƯỚC 1: STALE - Lấy dữ liệu cũ từ cache
      // ============================================
      if (!forceRefresh) {
        _logger.info('📥 [SWR-Stale] Đang lấy profile từ cache...', 'PROFILE');
        cachedProfile = await _cacheService.getProfile();

        if (cachedProfile != null) {
          _logger.success('✅ [SWR-Stale] Tìm thấy cache', 'PROFILE');
          _logger.debug('   Cached email: ${cachedProfile.email}', 'PROFILE');
          _logger.debug('   Cached ID: ${cachedProfile.id}', 'PROFILE');

          // Kiểm tra email có khớp không
          if (cachedProfile.email.toLowerCase() != email.toLowerCase()) {
            _logger.warning(
              '⚠️ Email trong cache không khớp, bỏ qua cache',
              'PROFILE',
            );
            cachedProfile = null;
          }
        } else {
          _logger.info('ℹ️ [SWR-Stale] Không có cache', 'PROFILE');
        }
      }

      // ============================================
      // BƯỚC 2: WHILE-REVALIDATE - Lấy dữ liệu mới từ server
      // ============================================
      _logger.info('🔄 [SWR-Revalidate] Gọi API server...', 'PROFILE');
      final serverProfile = await _fetchProfileFromServer(email);

      // ============================================
      // BƯỚC 3: COMPARE & UPDATE - So sánh và cập nhật
      // ============================================
      if (cachedProfile != null) {
        _logger.info('🔍 [SWR-Compare] So sánh cache vs server', 'PROFILE');

        // So sánh các trường quan trọng
        final bool hasChanged = _hasProfileChanged(
          cachedProfile,
          serverProfile,
        );

        if (hasChanged) {
          _logger.info(
            '📝 [SWR-Update] Dữ liệu đã thay đổi, cập nhật cache',
            'PROFILE',
          );
          await _cacheService.saveProfile(serverProfile);
        } else {
          _logger.success('✅ [SWR-Compare] Dữ liệu không thay đổi', 'PROFILE');
        }
      } else {
        // Không có cache, lưu luôn
        _logger.info('💾 [SWR-Update] Lưu profile mới vào cache', 'PROFILE');
        await _cacheService.saveProfile(serverProfile);
      }

      _logger.success('✅ [Profile] Lấy profile thành công', 'PROFILE');
      return serverProfile;
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [Profile] Lỗi khi lấy profile',
        e,
        stackTrace,
        'PROFILE',
      );

      // Nếu có lỗi và có cache, trả về cache
      if (!forceRefresh) {
        final cachedProfile = await _cacheService.getProfile();
        if (cachedProfile != null &&
            cachedProfile.email.toLowerCase() == email.toLowerCase()) {
          _logger.warning('⚠️ Lỗi API, trả về cache', 'PROFILE');
          return cachedProfile;
        }
      }

      rethrow;
    }
  }

  /// 🌐 Lấy profile từ server
  Future<UserResponse> _fetchProfileFromServer(String email) async {
    _logger.info(
      '🌐 [API] Gọi GET ${ApiEndpoints.userProfileByEmail}/$email',
      'PROFILE',
    );

    // Gọi API
    final response = await apiClient.get<Map<String, dynamic>>(
      '${ApiEndpoints.userProfileByEmail}/$email',
    );

    // Chuẩn hoá response
    final rawMap = _errorHandler.extractResponseMap(response);

    if (rawMap == null) {
      _logger.error(
        '❌ Không nhận được dữ liệu từ server',
        null,
        null,
        'PROFILE',
      );
      throw Exception('Không nhận được dữ liệu từ server');
    }

    _logger.debug('📡 Raw response: $rawMap', 'PROFILE');

    // Lấy code/message
    final code = rawMap['code'] is int
        ? rawMap['code'] as int
        : (response.statusCode == 200 || response.statusCode == 201)
        ? 1000
        : response.statusCode ?? 5000;

    final message = rawMap['message'] as String? ?? response.message ?? '';

    // Kiểm tra lỗi
    if (code != 1000 || !rawMap.containsKey('data')) {
      _logger.error(
        '❌ Server trả về lỗi - Code: $code, Message: $message',
        null,
        null,
        'PROFILE',
      );
      throw Exception(message);
    }

    // Parse UserResponse
    final data = rawMap['data'] as Map<String, dynamic>;
    final userProfile = UserResponse.fromJson(data);

    _logger.success('✅ Parse UserResponse thành công', 'PROFILE');
    _logger.info('   ID: ${userProfile.id}', 'PROFILE');
    _logger.info('   Email: ${userProfile.email}', 'PROFILE');
    _logger.info('   FullName: ${userProfile.fullName}', 'PROFILE');
    _logger.info('   Role: ${userProfile.primaryRole}', 'PROFILE');

    return userProfile;
  }

  /// 🔍 So sánh 2 profile để kiểm tra có thay đổi không
  bool _hasProfileChanged(UserResponse cached, UserResponse server) {
    // So sánh các trường quan trọng
    if (cached.fullName != server.fullName) {
      _logger.debug('   Changed: fullName', 'PROFILE');
      return true;
    }
    if (cached.phoneNumber != server.phoneNumber) {
      _logger.debug('   Changed: phoneNumber', 'PROFILE');
      return true;
    }
    if (cached.avatarUrl != server.avatarUrl) {
      _logger.debug('   Changed: avatarUrl', 'PROFILE');
      return true;
    }
    if (cached.status != server.status) {
      _logger.debug('   Changed: status', 'PROFILE');
      return true;
    }
    if (cached.loyaltyPoints != server.loyaltyPoints) {
      _logger.debug('   Changed: loyaltyPoints', 'PROFILE');
      return true;
    }
    if (cached.totalPaymentAmount != server.totalPaymentAmount) {
      _logger.debug('   Changed: totalPaymentAmount', 'PROFILE');
      return true;
    }
    if (cached.updatedAt != server.updatedAt) {
      _logger.debug('   Changed: updatedAt', 'PROFILE');
      return true;
    }

    return false;
  }

  /// 📥 Lấy profile từ cache
  @override
  Future<UserResponse?> getCachedProfile() async {
    return await _cacheService.getProfile();
  }

  /// 🗑️ Xóa profile cache
  @override
  Future<void> clearProfileCache() async {
    _logger.info('🗑️ [Profile] Xóa profile cache', 'PROFILE');
    await _cacheService.clearProfile();
  }

  /// 🔄 Refresh profile (force reload từ server)
  @override
  Future<UserResponse> refreshProfile(String email) async {
    _logger.info('🔄 [Profile] Force refresh profile', 'PROFILE');
    return await getProfileByEmail(email, forceRefresh: true);
  }

  /// 📝 Cập nhật profile user
  @override
  Future<UserResponse> updateProfile({
    required String userId,
    String? fullName,
    String? phoneNumber,
    String? avatarUrl,
  }) async {
    _logger.info('📝 [Profile] Cập nhật profile userId: $userId', 'PROFILE');

    try {
      // Chuẩn bị request body
      final Map<String, dynamic> requestBody = {};

      if (fullName != null) {
        requestBody['fullName'] = fullName;
        _logger.debug('   fullName: $fullName', 'PROFILE');
      }
      if (phoneNumber != null) {
        requestBody['phoneNumber'] = phoneNumber;
        _logger.debug('   phoneNumber: $phoneNumber', 'PROFILE');
      }
      if (avatarUrl != null) {
        requestBody['avatarUrl'] = avatarUrl;
        _logger.debug('   avatarUrl: $avatarUrl', 'PROFILE');
      }

      // Gọi API PUT
      final endpoint = ApiEndpoints.updateUserProfile.replaceAll(
        '{userId}',
        userId,
      );
      _logger.info('🌐 [API] Gọi PUT $endpoint', 'PROFILE');

      final response = await apiClient.put<Map<String, dynamic>>(
        endpoint,
        data: requestBody,
      );

      // Chuẩn hoá response
      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        _logger.error(
          '❌ Không nhận được dữ liệu từ server',
          null,
          null,
          'PROFILE',
        );
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.debug('📡 Raw response: $rawMap', 'PROFILE');

      // Lấy code/message
      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : (response.statusCode == 200 || response.statusCode == 201)
          ? 1000
          : response.statusCode ?? 5000;

      final message = rawMap['message'] as String? ?? response.message ?? '';

      // Kiểm tra lỗi
      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          '❌ Server trả về lỗi - Code: $code, Message: $message',
          null,
          null,
          'PROFILE',
        );
        throw Exception(message);
      }

      // Parse UserResponse
      final data = rawMap['data'] as Map<String, dynamic>;
      final updatedProfile = UserResponse.fromJson(data);

      _logger.success('✅ Cập nhật profile thành công', 'PROFILE');
      _logger.info('   ID: ${updatedProfile.id}', 'PROFILE');
      _logger.info('   Email: ${updatedProfile.email}', 'PROFILE');
      _logger.info('   FullName: ${updatedProfile.fullName}', 'PROFILE');

      // Cập nhật cache
      _logger.info('💾 Cập nhật profile cache', 'PROFILE');
      await _cacheService.saveProfile(updatedProfile);

      return updatedProfile;
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [Profile] Lỗi khi cập nhật profile',
        e,
        stackTrace,
        'PROFILE',
      );
      rethrow;
    }
  }

  /// Implement abstract methods từ BaseRepository
  @override
  Future<void> clearCache() async {
    await _cacheService.clearProfile();
  }

  @override
  Future<void> refresh() async {
    // Không làm gì vì cần email để refresh
    _logger.warning('⚠️ refresh() called without email', 'PROFILE');
  }
}
