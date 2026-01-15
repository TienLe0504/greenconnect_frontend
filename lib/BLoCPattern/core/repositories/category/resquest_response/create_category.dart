/// 📂 Request Models cho Categories API
///
/// Ánh xạ từ Java DTOs:
/// - com.greenconnect.greenconnect_api.dtos.request.CreateCategoryRequest
/// - com.greenconnect.greenconnect_api.dtos.request.UpdateCategoryRequest

import 'package:equatable/equatable.dart';

/// ✅ Create Category Request - Tạo danh mục mới
///
/// Được gửi khi Admin tạo danh mục mới
/// Validation từ server:
/// - name: @NotBlank, @Size(max=55)
/// - description: @Size(max=1000)
/// - imageUrl: @Size(max=55)
/// - displayOrder: Integer (default 0)
/// - isActive: Boolean (default true)
class CreateCategoryRequest extends Equatable {
  final String name;
  final String? description;
  final String? imageUrl;
  final int? displayOrder;
  final bool? isActive;

  const CreateCategoryRequest({
    required this.name,
    this.description,
    this.imageUrl,
    this.displayOrder,
    this.isActive,
  });

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (description != null) 'description': description,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (displayOrder != null) 'displayOrder': displayOrder,
      if (isActive != null) 'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [
    name,
    description,
    imageUrl,
    displayOrder,
    isActive,
  ];

  @override
  String toString() {
    return 'CreateCategoryRequest(name: $name, isActive: $isActive)';
  }
}

/// ✏️ Update Category Request - Cập nhật danh mục
///
/// Được gửi khi Admin cập nhật danh mục
/// Validation từ server:
/// - name: @Size(max=55)
/// - description: @Size(max=1000)
/// - imageUrl: @Size(max=55)
/// - displayOrder: Integer
/// - isActive: Boolean
class UpdateCategoryRequest extends Equatable {
  final String? name;
  final String? description;
  final String? imageUrl;
  final int? displayOrder;
  final bool? isActive;

  const UpdateCategoryRequest({
    this.name,
    this.description,
    this.imageUrl,
    this.displayOrder,
    this.isActive,
  });

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (displayOrder != null) 'displayOrder': displayOrder,
      if (isActive != null) 'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [
    name,
    description,
    imageUrl,
    displayOrder,
    isActive,
  ];

  @override
  String toString() {
    return 'UpdateCategoryRequest(name: $name, isActive: $isActive)';
  }
}
