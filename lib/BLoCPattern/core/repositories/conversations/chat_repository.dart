import '../../models/chat/chat_message_model.dart';
import '../../models/chat/conversation_model.dart';
import '../../requests/chat/chat_requests.dart';
import '../../responses/chat/chat_responses.dart';
import '../../responses/chat/conversation_response.dart';
import 'chat_callbacks.dart';

/// 💬 Chat Repository Interface
///
/// Định nghĩa contract cho chat operations với SWR pattern
abstract class ChatRepository {
  /// 🔍 Lấy conversation của user theo email
  ///
  /// GET /conversations/user/{email}
  /// Returns: ConversationResponse với conversationId và status
  Future<ConversationResponse> getUserConversation(String email);

  /// 🔍 Lấy conversation đang active của customer hiện tại
  ///
  /// GET /conversations/active
  /// Returns: ConversationModel hoặc null nếu chưa có conversation
  Future<ConversationModel?> getActiveConversation();

  /// 🆕 Khách hàng bắt đầu cuộc trò chuyện mới
  ///
  /// POST /conversations/start
  /// Returns: conversationId
  Future<StartConversationResponse> startConversation(
    StartConversationRequest request,
  );

  /// 📋 Lấy danh sách messages của một conversation (với phân trang + SWR)
  ///
  /// GET /conversations/{conversationId}/messages?page=0&size=20
  /// Returns: Page<MessageResponse>
  Future<List<ChatMessageModel>> getConversationMessages({
    required String conversationId,
    int page = 0,
    int size = 20,
    OnMessagesDataReceived? onDataReceived,
  });

  /// 📋 Lấy danh sách tất cả conversations (Admin/Support) với SWR
  ///
  /// GET /conversations/getAll?page=0&size=20
  /// Returns: Page<ConversationListItemResponse>
  Future<List<ConversationModel>> getAllConversations({
    int page = 0,
    int size = 20,
    OnConversationsDataReceived? onDataReceived,
  });

  /// 📋 Lấy danh sách conversations theo status (Admin/Support) với SWR
  ///
  /// GET /conversations/status/{status}?page=0&size=20
  /// Returns: Page<ConversationListItemResponse>
  Future<List<ConversationModel>> getConversationsByStatus({
    required String status,
    int page = 0,
    int size = 20,
    OnConversationsDataReceived? onDataReceived,
  });

  /// 📋 Lấy danh sách conversations của customer hiện tại với SWR
  ///
  /// GET /conversations/my?page=0&size=20
  /// Returns: Page<ConversationListItemResponse>
  Future<List<ConversationModel>> getMyConversations({
    int page = 0,
    int size = 20,
    OnConversationsDataReceived? onDataReceived,
  });

  /// 📋 Lấy danh sách conversations được assign cho agent hiện tại với SWR
  ///
  /// GET /conversations/assigned?page=0&size=20
  /// Returns: Page<ConversationListItemResponse>
  Future<List<ConversationModel>> getAssignedConversations({
    int page = 0,
    int size = 20,
    OnConversationsDataReceived? onDataReceived,
  });

  /// 🔌 Kết nối WebSocket
  Future<void> connectWebSocket();

  /// 🔌 Ngắt kết nối WebSocket
  void disconnectWebSocket();

  /// 📥 Subscribe vào conversation channel
  void subscribeToConversation(String conversationId);

  /// 📤 Unsubscribe khỏi conversation channel
  void unsubscribeFromConversation(String conversationId);

  /// 📥 Subscribe vào ACK channel
  void subscribeToAcks();

  /// 📥 Subscribe vào error channel
  void subscribeToErrors();

  /// 📥 Subscribe vào support notifications (Admin/Support only)
  void subscribeToSupportNotifications();

  /// 📤 Gửi tin nhắn qua WebSocket
  void sendMessage(String conversationId, SendMessageRequest request);

  /// 📖 Đánh dấu conversation đã đọc (REST API)
  ///
  /// POST /conversations/{conversationId}/mark-read
  Future<void> markConversationAsRead(String conversationId);

  /// 📖 Đánh dấu conversation đã đọc qua WebSocket
  ///
  /// STOMP: /app/chat.markRead/{conversationId}
  void markConversationAsReadWebSocket(String conversationId);

  /// 📖 Đếm số tin nhắn chưa đọc trong conversation
  ///
  /// GET /conversations/{conversationId}/unread-count
  Future<int> getUnreadCount(String conversationId);

  /// 📡 Stream nhận tin nhắn mới từ server
  Stream<ChatMessageModel> get messageStream;

  /// 📡 Stream nhận ACK (xác nhận tin nhắn đã gửi thành công)
  Stream<ChatMessageModel> get ackStream;

  /// 📡 Stream nhận error messages
  Stream<ChatMessageModel> get errorStream;

  /// 📡 Stream trạng thái kết nối WebSocket
  Stream<bool> get connectionStream;

  /// 📡 Stream nhận thông báo conversation mới (Admin/Support)
  Stream<NewConversationNotification> get newConversationStream;

  /// ✅ Kiểm tra trạng thái kết nối
  bool get isConnected;
}
