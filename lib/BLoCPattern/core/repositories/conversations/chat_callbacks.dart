import '../../models/chat/chat_message_model.dart';
import '../../models/chat/conversation_model.dart';

/// 📞 Callback khi nhận được conversations data (từ cache hoặc server)
///
/// [conversations] - Danh sách conversations
/// [isFromCache] - true nếu data từ cache, false nếu từ server
typedef OnConversationsDataReceived =
    void Function(List<ConversationModel> conversations, bool isFromCache);

/// 📞 Callback khi nhận được messages data (từ cache hoặc server)
///
/// [messages] - Danh sách messages
/// [isFromCache] - true nếu data từ cache, false nếu từ server
typedef OnMessagesDataReceived =
    void Function(List<ChatMessageModel> messages, bool isFromCache);
