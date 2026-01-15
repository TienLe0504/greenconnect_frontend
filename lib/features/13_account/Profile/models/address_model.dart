// lib/features/13_account/Profile/models/address_model.dart

class Address {
  final String id;
  final String fullName; // recipientName
  final String phoneNumber; // recipientPhone
  final String province; // city
  final String? provinceCode; // ✅ BACKEND LƯU LÀ STRING
  final String district; // district
  final String? districtCode; // ✅ BACKEND LƯU LÀ STRING
  final String ward; // ward
  final String? wardCode; // ✅ BACKEND LƯU LÀ STRING
  final String detailAddress; // streetAddress
  final String? instructions; // note
  final bool isDefault;
  final bool isPreMerge; // true = "CU" (63 tỉnh), false = "MOI" (34 tỉnh)

  // Lưu địa chỉ 34 tỉnh (sau sáp nhập)
  final String? cityNew; // Tỉnh/Thành phố sau sáp nhập
  final String? districtNew; // Quận/Huyện sau sáp nhập

  // ✅ Lưu địa chỉ 63 tỉnh khi address là 34 tỉnh (để nhớ lựa chọn cũ) - TẤT CẢ LÀ STRING
  final String? province63;
  final String? provinceCode63;
  final String? district63;
  final String? districtCode63;
  final String? ward63;
  final String? wardCode63;
  Address({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.province,
    this.provinceCode,
    required this.district,
    this.districtCode,
    required this.ward,
    this.wardCode,
    required this.detailAddress,
    this.instructions,
    this.isDefault = false,
    this.isPreMerge = false,
    this.cityNew,
    this.districtNew,
    this.province63,
    this.provinceCode63,
    this.district63,
    this.districtCode63,
    this.ward63,
    this.wardCode63,
  });

  String get fullAddress {
    if (isPreMerge) {
      // 63 tỉnh: Tỉnh/Quận/Phường
      return '$detailAddress, $ward, $district, $province';
    } else {
      // 34 tỉnh: Tỉnh/Phường (không có quận)
      return '$detailAddress, $ward, $province';
    }
  }

  Address copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? province,
    String? provinceCode,
    String? district,
    String? districtCode,
    String? ward,
    String? wardCode,
    String? detailAddress,
    String? instructions,
    bool? isDefault,
    bool? isPreMerge,
    String? cityNew,
    String? districtNew,
    String? province63,
    String? provinceCode63,
    String? district63,
    String? districtCode63,
    String? ward63,
    String? wardCode63,
  }) {
    return Address(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      province: province ?? this.province,
      provinceCode: provinceCode ?? this.provinceCode,
      district: district ?? this.district,
      districtCode: districtCode ?? this.districtCode,
      ward: ward ?? this.ward,
      wardCode: wardCode ?? this.wardCode,
      detailAddress: detailAddress ?? this.detailAddress,
      instructions: instructions ?? this.instructions,
      isDefault: isDefault ?? this.isDefault,
      isPreMerge: isPreMerge ?? this.isPreMerge,
      cityNew: cityNew ?? this.cityNew,
      districtNew: districtNew ?? this.districtNew,
      province63: province63 ?? this.province63,
      provinceCode63: provinceCode63 ?? this.provinceCode63,
      district63: district63 ?? this.district63,
      districtCode63: districtCode63 ?? this.districtCode63,
      ward63: ward63 ?? this.ward63,
      wardCode63: wardCode63 ?? this.wardCode63,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'province': province,
      'provinceCode': provinceCode,
      'district': district,
      'districtCode': districtCode,
      'ward': ward,
      'wardCode': wardCode,
      'detailAddress': detailAddress,
      'instructions': instructions,
      'isDefault': isDefault,
      'isPreMerge': isPreMerge,
      'cityNew': cityNew,
      'districtNew': districtNew,
      'district63': district63,
      'districtCode63': districtCode63,
    };
  }

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      province: json['province'] as String,
      provinceCode: json['provinceCode'] as String?,
      district: json['district'] as String,
      districtCode: json['districtCode'] as String?,
      ward: json['ward'] as String,
      wardCode: json['wardCode'] as String?,
      detailAddress: json['detailAddress'] as String,
      instructions: json['instructions'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
      isPreMerge: json['isPreMerge'] as bool? ?? false,
      cityNew: json['cityNew'] as String?,
      districtNew: json['districtNew'] as String?,
      district63: json['district63'] as String?,
      districtCode63: json['districtCode63'] as String?,
    );
  }

  /// Convert từ AddressResponse (backend) sang Address (UI model)
  ///
  /// Backend response structure:
  /// - 63 tỉnh (6 fields): provinceCode63, provinceName63, districtCode63, districtName63, wardCode63, wardName63
  /// - 34 tỉnh (4 fields): provinceCode34, provinceName34, wardCode34, wardName34
  factory Address.fromAddressResponse(dynamic response) {
    // Backend response có thể là Map hoặc AddressResponse object
    final Map<String, dynamic> json = response is Map<String, dynamic>
        ? response
        : (response as dynamic).toJson();

    final addressType = json['addressType'] as String;
    final isPreMerge =
        addressType == 'CU63'; // "CU63" = 63 tỉnh, "MOI34" = 34 tỉnh

    if (isPreMerge) {
      // 63 tỉnh: Dùng 63 fields làm main, 34 fields làm phụ
      return Address(
        id: json['id'] as String,
        fullName: json['recipientName'] as String,
        phoneNumber: json['recipientPhone'] as String,
        province: json['provinceName63'] as String? ?? '',
        provinceCode: json['provinceCode63'] as String?,
        district: json['districtName63'] as String? ?? '',
        districtCode: json['districtCode63'] as String?,
        ward: json['wardName63'] as String? ?? '',
        wardCode: json['wardCode63'] as String?,
        detailAddress: json['streetAddress'] as String,
        instructions: json['note'] as String?,
        isDefault: json['isDefault'] as bool? ?? false,
        isPreMerge: true,
        cityNew: json['provinceName34'] as String?,
        districtNew: null, // 34 tỉnh không có district
        province63: null, // 63 tỉnh không cần lưu 63 fields (vì đã là 63)
        provinceCode63: null,
        district63: null,
        districtCode63: null,
        ward63: null,
        wardCode63: null,
      );
    } else {
      // 34 tỉnh: Dùng 34 fields làm main, lưu 63 fields để nhớ lựa chọn cũ
      return Address(
        id: json['id'] as String,
        fullName: json['recipientName'] as String,
        phoneNumber: json['recipientPhone'] as String,
        province: json['provinceName34'] as String? ?? '',
        provinceCode: json['provinceCode34'] as String?,
        district: '', // 34 tỉnh không có district
        districtCode: null,
        ward: json['wardName34'] as String? ?? '',
        wardCode: json['wardCode34'] as String?,
        detailAddress: json['streetAddress'] as String,
        instructions: json['note'] as String?,
        isDefault: json['isDefault'] as bool? ?? false,
        isPreMerge: false,
        cityNew: null,
        districtNew: null,
        // ✅ Lưu đầy đủ 63 fields để nhớ lựa chọn cũ khi edit
        province63: json['provinceName63'] as String?,
        provinceCode63: json['provinceCode63'] as String?,
        district63: json['districtName63'] as String?,
        districtCode63: json['districtCode63'] as String?,
        ward63: json['wardName63'] as String?,
        wardCode63: json['wardCode63'] as String?,
      );
    }
  }
}
