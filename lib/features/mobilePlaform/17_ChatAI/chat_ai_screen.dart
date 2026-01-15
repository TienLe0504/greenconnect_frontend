import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../22_chat_with_ai/cubit/ai_chat_cubit.dart';
import '../../22_chat_with_ai/cubit/ai_chat_state.dart';
import '../../22_chat_with_ai/models/ai_message_model.dart'; // ✅ Thêm import cho AiMessageStatus
import '../../22_chat_with_ai/widgets/ai_message_bubble.dart';
import '../../22_chat_with_ai/widgets/ai_chat_input_field.dart';

class ChatAiScreen extends StatefulWidget {
  const ChatAiScreen({Key? key}) : super(key: key);

  @override
  State<ChatAiScreen> createState() => _ChatAiScreenState();
}

class _ChatAiScreenState extends State<ChatAiScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  bool _hasLoadedInitially = false; // Track if loaded before

  @override
  void initState() {
    super.initState();

    // Listen to scroll for load more
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Load only once (keep messages in RAM)
    if (!_hasLoadedInitially) {
      context.read<AiChatCubit>().loadMessages();
      _hasLoadedInitially = true;
    }
    // ✅ Không cần scroll vì reverse=true đã hiển tin nhắn mới ở dưới
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // ✅ Load more khi scroll gần maxScrollExtent (lên trên với reverse)
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 100 &&
        !_isLoadingMore) {
      final state = context.read<AiChatCubit>().state;
      if (state is AiChatLoaded &&
          state.hasMoreHistory &&
          !state.isLoadingMore) {
        setState(() => _isLoadingMore = true);
        context.read<AiChatCubit>().loadMoreHistory().then((_) {
          setState(() => _isLoadingMore = false);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 13, 35, 162),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: const [
            Icon(Icons.smart_toy, color: Colors.white, size: 24),
            SizedBox(width: 8),
            Text(
              'Chat với AI',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: BlocConsumer<AiChatCubit, AiChatState>(
        listener: (context, state) {
          // ✅ Không cần scroll vì reverse=true tự động hiển tin mới ở dưới
        },
        builder: (context, state) {
          // ✅ Kiểm tra xem có BẤT KỲ message nào của AI đang typing không
          bool isAiTyping = false;
          if (state is AiChatLoaded && state.messages.isNotEmpty) {
            // Check toàn bộ messages xem có message nào đang pending với '...' không
            isAiTyping = state.messages.any(
              (msg) =>
                  !msg.isUser &&
                  msg.content == '...' &&
                  msg.status == AiMessageStatus.pending,
            );
          }

          // ✅ Khóa input khi đang gửi HOẶC AI đang typing
          final isSending = state is AiChatSending || isAiTyping;

          return Column(
            children: [
              // Messages list
              Expanded(child: _buildMessagesList(state)),
              // Divider
              Container(height: 1, color: Colors.grey[200]),
              // Input field
              AiChatInputField(
                onSendMessage: (content) {
                  context.read<AiChatCubit>().sendMessage(content);
                },
                isSending:
                    isSending, // ✅ Khóa khi đang chờ AI HOẶC AI đang typing
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessagesList(AiChatState state) {
    if (state is AiChatLoadingHistory) {
      return _buildLoadingSkeleton();
    }

    if (state is AiChatError && state.messages.isEmpty) {
      return _buildErrorView(state.message);
    }

    if (state is AiChatLoaded || state is AiChatError) {
      final messages = state is AiChatLoaded
          ? state.messages
          : (state as AiChatError).messages;
      final isLoadingMore = state is AiChatLoaded && state.isLoadingMore;

      if (messages.isEmpty) {
        return _buildEmptyView();
      }

      return ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        physics: const ClampingScrollPhysics(),
        reverse: true, // ✅ Tin nhắn mới nhất ở dưới
        itemCount: messages.length + (isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          // Loading more indicator ở trên cùng (khi scroll lên)
          if (isLoadingMore && index == messages.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }

          // ✅ Đảo ngược thứ tự: tin mới nhất ở index 0 (dưới cùng)
          final messageIndex = messages.length - 1 - index;
          final message = messages[messageIndex];

          return AiMessageBubble(key: ValueKey(message.id), message: message);
        },
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildLoadingSkeleton() {
    return const Center(
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0D58A2)),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.smart_toy_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Bắt đầu trò chuyện với greenconctech AI',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hỏi tôi bất cứ điều gì!',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Có lỗi xảy ra',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                context.read<AiChatCubit>().loadMessages();
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D58A2),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
