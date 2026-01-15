import 'package:equatable/equatable.dart';

/// 📂 Supplier Model - Map từ SupplierResponse Java
///
/// Source: SupplierResponse.java
/// - UUID id
/// - String name
/// - String description
/// - String logoUrl
/// - String address
/// - String email
/// - String phoneNumber
/// - Boolean isActive
/// - LocalDateTime createdAt
/// - LocalDateTime updatedAt
class SupplierModel extends Equatable {
  final String id; // UUID as String
  final String name;
  final String? description;
  final String? logoUrl;
  final String? address;
  final String? email;
  final String? phoneNumber;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SupplierModel({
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

  /// Factory constructor from JSON (API Response)
  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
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

  /// Convert to JSON (Cache/API Request)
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

  /// Copy with (for immutable updates)
  SupplierModel copyWith({
    String? id,
    String? name,
    String? description,
    String? logoUrl,
    String? address,
    String? email,
    String? phoneNumber,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SupplierModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      address: address ?? this.address,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    return 'SupplierModel(id: $id, name: $name, isActive: $isActive, email: $email)';
  }
}
