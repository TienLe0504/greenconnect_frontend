import '../models/ai_message_model.dart';

abstract class AiChatState {}

/// Initial state
class AiChatInitial extends AiChatState {}

/// Loading history
class AiChatLoadingHistory extends AiChatState {}

/// Loaded with messages
class AiChatLoaded extends AiChatState {
  final List<AiChatMessage> messages;
  final bool hasMoreHistory;
  final bool isLoadingMore;

  AiChatLoaded({
    required this.messages,
    this.hasMoreHistory = true,
    this.isLoadingMore = false,
  });

  AiChatLoaded copyWith({
    List<AiChatMessage>? messages,
    bool? hasMoreHistory,
    bool? isLoadingMore,
  }) {
    return AiChatLoaded(
      messages: messages ?? this.messages,
      hasMoreHistory: hasMoreHistory ?? this.hasMoreHistory,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

/// Sending message (optimistic update)
class AiChatSending extends AiChatState {
  final List<AiChatMessage> messages;

  AiChatSending(this.messages);
}

/// Error state
class AiChatError extends AiChatState {
  final String message;
  final List<AiChatMessage> messages; // Giữ lại messages hiện tại

  AiChatError(this.message, this.messages);
}
