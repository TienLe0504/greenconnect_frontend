/// 📝 Update User Request - Request để cập nhật thông tin user
///
/// Tất cả các field đều OPTIONAL - chỉ update field nào khác null
/// Mapping với UpdateUserRequest từ backend

class UpdateUserRequest {
  /// Email của user cần update (dùng làm identifier)
  final String email;

  /// Trạng thái user (ACTIVE, INACTIVE, PENDING_ACTIVATION)
  /// Optional - chỉ update nếu khác null
  final String? status;

  /// Danh sách roles (ADMIN, ORDER_MANAGER, PRODUCT_MANAGER, etc.)
  /// Optional - chỉ update nếu khác null
  /// Nếu không null, sẽ thay thế toàn bộ roles hiện tại
  final List<String>? roles;

  UpdateUserRequest({required this.email, this.status, this.roles});

  /// Convert to JSON để gửi API
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    // Chỉ thêm field nào khác null
    if (status != null) {
      json['status'] = status;
    }

    if (roles != null && roles!.isNotEmpty) {
      json['roles'] = roles;
    }

    return json;
  }

  @override
  String toString() {
    return 'UpdateUserRequest(email: $email, status: $status, roles: $roles)';
  }
}
