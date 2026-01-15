/// 🔐 Reset Password Response - Kết quả đặt lại mật khẩu
class ResetPasswordResponse {
  final String status; // "SUCCESS" hoặc "ERROR"
  final String message;

  ResetPasswordResponse({required this.status, required this.message});

  factory ResetPasswordResponse.fromJson(Map<String, dynamic> json) {
    return ResetPasswordResponse(
      status: json['status'] as String? ?? 'ERROR',
      message: json['message'] as String? ?? '',
    );
  }

  bool get isSuccess => status == 'SUCCESS';
}
