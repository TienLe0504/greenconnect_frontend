/// Response model cho Product từ API
class ProductResponse {
  final String id;
  final String name;
  final String description;
  final CategoryInfo category;
  final SupplierInfo supplier;
  final double price;
  final double? discountPrice;
  final int stockQuantity;
  final bool inStock;
  final bool isOnSale;
  final bool isFeatured;
  final double? rating;
  final int? reviewCount;
  final String? mainImageUrl;
  final List<ProductImageInfo> images;
  final List<ProductVariantInfo> variants;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFavorited;

  const ProductResponse({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.supplier,
    required this.price,
    this.discountPrice,
    required this.stockQuantity,
    required this.inStock,
    required this.isOnSale,
    required this.isFeatured,
    this.rating,
    this.reviewCount,
    this.mainImageUrl,
    required this.images,
    required this.variants,
    required this.createdAt,
    required this.updatedAt,
    this.isFavorited = false,
  });

  /// Parse từ JSON response
  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      category: CategoryInfo.fromJson(json['category'] as Map<String, dynamic>),
      supplier: SupplierInfo.fromJson(json['supplier'] as Map<String, dynamic>),
      price: (json['price'] as num).toDouble(),
      discountPrice: json['discountPrice'] != null
          ? (json['discountPrice'] as num).toDouble()
          : null,
      stockQuantity: json['stockQuantity'] as int? ?? 0,
      inStock: json['inStock'] as bool? ?? false,
      isOnSale: json['isOnSale'] as bool? ?? false,
      isFeatured: json['isFeatured'] as bool? ?? false,
      rating: json['rating'] != null
          ? (json['rating'] as num).toDouble()
          : null,
      reviewCount: json['reviewCount'] as int?,
      mainImageUrl: json['mainImageUrl'] as String?,
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => ProductImageInfo.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      variants:
          (json['variants'] as List<dynamic>?)
              ?.map(
                (e) => ProductVariantInfo.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isFavorited: json['isFavorited'] as bool? ?? false,
    );
  }

  /// Chuyển đổi object thành JSON (cho cache)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category.toJson(),
      'supplier': supplier.toJson(),
      'price': price,
      'discountPrice': discountPrice,
      'stockQuantity': stockQuantity,
      'inStock': inStock,
      'isOnSale': isOnSale,
      'isFeatured': isFeatured,
      'rating': rating,
      'reviewCount': reviewCount,
      'mainImageUrl': mainImageUrl,
      'images': images.map((e) => e.toJson()).toList(),
      'variants': variants.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isFavorited': isFavorited,
    };
  }

  /// Tạo bản sao với wishlist status mới
  ProductResponse copyWith({bool? isFavorited}) {
    return ProductResponse(
      id: id,
      name: name,
      description: description,
      category: category,
      supplier: supplier,
      price: price,
      discountPrice: discountPrice,
      stockQuantity: stockQuantity,
      inStock: inStock,
      isOnSale: isOnSale,
      isFeatured: isFeatured,
      rating: rating,
      reviewCount: reviewCount,
      mainImageUrl: mainImageUrl,
      images: images,
      variants: variants,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isFavorited: isFavorited ?? this.isFavorited,
    );
  }
}

/// Thông tin danh mục sản phẩm
class CategoryInfo {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;

  const CategoryInfo({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
  });

  factory CategoryInfo.fromJson(Map<String, dynamic> json) {
    return CategoryInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
    };
  }
}

/// Thông tin nhà cung cấp
class SupplierInfo {
  final String id;
  final String name;
  final String? logoUrl;
  final String? address;
  final String? phoneNumber;

  const SupplierInfo({
    required this.id,
    required this.name,
    this.logoUrl,
    this.address,
    this.phoneNumber,
  });

  factory SupplierInfo.fromJson(Map<String, dynamic> json) {
    return SupplierInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      logoUrl: json['logoUrl'] as String?,
      address: json['address'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logoUrl': logoUrl,
      'address': address,
      'phoneNumber': phoneNumber,
    };
  }
}

/// Thông tin biến thể sản phẩm
class ProductVariantInfo {
  final String id;
  final String name;
  final String? sku;
  final double price;
  final int stockQuantity;
  final Map<String, dynamic>? attributes;

  const ProductVariantInfo({
    required this.id,
    required this.name,
    this.sku,
    required this.price,
    required this.stockQuantity,
    this.attributes,
  });

  factory ProductVariantInfo.fromJson(Map<String, dynamic> json) {
    return ProductVariantInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      sku: json['sku'] as String?,
      price: (json['price'] as num).toDouble(),
      stockQuantity: json['stockQuantity'] as int? ?? 0,
      attributes: json['attributes'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'price': price,
      'stockQuantity': stockQuantity,
      'attributes': attributes,
    };
  }
}

/// Thông tin hình ảnh sản phẩm
class ProductImageInfo {
  final String id;
  final String imageUrl;
  final bool isPrimary;
  final int displayOrder;

  const ProductImageInfo({
    required this.id,
    required this.imageUrl,
    required this.isPrimary,
    required this.displayOrder,
  });

  factory ProductImageInfo.fromJson(Map<String, dynamic> json) {
    return ProductImageInfo(
      id: json['id'] as String,
      imageUrl: json['imageUrl'] as String,
      isPrimary: json['isPrimary'] as bool? ?? false,
      displayOrder: json['displayOrder'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'isPrimary': isPrimary,
      'displayOrder': displayOrder,
    };
  }
}

/// Page response wrapper
class PageResponse<T> {
  final List<T> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;

  const PageResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
  });

  factory PageResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    // ✅ Xử lý null-safe cho content
    final contentData = json['content'];
    if (contentData == null) {
      throw Exception('PageResponse.content is null');
    }
    if (contentData is! List) {
      throw Exception(
        'PageResponse.content is not a List, got ${contentData.runtimeType}',
      );
    }

    return PageResponse(
      content: contentData
          .map((e) {
            if (e == null) {
              throw Exception('Null item in content list');
            }
            if (e is! Map<String, dynamic>) {
              throw Exception(
                'Content item is not a Map, got ${e.runtimeType}',
              );
            }
            return fromJsonT(e);
          })
          .toList()
          .cast<T>(),
      page: (json['page'] ?? 0) as int,
      size: (json['size'] ?? 0) as int,
      totalElements: (json['totalElements'] ?? 0) as int,
      totalPages: (json['totalPages'] ?? 0) as int,
      hasNext: (json['hasNext'] ?? false) as bool,
      hasPrevious: (json['hasPrevious'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toJson(Map<String, dynamic> Function(T) toJsonT) {
    return {
      'content': content.map((e) => toJsonT(e)).toList(),
      'page': page,
      'size': size,
      'totalElements': totalElements,
      'totalPages': totalPages,
      'hasNext': hasNext,
      'hasPrevious': hasPrevious,
    };
  }
}
