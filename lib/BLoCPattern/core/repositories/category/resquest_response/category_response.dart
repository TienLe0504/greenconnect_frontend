import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';

/// 📦 API Response wrapper cho Categories
///
/// Ánh xạ từ ResponseUtil.success<T> (Spring ResponseEntity)
/// Response format: { code: 00/01, message: String, data: T }
class CategoriesApiResponse<T> extends Equatable {
  final int code;
  final String message;
  final T? data;

  const CategoriesApiResponse({
    required this.code,
    required this.message,
    this.data,
  });

  factory CategoriesApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json) fromJsonT,
  ) {
    return CategoriesApiResponse<T>(
      code: json['code'] as int,
      message: json['message'] as String,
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

  bool get isSuccess => code >= 00 && code < 300;

  @override
  List<Object?> get props => [code, message, data];

  @override
  String toString() => 'CategoriesApiResponse(code: $code, message: $message)';
}

/// 📂 Category Response - Map từ CategoryResponse Java
///
/// Giống như CategoryModel, được trả về từ API
class CategoryResponse extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;
  final bool isActive;
  final int displayOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CategoryResponse({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.isActive = true,
    this.displayOrder = 0,
    this.createdAt,
    this.updatedAt,
  });

  /// Factory from JSON
  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    return CategoryResponse(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      displayOrder: json['displayOrder'] as int? ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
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
      'imageUrl': imageUrl,
      'isActive': isActive,
      'displayOrder': displayOrder,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Convert to CategoryModel
  CategoryModel toModel() {
    return CategoryModel(
      id: id,
      name: name,
      description: description,
      imageUrl: imageUrl,
      isActive: isActive,
      displayOrder: displayOrder,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    imageUrl,
    isActive,
    displayOrder,
    createdAt,
    updatedAt,
  ];

  @override
  String toString() {
    return 'CategoryResponse(id: $id, name: $name, isActive: $isActive)';
  }
}
