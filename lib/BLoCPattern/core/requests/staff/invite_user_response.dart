/// 📨 Invitation Response
/// Response sau khi gửi lời mời thành công
class InvitationResponse {
  final String email;
  final String fullName;
  final String role;
  final bool tokenSent;
  final String expiryDate;
  final String message;
  final String invitedAt;
  final String invitedByAdmin;

  InvitationResponse({
    required this.email,
    required this.fullName,
    required this.role,
    required this.tokenSent,
    required this.expiryDate,
    required this.message,
    required this.invitedAt,
    required this.invitedByAdmin,
  });

  /// Parse từ JSON response
  factory InvitationResponse.fromJson(Map<String, dynamic> json) {
    return InvitationResponse(
      email: json['email'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      role: json['role'] as String? ?? '',
      tokenSent: json['tokenSent'] as bool? ?? false,
      expiryDate: json['expiryDate'] as String? ?? '',
      message: json['message'] as String? ?? '',
      invitedAt: json['invitedAt'] as String? ?? '',
      invitedByAdmin: json['invitedByAdmin'] as String? ?? '',
    );
  }

  /// ❌ Tạo error response khi gửi lời mời thất bại
  factory InvitationResponse.error({
    required String email,
    required String errorMessage,
  }) {
    return InvitationResponse(
      email: email,
      fullName: '',
      role: '',
      tokenSent: false, // ⚠️ Đánh dấu là thất bại
      expiryDate: '',
      message: errorMessage,
      invitedAt: '',
      invitedByAdmin: '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'fullName': fullName,
      'role': role,
      'tokenSent': tokenSent,
      'expiryDate': expiryDate,
      'message': message,
      'invitedAt': invitedAt,
      'invitedByAdmin': invitedByAdmin,
    };
  }

  @override
  String toString() {
    return 'InvitationResponse{email: $email, fullName: $fullName, tokenSent: $tokenSent}';
  }
}
