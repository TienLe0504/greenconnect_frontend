import 'package:flutter/material.dart';

/// ✅ Utility class cho responsive design
/// Giúp quản lý breakpoints và responsive values dễ dàng
class ResponsiveUtils {
  // ✅ Breakpoints
  static const double mobileMaxWidth = 480;
  static const double tabletMinWidth = 481;
  static const double tabletMaxWidth = 768;
  static const double desktopMinWidth = 769;

  /// ✅ Kiểm tra loại thiết bị dựa trên width
  static DeviceType getDeviceType(double width) {
    if (width <= mobileMaxWidth) {
      return DeviceType.mobile;
    } else if (width <= tabletMaxWidth) {
      return DeviceType.tablet;
    } else {
      return DeviceType.desktop;
    }
  }

  /// ✅ Helper để kiểm tra nhanh
  static bool isMobile(double width) => width <= mobileMaxWidth;
  static bool isTablet(double width) =>
      width > mobileMaxWidth && width <= tabletMaxWidth;
  static bool isDesktop(double width) => width > tabletMaxWidth;

  /// ✅ Responsive padding (dựa trên width)
  static EdgeInsets getHorizontalPadding(double width) {
    if (isMobile(width)) {
      return const EdgeInsets.symmetric(horizontal: 12);
    } else if (isTablet(width)) {
      return const EdgeInsets.symmetric(horizontal: 20);
    } else {
      return const EdgeInsets.symmetric(horizontal: 30);
    }
  }

  /// ✅ Responsive font size
  static double getTitleFontSize(double width) {
    if (isMobile(width)) return 18;
    if (isTablet(width)) return 20;
    return 24;
  }

  static double getSubtitleFontSize(double width) {
    if (isMobile(width)) return 12;
    if (isTablet(width)) return 13;
    return 14;
  }

  static double getBodyFontSize(double width) {
    if (isMobile(width)) return 12;
    if (isTablet(width)) return 13;
    return 14;
  }

  /// ✅ Responsive spacing
  static double getSpacing(double width, {required SpacingSize size}) {
    switch (size) {
      case SpacingSize.small:
        return isMobile(width)
            ? 8
            : isTablet(width)
            ? 10
            : 12;
      case SpacingSize.medium:
        return isMobile(width)
            ? 12
            : isTablet(width)
            ? 16
            : 20;
      case SpacingSize.large:
        return isMobile(width)
            ? 16
            : isTablet(width)
            ? 24
            : 32;
      case SpacingSize.extraLarge:
        return isMobile(width)
            ? 20
            : isTablet(width)
            ? 28
            : 40;
    }
  }

  /// ✅ Responsive button height
  static double getButtonHeight(double width) {
    if (isMobile(width)) return 36;
    if (isTablet(width)) return 38;
    return 40;
  }

  /// ✅ Container width cho left/right sections (desktop layout)
  static double getLeftSectionWidth(double maxWidth) {
    return maxWidth * 0.65;
  }

  static double getRightSectionWidth(double maxWidth) {
    return maxWidth * 0.35;
  }

  /// ✅ Max width cho content container
  static double getMaxContentWidth(double screenWidth) {
    if (isDesktop(screenWidth)) {
      return 1200;
    }
    return screenWidth;
  }
}

enum DeviceType { mobile, tablet, desktop }

enum SpacingSize { small, medium, large, extraLarge }
