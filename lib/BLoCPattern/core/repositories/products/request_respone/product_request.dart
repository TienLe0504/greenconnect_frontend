import 'package:equatable/equatable.dart';

/// ➕ Create Product Request - Request tạo sản phẩm mới
///
/// Tương ứng với CreateProductRequest.java
class CreateProductRequest extends Equatable {
  final String categoryId; // UUID as String
  final String supplierId; // UUID as String
  final String name;
  final String? description;
  final String? slug; // Optional, auto-generate từ name nếu null
  final bool isActive;
  final bool isFeatured;
  final String? mainImageUrl; // Main image URL cached field
  final List<CreateProductImageRequest> images;
  final List<CreateProductVariantRequest> variants;

  const CreateProductRequest({
    required this.categoryId,
    required this.supplierId,
    required this.name,
    this.description,
    this.slug,
    this.isActive = true,
    this.isFeatured = false,
    this.mainImageUrl,
    this.images = const [],
    required this.variants,
  });

  /// Validation
  String? validate() {
    if (name.trim().isEmpty) {
      return 'Tên sản phẩm không được để trống';
    }
    if (name.length > 255) {
      return 'Tên sản phẩm không được vượt quá 255 ký tự';
    }
    if (description != null && description!.length > 2000) {
      return 'Mô tả không được vượt quá 2000 ký tự';
    }
    if (slug != null && slug!.length > 255) {
      return 'Slug không được vượt quá 255 ký tự';
    }
    if (mainImageUrl != null && mainImageUrl!.length > 255) {
      return 'URL ảnh chính không được vượt quá 255 ký tự';
    }
    if (variants.isEmpty) {
      return 'Sản phẩm phải có ít nhất 1 variant';
    }

    // Validate variants
    for (var i = 0; i < variants.length; i++) {
      final variantError = variants[i].validate();
      if (variantError != null) {
        return 'Variant ${i + 1}: $variantError';
      }
    }

    // Validate images
    for (var i = 0; i < images.length; i++) {
      final imageError = images[i].validate();
      if (imageError != null) {
        return 'Image ${i + 1}: $imageError';
      }
    }

    return null;
  }

  factory CreateProductRequest.fromJson(Map<String, dynamic> json) {
    return CreateProductRequest(
      categoryId:
          json['category_id'] as String? ?? json['categoryId'] as String? ?? '',
      supplierId:
          json['supplier_id'] as String? ?? json['supplierId'] as String? ?? '',
      name: json['name'] as String,
      description: json['description'] as String?,
      slug: json['slug'] as String?,
      isActive: json['is_active'] as bool? ?? json['isActive'] as bool? ?? true,
      isFeatured:
          json['is_featured'] as bool? ?? json['isFeatured'] as bool? ?? false,
      mainImageUrl:
          json['main_image_url'] as String? ?? json['mainImageUrl'] as String?,
      images: json['images'] != null
          ? (json['images'] as List)
                .map(
                  (i) => CreateProductImageRequest.fromJson(
                    i as Map<String, dynamic>,
                  ),
                )
                .toList()
          : [],
      variants: json['variants'] != null
          ? (json['variants'] as List)
                .map(
                  (v) => CreateProductVariantRequest.fromJson(
                    v as Map<String, dynamic>,
                  ),
                )
                .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId, // ✅ camelCase for backend
      'supplierId': supplierId, // ✅ camelCase for backend
      'name': name,
      'description': description,
      'slug': slug,
      'isActive': isActive, // ✅ camelCase for backend
      'isFeatured': isFeatured, // ✅ camelCase for backend
      'mainImageUrl': mainImageUrl, // ✅ camelCase for backend
      'images': images.map((i) => i.toJson()).toList(),
      'variants': variants.map((v) => v.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
    categoryId,
    supplierId,
    name,
    description,
    slug,
    isActive,
    isFeatured,
    mainImageUrl,
    images,
    variants,
  ];
}

/// 🎯 Create Product Variant Request - Request tạo variant
class CreateProductVariantRequest extends Equatable {
  final String name;
  final String? sku; // Optional, auto-generate nếu null
  final double price;
  final double? discountPercentage; // % giảm giá (0-100)
  final int stockQuantity;
  final String unit;
  final bool isActive;
  final bool isDefault;

  const CreateProductVariantRequest({
    required this.name,
    this.sku,
    required this.price,
    this.discountPercentage,
    required this.stockQuantity,
    required this.unit,
    this.isActive = true,
    this.isDefault = false,
  });

  /// Validation
  String? validate() {
    if (name.trim().isEmpty) {
      return 'Tên variant không được để trống';
    }
    if (name.length > 255) {
      return 'Tên variant không được vượt quá 255 ký tự';
    }
    if (sku != null && sku!.length > 100) {
      return 'SKU không được vượt quá 100 ký tự';
    }
    if (price <= 0) {
      return 'Giá phải lớn hơn 0';
    }
    if (discountPercentage != null &&
        (discountPercentage! < 0 || discountPercentage! > 100)) {
      return 'Phần trăm giảm giá phải từ 0 đến 100';
    }
    if (stockQuantity < 0) {
      return 'Số lượng tồn kho không được âm';
    }
    if (unit.trim().isEmpty) {
      return 'Đơn vị không được để trống';
    }
    if (unit.length > 50) {
      return 'Đơn vị không được vượt quá 50 ký tự';
    }
    return null;
  }

  factory CreateProductVariantRequest.fromJson(Map<String, dynamic> json) {
    return CreateProductVariantRequest(
      name: json['name'] as String,
      sku: json['sku'] as String?,
      price: _parseDouble(json['price']),
      discountPercentage: _parseDouble(
        json['discount_percentage'] ?? json['discountPercentage'],
      ),
      stockQuantity:
          json['stock_quantity'] as int? ?? json['stockQuantity'] as int? ?? 0,
      unit: json['unit'] as String,
      isActive: json['is_active'] as bool? ?? json['isActive'] as bool? ?? true,
      isDefault:
          json['is_default'] as bool? ?? json['isDefault'] as bool? ?? false,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sku': sku,
      'price': price,
      'discountPercentage': discountPercentage, // ✅ camelCase
      'stockQuantity': stockQuantity, // ✅ camelCase
      'unit': unit,
      'isActive': isActive, // ✅ camelCase
      'isDefault': isDefault, // ✅ camelCase
    };
  }

  @override
  List<Object?> get props => [
    name,
    sku,
    price,
    discountPercentage,
    stockQuantity,
    unit,
    isActive,
    isDefault,
  ];
}

/// 📸 Create Product Image Request - Request tạo image
class CreateProductImageRequest extends Equatable {
  final String mediaType; // IMAGE hoặc VIDEO
  final String mediaUrl;
  final int displayOrder;

  const CreateProductImageRequest({
    required this.mediaType,
    required this.mediaUrl,
    this.displayOrder = 0,
  });

  /// Validation
  String? validate() {
    if (mediaType.trim().isEmpty) {
      return 'Media type không được để trống';
    }
    if (mediaUrl.trim().isEmpty) {
      return 'URL media không được để trống';
    }
    if (mediaUrl.length > 255) {
      return 'URL media không được vượt quá 255 ký tự';
    }
    if (displayOrder < 0) {
      return 'Thứ tự hiển thị không được âm';
    }
    return null;
  }

  factory CreateProductImageRequest.fromJson(Map<String, dynamic> json) {
    return CreateProductImageRequest(
      mediaType:
          json['media_type'] as String? ??
          json['mediaType'] as String? ??
          'IMAGE',
      mediaUrl:
          json['media_url'] as String? ?? json['mediaUrl'] as String? ?? '',
      displayOrder:
          json['display_order'] as int? ?? json['displayOrder'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mediaType': mediaType, // ✅ camelCase
      'mediaUrl': mediaUrl, // ✅ camelCase
      'displayOrder': displayOrder, // ✅ camelCase
    };
  }

  @override
  List<Object?> get props => [mediaType, mediaUrl, displayOrder];
}
