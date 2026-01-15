import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/chat/chat_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/chat/chat_state.dart';
import 'package:green_connect/BLoCPattern/blocs/chat/conversation_list_cubit.dart';
import 'package:green_connect/BLoCPattern/core/models/chat/chat_message_model.dart';
import 'package:green_connect/features/7_support_chat/models/message_model.dart'
    as OldModel;
import 'package:green_connect/features/7_support_chat/widgets/message_bubble.dart';
import 'package:green_connect/features/7_support_chat/widgets/chat_input_field.dart';

class AdminListMessage extends StatefulWidget {
  final String customerId;
  final String customerName;

  const AdminListMessage({
    Key? key,
    required this.customerId,
    required this.customerName,
  }) : super(key: key);

  @override
  State<AdminListMessage> createState() => _AdminListMessageState();
}

class _AdminListMessageState extends State<AdminListMessage> {
  late ScrollController _scrollController;
  late ChatCubit _chatCubit;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _chatCubit = context.read<ChatCubit>();

    print('\n🔧 === ADMIN CHAT INIT ===');
    print('📋 ConversationId: ${widget.customerId}');
    print('👤 CustomerName: ${widget.customerName}');
    print('🔧 ========================\n');

    // ⭐ Kiểm tra xem ChatCubit đã có dữ liệu của conversation này chưa
    final currentState = _chatCubit.state;
    final bool alreadyHasData =
        currentState is ChatLoaded &&
        currentState.conversation.conversationId == widget.customerId;

    // ⭐⭐⭐ LUÔN load từ cache để cập nhật tin nhắn mới
    // Nếu đã có dữ liệu → silentRefresh = true (không hiện loading)
    // Cache đã được sync bởi ConversationListCubit khi có tin nhắn đến
    _loadConversationForCurrentUser(silentRefresh: alreadyHasData);

    if (alreadyHasData) {
      print('♻️ [AdminListMessage] Silent refresh for: ${widget.customerId}');
      print(
        '   📊 Current messages: ${(currentState as ChatLoaded).conversation.messages.length}',
      );
    }

    // Setup scroll listener for pagination
    _scrollController.addListener(_onScroll);
  }

  /// ⭐ Helper method để load conversation
  void _loadConversationForCurrentUser({bool silentRefresh = false}) {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      final userId = authState.user.id;
      final userRole = authState.user.primaryRole.toUpperCase();

      print('✅ Admin userId: $userId');
      print('✅ Admin role: $userRole');
      print('🔄 Silent refresh: $silentRefresh');

      _chatCubit.loadConversation(
        widget.customerId, // conversationId
        userId, // ⭐ userId thực của Admin
        userRole: userRole == 'CUSTOMER_SUPPORT' ? 'CUSTOMER_SUPPORT' : 'ADMIN',
        silentRefresh: silentRefresh,
      );
    } else {
      print('❌ User not authenticated');
    }
  }

  @override
  void didUpdateWidget(AdminListMessage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // ⭐ NOTE: Với key: ValueKey(_selectedCustomerId), didUpdateWidget sẽ KHÔNG được gọi
    // khi chuyển conversation vì widget sẽ được rebuild hoàn toàn
    // Nhưng để an toàn, vẫn giữ logic này phòng trường hợp không dùng ValueKey
    if (oldWidget.customerId != widget.customerId) {
      print('\n🔄 === SWITCHING CONVERSATION (didUpdateWidget) ===');
      print('📋 From: ${oldWidget.customerId}');
      print('📋 To: ${widget.customerId}');
      print('🔄 ==============================\n');

      // ⭐ Kiểm tra xem ChatCubit đã có dữ liệu của conversation mới chưa
      final currentState = _chatCubit.state;
      final bool alreadyHasData =
          currentState is ChatLoaded &&
          currentState.conversation.conversationId == widget.customerId;

      // ⭐⭐⭐ LUÔN load từ cache để cập nhật tin nhắn mới
      _loadConversationForCurrentUser(silentRefresh: alreadyHasData);
      _scrollToBottom();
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

  /// 🔄 Convert ChatMessageModel (new) → ChatMessage (old) để tương thích với MessageBubble
  OldModel.ChatMessage _convertToOldMessage(
    ChatMessageModel message,
    String? customerAvatarUrl,
  ) {
    // ✅ Xác định avatar dựa trên role
    final senderAvatar = message.senderRole == 'CUSTOMER'
        ? (customerAvatarUrl ?? '') // Customer: dùng avatar từ conversation
        : ''; // Admin/Support: không cần avatar

    return OldModel.ChatMessage(
      id: message.messageId ?? message.tempMessageId,
      conversationId: message.conversationId,
      content: message.content,
      timestamp: message.createdAt,
      sender: OldModel.ChatUser(
        id: message.senderId,
        name: message.senderName,
        avatar: senderAvatar,
        isAdmin: message.senderRole != 'CUSTOMER',
      ),
      type: _convertMessageType(message.messageType),
      media: message.mediaUrl != null
          ? OldModel.MediaAttachment(
              id: message.messageId ?? '',
              url: message.mediaUrl!,
              type: _convertMessageType(message.messageType),
            )
          : null,
      isLoading: message.status == MessageStatus.pending,
      status: _convertMessageStatus(message.status),
    );
  }

  OldModel.MessageType _convertMessageType(MessageType type) {
    switch (type) {
      case MessageType.text:
        return OldModel.MessageType.text;
      case MessageType.image:
        return OldModel.MessageType.image;
      case MessageType.video:
        return OldModel.MessageType.video;
      case MessageType.file:
        return OldModel.MessageType.text; // Fallback
    }
  }

  OldModel.MessageStatus _convertMessageStatus(MessageStatus status) {
    switch (status) {
      case MessageStatus.pending:
        return OldModel.MessageStatus.pending;
      case MessageStatus.sent:
        return OldModel.MessageStatus.sent;
      case MessageStatus.failed:
        return OldModel.MessageStatus.failed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        return Container(
          color: Colors.white,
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
                        widget.customerName.isNotEmpty
                            ? widget.customerName[0].toUpperCase()
                            : 'K',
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
                            widget.customerName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Đang hoạt động',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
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
                  // ⚠️ Legacy callback - không được dùng nữa
                  // Logic gửi tin nhắn đã chuyển sang onSendMultipleMessages
                },
                onSendMultipleMessages: (textContent, mediaFiles) {
                  // ✅ 1. Gửi nhiều tin nhắn (text + media) cùng lúc
                  _chatCubit.sendMultipleMessages(
                    textContent: textContent,
                    mediaFiles: mediaFiles,
                  );

                  // ✅ 2. Đánh dấu đã đọc qua WebSocket (để sync realtime)
                  _chatCubit.markConversationAsReadWhenSending();

                  // ✅ 3. Cập nhật UI list customer + cache ngay lập tức
                  final conversationListCubit = context
                      .read<ConversationListCubit>();
                  conversationListCubit.markConversationAsRead(
                    widget.customerId,
                  );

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
    if (state is ChatLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF0D58A2)),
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
                'Gửi tin nhắn đầu tiên để bắt đầu hội thoại',
                style: TextStyle(color: Colors.grey[400], fontSize: 13),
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
              final message = conversation.messages[index];
              // ✅ Admin (người đang dùng app) bên PHẢI → isCurrentUser = true
              // ✅ Customer bên TRÁI → isCurrentUser = false
              final isAdminMessage = message.senderRole != 'CUSTOMER';

              // ⭐ Convert ChatMessageModel -> ChatMessage (old model)
              // ⭐ Truyền avatar của customer từ conversation
              final oldMessage = _convertToOldMessage(
                message,
                conversation.customer.avatarUrl,
              );

              return MessageBubble(
                message: oldMessage,
                isCurrentUser: isAdminMessage, // Admin = true (bên phải)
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
                  child: const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF0D58A2),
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
