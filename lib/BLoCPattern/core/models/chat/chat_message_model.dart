/// 💬 Message Status Enum
///
/// Trạng thái của tin nhắn trong chat
enum MessageStatus {
  pending, // Đang gửi (hiển thị ⏳)
  sent, // Đã gửi lên server (hiển thị ✓)
  failed, // Gửi thất bại (hiển thị ❌)
}

/// 📝 Message Type Enum
///
/// Loại tin nhắn
enum MessageType {
  text, // Tin nhắn text thuần túy
  image, // Tin nhắn có hình ảnh
  video, // Tin nhắn có video
  file, // Tin nhắn có file đính kèm
}

/// 💬 Chat Message Model
///
/// Đại diện cho một tin nhắn trong conversation
class ChatMessageModel {
  final String? messageId; // ID từ server (null nếu đang pending)
  final String tempMessageId; // ID tạm để tracking trên client
  final String conversationId;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String content;
  final String? mediaUrl;
  final MessageType messageType;
  final MessageStatus status;
  final DateTime createdAt;
  final String? errorMessage;

  ChatMessageModel({
    this.messageId,
    required this.tempMessageId,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.content,
    this.mediaUrl,
    required this.messageType,
    required this.status,
    required this.createdAt,
    this.errorMessage,
  });

  /// Factory constructor từ JSON response của server
  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      messageId: json['messageId'] as String?,
      tempMessageId: json['tempMessageId'] as String? ?? '',
      conversationId: json['conversationId'] as String? ?? '',
      senderId: json['senderId'] as String? ?? '',
      senderName: json['senderName'] as String? ?? 'Unknown',
      senderRole: json['senderRole'] as String? ?? 'CUSTOMER',
      content: json['content'] as String? ?? '',
      mediaUrl: json['mediaUrl'] as String?,
      messageType: _parseMessageType(json['messageType'] as String?),
      status: _parseMessageStatus(json['status'] as String?),
      createdAt: DateTime.parse(json['createdAt'] as String),
      errorMessage: json['errorMessage'] as String?,
    );
  }

  /// Chuyển đổi sang JSON để gửi lên server
  Map<String, dynamic> toJson() {
    return {
      if (messageId != null) 'messageId': messageId,
      'tempMessageId': tempMessageId,
      'conversationId': conversationId,
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole,
      'content': content,
      if (mediaUrl != null) 'mediaUrl': mediaUrl,
      'messageType': messageType.name.toUpperCase(),
      'status': status.name.toUpperCase(),
      'createdAt': createdAt.toIso8601String(),
      if (errorMessage != null) 'errorMessage': errorMessage,
    };
  }

  /// Parse MessageType từ string
  static MessageType _parseMessageType(String? type) {
    if (type == null) return MessageType.text;
    switch (type.toUpperCase()) {
      case 'IMAGE':
        return MessageType.image;
      case 'VIDEO':
        return MessageType.video;
      case 'FILE':
        return MessageType.file;
      default:
        return MessageType.text;
    }
  }

  /// Parse MessageStatus từ string
  static MessageStatus _parseMessageStatus(String? status) {
    if (status == null) return MessageStatus.sent;
    switch (status.toUpperCase()) {
      case 'PENDING':
        return MessageStatus.pending;
      case 'FAILED':
        return MessageStatus.failed;
      default:
        return MessageStatus.sent;
    }
  }

  /// CopyWith method để cập nhật state
  ChatMessageModel copyWith({
    String? messageId,
    String? tempMessageId,
    String? conversationId,
    String? senderId,
    String? senderName,
    String? senderRole,
    String? content,
    String? mediaUrl,
    MessageType? messageType,
    MessageStatus? status,
    DateTime? createdAt,
    String? errorMessage,
  }) {
    return ChatMessageModel(
      messageId: messageId ?? this.messageId,
      tempMessageId: tempMessageId ?? this.tempMessageId,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderRole: senderRole ?? this.senderRole,
      content: content ?? this.content,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      messageType: messageType ?? this.messageType,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// Kiểm tra xem có phải tin nhắn của user hiện tại không
  bool isMyMessage(String currentUserId) => senderId == currentUserId;

  /// Kiểm tra xem tin nhắn có đang pending không
  bool get isPending => status == MessageStatus.pending;

  /// Kiểm tra xem tin nhắn có failed không
  bool get isFailed => status == MessageStatus.failed;

  /// Kiểm tra xem tin nhắn có sent thành công không
  bool get isSent => status == MessageStatus.sent;
}
