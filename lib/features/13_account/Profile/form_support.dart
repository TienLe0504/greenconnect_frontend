// lib/features/13_account/Profile/form_support.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/11_footer/Footer.dart';
import 'package:green_connect/features/7_support_chat/widgets/chat_popup_widget.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';

class FormSupport extends StatefulWidget {
  final VoidCallback? onOpenChat;

  const FormSupport({Key? key, this.onOpenChat}) : super(key: key);

  @override
  State<FormSupport> createState() => _FormSupportState();
}

class _FormSupportState extends State<FormSupport> {
  final ScrollController _scrollController = ScrollController();
  late int _lastResetTime = 0;

  @override
  void initState() {
    super.initState();
    // Listen signal reset scroll
    scrollSignal.addListener(_onScrollResetSignal);
  }

  void _onScrollResetSignal() {
    // Reset scroll khi signal phát
    if (scrollSignal.lastResetTime != _lastResetTime) {
      _lastResetTime = scrollSignal.lastResetTime;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    scrollSignal.removeListener(_onScrollResetSignal);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      // SỬA ĐỔI: Bọc bằng LayoutBuilder để thêm padding desktop
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 1160;

          // Đây là nội dung chính (trước đây là child của SingleChildScrollView)
          final mainContent = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SỬA ĐỔI: Thêm SizedBox 16px
              const SizedBox(height: 16),
              // Breadcrumb header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  //ertical: 12.0,
                ),
                decoration: BoxDecoration(color: Colors.white),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {},
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: const Text(
                              'Trung tâm giúp đỡ',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: Color.fromARGB(255, 0, 0, 0),
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),

                    // 2 mục nằm ngang
                    SizedBox(
                      height: 120,
                      child: Row(
                        children: [
                          // Gửi yêu cầu hỗ trợ
                          Expanded(
                            child: _buildSupportOption(
                              context: context,
                              icon: Icons.mail_outline,
                              title: 'Gửi yêu cầu hỗ trợ',
                              onTap: () {
                                // ✅ Use GoRouter with correct route: /profile/support
                                context.go('/profile/support/form_request');
                              },
                            ),
                          ),

                          const SizedBox(width: 16),

                          // Hỗ trợ trực tuyến
                          Expanded(
                            child: _buildSupportOption(
                              context: context,
                              icon: Icons.headset_mic_outlined,
                              title: 'Hỗ trợ trực tuyến',
                              onTap:
                                  widget.onOpenChat ??
                                  () {
                                    // ✅ Show chat popup ở bottom-right
                                    try {
                                      showChatPopup(context);
                                    } catch (e) {
                                      print('Error showing chat popup: $e');
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Lỗi mở chat'),
                                        ),
                                      );
                                    }
                                  },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 240),
              const Footer(),
            ],
          );

          // SỬA ĐỔI: Áp dụng logic Row/SizedBox cho desktop
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: mainContent),
              if (isDesktop) const SizedBox(width: 60),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSupportOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300, width: 1),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF0000CD).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF0000CD), size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chúng tôi có thể\ngiúp gì cho bạn?',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      height: 1.4,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
