/// 🛠️ Helper function để extract message từ exception
///
/// Chuyển đổi exception message từ:
/// - "Exception: message" → "message"
/// - "message" → "message"
class ErrorMessageExtractor {
  /// Extract message từ exception
  ///
  /// Examples:
  /// - `extractMessage(Exception("Đã đạt giới hạn"))` → "Đã đạt giới hạn"
  /// - `extractMessage("Đã đạt giới hạn")` → "Đã đạt giới hạn"
  static String extractMessage(dynamic error) {
    if (error == null) return 'Đã xảy ra lỗi không xác định';

    final errorString = error.toString();

    // Loại bỏ "Exception: " prefix nếu có
    if (errorString.startsWith('Exception: ')) {
      return errorString.substring('Exception: '.length);
    }

    return errorString;
  }
}
