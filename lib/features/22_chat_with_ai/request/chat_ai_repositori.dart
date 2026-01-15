/// Callback được gọi khi có data (từ cache hoặc API)
typedef OnChatHistoryDataReceived =
    void Function(Map<String, dynamic> data, {required bool isFromCache});

/// Repository interface for AI Chat
/// Backend tự động lấy userId từ JWT token
abstract class AiChatRepository {
  /// Send message and get bot response
  /// CHỈ GỬI userQuery! Backend tự động:
  /// - Extract userId từ JWT token
  /// - Tìm/tạo session active
  /// - Load context và gọi AI
  Future<Map<String, dynamic>> sendMessage({required String userQuery});

  /// Load chat history with SWR pattern (cache-first + background revalidation)
  /// Backend tự động lấy userId từ JWT token
  /// - page: Page number (0-based)
  /// - size: Messages per page (default 20)
  /// - onDataReceived: Callback được gọi 2 lần (cache trước, API sau)
  Future<Map<String, dynamic>> loadChatHistoryWithCacheFirst({
    required int page,
    required int size,
    required OnChatHistoryDataReceived onDataReceived,
  });
}
