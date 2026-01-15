import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../BLoCPattern/blocs/chat/chat_cubit.dart';
import '../../../../BLoCPattern/blocs/chat/chat_state.dart';
import '../../../../BLoCPattern/blocs/auth/auth_cubit.dart';
import '../../../../BLoCPattern/blocs/auth/auth_state.dart';
import '../../../../BLoCPattern/core/models/chat/chat_message_model.dart'
    as chat_model;
import '../../models/message_model.dart' as ui_model;
import '../../widgets/message_bubble.dart';
import '../../widgets/chat_input_field.dart';

class ChatScreen extends StatefulWidget {
  final String? conversationId; // Nullable - nếu null thì chưa có conversation
  final String userId; // ID của user hiện tại

  const ChatScreen({Key? key, this.conversationId, required this.userId})
    : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late ScrollController _scrollController;
  late ChatCubit _chatCubit;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _chatCubit = context.read<ChatCubit>();

    // ⭐ ƯU TIÊN: Lấy conversationId từ 3 nguồn (theo thứ tự ưu tiên):
    // 1. widget.conversationId (truyền từ bên ngoài)
    // 2. _chatCubit.currentConversationId (cached trong Cubit)
    // 3. null (chưa có conversation)
    final String? effectiveConversationId =
        widget.conversationId ?? _chatCubit.currentConversationId;

    debugPrint(
      '🔍 [ChatScreen.initState] widget.conversationId: ${widget.conversationId}',
    );
    debugPrint(
      '🔍 [ChatScreen.initState] cubit.currentConversationId: ${_chatCubit.currentConversationId}',
    );
    debugPrint(
      '🔍 [ChatScreen.initState] effectiveConversationId: $effectiveConversationId',
    );
    debugPrint(
      '🔍 [ChatScreen.initState] cubit.state: ${_chatCubit.state.runtimeType}',
    );

    // ⭐ KIỂM TRA: ChatCubit đã có dữ liệu của conversation này chưa
    final currentState = _chatCubit.state;
    final bool alreadyHasData =
        currentState is ChatLoaded &&
        effectiveConversationId != null &&
        currentState.conversation.conversationId == effectiveConversationId;

    if (effectiveConversationId != null) {
      // ⭐⭐⭐ LUÔN load từ cache để cập nhật tin nhắn mới
      // Nếu đã có dữ liệu → silentRefresh = true (không hiện loading)
      debugPrint(
        '📋 [ChatScreen] Loading conversation: $effectiveConversationId (silent: $alreadyHasData)',
      );
      if (alreadyHasData) {
        debugPrint(
          '   📊 Current messages: ${(currentState as ChatLoaded).conversation.messages.length}',
        );
      }
      _chatCubit.loadConversation(
        effectiveConversationId,
        widget.userId,
        silentRefresh: alreadyHasData,
      );
    } else {
      // Không có conversationId → khởi tạo với email
      _initializeChat();
    }

    // Setup scroll listener for pagination
    _scrollController.addListener(_onScroll);
  }

  /// ✅ Khởi tạo chat với email từ AuthCubit state
  void _initializeChat() {
    final authCubit = context.read<AuthCubit>();
    final authState = authCubit.state;

    // ✅ Lấy email trực tiếp từ state (ĐỒNG BỘ - không async)
    String? userEmail;
    if (authState is AuthAuthenticated) {
      userEmail = authState.user.email;
    }

    if (userEmail != null && userEmail.isNotEmpty) {
      // Có email → gọi API để lấy conversationId
      _chatCubit.initializeChatWithEmail(
        email: userEmail,
        userId: widget.userId,
      );
    } else {
      // Không có email → fallback
      _chatCubit.initializeChat(widget.userId);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Load more when scrolled near top (reverse scroll)
    if (_scrollController.position.pixels >
        _scrollController.position.maxScrollExtent - 100) {
      final state = _chatCubit.state;
      if (state is ChatLoaded &&
          state.conversation.hasMoreMessages &&
          !state.isLoadingMore) {
        _chatCubit.loadMoreMessages();
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  /// 🔄 Adapter: Chuyển ChatMessageModel sang ChatMessage (UI model)
  ui_model.ChatMessage _convertToUIMessage(
    chat_model.ChatMessageModel model,
    String currentUserId,
  ) {
    // ⭐ DEBUG: In ra URL của media
    if (model.mediaUrl != null) {
      debugPrint('📸 [ChatScreen] Media URL: ${model.mediaUrl}');
      debugPrint('   Type: ${model.messageType}');
    }

    return ui_model.ChatMessage(
      id: model.messageId ?? model.tempMessageId,
      conversationId: model.conversationId,
      sender: ui_model.ChatUser(
        id: model.senderId,
        name: model.senderName,
        avatar: '', // Có thể lấy từ user profile
        isAdmin: model.senderRole != 'CUSTOMER',
      ),
      content: model.content,
      type: _convertMessageType(model.messageType),
      timestamp: model.createdAt,
      isRead: true,
      media: model.mediaUrl != null
          ? ui_model.MediaAttachment(
              id: model.tempMessageId,
              url: model.mediaUrl!,
              type: _convertMessageType(model.messageType),
              fileName: null,
            )
          : null,
      isLoading: model.status == chat_model.MessageStatus.pending,
      status: _convertMessageStatus(model.status), // ⭐ Map status
    );
  }

  /// 🔄 Convert MessageType từ model sang UI enum
  ui_model.MessageType _convertMessageType(chat_model.MessageType type) {
    switch (type) {
      case chat_model.MessageType.text:
        return ui_model.MessageType.text;
      case chat_model.MessageType.image:
        return ui_model.MessageType.image;
      case chat_model.MessageType.video:
        return ui_model.MessageType.video;
      case chat_model.MessageType.file:
        return ui_model.MessageType.file;
    }
  }

  /// 🔄 Convert MessageStatus từ model sang UI enum
  ui_model.MessageStatus _convertMessageStatus(
    chat_model.MessageStatus status,
  ) {
    switch (status) {
      case chat_model.MessageStatus.pending:
        return ui_model.MessageStatus.pending;
      case chat_model.MessageStatus.sent:
        return ui_model.MessageStatus.sent;
      case chat_model.MessageStatus.failed:
        return ui_model.MessageStatus.failed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        return Container(
          color: Colors.white, // ✅ Nền trắng cho toàn bộ màn hình chat
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFF0D58A2),
                      child: Text(
                        'H',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hỗ trợ trực tuyến',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Đang hoạt động',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Messages List
              Expanded(child: _buildMessageList(state)),

              // Input Field
              ChatInputField(
                onSendMessage: (content, type, media) {
                  // Legacy callback - không dùng nữa
                },
                onSendMultipleMessages: (textContent, mediaFiles) async {
                  debugPrint('📤 [ChatScreen] Sending multiple messages');

                  final currentState = _chatCubit.state;

                  // ✅ CHỈ KIỂM TRA STATE - KHÔNG KIỂM TRA widget.conversationId
                  // Vì widget.conversationId là giá trị khởi tạo, không thay đổi khi đã tạo conversation
                  if (currentState is ChatInitial) {
                    // Lấy tin đầu tiên để tạo conversation
                    String firstMessage;
                    List<XFile> remainingMedia = [];

                    if (textContent != null && textContent.trim().isNotEmpty) {
                      // Nếu có text → dùng text làm tin đầu
                      firstMessage = textContent;
                      remainingMedia = mediaFiles; // Media sẽ gửi sau
                    } else if (mediaFiles.isNotEmpty) {
                      // Nếu không có text nhưng có media → dùng label media đầu tiên
                      final firstMedia = mediaFiles.first;
                      final isImage =
                          firstMedia.mimeType?.startsWith('image/') ??
                          firstMedia.name.endsWith('.jpg') ||
                              firstMedia.name.endsWith('.png');
                      firstMessage = isImage ? '📷 Ảnh' : '🎬 Video';

                      // Media còn lại sẽ gửi sau (loại bỏ cái đầu tiên)
                      remainingMedia = mediaFiles.skip(1).toList();
                    } else {
                      // Không có gì cả
                      return;
                    }

                    debugPrint(
                      '🆕 [ChatScreen] Starting new conversation with: $firstMessage',
                    );

                    // Tạo conversation với tin đầu tiên
                    await _chatCubit.startConversation(
                      firstMessage: firstMessage,
                      userId: widget.userId,
                    );

                    // ✅ Sau khi tạo conversation, gửi các tin còn lại (nếu có)
                    if (remainingMedia.isNotEmpty) {
                      debugPrint(
                        '📤 [ChatScreen] Sending ${remainingMedia.length} remaining media',
                      );
                      await _chatCubit.sendMultipleMessages(
                        textContent: null,
                        mediaFiles: remainingMedia,
                      );
                    }
                  } else {
                    // ✅ Đã có conversation (state is ChatLoaded), gửi tất cả bình thường
                    await _chatCubit.sendMultipleMessages(
                      textContent: textContent,
                      mediaFiles: mediaFiles,
                    );
                  }

                  // Auto-scroll to bottom after sending
                  _scrollToBottom();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessageList(ChatState state) {
    // Initial state - chưa có conversation
    if (state is ChatInitial) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Bắt đầu cuộc trò chuyện',
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Gửi tin nhắn để được hỗ trợ',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (state is ChatLoading) {
      return Center(
        child: CircularProgressIndicator(color: const Color(0xFF0D58A2)),
      );
    }

    if (state is ChatError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(state.message),
          ],
        ),
      );
    }

    if (state is ChatLoaded) {
      final conversation = state.conversation;

      if (conversation.messages.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.message_outlined, size: 48, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                'Chưa có tin nhắn nào',
                style: TextStyle(color: Colors.grey[500]),
              ),
              const SizedBox(height: 8),
              Text(
                'Gửi tin nhắn để bắt đầu cuộc trò chuyện',
                style: TextStyle(color: Colors.grey[400], fontSize: 12),
              ),
            ],
          ),
        );
      }

      return Stack(
        children: [
          // Messages ListView
          ListView.builder(
            controller: _scrollController,
            reverse: true,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: conversation.messages.length,
            itemBuilder: (context, index) {
              final messageModel = conversation.messages[index];

              // Convert ChatMessageModel -> ChatMessage (UI model)
              final uiMessage = _convertToUIMessage(
                messageModel,
                widget.userId,
              );

              return MessageBubble(
                message: uiMessage,
                isCurrentUser: messageModel.senderId == widget.userId,
              );
            },
          ),

          // Loading indicator when loading more
          if (state.isLoadingMore)
            Positioned(
              top: 16,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.grey[600]!,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return const SizedBox();
  }
}
