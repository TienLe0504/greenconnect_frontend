import 'chat_message_model.dart';
import 'chat_user_model.dart';

/// 📊 Conversation Status Enum
///
/// Trạng thái của cuộc hội thoại
enum ConversationStatus {
  newConversation, // Mới tạo, chưa có nhân viên xử lý
  open, // Đang mở, có nhân viên đang xử lý
  closed, // Đã đóng
}

/// 💬 Conversation Model
///
/// Đại diện cho một cuộc hội thoại trong hệ thống chat
class ConversationModel {
  final String conversationId;
  final String? title;
  final ConversationStatus status;

  // Thông tin khách hàng
  final ChatUserModel customer;

  // Thông tin nhân viên được phân công (có thể null)
  final ChatUserModel? assignee;

  // Danh sách tin nhắn (sorted by createdAt DESC)
  final List<ChatMessageModel> messages;

  // Tin nhắn cuối cùng
  final String? lastMessageContent;
  final DateTime? lastMessageTime;
  final String? lastSenderName;

  // Thống kê
  final int totalMessages;
  final int unreadMessages;

  // Timestamps
  final DateTime createdAt;
  final DateTime updatedAt;

  // Pagination
  final bool hasMoreMessages;

  ConversationModel({
    required this.conversationId,
    this.title,
    required this.status,
    required this.customer,
    this.assignee,
    required this.messages,
    this.lastMessageContent,
    this.lastMessageTime,
    this.lastSenderName,
    required this.totalMessages,
    required this.unreadMessages,
    required this.createdAt,
    required this.updatedAt,
    this.hasMoreMessages = false,
  });

  /// Factory constructor từ JSON response của server (ConversationListItemResponse)
  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      conversationId: json['conversationId'] as String,
      title: json['title'] as String?,
      status: _parseStatus(json['status'] as String?),
      customer: ChatUserModel(
        id: json['customerId'] as String,
        name: json['customerName'] as String? ?? 'Unknown',
        email: json['customerEmail'] as String,
        avatarUrl: json['customerAvatarUrl'] as String?,
        role: 'CUSTOMER',
      ),
      assignee: json['assigneeId'] != null
          ? ChatUserModel(
              id: json['assigneeId'] as String,
              name: json['assigneeName'] as String? ?? 'Unknown',
              email: '',
              role: json['assigneeRole'] as String? ?? 'CUSTOMER_SUPPORT',
            )
          : null,
      messages: [], // Messages sẽ được load riêng
      lastMessageContent: json['lastMessageContent'] as String?,
      lastMessageTime: json['lastMessageTime'] != null
          ? DateTime.parse(json['lastMessageTime'] as String)
          : null,
      lastSenderName: json['lastSenderName'] as String?,
      totalMessages: json['totalMessages'] as int? ?? 0,
      unreadMessages: json['unreadMessages'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      hasMoreMessages: false,
    );
  }

  /// Parse ConversationStatus từ string
  static ConversationStatus _parseStatus(String? status) {
    if (status == null) return ConversationStatus.newConversation;
    switch (status.toUpperCase()) {
      case 'NEW':
        return ConversationStatus.newConversation;
      case 'OPEN':
        return ConversationStatus.open;
      case 'CLOSED':
        return ConversationStatus.closed;
      default:
        return ConversationStatus.newConversation;
    }
  }

  /// Chuyển đổi sang JSON
  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      if (title != null) 'title': title,
      'status': status.name.toUpperCase(),
      'customerId': customer.id,
      'customerName': customer.name,
      'customerEmail': customer.email,
      if (customer.avatarUrl != null) 'customerAvatarUrl': customer.avatarUrl,
      if (assignee != null) ...{
        'assigneeId': assignee!.id,
        'assigneeName': assignee!.name,
        'assigneeRole': assignee!.role,
      },
      if (lastMessageContent != null) 'lastMessageContent': lastMessageContent,
      if (lastMessageTime != null)
        'lastMessageTime': lastMessageTime!.toIso8601String(),
      if (lastSenderName != null) 'lastSenderName': lastSenderName,
      'totalMessages': totalMessages,
      'unreadMessages': unreadMessages,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// CopyWith method để cập nhật state
  ConversationModel copyWith({
    String? conversationId,
    String? title,
    ConversationStatus? status,
    ChatUserModel? customer,
    ChatUserModel? assignee,
    List<ChatMessageModel>? messages,
    String? lastMessageContent,
    DateTime? lastMessageTime,
    String? lastSenderName,
    int? totalMessages,
    int? unreadMessages,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? hasMoreMessages,
  }) {
    return ConversationModel(
      conversationId: conversationId ?? this.conversationId,
      title: title ?? this.title,
      status: status ?? this.status,
      customer: customer ?? this.customer,
      assignee: assignee ?? this.assignee,
      messages: messages ?? this.messages,
      lastMessageContent: lastMessageContent ?? this.lastMessageContent,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastSenderName: lastSenderName ?? this.lastSenderName,
      totalMessages: totalMessages ?? this.totalMessages,
      unreadMessages: unreadMessages ?? this.unreadMessages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      hasMoreMessages: hasMoreMessages ?? this.hasMoreMessages,
    );
  }

  /// Thêm tin nhắn mới vào đầu danh sách
  ConversationModel addMessage(ChatMessageModel message) {
    final updatedMessages = [message, ...messages];
    return copyWith(
      messages: updatedMessages,
      lastMessageContent: message.content,
      lastMessageTime: message.createdAt,
      lastSenderName: message.senderName,
      totalMessages: totalMessages + 1,
    );
  }

  /// Cập nhật tin nhắn (dùng để update status từ pending -> sent)
  ConversationModel updateMessage(
    String tempMessageId,
    ChatMessageModel updatedMessage,
  ) {
    final updatedMessages = messages.map((msg) {
      if (msg.tempMessageId == tempMessageId) {
        return updatedMessage;
      }
      return msg;
    }).toList();

    return copyWith(messages: updatedMessages);
  }

  /// Xóa tin nhắn failed
  ConversationModel removeMessage(String tempMessageId) {
    final updatedMessages = messages
        .where((msg) => msg.tempMessageId != tempMessageId)
        .toList();
    return copyWith(messages: updatedMessages);
  }

  /// Load thêm messages (pagination)
  ConversationModel appendMessages(
    List<ChatMessageModel> newMessages,
    bool hasMore,
  ) {
    final updatedMessages = [...messages, ...newMessages];
    return copyWith(messages: updatedMessages, hasMoreMessages: hasMore);
  }
}
