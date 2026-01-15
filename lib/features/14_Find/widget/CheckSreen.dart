// lib/features/14_Find/widget/CheckSreen.dart

import 'package:flutter/material.dart';

/// Custom screen size checker for Find feature
/// Dùng breakpoint riêng cho sidebar filter, khác với DeviceUtils toàn cục
class FindScreenUtils {
  FindScreenUtils._(); // Private constructor

  // ✅ Breakpoint riêng cho Find screen
  // Sidebar hiển thị khi width >= 1420px
  static const double sidebarBreakpoint = 1335.0;
  static const double mobileBreakpoint = 600.0;

  /// Kiểm tra có nên hiển thị sidebar cố định không
  /// Sidebar hiển thị khi width >= 1420px
  static bool shouldShowSidebar(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= sidebarBreakpoint;
  }

  /// Kiểm tra có phải là mobile không (< 600px)
  static bool isMobile(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width < mobileBreakpoint;
  }

  /// Kiểm tra có phải là tablet không (600px - 1420px)
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileBreakpoint && width < sidebarBreakpoint;
  }

  /// Kiểm tra có phải là desktop không (>= 1420px)
  static bool isDesktop(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= sidebarBreakpoint;
  }

  /// Lấy chiều rộng màn hình
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Lấy chiều cao màn hình
  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// In thông tin màn hình (debug)
  static void printScreenInfo(BuildContext context) {
    final width = getScreenWidth(context);
    final height = getScreenHeight(context);
    final showSidebar = shouldShowSidebar(context);
    final isMobileDevice = isMobile(context);
    final isTabletDevice = isTablet(context);
    final isDesktopDevice = isDesktop(context);

    debugPrint('===== Find Screen Info =====');
    debugPrint('Width: ${width.toStringAsFixed(2)}px');
    debugPrint('Height: ${height.toStringAsFixed(2)}px');
    debugPrint('Show Sidebar: $showSidebar');
    debugPrint('Is Mobile: $isMobileDevice');
    debugPrint('Is Tablet: $isTabletDevice');
    debugPrint('Is Desktop: $isDesktopDevice');
    debugPrint('============================');
  }
}
