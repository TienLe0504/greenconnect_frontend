/// 📤 Start Conversation Request
///
/// Request để khách hàng bắt đầu cuộc trò chuyện mới
class StartConversationRequest {
  final String firstMessage;

  StartConversationRequest({required this.firstMessage});

  Map<String, dynamic> toJson() {
    return {'firstMessage': firstMessage};
  }
}

/// 📤 Send Message Request
///
/// Request để gửi tin nhắn qua WebSocket
class SendMessageRequest {
  final String tempMessageId;
  final String content;
  final String? mediaUrl;
  final String messageType; // TEXT, IMAGE, VIDEO, FILE

  SendMessageRequest({
    required this.tempMessageId,
    required this.content,
    this.mediaUrl,
    this.messageType = 'TEXT',
  });

  Map<String, dynamic> toJson() {
    return {
      'tempMessageId': tempMessageId,
      'content': content,
      if (mediaUrl != null) 'mediaUrl': mediaUrl,
      'messageType': messageType,
    };
  }
}
