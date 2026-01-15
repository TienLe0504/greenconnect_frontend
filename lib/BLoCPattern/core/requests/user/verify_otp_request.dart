/// 🔐 Verify OTP Request
/// Request gửi lên server để xác thực OTP
class VerifyOtpRequest {
  final String userId;
  final String otpCode;
  final String? deviceInfo;
  final String? fcmToken;
  final String? deviceType;

  VerifyOtpRequest({
    required this.userId,
    required this.otpCode,
    this.deviceInfo,
    this.fcmToken,
    this.deviceType,
  });

  /// 📤 Convert sang JSON
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'otpCode': otpCode,
      if (deviceInfo != null) 'deviceInfo': deviceInfo,
      if (fcmToken != null) 'fcmToken': fcmToken,
      if (deviceType != null) 'deviceType': deviceType,
    };
  }

  @override
  String toString() {
    return 'VerifyOtpRequest{userId: $userId, otpCode: ***, deviceType: $deviceType}';
  }
}
