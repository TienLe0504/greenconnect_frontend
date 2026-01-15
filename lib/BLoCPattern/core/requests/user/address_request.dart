// lib/BLoCPattern/core/requests/user/address_request.dart

/// Request DTO cho việc tạo mới hoặc cập nhật địa chỉ
///
/// Backend structure:
/// - 63 tỉnh (6 fields): provinceCode63, provinceName63, districtCode63, districtName63, wardCode63, wardName63
/// - 34 tỉnh (4 fields): provinceCode34, provinceName34, wardCode34, wardName34
class AddressRequest {
  final String? userId; // Optional: nếu không có, dùng current user
  final String recipientName;
  final String recipientPhone;
  final String streetAddress;
  final String? note;

  // ========== Vietnam Address (63 provinces) - All optional ==========
  final String? provinceCode63;
  final String? provinceName63;
  final String? districtCode63;
  final String? districtName63;
  final String? wardCode63;
  final String? wardName63;

  // ========== Vietnam Address (34 provinces - old system, optional) ==========
  final String? provinceCode34;
  final String? provinceName34;
  final String? wardCode34;
  final String? wardName34;

  final String addressType; // "MOI" (34 tỉnh) hoặc "CU" (63 tỉnh)
  final bool isDefault;

  AddressRequest({
    this.userId,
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
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'streetAddress': streetAddress,
      'addressType': addressType,
      'isDefault': isDefault,
    };

    // Optional fields
    if (userId != null) json['userId'] = userId;
    if (note != null && note!.isNotEmpty) json['note'] = note;

    // 63 tỉnh fields (optional)
    if (provinceCode63 != null) json['provinceCode63'] = provinceCode63;
    if (provinceName63 != null) json['provinceName63'] = provinceName63;
    if (districtCode63 != null) json['districtCode63'] = districtCode63;
    if (districtName63 != null) json['districtName63'] = districtName63;
    if (wardCode63 != null) json['wardCode63'] = wardCode63;
    if (wardName63 != null) json['wardName63'] = wardName63;

    // 34 tỉnh fields (optional)
    if (provinceCode34 != null) json['provinceCode34'] = provinceCode34;
    if (provinceName34 != null) json['provinceName34'] = provinceName34;
    if (wardCode34 != null) json['wardCode34'] = wardCode34;
    if (wardName34 != null) json['wardName34'] = wardName34;

    return json;
  }

  factory AddressRequest.fromJson(Map<String, dynamic> json) {
    return AddressRequest(
      userId: json['userId'] as String?,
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
    );
  }
}
