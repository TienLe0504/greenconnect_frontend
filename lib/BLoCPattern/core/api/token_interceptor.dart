import 'package:dio/dio.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/auth/auth_notifier.dart';
import 'api_config.dart';

/// 🔒 Token Interceptor - Tự động xử lý token hết hạn
///
/// Khi API trả về 401:
/// 1. Khóa Dio (các request khác đợi)
/// 2. Gọi API refresh token
/// 3. Lưu token mới
/// 4. Retry request ban đầu với token mới
/// 5. Mở khóa Dio
///
/// Sử dụng QueuedInterceptorsWrapper để tránh race condition
class TokenInterceptor extends QueuedInterceptorsWrapper {
  final AuthCacheService _authCache;
  final Dio _refreshDio; // Dio riêng để gọi refresh (tránh vòng lặp)

  // ✨ CRITICAL: Biến để track refresh token đang diễn ra
  bool _isRefreshing = false;
  String? _newAccessToken;

  TokenInterceptor({
    required AuthCacheService authCache,
    required String baseUrl,
  }) : _authCache = authCache,
       _refreshDio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: ApiConfig.connectTimeout,
           receiveTimeout: ApiConfig.receiveTimeout,
           headers: {
             'Content-Type': 'application/json',
             'Accept': 'application/json',
           },
         ),
       );

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    print('🚀 [TokenInterceptor] onRequest: ${options.method} ${options.path}');

    // Tự động thêm Access Token vào header
    try {
      final accessToken = await _authCache.getStoredAccessToken();
      print(
        '   🔑 Access Token from storage: ${accessToken != null ? "YES (${accessToken.substring(0, 20)}...)" : "NO"}',
      );

      if (accessToken != null) {
        options.headers['Authorization'] = 'Bearer $accessToken';
        print('   ✅ Added Authorization header');

        // Thêm device info nếu có
        final deviceInfo = await _authCache.getStoredDeviceInfo();
        if (deviceInfo != null) {
          options.headers['X-Device-Info'] = deviceInfo;
          print('   ✅ Added Device-Info header');
        }
      } else {
        print('   ⚠️ No access token available');
      }
    } catch (e) {
      print('⚠️ [TokenInterceptor] Error getting access token: $e');
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    print('🔍 [TokenInterceptor] onError triggered');
    print('   Status Code: ${err.response?.statusCode}');
    print('   Error Type: ${err.type}');
    print('   Path: ${err.requestOptions.path}');

    // ✅ Bỏ qua nếu là request refresh token (tránh vòng lặp)
    if (err.requestOptions.path.contains('/users/refresh')) {
      print('⚠️ [TokenInterceptor] Skip refresh token request error');
      return handler.next(err);
    }

    // ✅ Kiểm tra response data để xác định loại lỗi
    final responseData = err.response?.data;
    final errorCode = (responseData is Map<String, dynamic>) 
        ? responseData['code'] as int? 
        : null;

    // ==================== XỬ LÝ TOKEN HẾT HẠN ====================
    // Có 2 trường hợp cần refresh token:
    // 1. HTTP 401 + không phải business logic error
    // 2. HTTP 409 + code 4423 (Access token đã hết hạn)
    
    bool shouldRefreshToken = false;
    
    // Trường hợp 1: HTTP 409 + code 4423 (Token hết hạn - Backend mới)
    if (err.response?.statusCode == 409 && errorCode == 4423) {
      print('🔒 [TokenInterceptor] ✨ HTTP 409 + Code 4423: Access Token hết hạn');
      shouldRefreshToken = true;
    }
    // Trường hợp 2: HTTP 401 (logic cũ)
    else if (err.response?.statusCode == 401) {
      // ✅ CRITICAL: Kiểm tra xem 401 này có phải là lỗi business logic không
      // Nếu response body có error code đặc biệt → KHÔNG refresh token, chỉ pass error
      
      // Danh sách error codes mà 401 KHÔNG phải do token hết hạn
      const businessLogic401Codes = [
        4203, // Invalid username or password
        4204, // Account locked
        4205, // Account not verified
        4206, // Invalid old password
        4421, // Token invalid/malformed - không thể refresh
        4424, // Refresh token hết hạn - phải login lại
      ];

      if (errorCode != null && businessLogic401Codes.contains(errorCode)) {
        print('⏭️ [TokenInterceptor] 401 with business logic code: $errorCode');
        print('   Message: ${responseData['message']}');
        print('   → Passing to next handler (NOT refreshing token)');
        return handler.next(err);
      }
      
      print('🔒 [TokenInterceptor] ✨ HTTP 401: Token có thể hết hạn');
      shouldRefreshToken = true;
    }
    
    // Nếu không cần refresh token → pass error
    if (!shouldRefreshToken) {
      print('⏭️ [TokenInterceptor] Not a token expiry error, passing to next handler');
      return handler.next(err);
    }

    print('🔄 [TokenInterceptor] Bắt đầu quy trình refresh token...');

    // ✨ CRITICAL FIX: Nếu đã có refresh đang chạy, chờ nó xong
    if (_isRefreshing) {
      print('⏳ [TokenInterceptor] Refresh đang diễn ra, chờ kết quả...');

      // Chờ refresh hoàn tất (polling mỗi 100ms, tối đa 30s)
      int waitCount = 0;
      while (_isRefreshing && waitCount < 300) {
        await Future.delayed(const Duration(milliseconds: 100));
        waitCount++;
      }

      if (_newAccessToken != null) {
        // ✅ Refresh thành công, retry request với token mới
        print('✅ [TokenInterceptor] Refresh hoàn tất, retry với token mới');

        final newOptions = err.requestOptions.copyWith(
          headers: {
            ...err.requestOptions.headers,
            'Authorization': 'Bearer $_newAccessToken',
          },
        );

        try {
          final retryDio = Dio(
            BaseOptions(
              baseUrl: _refreshDio.options.baseUrl,
              connectTimeout: _refreshDio.options.connectTimeout,
              receiveTimeout: _refreshDio.options.receiveTimeout,
            ),
          );

          final clonedRequest = await retryDio.request(
            newOptions.path,
            data: newOptions.data,
            queryParameters: newOptions.queryParameters,
            options: Options(
              method: newOptions.method,
              headers: newOptions.headers,
            ),
          );

          print('✅ [TokenInterceptor] Retry thành công');
          return handler.resolve(clonedRequest);
        } catch (retryError) {
          print('❌ [TokenInterceptor] Retry failed: $retryError');
          return handler.next(err);
        }
      } else {
        // ❌ Refresh thất bại
        print('❌ [TokenInterceptor] Refresh failed, returning 401');
        return handler.next(err);
      }
    }

    // ✨ Bắt đầu refresh token (chỉ 1 thread được làm việc này)
    _isRefreshing = true;
    _newAccessToken = null;

    print('🔄 [TokenInterceptor] Bắt đầu refresh token...');

    try {
      // Lấy refresh token từ cache
      final refreshToken = await _authCache.getStoredRefreshToken();
      print(
        '🔑 [TokenInterceptor] Retrieved refresh token: ${refreshToken != null ? "YES (${refreshToken.substring(0, 20)}...)" : "NO"}',
      );

      if (refreshToken == null || refreshToken.isEmpty) {
        print('❌ [TokenInterceptor] Không có refresh token, đăng xuất');
        _isRefreshing = false;
        await _authCache.clearLoginData();
        return handler.next(err);
      }

      // Gọi API refresh token
      print('🔄 [TokenInterceptor] Đang gọi API refresh token...');
      print('   Endpoint: /users/refresh');

      final response = await _refreshDio.post(
        '/users/refresh',
        data: {'refreshToken': refreshToken},
      );

      print(
        '📥 [TokenInterceptor] Refresh API response: ${response.statusCode}',
      );

      if (response.statusCode == 200) {
        // Parse response để lấy token mới
        final data = response.data;

        // ⚠️ Kiểm tra xem response có chứa data không
        if (data == null || data is! Map<String, dynamic>) {
          print('❌ [TokenInterceptor] Response data không hợp lệ');
          _isRefreshing = false;
          _newAccessToken = null;
          await _authCache.clearLoginData();
          AuthNotifier.instance.reset();
          return handler.next(err);
        }

        // Kiểm tra code và data field
        final code = data['code'] as int?;
        if (code != 1000 || !data.containsKey('data')) {
          print(
            '❌ [TokenInterceptor] Refresh failed - Code: $code, Message: ${data['message']}',
          );
          _isRefreshing = false;
          _newAccessToken = null;
          await _authCache.clearLoginData();
          AuthNotifier.instance.reset();
          return handler.next(err);
        }

        print('📦 [TokenInterceptor] Response data structure: ${data.keys}');

        final tokenData = data['data'] as Map<String, dynamic>;
        final newAccessToken = tokenData['accessToken'] as String;
        final newRefreshToken = tokenData['refreshToken'] as String;

        print('✅ [TokenInterceptor] Làm mới token thành công');
        print('   New Access Token: ${newAccessToken.substring(0, 30)}...');

        // Lưu token mới vào cache
        await _authCache.tokenStorage.saveAccessToken(newAccessToken);
        await _authCache.tokenStorage.saveRefreshToken(newRefreshToken);

        // ✨ Lưu token mới vào biến shared để các request khác dùng
        _newAccessToken = newAccessToken;

        print('💾 [TokenInterceptor] Đã lưu token mới vào cache');

        // Retry request ban đầu với token mới
        final newOptions = err.requestOptions.copyWith(
          headers: {
            ...err.requestOptions.headers,
            'Authorization': 'Bearer $newAccessToken',
          },
        );

        print('🔁 [TokenInterceptor] Đang retry request ban đầu...');

        final retryDio = Dio(
          BaseOptions(
            baseUrl: _refreshDio.options.baseUrl,
            connectTimeout: _refreshDio.options.connectTimeout,
            receiveTimeout: _refreshDio.options.receiveTimeout,
          ),
        );

        final clonedRequest = await retryDio.request(
          newOptions.path,
          data: newOptions.data,
          queryParameters: newOptions.queryParameters,
          options: Options(
            method: newOptions.method,
            headers: newOptions.headers,
          ),
        );

        print('✅ [TokenInterceptor] Retry request thành công');

        // ✨ CRITICAL: Đánh dấu refresh hoàn tất
        _isRefreshing = false;

        return handler.resolve(clonedRequest);
      } else {
        print(
          '⚠️ [TokenInterceptor] Refresh API returned non-200: ${response.statusCode}',
        );
        _isRefreshing = false;
        _newAccessToken = null;
      }
    } catch (e, stackTrace) {
      print('❌ [TokenInterceptor] Làm mới token thất bại: $e');
      print('   Error type: ${e.runtimeType}');

      // Kiểm tra nếu là DioException với 401
      if (e is DioException && e.response?.statusCode == 401) {
        print('🔒 [TokenInterceptor] Refresh token không hợp lệ (401)');
        final responseData = e.response?.data;
        if (responseData != null && responseData is Map) {
          print('   Message: ${responseData['message']}');
        }
      } else {
        print('   StackTrace: $stackTrace');
      }

      _isRefreshing = false;
      _newAccessToken = null;

      // ✅ Quan trọng: Reset AuthNotifier hoàn toàn
      // GoRouter sẽ tự động redirect về /manage/login
      AuthNotifier.instance.reset();
      print('🚪 [TokenInterceptor] Reset AuthNotifier (logout)');

      // Xóa cache và yêu cầu đăng nhập lại
      await _authCache.clearLoginData();
    }

    // Nếu refresh thất bại, trả về lỗi 401 ban đầu
    print('🔚 [TokenInterceptor] Returning original 401 error');
    return handler.next(err);
  }
}
