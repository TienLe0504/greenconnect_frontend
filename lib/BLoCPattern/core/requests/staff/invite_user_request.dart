/// 📨 Invite User Request
/// Request để mời user mới (admin only)
class InviteUserRequest {
  final String email;
  final List<String> roles; // English roles: ADMIN, ORDER_MANAGER, etc.

  InviteUserRequest({required this.email, required this.roles});

  /// Convert sang JSON để gửi API
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'roles': roles,
      // fullName để trống - backend sẽ tự lấy từ phần trước @ của email
    };
  }

  @override
  String toString() {
    return 'InviteUserRequest{email: $email, roles: $roles}';
  }
}
