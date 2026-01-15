import 'package:json_annotation/json_annotation.dart';

part 'user_response.g.dart';

/// 📤 API Response Wrapper - Response chuẩn từ backend
@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  @JsonKey(name: 'code')
  final int code;

  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'data')
  final T? data;

  ApiResponse({required this.code, required this.message, this.data});

  /// Kiểm tra thành công
  bool get isSuccess => code == 1000;

  /// Convert to JSON
  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$ApiResponseToJson(this, toJsonT);

  /// Convert from JSON
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$ApiResponseFromJson(json, fromJsonT);
}

/// 👤 User Response - Thông tin user từ backend
@JsonSerializable()
class UserResponse {
  // ========== BASIC USER INFO ==========
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'email')
  final String email;

  @JsonKey(name: 'fullName')
  final String? fullName;

  @JsonKey(name: 'phoneNumber')
  final String? phoneNumber;

  @JsonKey(name: 'avatarUrl')
  final String? avatarUrl;

  // ========== ACCOUNT INFO ==========
  @JsonKey(name: 'provider')
  final String provider; // LOCAL, GOOGLE, FACEBOOK, APPLE

  @JsonKey(name: 'roles')
  final List<String> roles; // All active roles

  @JsonKey(name: 'primaryRole')
  final String primaryRole; // Primary role (CUSTOMER, ADMIN, etc.)

  @JsonKey(name: 'status')
  final String status; // ACTIVE, INACTIVE, BANNED

  @JsonKey(name: 'totpEnabled')
  final bool? totpEnabled; // 🔐 2FA/TOTP enabled status

  // ========== BUSINESS INFO ==========
  @JsonKey(name: 'userCode')
  final int? userCode;

  @JsonKey(name: 'loyaltyPoints')
  final double? loyaltyPoints;

  // ========== FINANCIAL INFO ==========
  @JsonKey(name: 'totalPaymentAmount')
  final double? totalPaymentAmount;

  @JsonKey(name: 'nameAccountBank')
  final String? nameAccountBank;

  @JsonKey(name: 'nameBank')
  final String? nameBank;

  @JsonKey(name: 'accountNumberBank')
  final int? accountNumberBank;

  @JsonKey(name: 'nameBankCode')
  final String? nameBankCode;

  // ========== PAYMENT PREFERENCES ==========
  @JsonKey(name: 'preferredPaymentMethod')
  final String? preferredPaymentMethod; // COD, VNPAY, MOMO, VIETQR

  // ========== TIMESTAMPS ==========
  @JsonKey(name: 'createdAt')
  final String? createdAt;

  @JsonKey(name: 'updatedAt')
  final String? updatedAt;

  UserResponse({
    required this.id,
    required this.email,
    this.fullName,
    this.phoneNumber,
    this.avatarUrl,
    required this.provider,
    required this.roles,
    required this.primaryRole,
    required this.status,
    this.totpEnabled,
    this.userCode,
    this.loyaltyPoints,
    this.totalPaymentAmount,
    this.nameAccountBank,
    this.nameBank,
    this.accountNumberBank,
    this.nameBankCode,
    this.preferredPaymentMethod,
    this.createdAt,
    this.updatedAt,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$UserResponseToJson(this);

  /// Convert from JSON
  factory UserResponse.fromJson(Map<String, dynamic> json) =>
      _$UserResponseFromJson(json);

  /// Copy with
  UserResponse copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? avatarUrl,
    String? provider,
    List<String>? roles,
    String? primaryRole,
    String? status,
    bool? totpEnabled,
    int? userCode,
    double? loyaltyPoints,
    double? totalPaymentAmount,
    String? nameAccountBank,
    String? nameBank,
    int? accountNumberBank,
    String? nameBankCode,
    String? preferredPaymentMethod,
    String? createdAt,
    String? updatedAt,
  }) {
    return UserResponse(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      provider: provider ?? this.provider,
      roles: roles ?? this.roles,
      primaryRole: primaryRole ?? this.primaryRole,
      status: status ?? this.status,
      totpEnabled: totpEnabled ?? this.totpEnabled,
      userCode: userCode ?? this.userCode,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      totalPaymentAmount: totalPaymentAmount ?? this.totalPaymentAmount,
      nameAccountBank: nameAccountBank ?? this.nameAccountBank,
      nameBank: nameBank ?? this.nameBank,
      accountNumberBank: accountNumberBank ?? this.accountNumberBank,
      nameBankCode: nameBankCode ?? this.nameBankCode,
      preferredPaymentMethod:
          preferredPaymentMethod ?? this.preferredPaymentMethod,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'UserResponse(id: $id, email: $email, fullName: $fullName, primaryRole: $primaryRole)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserResponse &&
        other.id == id &&
        other.email == email &&
        other.fullName == fullName &&
        other.phoneNumber == phoneNumber &&
        other.avatarUrl == avatarUrl &&
        other.provider == provider &&
        other.primaryRole == primaryRole &&
        other.status == status &&
        other.totpEnabled == totpEnabled &&
        other.userCode == userCode &&
        other.loyaltyPoints == loyaltyPoints &&
        other.totalPaymentAmount == totalPaymentAmount &&
        other.nameAccountBank == nameAccountBank &&
        other.nameBank == nameBank &&
        other.accountNumberBank == accountNumberBank &&
        other.nameBankCode == nameBankCode &&
        other.preferredPaymentMethod == preferredPaymentMethod &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    email,
    fullName,
    phoneNumber,
    avatarUrl,
    provider,
    primaryRole,
    status,
    totpEnabled,
    userCode,
    loyaltyPoints,
    totalPaymentAmount,
    nameAccountBank,
    nameBank,
    accountNumberBank,
    nameBankCode,
    preferredPaymentMethod,
    Object.hash(createdAt, updatedAt), // Nested hash for last 2 fields
  );
}
