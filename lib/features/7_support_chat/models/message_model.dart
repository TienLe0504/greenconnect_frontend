import 'dart:typed_data';

// Message type enum
enum MessageType { text, image, video, file }

// Message status enum
enum MessageStatus {
  pending, // ⏳ Đang gửi
  sent, // ✓ Đã gửi
  failed, // ❌ Gửi thất bại
}

// User model for chat
class ChatUser {
  final String id;
  final String name;
  final String avatar;
  final bool isAdmin;

  ChatUser({
    required this.id,
    required this.name,
    required this.avatar,
    required this.isAdmin,
  });
}

// Media model for attachments
class MediaAttachment {
  final String id;
  final String url;
  final MessageType type;
  final String? fileName;
  final int? duration; // For video duration in seconds
  final dynamic
  fileBytes; // For cross-platform image display (Uint8List or XFile)
  final Uint8List? thumbnailBytes; // For video thumbnail
  final String? localFilePath; // For local video path (before upload)

  MediaAttachment({
    required this.id,
    required this.url,
    required this.type,
    this.fileName,
    this.duration,
    this.fileBytes,
    this.thumbnailBytes,
    this.localFilePath,
  });

  // CopyWith method để dễ cập nhật thumbnail
  MediaAttachment copyWith({
    String? id,
    String? url,
    MessageType? type,
    String? fileName,
    int? duration,
    dynamic fileBytes,
    Uint8List? thumbnailBytes,
    String? localFilePath,
  }) {
    return MediaAttachment(
      id: id ?? this.id,
      url: url ?? this.url,
      type: type ?? this.type,
      fileName: fileName ?? this.fileName,
      duration: duration ?? this.duration,
      fileBytes: fileBytes ?? this.fileBytes,
      thumbnailBytes: thumbnailBytes ?? this.thumbnailBytes,
      localFilePath: localFilePath ?? this.localFilePath,
    );
  }
}

// Message model
class ChatMessage {
  final String id;
  final String conversationId;
  final ChatUser sender;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final bool isRead;
  final MediaAttachment? media;
  final bool isLoading; // For pending messages
  final MessageStatus status; // ⭐ Trạng thái tin nhắn

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.sender,
    required this.content,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.media,
    this.isLoading = false,
    this.status = MessageStatus.sent, // Default: đã gửi
  });

  // Copy with for state updates
  ChatMessage copyWith({
    String? id,
    String? conversationId,
    ChatUser? sender,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    bool? isRead,
    MediaAttachment? media,
    bool? isLoading,
    MessageStatus? status,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      sender: sender ?? this.sender,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      media: media ?? this.media,
      isLoading: isLoading ?? this.isLoading,
      status: status ?? this.status,
    );
  }
}

// Conversation model
class Conversation {
  final String id;
  final String title;
  final ChatUser otherUser;
  final List<ChatMessage> messages;
  final int totalMessages; // For pagination
  final bool hasMoreMessages;
  final DateTime lastMessageTime;

  Conversation({
    required this.id,
    required this.title,
    required this.otherUser,
    required this.messages,
    required this.totalMessages,
    required this.hasMoreMessages,
    required this.lastMessageTime,
  });

  Conversation copyWith({
    String? id,
    String? title,
    ChatUser? otherUser,
    List<ChatMessage>? messages,
    int? totalMessages,
    bool? hasMoreMessages,
    DateTime? lastMessageTime,
  }) {
    return Conversation(
      id: id ?? this.id,
      title: title ?? this.title,
      otherUser: otherUser ?? this.otherUser,
      messages: messages ?? this.messages,
      totalMessages: totalMessages ?? this.totalMessages,
      hasMoreMessages: hasMoreMessages ?? this.hasMoreMessages,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
    );
  }
}
