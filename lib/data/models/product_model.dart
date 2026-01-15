import 'package:green_connect/domain/entities/product_entity.dart';

/// Data model for Product (matches backend API response)
/// Expected JSON structure:
/// {
///   "id": "uuid",
///   "name": "Product Name",
///   "description": "...",
///   "slug": "product-slug",
///   "categoryId": "uuid",
///   "categoryName": "Category",
///   "supplierId": "uuid",
///   "supplierName": "Supplier",
///   "isActive": true,
///   "isFeatured": false,
///   "averageRating": 4.5,
///   "reviewCount": 100,
///   "mainImageUrl": "https://...",
///   "createdAt": "2025-01-01T00:00:00Z",
///   "updatedAt": "2025-01-01T00:00:00Z",
///   "defaultVariant": {
///     "id": "uuid",
///     "name": "1kg",
///     "sku": "SKU123",
///     "price": 49.99,
///     "discountPercentage": 10.0,
///     "stockQuantity": 100,
///     "unit": "kg",
///     "isActive": true
///   },
///   "images": ["url1", "url2", ...]
/// }
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.description,
    required super.slug,
    required super.categoryId,
    required super.categoryName,
    required super.supplierId,
    required super.supplierName,
    super.isActive,
    super.isFeatured,
    super.averageRating,
    super.reviewCount,
    super.sellNumber, // ⚡ Số lượng đã bán
    super.mainImageUrl,
    required super.createdAt,
    required super.updatedAt,
    required super.variantId,
    required super.variantName,
    super.sku,
    required super.price,
    super.discountPercentage,
    required super.stockQuantity,
    required super.unit,
    super.variantIsActive,
    super.imageUrls,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Parse default variant
    final variant = json['defaultVariant'] as Map<String, dynamic>? ?? {};

    return ProductModel(
      // Product fields
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      slug: json['slug'] as String,
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String? ?? 'Unknown',
      supplierId: json['supplierId'] as String,
      supplierName: json['supplierName'] as String? ?? 'Unknown',
      isActive: json['isActive'] as bool? ?? true,
      isFeatured: json['isFeatured'] as bool? ?? false,
      averageRating: json['averageRating'] != null
          ? (json['averageRating'] as num).toDouble()
          : 0.0,
      reviewCount: json['reviewCount'] as int? ?? 0,
      mainImageUrl: json['mainImageUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),

      // Default variant fields
      variantId: variant['id'] as String? ?? '',
      variantName: variant['name'] as String? ?? 'Default',
      sku: variant['sku'] as String?,
      price: variant['price'] != null
          ? (variant['price'] as num).toDouble()
          : 0.0,
      discountPercentage: variant['discountPercentage'] != null
          ? (variant['discountPercentage'] as num).toDouble()
          : null,
      stockQuantity: variant['stockQuantity'] as int? ?? 0,
      unit: variant['unit'] as String? ?? '',
      variantIsActive: variant['isActive'] as bool? ?? true,

      // Images
      imageUrls: json['images'] != null
          ? List<String>.from(json['images'] as List)
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'slug': slug,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'supplierId': supplierId,
      'supplierName': supplierName,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'mainImageUrl': mainImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'defaultVariant': {
        'id': variantId,
        'name': variantName,
        'sku': sku,
        'price': price,
        'discountPercentage': discountPercentage,
        'stockQuantity': stockQuantity,
        'unit': unit,
        'isActive': variantIsActive,
      },
      'images': imageUrls,
    };
  }

  Product toEntity() {
    return Product(
      id: id,
      name: name,
      description: description,
      slug: slug,
      categoryId: categoryId,
      categoryName: categoryName,
      supplierId: supplierId,
      supplierName: supplierName,
      isActive: isActive,
      isFeatured: isFeatured,
      averageRating: averageRating,
      reviewCount: reviewCount,
      sellNumber: sellNumber, // ⚡ Map sellNumber
      mainImageUrl: mainImageUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
      variantId: variantId,
      variantName: variantName,
      sku: sku,
      price: price,
      discountPercentage: discountPercentage,
      stockQuantity: stockQuantity,
      unit: unit,
      variantIsActive: variantIsActive,
      imageUrls: imageUrls,
    );
  }
}
