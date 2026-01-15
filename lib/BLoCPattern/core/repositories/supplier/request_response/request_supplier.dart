/// 📂 Request Models cho Suppliers API
///
/// Ánh xạ từ Java DTOs:
/// - com.greenconnect.greenconnect_api.dtos.request.RequestSupplier
/// - com.greenconnect.greenconnect_api.dtos.request.UpdateSupplier2

import 'package:equatable/equatable.dart';

/// ✅ Create Supplier Request - Tạo nhà cung cấp mới
///
/// Được gửi khi Admin tạo nhà cung cấp mới
/// Validation từ server:
/// - name: @NotBlank, unique
/// - email: unique
/// - isActive: Boolean (default true)
class CreateSupplierRequest extends Equatable {
  final String name;
  final String? description;
  final String? logoUrl;
  final String? address;
  final String? email;
  final String? phoneNumber;
  final bool? isActive;

  const CreateSupplierRequest({
    required this.name,
    this.description,
    this.logoUrl,
    this.address,
    this.email,
    this.phoneNumber,
    this.isActive,
  });

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'logoUrl': logoUrl,
      'address': address,
      'email': email,
      'phoneNumber': phoneNumber,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [
    name,
    description,
    logoUrl,
    address,
    email,
    phoneNumber,
    isActive,
  ];

  @override
  String toString() {
    return 'CreateSupplierRequest(name: $name, email: $email, isActive: $isActive)';
  }
}

/// ✏️ Update Supplier Request - Cập nhật nhà cung cấp
///
/// Được gửi khi Admin cập nhật nhà cung cấp
/// Validation từ server:
/// - name: unique
/// - email: unique
/// - isActive: Boolean
class UpdateSupplierRequest extends Equatable {
  final String? name;
  final String? description;
  final String? logoUrl;
  final String? address;
  final String? email;
  final String? phoneNumber;
  final bool? isActive;

  const UpdateSupplierRequest({
    this.name,
    this.description,
    this.logoUrl,
    this.address,
    this.email,
    this.phoneNumber,
    this.isActive,
  });

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (name != null) map['name'] = name;
    if (description != null) map['description'] = description;
    if (logoUrl != null) map['logoUrl'] = logoUrl;
    if (address != null) map['address'] = address;
    if (email != null) map['email'] = email;
    if (phoneNumber != null) map['phoneNumber'] = phoneNumber;
    if (isActive != null) map['isActive'] = isActive;
    return map;
  }

  @override
  List<Object?> get props => [
    name,
    description,
    logoUrl,
    address,
    email,
    phoneNumber,
    isActive,
  ];

  @override
  String toString() {
    return 'UpdateSupplierRequest(name: $name, email: $email, isActive: $isActive)';
  }
}
