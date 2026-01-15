/// 📦 API Response Wrapper
///
/// Đóng gói response từ API với format thống nhất
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final int? statusCode;
  final Map<String, dynamic>? errors;
  final dynamic raw; // Raw response data

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.statusCode,
    this.errors,
    this.raw,
  });

  /// Create success response
  factory ApiResponse.success({
    required T data,
    String? message,
    int? statusCode,
  }) {
    return ApiResponse<T>(
      success: true,
      data: data,
      message: message ?? 'Success',
      statusCode: statusCode ?? 200,
    );
  }

  /// Create error response
  factory ApiResponse.error({
    required String message,
    int? statusCode,
    Map<String, dynamic>? errors,
    dynamic raw,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      statusCode: statusCode ?? 500,
      errors: errors,
      raw: raw,
    );
  }

  /// Create from Dio Response
  factory ApiResponse.fromResponse(
    dynamic response,
    T Function(dynamic)? fromJson,
  ) {
    try {
      final data = response.data;
      final statusCode = response.statusCode;

      print('🔍 [ApiResponse] Raw Dio response.data type: ${data.runtimeType}');
      print('🔍 [ApiResponse] Raw Dio response.data: $data');

      // Xử lý response format từ server
      if (data is Map<String, dynamic>) {
        // Backend format: {"code": 1000, "message": "...", "data": {...}}
        // Trả về RAW data để repository tự xử lý, nhưng vẫn set success dựa trên statusCode
        final parsedData = fromJson != null ? fromJson(data) : data as T?;

        return ApiResponse<T>(
          success: statusCode == 200 || statusCode == 201,
          data: parsedData,
          message: data['message'] as String?,
          statusCode: statusCode,
          raw: data,
        );
      }

      // Fallback: Response không theo format chuẩn
      final parsedData = fromJson != null ? fromJson(data) : data as T?;
      return ApiResponse<T>(
        success: true,
        data: parsedData,
        statusCode: response.statusCode,
        raw: data,
      );
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Failed to parse response: ${e.toString()}',
        statusCode: response.statusCode,
        raw: response.data,
      );
    }
  }

  /// Create from DioException
  factory ApiResponse.fromError(dynamic error) {
    String message = 'An unexpected error occurred';
    int statusCode = 500;
    Map<String, dynamic>? errors;
    dynamic responseData;

    // Xử lý các loại error từ Dio
    try {
      if (error.response != null) {
        statusCode = error.response!.statusCode ?? 500;
        final data = error.response!.data;

        if (data is Map<String, dynamic>) {
          message = data['message'] as String? ?? message;
          errors = data['errors'] as Map<String, dynamic>?;
          // ✅ Trả về raw data để repository có thể parse (bao gồm code, message)
          responseData = data;
        } else if (data is String) {
          message = data.isNotEmpty ? data : message;
          responseData = null; // ✅ Don't try to cast String to T
        } else {
          // Empty response or other types
          responseData = null;
        }
      } else if (error.type.toString().contains('connectTimeout')) {
        message = 'Connection timeout. Please check your internet connection.';
        statusCode = 408;
      } else if (error.type.toString().contains('receiveTimeout')) {
        message = 'Server response timeout. Please try again.';
        statusCode = 408;
      } else if (error.type.toString().contains('cancel')) {
        message = 'Request was cancelled.';
        statusCode = 499;
      } else {
        message = error.message ?? message;
      }
    } catch (e) {
      message = 'Error: ${e.toString()}';
    }

    return ApiResponse<T>(
      success: false,
      data: responseData is T ? responseData : null, // ✅ Safe casting
      message: message,
      statusCode: statusCode,
      errors: errors,
      raw: error.response?.data,
    );
  }

  /// Check if response has data
  bool get hasData => data != null;

  /// Check if response has errors
  bool get hasErrors => errors != null && errors!.isNotEmpty;

  /// Get error message
  String get errorMessage => message ?? 'Unknown error';

  /// Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'data': data,
      'message': message,
      'statusCode': statusCode,
      'errors': errors,
    };
  }

  @override
  String toString() {
    return 'ApiResponse{success: $success, message: $message, statusCode: $statusCode, hasData: $hasData}';
  }
}

/// 📄 Paginated Response Wrapper
///
/// Đóng gói response có phân trang
class PaginatedResponse<T> {
  final List<T> items;
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int pageSize;
  final bool hasNextPage;
  final bool hasPreviousPage;

  PaginatedResponse({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.pageSize,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final itemsList = json['items'] as List? ?? [];
    final items = itemsList
        .map((item) => fromJsonT(item as Map<String, dynamic>))
        .toList();

    return PaginatedResponse<T>(
      items: items,
      currentPage: json['currentPage'] as int? ?? 1,
      totalPages: json['totalPages'] as int? ?? 1,
      totalItems: json['totalItems'] as int? ?? items.length,
      pageSize: json['pageSize'] as int? ?? items.length,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPreviousPage: json['hasPreviousPage'] as bool? ?? false,
    );
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
  int get length => items.length;

  @override
  String toString() {
    return 'PaginatedResponse{page: $currentPage/$totalPages, items: ${items.length}, total: $totalItems}';
  }
}
