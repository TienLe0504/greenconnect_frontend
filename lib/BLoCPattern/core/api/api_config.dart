import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

/// 🌐 API Configuration cho toàn bộ ứng dụng
/// Hỗ trợ cấu hình riêng cho Web và Mobile (Android/iOS)
class ApiConfig {
  // 🌐 Base URLs - Cấu hình theo môi trường

  // 🔥 Production Server
  // static const String _baseUrlWeb = 'https://greenconnect.click';
  // static const String _baseUrlMobileAndroid = 'https://greenconnect.click';
  // static const String _baseUrlMobileIOS = 'https://greenconnect.click';
  // static const String _baseUrlMobileDevice = 'https://greenconnect.click';

  // 💡 Local Development URLs (comment out khi deploy production)
  static const String _baseUrlWeb = 'http://localhost:8080';
  static const String _baseUrlMobileAndroid = 'http://10.0.2.2:8080';
  static const String _baseUrlMobileIOS = 'http://127.0.0.1:8080';
  static const String _baseUrlMobileDevice = 'http://10.0.2.2:8080';

  // 🔥 QUAN TRỌNG: Để Android Emulator kết nối được localhost của máy tính:
  // 1. Server backend PHẢI chạy với: server.address=0.0.0.0 (không chỉ localhost)
  // 2. Tắt Firewall Windows hoặc cho phép port 8080
  // 3. Thử cả 2 options: 10.0.2.2:8080 hoặc IP thật của máy tính (ipconfig)

  // 📱 Cloudinary Configuration
  static const String cloudinaryCloudName = 'di8z6qzbe';
  static const String cloudinaryUploadPreset = 'gconnect';
  static const String cloudinaryApiKey = '57734717484398';
  static const String cloudinaryApiSecret = 'BfMd4Wb9XvsHvH0iMOkRPzQt568';

  // ⏱️ Timeout Configuration
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // 🔄 Retry Configuration
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // 📦 API Version
  static const String apiVersion = 'v1';

  /// Get base URL dựa trên platform (Web hoặc Mobile)
  static String get baseUrl {
    if (kIsWeb) {
      return _baseUrlWeb;
    } else {
      // Mobile platform detection
      try {
        if (Platform.isAndroid) {
          return _baseUrlMobileAndroid;
        } else if (Platform.isIOS) {
          return _baseUrlMobileIOS;
        }
      } catch (e) {
        // Fallback nếu không detect được platform
        return _baseUrlMobileDevice;
      }
      return _baseUrlMobileDevice;
    }
  }

  /// Get Cloudinary upload URL
  static String get cloudinaryUploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudinaryCloudName/image/upload';

  /// Get Cloudinary video upload URL
  static String get cloudinaryVideoUploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudinaryCloudName/video/upload';

  /// Check if running on Web platform
  static bool get isWeb => kIsWeb;

  /// Check if running on Mobile platform
  static bool get isMobile => !kIsWeb;
}
