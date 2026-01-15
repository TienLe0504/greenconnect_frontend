import 'dart:async';
import 'dart:collection';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../models/chat/chat_message_model.dart';
import '../repositories/conversations/chat_repository.dart';
import '../requests/chat/chat_requests.dart';
import 'cloudinary_service.dart';
import 'logger_service.dart';

/// 📤 Pending Message Model
///
/// Đại diện cho một tin nhắn đang chờ gửi trong queue
class PendingMessage {
  final String tempMessageId;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String content;
  final MessageType messageType;
  final XFile? mediaFile; // File cần upload (nếu có)
  final DateTime createdAt;

  // Callback để thông báo trạng thái gửi
  final Function(ChatMessageModel)? onSent;
  final Function(String error)? onFailed;
  final Function(String mediaUrl)? onMediaUploaded;

  PendingMessage({
    required this.tempMessageId,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.messageType,
    this.mediaFile,
    required this.createdAt,
    this.onSent,
    this.onFailed,
    this.onMediaUploaded,
  });

  /// Convert to ChatMessageModel để hiển thị UI
  ChatMessageModel toDisplayModel({String? mediaUrl, MessageStatus? status}) {
    return ChatMessageModel(
      tempMessageId: tempMessageId,
      conversationId: conversationId,
      senderId: senderId,
      senderName: senderName,
      senderRole: 'CUSTOMER',
      content: content,
      mediaUrl: mediaUrl,
      messageType: messageType,
      status: status ?? MessageStatus.pending,
      createdAt: createdAt,
    );
  }
}

/// 📬 Message Queue Service
///
/// Service quản lý queue gửi tin nhắn tuần tự
/// Tự động upload media lên Cloudinary trước khi gửi
///
/// **Flow:**
/// 1. User gửi nhiều tin nhắn (text + images + videos)
/// 2. Tất cả tin nhắn được add vào queue với status PENDING
/// 3. Queue xử lý từng tin một:
///    - Nếu có media → upload lên Cloudinary
///    - Gửi tin nhắn với mediaUrl qua WebSocket
///    - Đợi ACK từ server
///    - Update status → SENT hoặc FAILED
/// 4. Tiếp tục tin nhắn tiếp theo
class MessageQueueService {
  static final MessageQueueService _instance = MessageQueueService._internal();
  factory MessageQueueService() => _instance;

  final LoggerService _logger = LoggerService();
  final CloudinaryService _cloudinaryService = CloudinaryService();
  final _uuid = const Uuid();

  // Queue để lưu trữ các tin nhắn chờ gửi
  final Queue<PendingMessage> _messageQueue = Queue<PendingMessage>();

  // Flag để biết có đang xử lý tin nhắn không
  bool _isProcessing = false;

  // Repository để gửi tin nhắn
  ChatRepository? _repository;

  // Stream controller để emit các tin nhắn pending (hiển thị UI)
  final _pendingMessagesController =
      StreamController<List<PendingMessage>>.broadcast();

  MessageQueueService._internal() {
    _logger.info('📬 [MessageQueueService] Initialized', 'MSG_QUEUE');
  }

  /// Set repository để gửi tin nhắn
  void setRepository(ChatRepository repository) {
    _repository = repository;
  }

  /// Stream các tin nhắn đang pending (để UI hiển thị)
  Stream<List<PendingMessage>> get pendingMessagesStream =>
      _pendingMessagesController.stream;

  /// Lấy danh sách tin nhắn đang pending
  List<PendingMessage> get pendingMessages => _messageQueue.toList();

  /// Số lượng tin nhắn đang chờ
  int get queueLength => _messageQueue.length;

  /// Có đang xử lý tin nhắn không
  bool get isProcessing => _isProcessing;

  /// 📤 Add tin nhắn vào queue
  ///
  /// [conversationId] - ID của conversation
  /// [senderId] - ID của người gửi
  /// [senderName] - Tên người gửi
  /// [content] - Nội dung tin nhắn
  /// [messageType] - Loại tin nhắn (TEXT, IMAGE, VIDEO)
  /// [mediaFile] - File media cần upload (nếu có)
  /// [onSent] - Callback khi gửi thành công
  /// [onFailed] - Callback khi gửi thất bại
  /// [onMediaUploaded] - Callback khi upload media xong
  String enqueueMessage({
    required String conversationId,
    required String senderId,
    required String senderName,
    required String content,
    required MessageType messageType,
    XFile? mediaFile,
    Function(ChatMessageModel)? onSent,
    Function(String error)? onFailed,
    Function(String mediaUrl)? onMediaUploaded,
  }) {
    final tempId = _uuid.v4();

    final pendingMessage = PendingMessage(
      tempMessageId: tempId,
      conversationId: conversationId,
      senderId: senderId,
      senderName: senderName,
      content: content,
      messageType: messageType,
      mediaFile: mediaFile,
      createdAt: DateTime.now(),
      onSent: onSent,
      onFailed: onFailed,
      onMediaUploaded: onMediaUploaded,
    );

    _messageQueue.add(pendingMessage);

    _logger.info(
      '📥 [Enqueue] Message added to queue (${_messageQueue.length} total)',
      'MSG_QUEUE',
    );
    _logger.info('   ├── Type: ${messageType.name}', 'MSG_QUEUE');
    _logger.info('   ├── Content: $content', 'MSG_QUEUE');
    _logger.info('   └── Has Media: ${mediaFile != null}', 'MSG_QUEUE');

    // Emit updated queue
    _emitPendingMessages();

    // Bắt đầu xử lý queue nếu chưa đang xử lý
    if (!_isProcessing) {
      _processQueue();
    }

    return tempId;
  }

  /// 🔄 Xử lý queue tuần tự
  Future<void> _processQueue() async {
    if (_isProcessing || _messageQueue.isEmpty) return;

    _isProcessing = true;
    _logger.info(
      '🔄 [Process Queue] Starting to process ${_messageQueue.length} messages',
      'MSG_QUEUE',
    );

    while (_messageQueue.isNotEmpty) {
      final message = _messageQueue.first;

      _logger.info(
        '📤 [Processing] Message ${_messageQueue.length} remaining',
        'MSG_QUEUE',
      );
      _logger.info('   ├── Type: ${message.messageType.name}', 'MSG_QUEUE');
      _logger.info('   └── TempId: ${message.tempMessageId}', 'MSG_QUEUE');

      try {
        // Bước 1: Upload media nếu có
        String? mediaUrl;
        if (message.mediaFile != null) {
          mediaUrl = await _uploadMedia(message);

          // Callback khi upload xong
          message.onMediaUploaded?.call(mediaUrl);
        }

        // Bước 2: Gửi tin nhắn qua WebSocket
        await _sendMessage(message, mediaUrl);

        // Bước 3: Đợi một chút để nhận ACK (hoặc có thể dùng Future.timeout)
        // Trong thực tế, ACK sẽ được xử lý trong ChatCubit qua ackStream
        await Future.delayed(const Duration(milliseconds: 500));

        // Callback thành công
        final sentMessage = message.toDisplayModel(
          mediaUrl: mediaUrl,
          status: MessageStatus.sent,
        );
        message.onSent?.call(sentMessage);

        _logger.success('✅ [Sent] Message sent successfully', 'MSG_QUEUE');
      } catch (e, stackTrace) {
        _logger.error(
          '❌ [Failed] Failed to send message',
          e,
          stackTrace,
          'MSG_QUEUE',
        );

        // Callback thất bại
        message.onFailed?.call(e.toString());

        // TODO: Có thể implement retry logic ở đây
      } finally {
        // Remove message khỏi queue
        _messageQueue.removeFirst();
        _emitPendingMessages();
      }
    }

    _isProcessing = false;
    _logger.success('✅ [Complete] Queue processing complete', 'MSG_QUEUE');
  }

  /// ☁️ Upload media lên Cloudinary
  Future<String> _uploadMedia(PendingMessage message) async {
    if (message.mediaFile == null) {
      throw Exception('No media file to upload');
    }

    _logger.info('☁️ [Upload Media] Starting upload...', 'MSG_QUEUE');

    try {
      final bytes = await message.mediaFile!.readAsBytes();
      final filename = message.mediaFile!.name;

      // Xác định folder dựa vào loại media
      final isImage = message.messageType == MessageType.image;
      final folder = isImage ? 'chat_images' : 'chat_videos';

      // ✅ Gọi đúng method upload dựa vào loại file
      final String mediaUrl;
      if (isImage) {
        mediaUrl = await _cloudinaryService.uploadImageFromBytes(
          bytes,
          filename: filename,
          folder: folder,
        );
      } else {
        // 🎬 Upload video
        mediaUrl = await _cloudinaryService.uploadVideoFromBytes(
          bytes,
          filename: filename,
          folder: folder,
        );
      }

      _logger.success('✅ [Upload Success] URL: $mediaUrl', 'MSG_QUEUE');
      return mediaUrl;
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [Upload Failed] Cloudinary upload error',
        e,
        stackTrace,
        'MSG_QUEUE',
      );
      rethrow;
    }
  }

  /// 📨 Gửi tin nhắn qua WebSocket
  Future<void> _sendMessage(PendingMessage message, String? mediaUrl) async {
    if (_repository == null) {
      throw Exception('Repository not set. Call setRepository() first.');
    }

    _logger.info('📨 [Send Message] Sending via WebSocket...', 'MSG_QUEUE');

    final request = SendMessageRequest(
      tempMessageId: message.tempMessageId,
      content: message.content,
      mediaUrl: mediaUrl,
      messageType: message.messageType.name.toUpperCase(),
    );

    try {
      _repository!.sendMessage(message.conversationId, request);
      _logger.success('✅ [WebSocket] Message sent', 'MSG_QUEUE');
    } catch (e, stackTrace) {
      _logger.error('❌ [WebSocket] Send error', e, stackTrace, 'MSG_QUEUE');
      rethrow;
    }
  }

  /// 📡 Emit danh sách tin nhắn pending
  void _emitPendingMessages() {
    _pendingMessagesController.add(_messageQueue.toList());
  }

  /// 🧹 Clear toàn bộ queue
  void clearQueue() {
    _messageQueue.clear();
    _emitPendingMessages();
    _logger.info('🧹 [Clear Queue] Queue cleared', 'MSG_QUEUE');
  }

  /// 🗑️ Remove một tin nhắn khỏi queue
  bool removeMessage(String tempMessageId) {
    final removed = _messageQueue
        .where((msg) => msg.tempMessageId == tempMessageId)
        .isNotEmpty;

    if (removed) {
      _messageQueue.removeWhere((msg) => msg.tempMessageId == tempMessageId);
      _emitPendingMessages();
      _logger.info('🗑️ [Remove] Message removed from queue', 'MSG_QUEUE');
    }

    return removed;
  }

  /// 🔄 Retry một tin nhắn failed
  void retryMessage(String tempMessageId) {
    // Find message in queue
    final messageIndex = _messageQueue.toList().indexWhere(
      (msg) => msg.tempMessageId == tempMessageId,
    );

    if (messageIndex != -1) {
      _logger.info('🔄 [Retry] Retrying message', 'MSG_QUEUE');

      // Move to end of queue and process
      final message = _messageQueue.elementAt(messageIndex);
      _messageQueue.remove(message);
      _messageQueue.add(message);

      if (!_isProcessing) {
        _processQueue();
      }
    }
  }

  /// 🧹 Dispose
  void dispose() {
    _pendingMessagesController.close();
    _messageQueue.clear();
    _logger.info('🧹 [MessageQueueService] Disposed', 'MSG_QUEUE');
  }
}
