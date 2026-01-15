import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';

/// 📦 API Response wrapper cho Suppliers
///
/// Ánh xạ từ ResponseUtil.success<T> (Spring ResponseEntity)
/// Response format: { code: 1000/..., message: String, data: T }
class SuppliersApiResponse<T> extends Equatable {
  final int code;
  final String message;
  final T? data;

  const SuppliersApiResponse({
    required this.code,
    required this.message,
    this.data,
  });

  factory SuppliersApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json) fromJsonT,
  ) {
    return SuppliersApiResponse<T>(
      code: json['code'] as int? ?? 1000,
      message: json['message'] as String? ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) {
    return {
      'code': code,
      'message': message,
      'data': data != null ? toJsonT(data as T) : null,
    };
  }

  bool get isSuccess => code >= 1000 && code < 2000;

  @override
  List<Object?> get props => [code, message, data];

  @override
  String toString() => 'SuppliersApiResponse(code: $code, message: $message)';
}

/// 📂 Supplier Response - Map từ SupplierResponse Java
///
/// Giống như SupplierModel, được trả về từ API
class SupplierResponse extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? logoUrl;
  final String? address;
  final String? email;
  final String? phoneNumber;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SupplierResponse({
    required this.id,
    required this.name,
    this.description,
    this.logoUrl,
    this.address,
    this.email,
    this.phoneNumber,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  /// Factory from JSON
  factory SupplierResponse.fromJson(Map<String, dynamic> json) {
    return SupplierResponse(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      logoUrl: json['logo_url'] as String? ?? json['logoUrl'] as String?,
      address: json['address'] as String?,
      email: json['email'] as String?,
      phoneNumber:
          json['phone_number'] as String? ?? json['phoneNumber'] as String?,
      isActive: json['is_active'] as bool? ?? json['isActive'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'logo_url': logoUrl,
      'address': address,
      'email': email,
      'phone_number': phoneNumber,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Convert to SupplierModel
  SupplierModel toModel() {
    return SupplierModel(
      id: id,
      name: name,
      description: description,
      logoUrl: logoUrl,
      address: address,
      email: email,
      phoneNumber: phoneNumber,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    logoUrl,
    address,
    email,
    phoneNumber,
    isActive,
    createdAt,
    updatedAt,
  ];

  @override
  String toString() {
    return 'SupplierResponse(id: $id, name: $name, isActive: $isActive)';
  }
}
