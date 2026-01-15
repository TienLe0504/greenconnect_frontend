import 'package:dio/dio.dart';

/// 🚨 Error Handler Service
///
/// Service xử lý lỗi từ API và chuyển đổi thành message user-friendly
class ErrorHandlerService {
  static final ErrorHandlerService _instance = ErrorHandlerService._internal();
  factory ErrorHandlerService() => _instance;

  ErrorHandlerService._internal();

  /// Handle DioException và trả về error message
  String handleError(dynamic error) {
    if (error is DioException) {
      return _handleDioError(error);
    }

    return error.toString();
  }

  /// Handle Dio-specific errors
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Kết nối quá thời gian chờ. Vui lòng thử lại.';

      case DioExceptionType.sendTimeout:
        return 'Gửi dữ liệu quá thời gian chờ. Vui lòng thử lại.';

      case DioExceptionType.receiveTimeout:
        return 'Nhận dữ liệu quá thời gian chờ. Vui lòng thử lại.';

      case DioExceptionType.badResponse:
        return _handleStatusCode(error.response?.statusCode);

      case DioExceptionType.cancel:
        return 'Yêu cầu đã bị hủy.';

      case DioExceptionType.connectionError:
        return 'Không có kết nối mạng. Vui lòng kiểm tra lại.';

      case DioExceptionType.badCertificate:
        return 'Chứng chỉ bảo mật không hợp lệ.';

      case DioExceptionType.unknown:
        return 'Đã có lỗi xảy ra. Vui lòng thử lại.';

      default:
        return 'Đã có lỗi xảy ra. Vui lòng thử lại.';
    }
  }

  /// Handle HTTP status codes
  String _handleStatusCode(int? statusCode) {
    if (statusCode == null) {
      return 'Không nhận được phản hồi từ máy chủ.';
    }

    switch (statusCode) {
      case 400:
        return 'Yêu cầu không hợp lệ.';
      case 401:
        return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
      case 403:
        return 'Bạn không có quyền truy cập.';
      case 404:
        return 'Không tìm thấy dữ liệu.';
      case 408:
        return 'Kết nối quá thời gian chờ.';
      case 429:
        return 'Quá nhiều yêu cầu. Vui lòng thử lại sau.';
      case 500:
        return 'Lỗi máy chủ. Vui lòng thử lại sau.';
      case 502:
        return 'Máy chủ không phản hồi.';
      case 503:
        return 'Dịch vụ tạm thời không khả dụng.';
      default:
        return 'Đã có lỗi xảy ra (Mã lỗi: $statusCode).';
    }
  }

  /// Get error type for logging
  String getErrorType(dynamic error) {
    if (error is DioException) {
      return error.type.toString();
    }
    return 'UnknownError';
  }

  /// Check if error is network-related
  bool isNetworkError(dynamic error) {
    if (error is DioException) {
      return error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout;
    }
    return false;
  }

  /// Check if error is authentication-related
  bool isAuthError(dynamic error) {
    if (error is DioException) {
      return error.response?.statusCode == 401;
    }
    return false;
  }
}
