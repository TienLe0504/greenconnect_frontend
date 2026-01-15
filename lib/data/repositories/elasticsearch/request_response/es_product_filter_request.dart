import 'package:green_connect/domain/entities/es_product_entity.dart';

/// 🔍 Elasticsearch Product Filter Request
/// Tương ứng với /search/products/advanced endpoint
class EsProductFilterRequest {
  final String? keyword;
  final List<String>? categoryIds;
  final List<String>? supplierIds;
  final PriceRange? priceRange;
  final bool? inStock;
  final ProductSortType? sortBy;

  const EsProductFilterRequest({
    this.keyword,
    this.categoryIds,
    this.supplierIds,
    this.priceRange,
    this.inStock,
    this.sortBy,
  });

  /// Convert to query parameters
  Map<String, dynamic> toQueryParameters() {
    final Map<String, dynamic> params = {};

    if (keyword != null && keyword!.isNotEmpty) {
      params['keyword'] = keyword;
    }

    if (categoryIds != null && categoryIds!.isNotEmpty) {
      // ✅ Dio sẽ tự động format thành ?categoryIds=id1&categoryIds=id2
      params['categoryIds'] = categoryIds;
    }

    if (supplierIds != null && supplierIds!.isNotEmpty) {
      // ✅ Dio sẽ tự động format thành ?supplierIds=id1&supplierIds=id2
      params['supplierIds'] = supplierIds;
    }

    if (priceRange != null) {
      params['priceRange'] = priceRange!.name.toUpperCase();
    }

    if (inStock != null) {
      params['inStock'] = inStock;
    }

    if (sortBy != null) {
      params['sortBy'] = sortBy!.name.toUpperCase();
    }

    return params;
  }

  EsProductFilterRequest copyWith({
    String? keyword,
    List<String>? categoryIds,
    List<String>? supplierIds,
    PriceRange? priceRange,
    bool? inStock,
    ProductSortType? sortBy,
  }) {
    return EsProductFilterRequest(
      keyword: keyword ?? this.keyword,
      categoryIds: categoryIds ?? this.categoryIds,
      supplierIds: supplierIds ?? this.supplierIds,
      priceRange: priceRange ?? this.priceRange,
      inStock: inStock ?? this.inStock,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  @override
  String toString() {
    return 'EsProductFilterRequest(keyword: $keyword, categoryIds: $categoryIds, supplierIds: $supplierIds, priceRange: $priceRange, inStock: $inStock, sortBy: $sortBy)';
  }
}

/// 🔍 Price Range Enum (đồng bộ với backend)
enum PriceRange {
  ALL,
  UNDER_100K,
  FROM_100K_TO_200K,
  FROM_200K_TO_500K,
  FROM_500K_TO_1M,
  FROM_1M_TO_3M,
  OVER_3M,
}

/// 🔍 Product Sort Type Enum (đồng bộ với backend)
enum ProductSortType {
  PRICE_ASC,
  PRICE_DESC,
  NAME_ASC,
  NAME_DESC,
  NEWEST,
  OLDEST,
  RATING_ASC,
  RATING_DESC,
}

/// 🔍 Page Elasticsearch Product Response
class PageEsProductResponse {
  final List<EsProductEntity> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;
  final bool isFirst;
  final bool isLast;

  const PageEsProductResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
    required this.isFirst,
    required this.isLast,
  });

  /// Parse từ JSON (Spring Boot Page response format)
  factory PageEsProductResponse.fromJson(Map<String, dynamic> json) {
    final contentList =
        (json['content'] as List?)
            ?.map((item) => _parseEsProduct(item as Map<String, dynamic>))
            .toList() ??
        [];

    return PageEsProductResponse(
      content: contentList,
      page: (json['number'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 20,
      totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      hasNext: json['last'] == false,
      hasPrevious: json['first'] == false,
      isFirst: json['first'] ?? true,
      isLast: json['last'] ?? true,
    );
  }

  /// Parse EsProduct từ JSON
  static EsProductEntity _parseEsProduct(Map<String, dynamic> json) {
    return EsProductEntity(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      slug: json['slug'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      isFeatured: json['isFeatured'] as bool? ?? false,
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      reviewCount: (json['reviewCount'] as num?)?.toInt(),
      sellNumber:
          (json['sellNumber'] as num?)?.toInt() ??
          (json['sell_number'] as num?)
              ?.toInt(), // ⚡ Parse sellNumber từ Elasticsearch
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
      categoryId: json['categoryId'] as String?,
      categoryName: json['categoryName'] as String?,
      categoryImageUrl: json['categoryImageUrl'] as String?,
      categoryDisplayOrder: (json['categoryDisplayOrder'] as num?)?.toInt(),
      categoryIsActive: json['categoryIsActive'] as bool?,
      supplierId: json['supplierId'] as String?,
      supplierName: json['supplierName'] as String?,
      supplierEmail: json['supplierEmail'] as String?,
      supplierPhone: json['supplierPhone'] as String?,
      supplierLogoUrl: json['supplierLogoUrl'] as String?,
      supplierIsActive: json['supplierIsActive'] as bool?,
      variants:
          (json['variants'] as List?)
              ?.map((v) => _parseVariant(v as Map<String, dynamic>))
              .toList() ??
          [],
      images:
          (json['images'] as List?)
              ?.map((i) => _parseImage(i as Map<String, dynamic>))
              .toList() ??
          [],
      minPrice: (json['minPrice'] as num?)?.toDouble(),
      maxPrice: (json['maxPrice'] as num?)?.toDouble(),
      minDiscountedPrice: (json['minDiscountedPrice'] as num?)?.toDouble(),
      maxDiscountedPrice: (json['maxDiscountedPrice'] as num?)?.toDouble(),
      defaultPrice: (json['defaultPrice'] as num?)?.toDouble(),
      defaultDiscountedPrice: (json['defaultDiscountedPrice'] as num?)
          ?.toDouble(),
      totalStock: (json['totalStock'] as num?)?.toInt(),
      inStock: json['inStock'] as bool? ?? false,
      mainImageUrl: json['mainImageUrl'] as String?,
      searchText: json['searchText'] as String?,
    );
  }

  /// Parse EsProductVariant từ JSON
  static EsProductVariantEntity _parseVariant(Map<String, dynamic> json) {
    return EsProductVariantEntity(
      id: json['id'] as String?,
      sku: json['sku'] as String?,
      size: json['size'] as String?,
      color: json['color'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      discountedPrice: (json['discountedPrice'] as num?)?.toDouble(),
      stockQuantity: (json['stockQuantity'] as num?)?.toInt(),
      isDefault: json['isDefault'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      variantImageUrl: json['variantImageUrl'] as String?,
    );
  }

  /// Parse EsProductImage từ JSON
  static EsProductImageEntity _parseImage(Map<String, dynamic> json) {
    return EsProductImageEntity(
      id: json['id'] as String?,
      imageUrl: json['imageUrl'] as String?,
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      isMain: json['isMain'] as bool? ?? false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'content': content.map((e) => _esProductToJson(e)).toList(),
      'number': page,
      'size': size,
      'totalElements': totalElements,
      'totalPages': totalPages,
      'last': !hasNext,
      'first': !hasPrevious,
    };
  }

  static Map<String, dynamic> _esProductToJson(EsProductEntity product) {
    return {
      'id': product.id,
      'name': product.name,
      'description': product.description,
      'slug': product.slug,
      'isActive': product.isActive,
      'isFeatured': product.isFeatured,
      'averageRating': product.averageRating,
      'reviewCount': product.reviewCount,
      'sellNumber': product.sellNumber, // ⚡ Thêm sellNumber vào JSON
      'createdAt': product.createdAt?.toIso8601String(),
      'updatedAt': product.updatedAt?.toIso8601String(),
      'categoryId': product.categoryId,
      'categoryName': product.categoryName,
      'categoryImageUrl': product.categoryImageUrl,
      'categoryDisplayOrder': product.categoryDisplayOrder,
      'categoryIsActive': product.categoryIsActive,
      'supplierId': product.supplierId,
      'supplierName': product.supplierName,
      'supplierEmail': product.supplierEmail,
      'supplierPhone': product.supplierPhone,
      'supplierLogoUrl': product.supplierLogoUrl,
      'supplierIsActive': product.supplierIsActive,
      'variants': product.variants.map((v) => _variantToJson(v)).toList(),
      'images': product.images.map((i) => _imageToJson(i)).toList(),
      'minPrice': product.minPrice,
      'maxPrice': product.maxPrice,
      'minDiscountedPrice': product.minDiscountedPrice,
      'maxDiscountedPrice': product.maxDiscountedPrice,
      'defaultPrice': product.defaultPrice,
      'defaultDiscountedPrice': product.defaultDiscountedPrice,
      'totalStock': product.totalStock,
      'inStock': product.inStock,
      'mainImageUrl': product.mainImageUrl,
      'searchText': product.searchText,
    };
  }

  static Map<String, dynamic> _variantToJson(EsProductVariantEntity variant) {
    return {
      'id': variant.id,
      'sku': variant.sku,
      'size': variant.size,
      'color': variant.color,
      'price': variant.price,
      'discountedPrice': variant.discountedPrice,
      'stockQuantity': variant.stockQuantity,
      'isDefault': variant.isDefault,
      'isActive': variant.isActive,
      'variantImageUrl': variant.variantImageUrl,
    };
  }

  static Map<String, dynamic> _imageToJson(EsProductImageEntity image) {
    return {
      'id': image.id,
      'imageUrl': image.imageUrl,
      'displayOrder': image.displayOrder,
      'isMain': image.isMain,
    };
  }
}
