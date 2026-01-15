import 'package:equatable/equatable.dart';

/// ✏️ Update Product Request - Request cập nhật sản phẩm
///
/// Tương ứng với UpdateProductRequest.java
class UpdateProductRequest extends Equatable {
  final String? name;
  final String? description;
  final String? slug;
  final bool? isActive;
  final bool? isFeatured;
  final String? categoryId; // UUID as String
  final String? supplierId; // UUID as String
  final String? mainImageUrl;
  final List<UpdateProductImageRequest>? images;
  final List<UpdateProductVariantRequest>? variants;

  const UpdateProductRequest({
    this.name,
    this.description,
    this.slug,
    this.isActive,
    this.isFeatured,
    this.categoryId,
    this.supplierId,
    this.mainImageUrl,
    this.images,
    this.variants,
  });

  /// Validation
  String? validate() {
    if (name != null && name!.trim().isEmpty) {
      return 'Tên sản phẩm không được để trống';
    }
    if (name != null && name!.length > 255) {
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

    // Validate variants
    if (variants != null) {
      for (var i = 0; i < variants!.length; i++) {
        final variantError = variants![i].validate();
        if (variantError != null) {
          return 'Variant ${i + 1}: $variantError';
        }
      }
    }

    // Validate images
    if (images != null) {
      for (var i = 0; i < images!.length; i++) {
        final imageError = images![i].validate();
        if (imageError != null) {
          return 'Image ${i + 1}: $imageError';
        }
      }
    }

    return null;
  }

  factory UpdateProductRequest.fromJson(Map<String, dynamic> json) {
    return UpdateProductRequest(
      name: json['name'] as String?,
      description: json['description'] as String?,
      slug: json['slug'] as String?,
      isActive: json['is_active'] as bool? ?? json['isActive'] as bool?,
      isFeatured: json['is_featured'] as bool? ?? json['isFeatured'] as bool?,
      categoryId:
          json['category_id'] as String? ?? json['categoryId'] as String?,
      supplierId:
          json['supplier_id'] as String? ?? json['supplierId'] as String?,
      mainImageUrl:
          json['main_image_url'] as String? ?? json['mainImageUrl'] as String?,
      images: json['images'] != null
          ? (json['images'] as List)
                .map(
                  (i) => UpdateProductImageRequest.fromJson(
                    i as Map<String, dynamic>,
                  ),
                )
                .toList()
          : null,
      variants: json['variants'] != null
          ? (json['variants'] as List)
                .map(
                  (v) => UpdateProductVariantRequest.fromJson(
                    v as Map<String, dynamic>,
                  ),
                )
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    if (name != null) json['name'] = name;
    if (description != null) json['description'] = description;
    if (slug != null) json['slug'] = slug;
    if (isActive != null) json['isActive'] = isActive; // ✅ camelCase
    if (isFeatured != null) json['isFeatured'] = isFeatured; // ✅ camelCase
    if (categoryId != null) json['categoryId'] = categoryId; // ✅ camelCase
    if (supplierId != null) json['supplierId'] = supplierId; // ✅ camelCase
    if (mainImageUrl != null)
      json['mainImageUrl'] = mainImageUrl; // ✅ camelCase
    if (images != null)
      json['images'] = images!.map((i) => i.toJson()).toList();
    if (variants != null)
      json['variants'] = variants!.map((v) => v.toJson()).toList();

    return json;
  }

  @override
  List<Object?> get props => [
    name,
    description,
    slug,
    isActive,
    isFeatured,
    categoryId,
    supplierId,
    mainImageUrl,
    images,
    variants,
  ];
}

/// 🎯 Update Product Variant Request - Request cập nhật variant
class UpdateProductVariantRequest extends Equatable {
  final String? id; // UUID as String - null = tạo mới, có id = update
  final String? name;
  final String? sku;
  final double? price;
  final double? discountPercentage;
  final int? stockQuantity;
  final String? unit;
  final bool? isActive;
  final bool? isDefault;
  final bool toDelete; // Flag để xóa variant

  const UpdateProductVariantRequest({
    this.id,
    this.name,
    this.sku,
    this.price,
    this.discountPercentage,
    this.stockQuantity,
    this.unit,
    this.isActive,
    this.isDefault,
    this.toDelete = false,
  });

  /// Validation
  String? validate() {
    if (toDelete) return null; // Skip validation if deleting

    if (name != null && name!.trim().isEmpty) {
      return 'Tên variant không được để trống';
    }
    if (name != null && name!.length > 255) {
      return 'Tên variant không được vượt quá 255 ký tự';
    }
    if (sku != null && sku!.length > 100) {
      return 'SKU không được vượt quá 100 ký tự';
    }
    if (price != null && price! <= 0) {
      return 'Giá phải lớn hơn 0';
    }
    if (discountPercentage != null &&
        (discountPercentage! < 0 || discountPercentage! > 100)) {
      return 'Phần trăm giảm giá phải từ 0 đến 100';
    }
    if (stockQuantity != null && stockQuantity! < 0) {
      return 'Số lượng tồn kho không được âm';
    }
    if (unit != null && unit!.trim().isEmpty) {
      return 'Đơn vị không được để trống';
    }
    if (unit != null && unit!.length > 50) {
      return 'Đơn vị không được vượt quá 50 ký tự';
    }
    return null;
  }

  factory UpdateProductVariantRequest.fromJson(Map<String, dynamic> json) {
    return UpdateProductVariantRequest(
      id: json['id'] as String?,
      name: json['name'] as String?,
      sku: json['sku'] as String?,
      price: _parseDouble(json['price']),
      discountPercentage: _parseDouble(
        json['discount_percentage'] ?? json['discountPercentage'],
      ),
      stockQuantity:
          json['stock_quantity'] as int? ?? json['stockQuantity'] as int?,
      unit: json['unit'] as String?,
      isActive: json['is_active'] as bool? ?? json['isActive'] as bool?,
      isDefault: json['is_default'] as bool? ?? json['isDefault'] as bool?,
      toDelete:
          json['to_delete'] as bool? ?? json['toDelete'] as bool? ?? false,
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    if (id != null) json['id'] = id;
    if (name != null) json['name'] = name;
    if (sku != null) json['sku'] = sku;
    if (price != null) json['price'] = price;
    if (discountPercentage != null)
      json['discountPercentage'] = discountPercentage; // ✅ camelCase
    if (stockQuantity != null)
      json['stockQuantity'] = stockQuantity; // ✅ camelCase
    if (unit != null) json['unit'] = unit;
    if (isActive != null) json['isActive'] = isActive; // ✅ camelCase
    if (isDefault != null) json['isDefault'] = isDefault; // ✅ camelCase
    json['toDelete'] = toDelete; // ✅ camelCase

    return json;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    sku,
    price,
    discountPercentage,
    stockQuantity,
    unit,
    isActive,
    isDefault,
    toDelete,
  ];
}

/// 📸 Update Product Image Request - Request cập nhật image
class UpdateProductImageRequest extends Equatable {
  final String? id; // UUID as String - null = tạo mới, có id = update
  final String? mediaType;
  final String? mediaUrl;
  final int? displayOrder;
  final bool? isMain;
  final bool toDelete; // Flag để xóa image

  const UpdateProductImageRequest({
    this.id,
    this.mediaType,
    this.mediaUrl,
    this.displayOrder,
    this.isMain,
    this.toDelete = false,
  });

  /// Validation
  String? validate() {
    if (toDelete) return null; // Skip validation if deleting

    if (mediaType != null && mediaType!.trim().isEmpty) {
      return 'Media type không được để trống';
    }
    if (mediaType != null && mediaType!.length > 10) {
      return 'Media type không hợp lệ';
    }
    if (mediaUrl != null && mediaUrl!.trim().isEmpty) {
      return 'URL media không được để trống';
    }
    if (mediaUrl != null && mediaUrl!.length > 255) {
      return 'URL media không được vượt quá 255 ký tự';
    }
    if (displayOrder != null && displayOrder! < 0) {
      return 'Thứ tự hiển thị không được âm';
    }
    return null;
  }

  factory UpdateProductImageRequest.fromJson(Map<String, dynamic> json) {
    return UpdateProductImageRequest(
      id: json['id'] as String?,
      mediaType: json['media_type'] as String? ?? json['mediaType'] as String?,
      mediaUrl: json['media_url'] as String? ?? json['mediaUrl'] as String?,
      displayOrder:
          json['display_order'] as int? ?? json['displayOrder'] as int?,
      isMain: json['is_main'] as bool? ?? json['isMain'] as bool?,
      toDelete:
          json['to_delete'] as bool? ?? json['toDelete'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    if (id != null) json['id'] = id;
    if (mediaType != null) json['mediaType'] = mediaType; // ✅ camelCase
    if (mediaUrl != null) json['mediaUrl'] = mediaUrl; // ✅ camelCase
    if (displayOrder != null)
      json['displayOrder'] = displayOrder; // ✅ camelCase
    if (isMain != null) json['isMain'] = isMain; // ✅ camelCase
    json['toDelete'] = toDelete; // ✅ camelCase

    return json;
  }

  @override
  List<Object?> get props => [
    id,
    mediaType,
    mediaUrl,
    displayOrder,
    isMain,
    toDelete,
  ];
}
