import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../BLoCPattern/blocs/chat/chat_cubit.dart';
import 'chat_screen.dart';
import '../../../../BLoCPattern/blocs/auth/auth_cubit.dart';
import '../../../../BLoCPattern/blocs/auth/auth_state.dart';

/// ✅ Check if user is authenticated before showing chat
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

/// Shows chat as a bottom sheet modal popup
Future<void> showChatBottomSheet(BuildContext context) {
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

  // ⭐ Lấy ChatCubit từ context (đã được provide ở bloc_providers.dart)
  final chatCubit = context.read<ChatCubit>();

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (BuildContext dialogContext) {
      return SizedBox(
        height: MediaQuery.of(dialogContext).size.height * 0.85,
        // ⭐ Dùng BlocProvider.value để tái sử dụng ChatCubit global
        child: BlocProvider.value(
          value: chatCubit,
          child: ChatScreen(conversationId: null, userId: userId),
        ),
      );
    },
  );
}

/// Alternative: Shows chat as a full-screen dialog
Future<void> showChatDialog(BuildContext context) {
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

  // ⭐ Lấy ChatCubit từ context (đã được provide ở bloc_providers.dart)
  final chatCubit = context.read<ChatCubit>();

  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return Dialog.fullscreen(
        // ⭐ Dùng BlocProvider.value để tái sử dụng ChatCubit global
        child: BlocProvider.value(
          value: chatCubit,
          child: ChatScreen(conversationId: null, userId: userId),
        ),
      );
    },
  );
}

/// Alternative: Shows chat as a slide-up modal
Future<void> showChatSlideUp(BuildContext context) {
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

  // ⭐ Lấy ChatCubit từ context (đã được provide ở bloc_providers.dart)
  final chatCubit = context.read<ChatCubit>();

  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.3),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      // ⭐ Dùng BlocProvider.value để tái sử dụng ChatCubit global
      return BlocProvider.value(
        value: chatCubit,
        child: ChatScreen(conversationId: null, userId: userId),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      );
    },
  );
}
