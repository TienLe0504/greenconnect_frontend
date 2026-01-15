/// 📨 Verify Forgot Password OTP Request Model
///
/// Request body cho endpoint `/forgot-password/verify-otp`
/// Dùng để xác thực OTP trước khi cho phép đổi mật khẩu
class VerifyForgotPasswordOtpRequest {
  final String email;
  final String otp;

  VerifyForgotPasswordOtpRequest({required this.email, required this.otp});

  /// Convert sang Map để gửi API
  Map<String, dynamic> toJson() {
    return {'email': email, 'otp': otp};
  }

  /// Tạo instance từ JSON (không dùng nhưng giữ để consistency)
  factory VerifyForgotPasswordOtpRequest.fromJson(Map<String, dynamic> json) {
    return VerifyForgotPasswordOtpRequest(
      email: json['email'] as String,
      otp: json['otp'] as String,
    );
  }

  @override
  String toString() {
    return 'VerifyForgotPasswordOtpRequest(email: $email, otp: ***${otp.substring(otp.length - 2)})';
  }
}
