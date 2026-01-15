import '../models/message_model.dart';

abstract class ChatEvent {}

class LoadConversation extends ChatEvent {
  final String conversationId;

  LoadConversation(this.conversationId);
}

class LoadMoreMessages extends ChatEvent {
  final String conversationId;
  final int pageSize;

  LoadMoreMessages(this.conversationId, {this.pageSize = 12});
}

class SendMessage extends ChatEvent {
  final String conversationId;
  final String content;
  final MessageType type;
  final MediaAttachment? media;

  SendMessage(this.conversationId, this.content, this.type, {this.media});
}

class MarkMessagesAsRead extends ChatEvent {
  final String conversationId;
  final List<String> messageIds;

  MarkMessagesAsRead(this.conversationId, this.messageIds);
}
