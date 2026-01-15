import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'support_request_list_screen_mobile.dart';
import '../../../../BLoCPattern/blocs/auth/auth_cubit.dart';
import '../../../../BLoCPattern/blocs/auth/auth_state.dart';
import '../../../../BLoCPattern/blocs/chat/chat_cubit.dart';
import '../../../7_support_chat/screens/chat/chat_screen.dart';

class SupportMobile extends StatelessWidget {
  const SupportMobile({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const _SupportMobileView();
  }
}

class _SupportMobileView extends StatefulWidget {
  const _SupportMobileView({Key? key}) : super(key: key);

  @override
  State<_SupportMobileView> createState() => _SupportMobileViewState();
}

class _SupportMobileViewState extends State<_SupportMobileView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// ✅ Mở chat support - navigate đến ChatScreen với fullscreen
  void _openChatSupport(BuildContext context) {
    // ✅ Check authentication first
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      _showLoginRequiredDialog(context);
      return;
    }

    final user = authState.user;
    final userId = user.id;

    // ⭐ Lấy ChatCubit từ context (đã được provide ở bloc_providers.dart)
    final chatCubit = context.read<ChatCubit>();

    // ✅ Navigate đến ChatScreen (fullscreen trên mobile)
    // ⭐ Dùng BlocProvider.value để tái sử dụng Cubit từ global
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: chatCubit,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xFF0D23A2),
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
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
                      color: Colors.white,
                    ),
                  ),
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
            body: ChatScreen(conversationId: null, userId: userId),
          ),
        ),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: const Text(
                'Trung tâm giúp đỡ',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Montserrat',
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Support Options - Stacked for mobile
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  // Option 1: Gửi yêu cầu hỗ trợ
                  _buildSupportOption(
                    context: context,
                    icon: Icons.mail_outline,
                    title: 'Gửi yêu cầu hỗ trợ',
                    description: 'Gửi yêu cầu hỗ trợ của bạn đến đội ngũ',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const SupportRequestListScreenMobile(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Option 2: Hỗ trợ trực tuyến
                  _buildSupportOption(
                    context: context,
                    icon: Icons.headset_mic_outlined,
                    title: 'Hỗ trợ trực tuyến',
                    description: 'Chat với đội hỗ trợ của chúng tôi',
                    onTap: () => _openChatSupport(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF1951D2)),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Trung tâm giúp đỡ',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1951D2),
          fontFamily: 'Montserrat',
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildSupportOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300, width: 1),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon container
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF1951D2).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF1951D2), size: 24),
            ),
            const SizedBox(width: 16),

            // Title and description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontFamily: 'Montserrat',
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            // Arrow icon
            Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 24),
          ],
        ),
      ),
    );
  }
}
