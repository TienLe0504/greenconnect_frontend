import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../BLoCPattern/blocs/chat/chat_cubit.dart';
import '../screens/chat/chat_screen.dart';
import '../../../BLoCPattern/blocs/auth/auth_cubit.dart';
import '../../../BLoCPattern/blocs/auth/auth_state.dart';

/// ✅ Check if user is authenticated
bool _isUserAuthenticated(BuildContext context) {
  final authState = context.read<AuthCubit>().state;
  return authState is AuthAuthenticated;
}

/// ✅ Get current user ID
String? _getCurrentUserId(BuildContext context) {
  final authState = context.read<AuthCubit>().state;
  if (authState is AuthAuthenticated) {
    return authState.user.id;
  }
  return null;
}

/// 🚫 Show login required dialog
void _showLoginRequiredDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Row(
          children: [
            Icon(Icons.lock_outline, color: Colors.orange[700]),
            const SizedBox(width: 12),
            const Text('Yêu cầu đăng nhập'),
          ],
        ),
        content: const Text(
          'Vui lòng đăng nhập để sử dụng tính năng chat hỗ trợ.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Navigate to login screen
              // Navigator.pushNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D58A2),
            ),
            child: const Text('Đăng nhập'),
          ),
        ],
      );
    },
  );
}

// ✅ STATELESS WIDGET - Chỉ hiển thị UI, không quản lý animation
class ChatPopupWidget extends StatelessWidget {
  final VoidCallback? onClose;
  final String userId; // ✅ Thêm userId parameter
  final ChatCubit chatCubit; // ⭐ Thêm ChatCubit global

  const ChatPopupWidget({
    Key? key,
    this.onClose,
    required this.userId, // ✅ Required
    required this.chatCubit, // ⭐ Required - global ChatCubit
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    print('✅ ChatPopupWidget build - rendering UI');

    return Material(
      elevation: 16,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, // ✅ Nền trắng cho toàn bộ popup
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            // ✅ Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 13, 35, 162),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Chat với hỗ trợ',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        // const SizedBox(height: 4),
                        // Text(
                        //   'Đang hoạt động',
                        //   style: TextStyle(
                        //     fontSize: 12,
                        //     color: Colors.green[300],
                        //     fontWeight: FontWeight.w500,
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: onClose,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // ✅ Chat Screen với nền trắng
            Expanded(
              child: Container(
                color: Colors.white, // ✅ Nền trắng cho phần chứa tin nhắn
                // ⭐ Dùng BlocProvider.value để tái sử dụng ChatCubit global (KHÔNG tạo mới)
                child: BlocProvider.value(
                  value: chatCubit, // ⭐ Dùng global ChatCubit được truyền vào
                  child: ChatScreen(
                    conversationId: null, // null = cuộc trò chuyện mới
                    userId: userId,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ✅ HÀM SHOW POPUP - Toàn bộ animation được xử lý ở đây
Future<void> showChatPopup(BuildContext context) {
  print('✅ showChatPopup called');

  // ✅ Check authentication first
  if (!_isUserAuthenticated(context)) {
    _showLoginRequiredDialog(context);
    return Future.value();
  }

  final userId = _getCurrentUserId(context);
  if (userId == null) {
    _showLoginRequiredDialog(context);
    return Future.value();
  }

  // ⭐ Lấy ChatCubit global từ context (đã được provide ở bloc_providers.dart)
  final chatCubit = context.read<ChatCubit>();
  print(
    '⭐ [showChatPopup] Using global ChatCubit, currentConversationId: ${chatCubit.currentConversationId}',
  );

  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close Chat',
    barrierColor: Colors.black.withOpacity(0.15),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      print('✅ pageBuilder called - creating popup content');

      return Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 16, bottom: 16),
          child: SizedBox(
            width: 400,
            height: 600,
            child: ChatPopupWidget(
              userId: userId,
              chatCubit: chatCubit, // ⭐ Truyền global ChatCubit
              onClose: () {
                print('✅ onClose callback - closing dialog');
                Navigator.of(dialogContext).pop();
              },
            ),
          ),
        ),
      );
    },
    // ✅ Animation xử lý ở đây - Slide từ phải sang trái
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0), // Từ phải
          end: Offset.zero, // Tới center
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: child,
      );
    },
  );
}
