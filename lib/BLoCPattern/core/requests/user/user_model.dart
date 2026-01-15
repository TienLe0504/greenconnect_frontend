import 'package:json_annotation/json_annotation.dart';
import 'package:green_connect/BLoCPattern/core/requests/customer/customer_address_response.dart';

part 'user_model.g.dart';

/// 👤 User Model - Thông tin chi tiết người dùng
@JsonSerializable()
class UserModel {
  /// ID của người dùng
  @JsonKey(name: 'id')
  final String id;

  /// Email
  @JsonKey(name: 'email')
  final String email;

  /// Tên đầy đủ
  @JsonKey(name: 'fullName')
  final String fullName;

  /// Số điện thoại
  @JsonKey(name: 'phoneNumber')
  final String? phoneNumber;

  /// URL ảnh đại diện
  @JsonKey(name: 'avatarUrl')
  final String? avatarUrl;

  /// Nhà cung cấp đăng nhập (LOCAL, GOOGLE, etc)
  @JsonKey(name: 'provider', defaultValue: 'LOCAL')
  final String provider;

  /// Danh sách roles
  @JsonKey(name: 'roles')
  final List<String> roles;

  /// Role chính
  @JsonKey(name: 'primaryRole')
  final String primaryRole;

  /// Trạng thái
  @JsonKey(name: 'status')
  final String status;

  /// Mã người dùng
  @JsonKey(name: 'userCode')
  final dynamic userCode;

  /// Điểm loyalty
  @JsonKey(name: 'loyaltyPoints', defaultValue: 0.0)
  final double loyaltyPoints;

  /// Tổng số tiền thanh toán
  @JsonKey(name: 'totalPaymentAmount')
  final double? totalPaymentAmount;

  /// Tên chủ tài khoản ngân hàng
  @JsonKey(name: 'nameAccountBank')
  final String? nameAccountBank;

  /// Tên ngân hàng
  @JsonKey(name: 'nameBank')
  final String? nameBank;

  /// Số tài khoản ngân hàng
  @JsonKey(name: 'accountNumberBank')
  final dynamic accountNumberBank;

  /// Mã ngân hàng
  @JsonKey(name: 'nameBankCode')
  final String? nameBankCode;

  /// Phương thức thanh toán ưu tiên (COD, VNPAY, MOMO, VIETQR)
  @JsonKey(name: 'preferredPaymentMethod')
  final String? preferredPaymentMethod;

  /// ✅ Địa chễ mặc định (từ backend)
  @JsonKey(
    name: 'defaultAddress',
    fromJson: _addressFromJson,
    toJson: _addressToJson,
  )
  final CustomerAddressResponse? defaultAddress;

  /// ✅ Danh sách địa chỉ (cache local)
  @JsonKey(name: 'addresses')
  final List<dynamic>? addresses;

  /// 💖 Danh sách sản phẩm yêu thích (cache local)
  @JsonKey(name: 'favorites')
  final List<dynamic>? favorites;

  /// Secret key cho 2FA (TOTP - Google Authenticator)
  @JsonKey(name: 'secretKey2FA')
  final String? secretKey;

  /// Trạng thái kích hoạt 2FA
  @JsonKey(name: 'totpEnabled')
  final bool totpEnabled;

  /// Ngày tạo
  @JsonKey(name: 'createdAt')
  final String createdAt;

  /// Ngày cập nhật
  @JsonKey(name: 'updatedAt')
  final String updatedAt;

  /// Helper method để parse defaultAddress từ JSON
  static CustomerAddressResponse? _addressFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    try {
      return CustomerAddressResponse.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  /// Helper method để convert defaultAddress sang JSON
  static Map<String, dynamic>? _addressToJson(
    CustomerAddressResponse? address,
  ) {
    return address?.toJson();
  }

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.phoneNumber,
    this.avatarUrl,
    this.provider = 'LOCAL',
    required this.roles,
    required this.primaryRole,
    required this.status,
    this.userCode,
    this.loyaltyPoints = 0.0,
    this.totalPaymentAmount,
    this.nameAccountBank,
    this.nameBank,
    this.accountNumberBank,
    this.nameBankCode,
    this.preferredPaymentMethod,
    this.defaultAddress,
    this.addresses,
    this.favorites,
    this.secretKey,
    this.totpEnabled = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  /// Convert from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  /// Kiểm tra xem người dùng có phải admin không
  bool get isAdmin => primaryRole == 'ADMIN' || roles.contains('ADMIN');

  /// Kiểm tra xem người dùng có phải staff không
  bool get isStaff => primaryRole == 'STAFF' || roles.contains('STAFF');

  /// Builder pattern
  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? avatarUrl,
    String? provider,
    List<String>? roles,
    String? primaryRole,
    String? status,
    String? userCode,
    double? loyaltyPoints,
    double? totalPaymentAmount,
    String? nameAccountBank,
    String? nameBank,
    String? accountNumberBank,
    String? nameBankCode,
    String? preferredPaymentMethod,
    CustomerAddressResponse? defaultAddress,
    List<dynamic>? addresses,
    List<dynamic>? favorites,
    String? secretKey,
    bool? totpEnabled,
    String? createdAt,
    String? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      provider: provider ?? this.provider,
      roles: roles ?? this.roles,
      primaryRole: primaryRole ?? this.primaryRole,
      status: status ?? this.status,
      userCode: userCode ?? this.userCode,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      totalPaymentAmount: totalPaymentAmount ?? this.totalPaymentAmount,
      nameAccountBank: nameAccountBank ?? this.nameAccountBank,
      nameBank: nameBank ?? this.nameBank,
      accountNumberBank: accountNumberBank ?? this.accountNumberBank,
      nameBankCode: nameBankCode ?? this.nameBankCode,
      preferredPaymentMethod:
          preferredPaymentMethod ?? this.preferredPaymentMethod,
      defaultAddress: defaultAddress ?? this.defaultAddress,
      addresses: addresses ?? this.addresses,
      favorites: favorites ?? this.favorites,
      secretKey: secretKey ?? this.secretKey,
      totpEnabled: totpEnabled ?? this.totpEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'UserModel(id: $id, email: $email, fullName: $fullName)';
}
