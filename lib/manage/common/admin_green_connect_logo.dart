// lib/manage/common/admin_green_connect_logo.dart
import 'package:flutter/material.dart';

/// Admin Green Connect Logo - Phiên bản dành cho Admin Sidebar
///
/// Khác biệt với GreenConnectLogo:
/// - ❌ KHÔNG có click navigation (admin không nên về trang customer)
/// - ❌ KHÔNG có cursor pointer
/// - ✅ GIỮ NGUYÊN animation và design
/// - ✅ Tách biệt để tránh conflict với customer navbar
class AdminGreenConnectLogo extends StatefulWidget {
  final bool showLogo; // Biến để ẩn/hiện logo

  const AdminGreenConnectLogo({super.key, this.showLogo = true});

  @override
  State<AdminGreenConnectLogo> createState() => _AdminGreenConnectLogoState();
}

class _AdminGreenConnectLogoState extends State<AdminGreenConnectLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: -0.2,
      end: 0.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Nếu showLogo = false, trả về SizedBox trống
    if (!widget.showLogo) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ❌ KHÔNG wrap MouseRegion với click cursor
        // ❌ KHÔNG có GestureDetector - admin không được navigate
        // ✅ CHỈ hiển thị logo với animation
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 96, 136, 206),
                Color.fromARGB(255, 39, 29, 146),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(255, 48, 203, 220).withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          // AnimatedBuilder chỉ bọc icon để tạo hiệu ứng
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _animation.value,
                child: child, // 'child' ở đây chính là Icon bên dưới
              );
            },
            // Icon được truyền vào làm child để không bị build lại liên tục
            child: const Icon(
              Icons.eco,
              color: Color.fromARGB(255, 72, 255, 0),
              size: 28,
            ),
          ),
        ),
        const SizedBox(width: 10),
        // 2. Text column
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'GREEN',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: Color.fromARGB(255, 39, 29, 146),
                height: 1.0,
                letterSpacing: 0.8,
                fontFamily: 'Montserrat',
              ),
            ),
            Text(
              'Connect',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: const Color.fromARGB(255, 47, 207, 15),
                height: 1.1,
                letterSpacing: 0.05,
                fontFamily: 'Montserrat',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
