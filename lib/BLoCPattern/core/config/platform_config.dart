import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

/// 📱 Platform Configuration
///
/// Cấu hình dựa trên platform (Web, Android, iOS)

class PlatformConfig {
  /// Detect current platform
  static PlatformType get currentPlatform {
    if (kIsWeb) return PlatformType.web;
    if (Platform.isAndroid) return PlatformType.android;
    if (Platform.isIOS) return PlatformType.ios;
    return PlatformType.unknown;
  }

  /// Check if running on web
  static bool get isWeb => kIsWeb;

  /// Check if running on mobile
  static bool get isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Check if running on Android
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;

  /// Check if running on iOS
  static bool get isIOS => !kIsWeb && Platform.isIOS;

  /// Get platform name
  static String get platformName {
    if (kIsWeb) return 'Web';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    return 'Unknown';
  }

  /// Get device info for API headers
  static String get deviceInfo {
    if (kIsWeb) return 'Web Browser';
    if (Platform.isAndroid) return 'Android ${Platform.operatingSystemVersion}';
    if (Platform.isIOS) return 'iOS ${Platform.operatingSystemVersion}';
    return 'Unknown Device';
  }
}

enum PlatformType { web, android, ios, unknown }
