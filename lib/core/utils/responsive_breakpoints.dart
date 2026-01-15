// lib/core/utils/responsive_breakpoints.dart

import 'package:flutter/material.dart';

/// Responsive breakpoints for the app
/// Mobile: < 750px
/// Tablet: 750px - 949px
/// Desktop: >= 950px
class ResponsiveBreakpoints {
  ResponsiveBreakpoints._(); // Private constructor to prevent instantiation

  // Breakpoints
  static const double mobileMaxWidth = 750.0;
  static const double tabletMaxWidth = 950.0;

  /// Get screen width
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Get screen height
  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// Check if device is mobile (< 750px)
  static bool isMobile(BuildContext context) {
    return getScreenWidth(context) < mobileMaxWidth;
  }

  /// Check if device is tablet (750px - 949px)
  static bool isTablet(BuildContext context) {
    final width = getScreenWidth(context);
    return width >= mobileMaxWidth && width < tabletMaxWidth;
  }

  /// Check if device is desktop (>= 950px)
  static bool isDesktop(BuildContext context) {
    return getScreenWidth(context) >= tabletMaxWidth;
  }

  /// Check if device width is less than 750px
  static bool isMobileWidth(double width) {
    return width < mobileMaxWidth;
  }

  /// Check if device width is between 750px and 949px
  static bool isTabletWidth(double width) {
    return width >= mobileMaxWidth && width < tabletMaxWidth;
  }

  /// Check if device width is >= 950px
  static bool isDesktopWidth(double width) {
    return width >= tabletMaxWidth;
  }

  /// Get responsive value based on screen width
  static T getResponsiveValue<T>({
    required BuildContext context,
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    final width = getScreenWidth(context);
    if (width < mobileMaxWidth) {
      return mobile;
    } else if (width < tabletMaxWidth) {
      return tablet;
    } else {
      return desktop;
    }
  }

  /// Get responsive padding
  static EdgeInsets getResponsivePadding(BuildContext context) {
    final width = getScreenWidth(context);
    if (width < mobileMaxWidth) {
      return const EdgeInsets.symmetric(horizontal: 16.0);
    } else if (width < tabletMaxWidth) {
      return const EdgeInsets.symmetric(horizontal: 24.0);
    } else {
      return const EdgeInsets.symmetric(horizontal: 20.0);
    }
  }

  /// Get responsive horizontal padding
  static double getResponsiveHorizontalPadding(BuildContext context) {
    final width = getScreenWidth(context);
    if (width < mobileMaxWidth) {
      return 16.0;
    } else if (width < tabletMaxWidth) {
      return 24.0;
    } else {
      return 20.0;
    }
  }

  /// Get device type name
  static String getDeviceTypeName(BuildContext context) {
    if (isMobile(context)) {
      return 'Mobile';
    } else if (isTablet(context)) {
      return 'Tablet';
    } else {
      return 'Desktop';
    }
  }

  /// Print responsive info (for debugging)
  static void printResponsiveInfo(BuildContext context) {
    final width = getScreenWidth(context);
    final height = getScreenHeight(context);
    final deviceType = getDeviceTypeName(context);

    debugPrint('===== Responsive Info =====');
    debugPrint('Width: ${width.toStringAsFixed(2)}px');
    debugPrint('Height: ${height.toStringAsFixed(2)}px');
    debugPrint('Device Type: $deviceType');
    debugPrint('============================');
  }
}

/// Extension on BuildContext for easier access
extension ResponsiveBreakpointsExtension on BuildContext {
  /// Check if mobile
  bool get isMobile => ResponsiveBreakpoints.isMobile(this);

  /// Check if tablet
  bool get isTablet => ResponsiveBreakpoints.isTablet(this);

  /// Check if desktop
  bool get isDesktop => ResponsiveBreakpoints.isDesktop(this);

  /// Get screen width
  double get screenWidth => ResponsiveBreakpoints.getScreenWidth(this);

  /// Get screen height
  double get screenHeight => ResponsiveBreakpoints.getScreenHeight(this);

  /// Get device type name
  String get deviceTypeName => ResponsiveBreakpoints.getDeviceTypeName(this);

  /// Get responsive horizontal padding
  double get responsiveHorizontalPadding =>
      ResponsiveBreakpoints.getResponsiveHorizontalPadding(this);
}
