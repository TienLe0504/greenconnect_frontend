import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Một layout Scaffold "câm" (dumb) được tối ưu hóa cho
/// Mobile Platform (iOS/Android).
///
/// Nó không chứa logic, chỉ nhận các thành phần đã được
/// quyết định từ widget cha.
///
/// Bao gồm 3 khe cắm (slots):
/// 1. `appBar`: Dành cho header (ví dụ: HeaderMobilePlatform).
/// 2. `body`: Dành cho nội dung trang (widget.child).
/// 3. `bottomNavigationBar`: Dành cho thanh điều hướng dưới cùng.
class MobileScaffold extends StatelessWidget {
  /// Header (AppBar) của trang.
  final PreferredSizeWidget? appBar;

  /// Nội dung chính của trang.
  final Widget body;

  /// Thanh điều hướng dưới cùng (BottomNavBar).
  final Widget? bottomNavigationBar;

  const MobileScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    // Áp dụng style cho status bar và navigation bar của điện thoại
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // Trong suốt
        statusBarIconBrightness: Brightness.dark, // Icon (pin, sóng) màu đen
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor:
            Colors.white, // Thanh nav (nút home) màu trắng
        systemNavigationBarIconBrightness:
            Brightness.dark, // Icon (nút home) màu đen
      ),
      child: Scaffold(
        backgroundColor: Colors.white,

        // 1. Hiển thị AppBar được truyền vào
        appBar: appBar,

        // 2. Hiển thị Body được truyền vào
        body: body,

        // 3. Hiển thị BottomNav được truyền vào
        bottomNavigationBar: bottomNavigationBar,

        // Các thuộc tính quan trọng cho mobile platform
        // Cho phép body tràn lên sau AppBar
        extendBodyBehindAppBar: true,
        // Cho phép body tràn xuống sau BottomNavBar
        extendBody: true,
      ),
    );
  }
}
