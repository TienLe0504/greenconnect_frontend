/// 🔧 App Constants
///
/// Các hằng số dùng chung trong toàn bộ ứng dụng

class AppConstants {
  // ============================================
  // 🏷️ APP INFO
  // ============================================
  static const String appName = 'Green Connect';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  // ============================================
  // 🔐 AUTHENTICATION
  // ============================================
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';

  // Token expiry
  static const Duration accessTokenExpiry = Duration(hours: 1);
  static const Duration refreshTokenExpiry = Duration(days: 30);

  // ============================================
  // 📦 PAGINATION
  // ============================================
  static const int defaultPageSize = 20;
  static const int defaultPage = 1;
  static const int maxPageSize = 100;

  // ============================================
  // ⏱️ TIMEOUTS
  // ============================================
  static const Duration apiConnectTimeout = Duration(seconds: 30);
  static const Duration apiReceiveTimeout = Duration(seconds: 30);
  static const Duration apiSendTimeout = Duration(seconds: 30);

  // ============================================
  // 📁 STORAGE KEYS
  // ============================================
  static const String keyLanguage = 'app_language';
  static const String keyTheme = 'app_theme';
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyCacheVersion = 'cache_version';

  // ============================================
  // 🖼️ IMAGE & MEDIA
  // ============================================
  static const int maxImageFileSize = 5 * 1024 * 1024; // 5MB
  static const int maxVideoFileSize = 50 * 1024 * 1024; // 50MB
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
  ];
  static const List<String> allowedVideoExtensions = ['mp4', 'mov', 'avi'];

  // Image quality
  static const int imageQuality = 85;
  static const int thumbnailSize = 200;

  // ============================================
  // 💰 CURRENCY & FORMAT
  // ============================================
  static const String currencySymbol = '₫';
  static const String currencyCode = 'VND';
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';

  // ============================================
  // 🛒 CART & ORDER
  // ============================================
  static const int maxCartItemQuantity = 99;
  static const int minOrderAmount = 50000; // 50,000 VND
  static const double defaultShippingFee = 30000; // 30,000 VND
  static const double freeShippingThreshold = 500000; // 500,000 VND

  // ============================================
  // ⭐ RATING & REVIEW
  // ============================================
  static const int minRating = 1;
  static const int maxRating = 5;
  static const int minReviewLength = 10;
  static const int maxReviewLength = 500;
  static const int maxReviewImages = 5;

  // ============================================
  // 📱 CONTACT & SUPPORT
  // ============================================
  static const String supportEmail = 'support@greenconnect.com';
  static const String supportPhone = '1900 1234';
  static const String facebookUrl = 'https://facebook.com/greenconnect';
  static const String instagramUrl = 'https://instagram.com/greenconnect';

  // ============================================
  // 🔔 NOTIFICATIONS
  // ============================================
  static const int notificationBadgeMax = 99;
  static const Duration notificationFetchInterval = Duration(minutes: 5);

  // ============================================
  // 🗺️ MAP & LOCATION
  // ============================================
  static const double defaultLatitude = 10.762622; // TP.HCM
  static const double defaultLongitude = 106.660172;
  static const double defaultZoom = 15.0;
  static const double maxDeliveryRadius = 20.0; // 20km

  // ============================================
  // 🎨 UI CONSTANTS
  // ============================================
  static const double defaultBorderRadius = 12.0;
  static const double defaultPadding = 16.0;
  static const double defaultElevation = 2.0;

  // Animation durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // ============================================
  // 🔢 REGEX PATTERNS
  // ============================================
  static const String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const String phonePattern = r'^[0-9]{10,11}$';
  static const String passwordPattern =
      r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$';

  // ============================================
  // 🌐 ERROR MESSAGES
  // ============================================
  static const String errorNetworkConnection = 'Không có kết nối mạng';
  static const String errorServerError = 'Lỗi máy chủ, vui lòng thử lại';
  static const String errorTimeout = 'Kết nối quá thời gian chờ';
  static const String errorUnknown = 'Đã có lỗi xảy ra';
  static const String errorInvalidData = 'Dữ liệu không hợp lệ';

  // ============================================
  // 🎯 FEATURE FLAGS (Default values)
  // ============================================
  static const bool enableGoogleSignIn = true;
  static const bool enableFacebookSignIn = false;
  static const bool enableAppleSignIn = false;
  static const bool enableBiometric = true;
  static const bool enableDarkMode = true;
  static const bool enableMultiLanguage = true;
}
