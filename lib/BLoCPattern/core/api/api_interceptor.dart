import 'package:dio/dio.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';

/// 🔌 API Interceptor - Xử lý request/response
///
/// Chức năng:
/// - Thêm Access Token vào header ✅ Giai đoạn 2
/// - Refresh token khi hết hạn (401)
/// - Log request/response
/// - Xử lý error chung
class ApiInterceptor extends Interceptor {
  final AuthCacheService _authCache;

  ApiInterceptor({AuthCacheService? authCache})
    : _authCache = authCache ?? AuthCacheService();

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // 📝 Log request
    print('🚀 REQUEST[${options.method}] => PATH: ${options.path}');

    // ✨ Giai đoạn 2: Thêm Access Token vào header
    try {
      // Ưu tiên lấy từ persistent storage (có thể dùng sau khi app restart)
      String? accessToken = await _authCache.getStoredAccessToken();

      // Fallback: Lấy từ memory cache
      if (accessToken == null || accessToken.isEmpty) {
        accessToken = await _authCache.getAccessToken();
      }

      if (accessToken != null && accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $accessToken';
        print('🔐 Added Access Token to request');
      }
    } catch (e) {
      print('⚠️ Failed to get access token: $e');
    }

    // Thêm các header mặc định
    options.headers['Accept'] = 'application/json';
    options.headers['Content-Type'] = 'application/json';

    // ✨ Giai đoạn 2: Thêm Device Info
    try {
      final deviceInfo = await _authCache.getStoredDeviceInfo();
      if (deviceInfo != null && deviceInfo.isNotEmpty) {
        options.headers['X-Device-Info'] = deviceInfo;
      }
    } catch (e) {
      print('⚠️ Failed to get device info: $e');
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // 📝 Log response
    print(
      '✅ RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}',
    );

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // 📝 Log error
    print(
      '❌ [ApiInterceptor] ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}',
    );
    print('❌ [ApiInterceptor] ERROR MESSAGE: ${err.message}');

    // ⚠️ QUAN TRỌNG: KHÔNG xử lý 401 ở đây
    // TokenInterceptor sẽ xử lý 401 (refresh token)
    // ApiInterceptor chỉ log và xử lý các error khác

    // Xử lý các error codes khác (không phải 401)
    if (err.response?.statusCode == 401) {
      print(
        '🔓 [ApiInterceptor] 401 detected - letting TokenInterceptor handle it',
      );
      // Không gọi super.onError, để TokenInterceptor xử lý
      return handler.next(err);
    } else if (err.response?.statusCode == 403) {
      print('🚫 [ApiInterceptor] Forbidden: Insufficient permissions');
    } else if (err.response?.statusCode == 404) {
      print('🔍 [ApiInterceptor] Not Found: Resource does not exist');
    } else if (err.response?.statusCode == 500) {
      print('💥 [ApiInterceptor] Server Error: Internal server error');
    }

    super.onError(err, handler);
  }
}

/// 🔐 Token Manager Interface (để mở rộng sau này)
/// 
/// TODO: [FUTURE] Implement class này để quản lý tokens
/// 
/// ```dart
/// class TokenManager {
///   // Lưu trữ tokens (SharedPreferences/Secure Storage)
///   Future<void> saveTokens(String accessToken, String refreshToken);
///   
///   // Lấy access token
///   Future<String?> getAccessToken();
///   
///   // Lấy refresh token
///   Future<String?> getRefreshToken();
///   
///   // Refresh access token
///   Future<String?> refreshAccessToken();
///   
///   // Clear tokens (logout)
///   Future<void> clearTokens();
///   
///   // Check if token is valid
///   Future<bool> isTokenValid();
/// }
/// ```
