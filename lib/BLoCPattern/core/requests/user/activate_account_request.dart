/// 🔐 Activate Account Request
/// Request gửi lên server để kích hoạt tài khoản với password
class ActivateAccountRequest {
  final String token;
  final String password;
  final String confirmPassword;
  final String? fcmToken;
  final String? deviceType;

  ActivateAccountRequest({
    required this.token,
    required this.password,
    required this.confirmPassword,
    this.fcmToken,
    this.deviceType,
  });

  /// 📤 Convert sang JSON
  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'password': password,
      'confirmPassword': confirmPassword,
      if (fcmToken != null) 'fcmToken': fcmToken,
      if (deviceType != null) 'deviceType': deviceType,
    };
  }

  @override
  String toString() {
    return 'ActivateAccountRequest{token: ${token.substring(0, 8)}***, password: ***, deviceType: $deviceType}';
  }
}
