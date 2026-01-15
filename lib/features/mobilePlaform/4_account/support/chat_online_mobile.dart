import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/chat/chat_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/7_support_chat/screens/chat/chat_screen.dart';

class ChatOnlineMobile extends StatelessWidget {
  const ChatOnlineMobile({Key? key}) : super(key: key);

  /// ✅ Get current user ID from AuthCubit
  String? _getCurrentUserId(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      return authState.user.id;
    }
    return null;
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(
        0xFF0D23A2,
      ), // ✅ Màu xanh dương đậm giống support_mobile.dart
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white), // ✅ Icon trắng
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chat với hỗ trợ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white, // ✅ Chữ trắng
            ),
          ),
          // Text(
          //   'Đang hoạt động', // ✅ Thêm dòng online
          //   style: TextStyle(
          //     fontSize: 12,
          //     color: Colors.green[300],
          //     fontWeight: FontWeight.w500,
          //   ),
          // ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Lấy userId từ AuthCubit
    final userId = _getCurrentUserId(context);

    // ✅ Nếu chưa đăng nhập, hiển thị thông báo
    if (userId == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(context),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 64, color: Colors.orange[700]),
              const SizedBox(height: 16),
              const Text(
                'Vui lòng đăng nhập',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'để sử dụng tính năng chat hỗ trợ',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    // ⭐ Lấy ChatCubit từ context (đã được provide ở bloc_providers.dart)
    // Dùng BlocProvider.value để tái sử dụng ChatCubit global
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: BlocProvider.value(
        value: context.read<ChatCubit>(),
        child: ChatScreen(
          conversationId: null, // ✅ null = cuộc trò chuyện mới
          userId: userId, // ✅ Truyền userId
        ),
      ),
    );
  }
}
