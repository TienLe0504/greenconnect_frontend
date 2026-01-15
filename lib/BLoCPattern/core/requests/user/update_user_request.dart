import 'package:json_annotation/json_annotation.dart';

part 'update_user_request.g.dart';

/// 📝 UpdateUserRequest - DTO để cập nhật thông tin user
///
/// Tất cả fields đều optional - chỉ gửi những field cần update
///
/// Backend validation:
/// - Nếu update password: bắt buộc phải có oldPassword
/// - Password mới phải >= 8 ký tự
/// - Một số fields chỉ admin mới được update (roles, loyaltyPoints, status, totalPaymentAmount)
@JsonSerializable()
class UpdateUserRequest {
  // ============================================
  // 👤 PROFILE FIELDS (Customer có thể update)
  // ============================================

  @JsonKey(name: 'fullName')
  final String? fullName;

  @JsonKey(name: 'phoneNumber')
  final String? phoneNumber;

  @JsonKey(name: 'avatarUrl')
  final String? avatarUrl;

  // ============================================
  // 🔐 PASSWORD FIELDS
  // ============================================

  /// Password cũ - BẮT BUỘC nếu muốn đổi password
  @JsonKey(name: 'oldPassword')
  final String? oldPassword;

  /// Password mới - phải >= 8 ký tự
  @JsonKey(name: 'password')
  final String? password;

  // ============================================
  // 🏦 BANKING FIELDS
  // ============================================

  @JsonKey(name: 'nameAccountBank')
  final String? nameAccountBank;

  @JsonKey(name: 'nameBank')
  final String? nameBank;

  @JsonKey(name: 'accountNumberBank')
  final String? accountNumberBank;

  @JsonKey(name: 'nameBankCode')
  final String? nameBankCode;

  // ============================================
  // 💳 PAYMENT PREFERENCE
  // ============================================

  /// Phương thức thanh toán ưa thích: COD, VNPAY, MOMO, VIETQR
  @JsonKey(name: 'preferredPaymentMethod')
  final String? preferredPaymentMethod;

  // ============================================
  // 🔧 ADMIN ONLY FIELDS (Customer không được update)
  // ============================================

  @JsonKey(name: 'roles')
  final List<String>? roles;

  @JsonKey(name: 'loyaltyPoints')
  final int? loyaltyPoints;

  @JsonKey(name: 'status')
  final String? status;

  @JsonKey(name: 'totalPaymentAmount')
  final double? totalPaymentAmount;

  const UpdateUserRequest({
    this.fullName,
    this.phoneNumber,
    this.avatarUrl,
    this.oldPassword,
    this.password,
    this.nameAccountBank,
    this.nameBank,
    this.accountNumberBank,
    this.nameBankCode,
    this.preferredPaymentMethod,
    this.roles,
    this.loyaltyPoints,
    this.status,
    this.totalPaymentAmount,
  });

  // ============================================
  // 🏭 FACTORY CONSTRUCTORS
  // ============================================

  /// Cập nhật tên
  factory UpdateUserRequest.updateFullName(String fullName) {
    return UpdateUserRequest(fullName: fullName);
  }

  /// Cập nhật số điện thoại
  factory UpdateUserRequest.updatePhoneNumber(String phoneNumber) {
    return UpdateUserRequest(phoneNumber: phoneNumber);
  }

  /// Cập nhật avatar
  factory UpdateUserRequest.updateAvatar(String avatarUrl) {
    return UpdateUserRequest(avatarUrl: avatarUrl);
  }

  /// Đổi mật khẩu (yêu cầu oldPassword)
  factory UpdateUserRequest.changePassword({
    required String oldPassword,
    required String newPassword,
  }) {
    return UpdateUserRequest(oldPassword: oldPassword, password: newPassword);
  }

  /// Cập nhật phương thức thanh toán ưa thích
  factory UpdateUserRequest.updatePaymentMethod(String paymentMethod) {
    return UpdateUserRequest(preferredPaymentMethod: paymentMethod);
  }

  /// Cập nhật thông tin ngân hàng
  factory UpdateUserRequest.updateBankInfo({
    String? nameAccountBank,
    String? nameBank,
    String? accountNumberBank,
    String? nameBankCode,
  }) {
    return UpdateUserRequest(
      nameAccountBank: nameAccountBank,
      nameBank: nameBank,
      accountNumberBank: accountNumberBank,
      nameBankCode: nameBankCode,
    );
  }

  // ============================================
  // 📦 JSON SERIALIZATION
  // ============================================

  factory UpdateUserRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateUserRequestToJson(this);
}
