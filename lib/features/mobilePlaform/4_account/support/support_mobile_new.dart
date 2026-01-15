import 'package:flutter/material.dart';
import 'chat_online_mobile.dart';
import 'support_request_list_screen_mobile.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                    description: 'Xem danh sách yêu cầu hỗ trợ của bạn',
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
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChatOnlineMobile(),
                        ),
                      );
                    },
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
