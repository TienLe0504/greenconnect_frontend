/// Request DTO cho kích hoạt tài khoản Admin bằng Google
/// Endpoint: POST /admin/manage/activate-google
class RegisterGoogleManageRequest {
  /// Token kích hoạt từ email (UUID)
  final String token;

  /// Tên người dùng từ Firebase
  final String? fullName;

  /// Avatar URL từ Firebase
  final String? photoURL;

  /// Firebase User ID hoặc Google User ID
  final String providerId;

  /// FCM Token
  final String? fcmToken;

  /// Device Type
  final String? deviceType;

  RegisterGoogleManageRequest({
    required this.token,
    required this.providerId,
    this.fullName,
    this.photoURL,
    this.fcmToken,
    this.deviceType,
  });

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'providerId': providerId,
      if (fullName != null) 'fullName': fullName,
      if (photoURL != null) 'photoURL': photoURL,
      if (fcmToken != null) 'fcmToken': fcmToken,
      if (deviceType != null) 'deviceType': deviceType,
    };
  }

  factory RegisterGoogleManageRequest.fromJson(Map<String, dynamic> json) {
    return RegisterGoogleManageRequest(
      token: json['token'] as String,
      providerId: json['providerId'] as String,
      fullName: json['fullName'] as String?,
      photoURL: json['photoURL'] as String?,
      fcmToken: json['fcmToken'] as String?,
      deviceType: json['deviceType'] as String?,
    );
  }
}
