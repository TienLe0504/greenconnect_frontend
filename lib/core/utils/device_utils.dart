// lib/core/utils/device_utils.dart

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Device type enum - based on screen size
enum DeviceType {
  mobile, // < 600px
  tablet, // 600px - 1099px
  desktop, // >= 1100px
}

/// Platform type enum - based on actual platform
enum PlatformType { android, iOS, web, windows, macOS, linux, fuchsia, unknown }

/// Utility class for device detection and responsive helpers
class DeviceUtils {
  DeviceUtils._(); // Private constructor to prevent instantiation

  // Breakpoints (same as used in the app)
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 1100.0;

  /// Get current device type based on screen width
  static DeviceType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return getDeviceTypeFromWidth(width);
  }

  /// Get device type from width value
  static DeviceType getDeviceTypeFromWidth(double width) {
    if (width < mobileBreakpoint) {
      return DeviceType.mobile;
    } else if (width < tabletBreakpoint) {
      return DeviceType.tablet;
    } else {
      return DeviceType.desktop;
    }
  }

  /// Check if current device is mobile
  static bool isMobile(BuildContext context) {
    return getDeviceType(context) == DeviceType.mobile;
  }

  /// Check if current device is tablet
  static bool isTablet(BuildContext context) {
    return getDeviceType(context) == DeviceType.tablet;
  }

  /// Check if current device is desktop
  static bool isDesktop(BuildContext context) {
    return getDeviceType(context) == DeviceType.desktop;
  }

  /// Check if screen width is less than mobile breakpoint
  static bool isMobileWidth(double width) {
    return width < mobileBreakpoint;
  }

  /// Check if screen width is in tablet range
  static bool isTabletWidth(double width) {
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  /// Check if screen width is desktop size
  static bool isDesktopWidth(double width) {
    return width >= tabletBreakpoint;
  }

  /// Get screen width
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Get screen height
  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// Get device type name as string
  static String getDeviceTypeName(BuildContext context) {
    switch (getDeviceType(context)) {
      case DeviceType.mobile:
        return 'Mobile';
      case DeviceType.tablet:
        return 'Tablet';
      case DeviceType.desktop:
        return 'Desktop';
    }
  }

  /// Get responsive value based on device type
  /// Usage: DeviceUtils.getResponsiveValue(context, mobile: 12, tablet: 16, desktop: 24)
  static T getResponsiveValue<T>({
    required BuildContext context,
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    switch (getDeviceType(context)) {
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return tablet;
      case DeviceType.desktop:
        return desktop;
    }
  }

  /// Get responsive spacing based on device type
  static double getResponsiveSpacing(BuildContext context) {
    return getResponsiveValue(
      context: context,
      mobile: 12.0,
      tablet: 16.0,
      desktop: 24.0,
    );
  }

  /// Get responsive padding based on device type
  static EdgeInsets getResponsivePadding(BuildContext context) {
    final spacing = getResponsiveSpacing(context);
    return EdgeInsets.all(spacing);
  }

  /// Get responsive horizontal padding
  static EdgeInsets getResponsiveHorizontalPadding(BuildContext context) {
    final spacing = getResponsiveSpacing(context);
    return EdgeInsets.symmetric(horizontal: spacing);
  }

  /// Get responsive vertical padding
  static EdgeInsets getResponsiveVerticalPadding(BuildContext context) {
    final spacing = getResponsiveSpacing(context);
    return EdgeInsets.symmetric(vertical: spacing);
  }

  /// Check if device is in portrait orientation
  static bool isPortrait(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }

  /// Check if device is in landscape orientation
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Get device pixel ratio
  static double getDevicePixelRatio(BuildContext context) {
    return MediaQuery.of(context).devicePixelRatio;
  }

  /// Check if device is high resolution (retina)
  static bool isHighResolution(BuildContext context) {
    return getDevicePixelRatio(context) >= 2.0;
  }

  /// Get safe area padding (for notches, status bars, etc.)
  static EdgeInsets getSafeAreaPadding(BuildContext context) {
    return MediaQuery.of(context).padding;
  }

  /// Get text scale factor
  static double getTextScaleFactor(BuildContext context) {
    return MediaQuery.of(context).textScaleFactor;
  }

  /// Print device info (useful for debugging)
  static void printDeviceInfo(BuildContext context) {
    final width = getScreenWidth(context);
    final height = getScreenHeight(context);
    final deviceType = getDeviceTypeName(context);
    final orientation = isPortrait(context) ? 'Portrait' : 'Landscape';
    final pixelRatio = getDevicePixelRatio(context);

    debugPrint('===== Device Info =====');
    debugPrint('Type: $deviceType');
    debugPrint('Width: ${width.toStringAsFixed(2)}px');
    debugPrint('Height: ${height.toStringAsFixed(2)}px');
    debugPrint('Orientation: $orientation');
    debugPrint('Pixel Ratio: ${pixelRatio.toStringAsFixed(2)}');
    debugPrint('=======================');
  }

  // ==================== PLATFORM DETECTION ====================

  /// Get current platform type
  static PlatformType getPlatformType() {
    if (kIsWeb) {
      return PlatformType.web;
    }

    try {
      if (Platform.isAndroid) {
        return PlatformType.android;
      } else if (Platform.isIOS) {
        return PlatformType.iOS;
      } else if (Platform.isWindows) {
        return PlatformType.windows;
      } else if (Platform.isMacOS) {
        return PlatformType.macOS;
      } else if (Platform.isLinux) {
        return PlatformType.linux;
      } else if (Platform.isFuchsia) {
        return PlatformType.fuchsia;
      }
    } catch (e) {
      // Platform not supported or error occurred
      return PlatformType.unknown;
    }

    return PlatformType.unknown;
  }

  /// Get platform type name as string
  static String getPlatformTypeName() {
    switch (getPlatformType()) {
      case PlatformType.android:
        return 'Android';
      case PlatformType.iOS:
        return 'iOS';
      case PlatformType.web:
        return 'Web';
      case PlatformType.windows:
        return 'Windows';
      case PlatformType.macOS:
        return 'MacOS';
      case PlatformType.linux:
        return 'Linux';
      case PlatformType.fuchsia:
        return 'Fuchsia';
      case PlatformType.unknown:
        return 'Unknown';
    }
  }

  /// Check if running on Web
  static bool get isWeb => kIsWeb;

  /// Check if running on Android
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;

  /// Check if running on iOS
  static bool get isIOS => !kIsWeb && Platform.isIOS;

  /// Check if running on Windows
  static bool get isWindows => !kIsWeb && Platform.isWindows;

  /// Check if running on MacOS
  static bool get isMacOS => !kIsWeb && Platform.isMacOS;

  /// Check if running on Linux
  static bool get isLinux => !kIsWeb && Platform.isLinux;

  /// Check if running on Fuchsia
  static bool get isFuchsia => !kIsWeb && Platform.isFuchsia;

  /// Check if running on mobile platform (Android or iOS)
  static bool get isMobilePlatform => isAndroid || isIOS;

  /// Check if running on desktop platform (Windows, MacOS, or Linux)
  static bool get isDesktopPlatform => isWindows || isMacOS || isLinux;

  /// Print platform info (useful for debugging)
  static void printPlatformInfo() {
    final platformType = getPlatformTypeName();
    final isMobile = isMobilePlatform;
    final isDesktop = isDesktopPlatform;

    debugPrint('===== Platform Info =====');
    debugPrint('Platform: $platformType');
    debugPrint('Is Web: $isWeb');
    debugPrint('Is Mobile Platform: $isMobile');
    debugPrint('Is Desktop Platform: $isDesktop');
    debugPrint('=========================');
  }

  /// Print complete info (device + platform)
  static void printCompleteInfo(BuildContext context) {
    printDeviceInfo(context);
    printPlatformInfo();
  }
}

/// Extension on BuildContext for easier access to device utils
extension DeviceUtilsExtension on BuildContext {
  /// Get current device type
  DeviceType get deviceType => DeviceUtils.getDeviceType(this);

  /// Check if mobile
  bool get isMobile => DeviceUtils.isMobile(this);

  /// Check if tablet
  bool get isTablet => DeviceUtils.isTablet(this);

  /// Check if desktop
  bool get isDesktop => DeviceUtils.isDesktop(this);

  /// Get screen width
  double get screenWidth => DeviceUtils.getScreenWidth(this);

  /// Get screen height
  double get screenHeight => DeviceUtils.getScreenHeight(this);

  /// Get device type name
  String get deviceTypeName => DeviceUtils.getDeviceTypeName(this);

  /// Check if portrait
  bool get isPortrait => DeviceUtils.isPortrait(this);

  /// Check if landscape
  bool get isLandscape => DeviceUtils.isLandscape(this);

  /// Get responsive spacing
  double get responsiveSpacing => DeviceUtils.getResponsiveSpacing(this);

  /// Print device info
  void printDeviceInfo() => DeviceUtils.printDeviceInfo(this);

  // ==================== PLATFORM EXTENSIONS ====================

  /// Get current platform type
  PlatformType get platformType => DeviceUtils.getPlatformType();

  /// Get platform type name
  String get platformTypeName => DeviceUtils.getPlatformTypeName();

  /// Check if running on Web
  bool get isWeb => DeviceUtils.isWeb;

  /// Check if running on Android
  bool get isAndroid => DeviceUtils.isAndroid;

  /// Check if running on iOS
  bool get isIOS => DeviceUtils.isIOS;

  /// Check if running on Windows
  bool get isWindows => DeviceUtils.isWindows;

  /// Check if running on MacOS
  bool get isMacOS => DeviceUtils.isMacOS;

  /// Check if running on Linux
  bool get isLinux => DeviceUtils.isLinux;

  /// Check if running on mobile platform (Android or iOS)
  bool get isMobilePlatform => DeviceUtils.isMobilePlatform;

  /// Check if running on desktop platform (Windows, MacOS, or Linux)
  bool get isDesktopPlatform => DeviceUtils.isDesktopPlatform;

  /// Print platform info
  void printPlatformInfo() => DeviceUtils.printPlatformInfo();

  /// Print complete info (device + platform)
  void printCompleteInfo() => DeviceUtils.printCompleteInfo(this);
}
