/// 🔄 Resend Activation Request
/// Request để gửi lại email kích hoạt tài khoản
class ResendActivationRequest {
  final String email;

  ResendActivationRequest({required this.email});

  Map<String, dynamic> toJson() {
    return {'email': email};
  }

  @override
  String toString() {
    return 'ResendActivationRequest{email: $email}';
  }
}
