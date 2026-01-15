/// 👤 Chat User Model
///
/// Đại diện cho người dùng trong hệ thống chat
class ChatUserModel {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String role; // CUSTOMER, ADMIN, CUSTOMER_SUPPORT

  ChatUserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    required this.role,
  });

  factory ChatUserModel.fromJson(Map<String, dynamic> json) {
    return ChatUserModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? json['fullName'] as String? ?? 'Unknown',
      email: json['email'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      role: json['role'] as String? ?? 'CUSTOMER',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'role': role,
    };
  }

  bool get isCustomer => role == 'CUSTOMER';
  bool get isAdmin => role == 'ADMIN';
  bool get isSupport => role == 'CUSTOMER_SUPPORT';
  bool get isStaff => isAdmin || isSupport;
}
