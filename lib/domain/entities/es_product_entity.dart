import 'package:equatable/equatable.dart';

/// 🔍 Elasticsearch Product Entity
/// Đồng bộ với EsProduct.java từ backend
class EsProductEntity extends Equatable {
  final String id;

  // ===== BASIC PRODUCT INFO =====
  final String name;
  final String? description;
  final String? slug;
  final bool isActive;
  final bool isFeatured;
  final double? averageRating;
  final int? reviewCount;
  final int? sellNumber; // ⚡ Số lượng đã bán
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // ===== CATEGORY INFO =====
  final String? categoryId;
  final String? categoryName;
  final String? categoryImageUrl;
  final int? categoryDisplayOrder;
  final bool? categoryIsActive;

  // ===== SUPPLIER INFO =====
  final String? supplierId;
  final String? supplierName;
  final String? supplierEmail;
  final String? supplierPhone;
  final String? supplierLogoUrl;
  final bool? supplierIsActive;

  // ===== VARIANTS INFO =====
  final List<EsProductVariantEntity> variants;

  // ===== IMAGES INFO =====
  final List<EsProductImageEntity> images;

  // ===== COMPUTED FIELDS =====
  final double? minPrice;
  final double? maxPrice;
  final double? minDiscountedPrice;
  final double? maxDiscountedPrice;
  final double? defaultPrice;
  final double? defaultDiscountedPrice;
  final int? totalStock;
  final bool inStock;
  final String? mainImageUrl;

  // ===== SEARCH OPTIMIZATION =====
  final String? searchText;

  const EsProductEntity({
    required this.id,
    required this.name,
    this.description,
    this.slug,
    this.isActive = true,
    this.isFeatured = false,
    this.averageRating,
    this.reviewCount,
    this.sellNumber, // ⚡ Số lượng đã bán
    this.createdAt,
    this.updatedAt,
    this.categoryId,
    this.categoryName,
    this.categoryImageUrl,
    this.categoryDisplayOrder,
    this.categoryIsActive,
    this.supplierId,
    this.supplierName,
    this.supplierEmail,
    this.supplierPhone,
    this.supplierLogoUrl,
    this.supplierIsActive,
    this.variants = const [],
    this.images = const [],
    this.minPrice,
    this.maxPrice,
    this.minDiscountedPrice,
    this.maxDiscountedPrice,
    this.defaultPrice,
    this.defaultDiscountedPrice,
    this.totalStock,
    this.inStock = false,
    this.mainImageUrl,
    this.searchText,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    slug,
    isActive,
    isFeatured,
    averageRating,
    reviewCount,
    sellNumber, // ⚡ Thêm sellNumber vào props
    createdAt,
    updatedAt,
    categoryId,
    categoryName,
    categoryImageUrl,
    categoryDisplayOrder,
    categoryIsActive,
    supplierId,
    supplierName,
    supplierEmail,
    supplierPhone,
    supplierLogoUrl,
    supplierIsActive,
    variants,
    images,
    minPrice,
    maxPrice,
    minDiscountedPrice,
    maxDiscountedPrice,
    defaultPrice,
    defaultDiscountedPrice,
    totalStock,
    inStock,
    mainImageUrl,
    searchText,
  ];
}

/// 🔍 Elasticsearch Product Variant Entity
class EsProductVariantEntity extends Equatable {
  final String? id;
  final String? sku;
  final String? size;
  final String? color;
  final double? price;
  final double? discountedPrice;
  final int? stockQuantity;
  final bool isDefault;
  final bool isActive;
  final String? variantImageUrl;

  const EsProductVariantEntity({
    this.id,
    this.sku,
    this.size,
    this.color,
    this.price,
    this.discountedPrice,
    this.stockQuantity,
    this.isDefault = false,
    this.isActive = true,
    this.variantImageUrl,
  });

  @override
  List<Object?> get props => [
    id,
    sku,
    size,
    color,
    price,
    discountedPrice,
    stockQuantity,
    isDefault,
    isActive,
    variantImageUrl,
  ];
}

/// 🔍 Elasticsearch Product Image Entity
class EsProductImageEntity extends Equatable {
  final String? id;
  final String? imageUrl;
  final int displayOrder;
  final bool isMain;

  const EsProductImageEntity({
    this.id,
    this.imageUrl,
    this.displayOrder = 0,
    this.isMain = false,
  });

  @override
  List<Object?> get props => [id, imageUrl, displayOrder, isMain];
}
