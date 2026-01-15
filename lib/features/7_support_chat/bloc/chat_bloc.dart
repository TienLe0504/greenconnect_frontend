import 'package:flutter_bloc/flutter_bloc.dart';
import 'chat_event.dart';
import 'chat_state.dart';
import '../models/message_model.dart';
import '../providers/mock_chat_provider.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final MockChatProvider _mockProvider = MockChatProvider();
  Map<String, Conversation> _conversations = {};
  Map<String, int> _pageNumbers = {}; // Track page number per conversation

  ChatBloc() : super(ChatInitial()) {
    on<LoadConversation>(_onLoadConversation);
    on<LoadMoreMessages>(_onLoadMoreMessages);
    on<SendMessage>(_onSendMessage);
    on<MarkMessagesAsRead>(_onMarkMessagesAsRead);
  }

  Future<void> _onLoadConversation(
    LoadConversation event,
    Emitter<ChatState> emit,
  ) async {
    try {
      emit(ChatLoading());

      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 800));

      // Get initial messages (first 12)
      final conversation = await _mockProvider.getConversation(
        event.conversationId,
        page: 0,
        pageSize: 12,
      );

      _conversations[event.conversationId] = conversation;
      _pageNumbers[event.conversationId] = 0;

      emit(ChatLoaded(conversation: conversation));
    } catch (e) {
      emit(ChatError('Failed to load conversation: ${e.toString()}'));
    }
  }

  Future<void> _onLoadMoreMessages(
    LoadMoreMessages event,
    Emitter<ChatState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ChatLoaded) return;

    try {
      emit(currentState.copyWith(isLoadingMore: true));

      // Simulate network delay for history loading
      await Future.delayed(const Duration(milliseconds: 600));

      int nextPage = (_pageNumbers[event.conversationId] ?? 0) + 1;

      final olderMessages = await _mockProvider.getConversation(
        event.conversationId,
        page: nextPage,
        pageSize: event.pageSize,
      );

      // Combine old messages with current messages
      List<ChatMessage> allMessages = [
        ...olderMessages.messages,
        ...currentState.conversation.messages,
      ];

      final updatedConversation = currentState.conversation.copyWith(
        messages: allMessages,
        hasMoreMessages: olderMessages.hasMoreMessages,
        totalMessages: olderMessages.totalMessages,
      );

      _conversations[event.conversationId] = updatedConversation;
      _pageNumbers[event.conversationId] = nextPage;

      emit(ChatLoaded(conversation: updatedConversation, isLoadingMore: false));
    } catch (e) {
      emit(currentState.copyWith(isLoadingMore: false, hasError: true));
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ChatLoaded) return;

    try {
      // Sử dụng media trực tiếp - thumbnail đã được chuẩn bị ở phần preview
      MediaAttachment? preparedMedia = event.media;

      // Create pending message
      final pendingMessage = ChatMessage(
        id: 'pending_${DateTime.now().millisecondsSinceEpoch}',
        conversationId: event.conversationId,
        sender: _mockProvider.getCurrentUser(),
        content: event.content,
        type: event.type,
        timestamp: DateTime.now(),
        media: preparedMedia,
        isLoading: true,
      );

      // Add pending message to UI
      List<ChatMessage> messagesWithPending = [
        pendingMessage,
        ...currentState.conversation.messages,
      ];

      emit(
        ChatLoaded(
          conversation: currentState.conversation.copyWith(
            messages: messagesWithPending,
          ),
        ),
      );

      // Simulate upload and sending
      await Future.delayed(const Duration(milliseconds: 1200));

      // Replace pending with actual message
      final sentMessage = pendingMessage.copyWith(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        isLoading: false,
      );

      List<ChatMessage> updatedMessages = [
        for (var msg in messagesWithPending)
          msg.id == pendingMessage.id ? sentMessage : msg,
      ];

      emit(
        ChatLoaded(
          conversation: currentState.conversation.copyWith(
            messages: updatedMessages,
          ),
        ),
      );
    } catch (e) {
      emit(ChatError('Failed to send message: ${e.toString()}'));
    }
  }

  Future<void> _onMarkMessagesAsRead(
    MarkMessagesAsRead event,
    Emitter<ChatState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ChatLoaded) return;

    try {
      final updatedMessages = currentState.conversation.messages.map((msg) {
        if (event.messageIds.contains(msg.id)) {
          return msg.copyWith(isRead: true);
        }
        return msg;
      }).toList();

      emit(
        ChatLoaded(
          conversation: currentState.conversation.copyWith(
            messages: updatedMessages,
          ),
        ),
      );
    } catch (e) {
      // Silent fail for read receipts
    }
  }
}
