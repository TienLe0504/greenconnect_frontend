/// 📧 Forgot Password Response - Kết quả gửi OTP
class ForgotPasswordResponse {
  final String status; // "SUCCESS" hoặc "ERROR"
  final String message;
  final String? email;

  ForgotPasswordResponse({
    required this.status,
    required this.message,
    this.email,
  });

  factory ForgotPasswordResponse.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordResponse(
      status: json['status'] as String? ?? 'ERROR',
      message: json['message'] as String? ?? '',
      email: json['email'] as String?,
    );
  }

  bool get isSuccess => status == 'SUCCESS';
}
