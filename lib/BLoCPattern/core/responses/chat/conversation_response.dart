/// 📋 Conversation Response
///
/// Response từ API GET /conversations/user/{email}
class ConversationResponse {
  final String? conversationId;
  final String? status; // NEW, OPEN, RESOLVED, CLOSED

  ConversationResponse({this.conversationId, this.status});

  factory ConversationResponse.fromJson(Map<String, dynamic> json) {
    return ConversationResponse(
      conversationId: json['conversationId'] as String?,
      status: json['status'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'conversationId': conversationId, 'status': status};
  }

  bool get hasConversation =>
      conversationId != null && conversationId!.isNotEmpty;
}
