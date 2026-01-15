/// Response DTO cho địa chỉ của customer từ backend
/// Khớp với AddressResponse.java trong backend
class CustomerAddressResponse {
  final String id;
  final String userId;
  final String recipientName;
  final String recipientPhone;
  final String streetAddress;
  final String? note;

  // Vietnam Address fields
  final String? ward;
  final String? district;
  final String? city;
  final String? districtNew;
  final String? cityNew;

  final String addressType; // "MOI34", "CU63", etc.
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  CustomerAddressResponse({
    required this.id,
    required this.userId,
    required this.recipientName,
    required this.recipientPhone,
    required this.streetAddress,
    this.note,
    this.ward,
    this.district,
    this.city,
    this.districtNew,
    this.cityNew,
    required this.addressType,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CustomerAddressResponse.fromJson(Map<String, dynamic> json) {
    return CustomerAddressResponse(
      id: json['id'] as String,
      userId: json['userId'] as String,
      recipientName: json['recipientName'] as String,
      recipientPhone: json['recipientPhone'] as String,
      streetAddress: json['streetAddress'] as String,
      note: json['note'] as String?,
      ward: json['ward'] as String?,
      district: json['district'] as String?,
      city: json['city'] as String?,
      districtNew: json['districtNew'] as String?,
      cityNew: json['cityNew'] as String?,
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
      'ward': ward,
      'district': district,
      'city': city,
      'districtNew': districtNew,
      'cityNew': cityNew,
      'addressType': addressType,
      'isDefault': isDefault,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
