import '../../core/models/chat/chat_message_model.dart';
import '../../core/models/chat/conversation_model.dart';

/// 💬 Chat State - Base class
abstract class ChatState {
  const ChatState();
}

/// ⏳ Initial state
class ChatInitial extends ChatState {
  const ChatInitial();
}

/// 🔄 Loading state (khi đang start conversation hoặc load messages lần đầu)
class ChatLoading extends ChatState {
  const ChatLoading();
}

/// ✅ Loaded state - Conversation đã được load
class ChatLoaded extends ChatState {
  final ConversationModel conversation;
  final bool isLoadingMore; // Đang load thêm messages (pagination)
  final bool isConnected; // WebSocket connection status
  final String? error; // Error message (nếu có)

  const ChatLoaded({
    required this.conversation,
    this.isLoadingMore = false,
    this.isConnected = false,
    this.error,
  });

  /// CopyWith để update state
  ChatLoaded copyWith({
    ConversationModel? conversation,
    bool? isLoadingMore,
    bool? isConnected,
    String? error,
    bool clearError = false,
  }) {
    return ChatLoaded(
      conversation: conversation ?? this.conversation,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isConnected: isConnected ?? this.isConnected,
      error: clearError ? null : (error ?? this.error),
    );
  }

  /// Helper methods
  bool get hasError => error != null;
  bool get canSendMessage => isConnected && !isLoadingMore;
}

/// ❌ Error state - Khi có lỗi nghiêm trọng (khác với ChatLoaded.error)
class ChatError extends ChatState {
  final String message;
  final Object? exception;
  final StackTrace? stackTrace;

  const ChatError({required this.message, this.exception, this.stackTrace});
}

/// 📤 Sending message state (optional, có thể dùng isPending trong message)
class ChatSendingMessage extends ChatState {
  final ChatMessageModel message;

  const ChatSendingMessage(this.message);
}

/// ✅ Message sent successfully
class ChatMessageSent extends ChatState {
  final ChatMessageModel message;

  const ChatMessageSent(this.message);
}

/// ❌ Message send failed
class ChatMessageFailed extends ChatState {
  final ChatMessageModel message;
  final String errorMessage;

  const ChatMessageFailed({required this.message, required this.errorMessage});
}
