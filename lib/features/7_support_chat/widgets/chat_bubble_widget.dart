import 'package:flutter/material.dart';
import 'chat_popup_widget.dart'; // Đảm bảo bạn đã import file này
import '../../../BLoCPattern/blocs/auth/auth_cubit.dart';
import '../../../BLoCPattern/blocs/auth/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../0_auth/screens/layout/popup_auth.dart';
import '../../22_chat_with_ai/popup_chat_ai.dart'; // ✅ Import AI chat popup

/// 🔵 Chat Bubble - Hiển thị ở bottom-right
class ChatBubbleWidget extends StatefulWidget {
  const ChatBubbleWidget({Key? key}) : super(key: key);

  @override
  State<ChatBubbleWidget> createState() => _ChatBubbleWidgetState();
}

class _ChatBubbleWidgetState extends State<ChatBubbleWidget> {
  bool _isHidden = false;

  /// ✅ Helper: Kiểm tra user đã đăng nhập chưa
  bool _isUserAuthenticated() {
    final authState = context.read<AuthCubit>().state;
    return authState is AuthAuthenticated;
  }

  /// ✅ Helper: Hiện popup đăng nhập
  Future<void> _showLoginRequiredDialog() async {
    await showDialog(context: context, builder: (context) => const PopupAuth());
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Ẩn bubble nếu _isHidden = true
    if (_isHidden) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 32,
      right: 32,
      child: FloatingActionButton(
        onPressed: () {
          // ✅ Ẩn bubble ngay khi click
          setState(() => _isHidden = true);
          // Hiện menu và xử lý việc hiện lại bubble sau khi menu/popup đóng
          _showChatMenu(context);
        },
        backgroundColor: const Color.fromARGB(255, 13, 35, 162),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        elevation: 8,
        child: const Icon(
          Icons.chat_bubble_outline,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  /// 📋 Hiện menu 2 tab và xử lý logic hiện/ẩn bubble
  void _showChatMenu(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.transparent, // ✅ Không làm mờ nền
      builder: (BuildContext dialogContext) {
        // Sử dụng dialogContext để tránh nhầm lẫn
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              Positioned(
                bottom: 80, // ✅ Hiện ngay phía trên vị trí bubble cũ
                right: 16,
                child: Container(
                  width: 280,
                  decoration: BoxDecoration(
                    color: Colors.white,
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 🔵 Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(
                          color: Color.fromARGB(255, 13, 35, 162),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Trợ giúp',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18,
                              ),
                              onPressed: () => Navigator.pop(dialogContext),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),

                      // 📑 Tab Options
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                        child: Row(
                          children: [
                            // Tab 1: Chat AI
                            _buildMenuOption(
                              context: dialogContext,
                              icon: Icons.smart_toy,
                              label: 'Chat AI',
                              onTap: () async {
                                // 1. Đóng menu nhỏ
                                Navigator.pop(dialogContext);

                                // 2. ✅ Kiểm tra authentication
                                if (!_isUserAuthenticated()) {
                                  // Hiện popup login và đợi kết quả
                                  await _showLoginRequiredDialog();

                                  // Sau khi login popup đóng, kiểm tra lại auth
                                  if (mounted && _isUserAuthenticated()) {
                                    // Nếu đã đăng nhập, mở AI chat
                                    await showAiChatPopup(context);
                                  }

                                  // Hiện lại bubble
                                  if (mounted) {
                                    setState(() => _isHidden = false);
                                  }
                                  return;
                                }

                                // 3. Nếu đã đăng nhập từ đầu, mở AI chat popup ngay
                                await showAiChatPopup(context);

                                // 4. SAU KHI popup đóng, hiện lại bubble
                                if (mounted) {
                                  setState(() => _isHidden = false);
                                }
                              },
                            ),
                            const SizedBox(width: 8),
                            // Tab 2: Hỗ trợ
                            _buildMenuOption(
                              context: dialogContext,
                              icon: Icons.headset_mic,
                              label: 'Hỗ trợ',
                              onTap: () async {
                                // 1. Đóng menu nhỏ
                                Navigator.pop(dialogContext);

                                // 2. ✅ Kiểm tra authentication
                                if (!_isUserAuthenticated()) {
                                  // Hiện popup login và đợi kết quả
                                  await _showLoginRequiredDialog();

                                  // Sau khi login popup đóng, kiểm tra lại auth
                                  if (mounted && _isUserAuthenticated()) {
                                    // Nếu đã đăng nhập, mở chat
                                    await showChatPopup(context);
                                  }

                                  // Hiện lại bubble
                                  if (mounted) {
                                    setState(() => _isHidden = false);
                                  }
                                  return;
                                }

                                // 3. Nếu đã đăng nhập từ đầu, mở popup chat ngay
                                await showChatPopup(context);

                                // 4. SAU KHI popup đóng, hiện lại bubble
                                if (mounted) {
                                  setState(() => _isHidden = false);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ).then((_) {
      // ✨ THEN BLOCK: Sẽ chạy khi dialog đóng (bằng nút close hoặc bấm ra ngoài)
      // Điều này đảm bảo bubble luôn hiện lại nếu popup chat lớn không được mở.
      if (mounted) {
        setState(() {
          _isHidden = false;
        });
      }
    });
  }

  /// Widget con để xây dựng các tùy chọn trong menu
  Widget _buildMenuOption({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
            border: Border.all(color: Colors.grey[300]!, width: 1),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 20,
                color: const Color.fromARGB(255, 13, 35, 162),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color.fromARGB(255, 13, 35, 162),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
