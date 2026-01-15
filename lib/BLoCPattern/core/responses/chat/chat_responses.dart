/// 📥 Start Conversation Response
///
/// Response khi khách hàng tạo cuộc trò chuyện mới thành công
class StartConversationResponse {
  final String conversationId;

  StartConversationResponse({required this.conversationId});

  factory StartConversationResponse.fromJson(Map<String, dynamic> json) {
    return StartConversationResponse(
      conversationId: json['conversationId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'conversationId': conversationId};
  }
}

/// 📥 New Conversation Notification
///
/// Thông báo về cuộc trò chuyện mới (dành cho Admin/Support)
class NewConversationNotification {
  final String conversationId;
  final String customerName;
  final String customerEmail;
  final String firstMessage;
  final DateTime createdAt;
  final String notificationType;
  final String status;

  NewConversationNotification({
    required this.conversationId,
    required this.customerName,
    required this.customerEmail,
    required this.firstMessage,
    required this.createdAt,
    this.notificationType = 'NEW_CONVERSATION',
    this.status = 'NEW',
  });

  factory NewConversationNotification.fromJson(Map<String, dynamic> json) {
    return NewConversationNotification(
      conversationId: json['conversationId'] as String,
      customerName: json['customerName'] as String,
      customerEmail: json['customerEmail'] as String,
      firstMessage: json['firstMessage'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      notificationType:
          json['notificationType'] as String? ?? 'NEW_CONVERSATION',
      status: json['status'] as String? ?? 'NEW',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'firstMessage': firstMessage,
      'createdAt': createdAt.toIso8601String(),
      'notificationType': notificationType,
      'status': status,
    };
  }
}
