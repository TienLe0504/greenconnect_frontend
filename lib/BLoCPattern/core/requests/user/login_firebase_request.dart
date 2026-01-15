/// Request DTO cho đăng nhập Firebase/Google cho Admin
/// Endpoint: POST /admin/google-login
class LoginFirebaseRequest {
  /// Email từ Firebase
  final String email;

  /// Firebase User ID hoặc Google User ID
  final String providerId;

  /// Tên người dùng từ Firebase (optional)
  final String? fullName;

  /// Avatar URL từ Firebase (optional)
  final String? photoURL;

  /// Device info (optional)
  final String? deviceInfo;

  /// FCM Token (optional)
  final String? fcmToken;

  /// Device type (optional) - ANDROID, IOS, WEB
  final String? deviceType;

  LoginFirebaseRequest({
    required this.email,
    required this.providerId,
    this.fullName,
    this.photoURL,
    this.deviceInfo,
    this.fcmToken,
    this.deviceType,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'providerId': providerId,
      if (fullName != null) 'fullName': fullName,
      if (photoURL != null) 'photoURL': photoURL,
      if (deviceInfo != null) 'deviceInfo': deviceInfo,
      if (fcmToken != null) 'fcmToken': fcmToken,
      if (deviceType != null) 'deviceType': deviceType,
    };
  }

  factory LoginFirebaseRequest.fromJson(Map<String, dynamic> json) {
    return LoginFirebaseRequest(
      email: json['email'] as String,
      providerId: json['providerId'] as String,
      fullName: json['fullName'] as String?,
      photoURL: json['photoURL'] as String?,
      deviceInfo: json['deviceInfo'] as String?,
      fcmToken: json['fcmToken'] as String?,
      deviceType: json['deviceType'] as String?,
    );
  }
}
