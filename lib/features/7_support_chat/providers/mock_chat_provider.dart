import '../models/message_model.dart';

class MockChatProvider {
  static final MockChatProvider _instance = MockChatProvider._internal();

  factory MockChatProvider() {
    return _instance;
  }

  MockChatProvider._internal();

  // Current user (simulated)
  final ChatUser _currentUser = ChatUser(
    id: 'user_1',
    name: 'Bạn',
    avatar: 'assets/user_avatar.png',
    isAdmin: false,
  );

  // Admin user
  final ChatUser _adminUser = ChatUser(
    id: 'admin_1',
    name: 'Hỗ trợ viên',
    avatar: 'assets/admin_avatar.png',
    isAdmin: true,
  );

  ChatUser getCurrentUser() => _currentUser;

  // Generate mock messages
  List<ChatMessage> _generateMockMessages(int page, int pageSize) {
    List<ChatMessage> messages = [];

    // Total 50 messages to simulate
    int startIndex = page * pageSize;
    int endIndex = startIndex + pageSize;

    // Messages are in reverse chronological order (newest first)
    for (int i = 50; i > 0; i--) {
      if (i <= startIndex || i > 50 - endIndex) continue;

      // Alternate between user and admin
      bool isUserMessage = i % 2 == 0;
      final sender = isUserMessage ? _currentUser : _adminUser;

      // Vary message types
      int messageType = i % 4;
      MessageType type = MessageType.text;
      MediaAttachment? media;
      String content;

      switch (messageType) {
        case 0: // Text message
          type = MessageType.text;
          content = _getTextContent(i);
          break;
        case 1: // Image
          type = MessageType.image;
          content = 'Ảnh được gửi';
          media = MediaAttachment(
            id: 'img_$i',
            url: 'assets/mock_image_$i.png',
            type: MessageType.image,
            fileName: 'image_$i.jpg',
          );
          break;
        case 2: // Video
          type = MessageType.video;
          content = 'Video được gửi';
          media = MediaAttachment(
            id: 'vid_$i',
            url: 'assets/mock_video_$i.mp4',
            type: MessageType.video,
            fileName: 'video_$i.mp4',
            duration: 45,
          );
          break;
        default: // File
          type = MessageType.file;
          content = 'Tệp được gửi';
          media = MediaAttachment(
            id: 'file_$i',
            url: 'assets/mock_file_$i.pdf',
            type: MessageType.file,
            fileName: 'document_$i.pdf',
          );
      }

      DateTime messageTime = DateTime.now().subtract(Duration(minutes: 50 - i));

      messages.add(
        ChatMessage(
          id: 'msg_$i',
          conversationId: 'conv_1',
          sender: sender,
          content: content,
          type: type,
          timestamp: messageTime,
          isRead: i < 45, // Most messages are read
          media: media,
        ),
      );
    }

    return messages;
  }

  String _getTextContent(int index) {
    final contents = [
      'Xin chào, tôi có thể giúp bạn với vấn đề gì?',
      'Bạn có thể mô tả chi tiết vấn đề của mình không?',
      'Tôi đang gặp vấn đề với tài khoản của mình',
      'Cảm ơn bạn đã chờ. Tôi đang kiểm tra tài khoản của bạn',
      'Mọi thứ có vẻ ổn định. Bạn đã thử đăng xuất rồi đăng nhập lại chưa?',
      'Vâng, tôi đã thử rồi nhưng vẫn không được',
      'Được rồi, để tôi gửi cho bạn một liên kết để đặt lại mật khẩu',
      'Cảm ơn bạn rất nhiều! Mọi thứ đã hoạt động bình thường',
      'Rất vui được giúp bạn. Có cái gì khác không?',
      'Không, đó là tất cả. Cảm ơn!',
    ];
    return contents[index % contents.length];
  }

  Future<Conversation> getConversation(
    String conversationId, {
    int page = 0,
    int pageSize = 20,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 400));

    final messages = _generateMockMessages(page, pageSize);

    return Conversation(
      id: conversationId,
      title: 'Trợ giúp từ hỗ trợ viên',
      otherUser: _adminUser,
      messages: messages,
      totalMessages: 50,
      hasMoreMessages: (page + 1) * pageSize < 50,
      lastMessageTime: DateTime.now(),
    );
  }
}
