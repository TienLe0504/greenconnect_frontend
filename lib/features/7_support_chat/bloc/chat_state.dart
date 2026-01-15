import '../models/message_model.dart';

abstract class ChatState {}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final Conversation conversation;
  final bool isLoadingMore;
  final bool hasError;

  ChatLoaded({
    required this.conversation,
    this.isLoadingMore = false,
    this.hasError = false,
  });

  ChatLoaded copyWith({
    Conversation? conversation,
    bool? isLoadingMore,
    bool? hasError,
  }) {
    return ChatLoaded(
      conversation: conversation ?? this.conversation,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasError: hasError ?? this.hasError,
    );
  }
}

class ChatError extends ChatState {
  final String message;

  ChatError(this.message);
}
