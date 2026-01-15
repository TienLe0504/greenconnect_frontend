import 'package:dio/dio.dart';
import 'api_config.dart';
import 'api_interceptor.dart';
import 'token_interceptor.dart';
import 'api_response.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';

/// 🌐 API Client - HTTP Client chính cho toàn bộ ứng dụng
///
/// Singleton pattern - Chỉ có 1 instance duy nhất
/// Sử dụng Dio package để thực hiện HTTP requests
class ApiClient {
  // Singleton instance
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio _dio;

  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // ✨ THÊM TokenInterceptor - Xử lý 401 tự động (THÊM TRƯỚC ApiInterceptor)
    _dio.interceptors.add(
      TokenInterceptor(
        authCache: AuthCacheService(),
        baseUrl: ApiConfig.baseUrl,
      ),
    );

    // Add interceptors
    _dio.interceptors.add(ApiInterceptor());

    // Add logging interceptor (development only)
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
        logPrint: (obj) => print('🚀 API: $obj'),
      ),
    );
  }

  /// Get Dio instance (cho advanced usage)
  Dio get dio => _dio;

  // ============================================
  // 🔽 GET REQUEST
  // ============================================

  /// GET request
  ///
  /// Ví dụ:
  /// ```dart
  /// final response = await apiClient.get<List<Product>>(
  ///   '/products',
  ///   queryParameters: {'page': 1, 'limit': 20},
  ///   fromJson: (data) => (data as List)
  ///     .map((item) => Product.fromJson(item))
  ///     .toList(),
  /// );
  /// ```
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: Options(
          headers: headers,
          sendTimeout: Duration.zero, // Disable sendTimeout for GET (no body)
        ),
      );
      return ApiResponse.fromResponse(response, fromJson);
    } on DioException catch (e) {
      return ApiResponse.fromError(e);
    } catch (e) {
      return ApiResponse.error(message: 'Unexpected error: ${e.toString()}');
    }
  }

  // ============================================
  // 🔼 POST REQUEST
  // ============================================

  /// POST request
  ///
  /// Ví dụ:
  /// ```dart
  /// final response = await apiClient.post<Order>(
  ///   '/orders',
  ///   data: {
  ///     'userId': '123',
  ///     'items': [...]
  ///   },
  ///   fromJson: (data) => Order.fromJson(data),
  /// );
  /// ```
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return ApiResponse.fromResponse(response, fromJson);
    } on DioException catch (e) {
      return ApiResponse.fromError(e);
    } catch (e) {
      return ApiResponse.error(message: 'Unexpected error: ${e.toString()}');
    }
  }

  // ============================================
  // 🔄 PUT REQUEST
  // ============================================

  /// PUT request (update toàn bộ resource)
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return ApiResponse.fromResponse(response, fromJson);
    } on DioException catch (e) {
      return ApiResponse.fromError(e);
    } catch (e) {
      return ApiResponse.error(message: 'Unexpected error: ${e.toString()}');
    }
  }

  // ============================================
  // 🩹 PATCH REQUEST
  // ============================================

  /// PATCH request (update một phần resource)
  Future<ApiResponse<T>> patch<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return ApiResponse.fromResponse(response, fromJson);
    } on DioException catch (e) {
      return ApiResponse.fromError(e);
    } catch (e) {
      return ApiResponse.error(message: 'Unexpected error: ${e.toString()}');
    }
  }

  // ============================================
  // ❌ DELETE REQUEST
  // ============================================

  /// DELETE request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          headers: headers,
          sendTimeout: data == null
              ? Duration.zero
              : null, // Disable for no-body DELETE
        ),
      );
      return ApiResponse.fromResponse(response, fromJson);
    } on DioException catch (e) {
      return ApiResponse.fromError(e);
    } catch (e) {
      return ApiResponse.error(message: 'Unexpected error: ${e.toString()}');
    }
  }

  // ============================================
  // 📁 FILE UPLOAD
  // ============================================

  /// Upload file to server (Internal)
  ///
  /// Ví dụ:
  /// ```dart
  /// final response = await apiClient.uploadFile(
  ///   '/media/upload/image',
  ///   filePath: '/path/to/image.jpg',
  ///   fieldName: 'file',
  /// );
  /// ```
  Future<ApiResponse<String>> uploadFile(
    String endpoint, {
    required String filePath,
    String fieldName = 'file',
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
        ...?additionalData,
      });

      final response = await _dio.post(
        endpoint,
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final url =
            response.data['url'] as String? ??
            response.data['data']?['url'] as String?;

        if (url != null) {
          return ApiResponse.success(data: url, message: 'Upload successful');
        }
      }

      return ApiResponse.error(message: 'Upload failed');
    } on DioException catch (e) {
      return ApiResponse.fromError(e);
    } catch (e) {
      return ApiResponse.error(message: 'Upload error: ${e.toString()}');
    }
  }

  /// Upload multiple files
  Future<ApiResponse<List<String>>> uploadMultipleFiles(
    String endpoint, {
    required List<String> filePaths,
    String fieldName = 'files',
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final files = await Future.wait(
        filePaths.map((path) => MultipartFile.fromFile(path)),
      );

      FormData formData = FormData.fromMap({
        fieldName: files,
        ...?additionalData,
      });

      final response = await _dio.post(
        endpoint,
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final urls =
            (response.data['urls'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [];

        return ApiResponse.success(data: urls, message: 'Upload successful');
      }

      return ApiResponse.error(message: 'Upload failed');
    } on DioException catch (e) {
      return ApiResponse.fromError(e);
    } catch (e) {
      return ApiResponse.error(message: 'Upload error: ${e.toString()}');
    }
  }

  /// Upload to Cloudinary
  ///
  /// Ví dụ:
  /// ```dart
  /// final response = await apiClient.uploadToCloudinary('/path/to/image.jpg');
  /// if (response.success) {
  ///   final imageUrl = response.data;
  /// }
  /// ```
  Future<ApiResponse<String>> uploadToCloudinary(String filePath) async {
    try {
      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        'upload_preset': ApiConfig.cloudinaryUploadPreset,
        'cloud_name': ApiConfig.cloudinaryCloudName,
      });

      final response = await _dio.post(
        ApiConfig.cloudinaryUploadUrl,
        data: formData,
      );

      if (response.statusCode == 200) {
        return ApiResponse<String>(
          success: true,
          data: response.data['secure_url'] as String,
          message: 'Upload successful',
          statusCode: 200,
        );
      }

      return ApiResponse.error(message: 'Cloudinary upload failed');
    } on DioException catch (e) {
      return ApiResponse.fromError(e);
    } catch (e) {
      return ApiResponse.error(
        message: 'Cloudinary upload error: ${e.toString()}',
      );
    }
  }

  /// Upload video to Cloudinary
  Future<ApiResponse<String>> uploadVideoToCloudinary(String filePath) async {
    try {
      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        'upload_preset': ApiConfig.cloudinaryUploadPreset,
        'cloud_name': ApiConfig.cloudinaryCloudName,
        'resource_type': 'video',
      });

      final response = await _dio.post(
        ApiConfig.cloudinaryVideoUploadUrl,
        data: formData,
      );

      if (response.statusCode == 200) {
        return ApiResponse<String>(
          success: true,
          data: response.data['secure_url'] as String,
          message: 'Video upload successful',
          statusCode: 200,
        );
      }

      return ApiResponse.error(message: 'Cloudinary video upload failed');
    } on DioException catch (e) {
      return ApiResponse.fromError(e);
    } catch (e) {
      return ApiResponse.error(
        message: 'Cloudinary video upload error: ${e.toString()}',
      );
    }
  }

  // ============================================
  // 🛠️ UTILITY METHODS
  // ============================================

  /// Cancel all pending requests
  void cancelRequests([String? reason]) {
    _dio.close(force: true);
  }

  /// Update base URL (useful for switching environments)
  void updateBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
  }

  /// Update headers
  void updateHeaders(Map<String, dynamic> headers) {
    _dio.options.headers.addAll(headers);
  }

  /// TODO: [FUTURE] Set authorization token
  ///
  /// ```dart
  /// apiClient.setAuthToken('your-access-token');
  /// ```
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// TODO: [FUTURE] Clear authorization token
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }
}
