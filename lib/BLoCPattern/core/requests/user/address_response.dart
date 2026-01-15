// lib/BLoCPattern/core/requests/user/address_response.dart

/// Response DTO cho địa chỉ từ backend
class AddressResponse {
  final String id;
  final String userId;
  final String recipientName;
  final String recipientPhone;
  final String streetAddress;
  final String? note;

  // Vietnam Address (63 provinces)
  final String? provinceCode63;
  final String? provinceName63;
  final String? districtCode63;
  final String? districtName63;
  final String? wardCode63;
  final String? wardName63;

  // Vietnam Address (34 provinces - old system)
  final String? provinceCode34;
  final String? provinceName34;
  final String? wardCode34;
  final String? wardName34;

  final String addressType; // "MOI" hoặc "CU"
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  AddressResponse({
    required this.id,
    required this.userId,
    required this.recipientName,
    required this.recipientPhone,
    required this.streetAddress,
    this.note,
    this.provinceCode63,
    this.provinceName63,
    this.districtCode63,
    this.districtName63,
    this.wardCode63,
    this.wardName63,
    this.provinceCode34,
    this.provinceName34,
    this.wardCode34,
    this.wardName34,
    required this.addressType,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AddressResponse.fromJson(Map<String, dynamic> json) {
    return AddressResponse(
      id: json['id'] as String,
      userId: json['userId'] as String,
      recipientName: json['recipientName'] as String,
      recipientPhone: json['recipientPhone'] as String,
      streetAddress: json['streetAddress'] as String,
      note: json['note'] as String?,
      provinceCode63: json['provinceCode63'] as String?,
      provinceName63: json['provinceName63'] as String?,
      districtCode63: json['districtCode63'] as String?,
      districtName63: json['districtName63'] as String?,
      wardCode63: json['wardCode63'] as String?,
      wardName63: json['wardName63'] as String?,
      provinceCode34: json['provinceCode34'] as String?,
      provinceName34: json['provinceName34'] as String?,
      wardCode34: json['wardCode34'] as String?,
      wardName34: json['wardName34'] as String?,
      addressType: json['addressType'] as String,
      isDefault: json['isDefault'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'streetAddress': streetAddress,
      'note': note,
      'provinceCode63': provinceCode63,
      'provinceName63': provinceName63,
      'districtCode63': districtCode63,
      'districtName63': districtName63,
      'wardCode63': wardCode63,
      'wardName63': wardName63,
      'provinceCode34': provinceCode34,
      'provinceName34': provinceName34,
      'wardCode34': wardCode34,
      'wardName34': wardName34,
      'addressType': addressType,
      'isDefault': isDefault,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
