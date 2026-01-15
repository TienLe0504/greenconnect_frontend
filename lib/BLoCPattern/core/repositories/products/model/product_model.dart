import 'package:equatable/equatable.dart';
import 'product_image.dart';
import 'product_variant_model.dart';

/// 📦 Product Model - Sản phẩm chính
///
/// Tương ứng với Product Entity trong Java
class ProductModel extends Equatable {
  final String id; // UUID as String
  final String categoryId; // UUID as String
  final String supplierId; // UUID as String
  final String name;
  final String? description;
  final String slug;
  final bool isActive;
  final bool isFeatured;
  final double averageRating; // BigDecimal -> double
  final int reviewCount;
  final String? mainImageUrl; // Cache ảnh chính
  final int sellNumber; // Số lượt bán
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Relationships (nested objects)
  final List<ProductVariantModel> variants;
  final List<ProductImageModel> images;

  // Calculated fields (từ variants)
  final double? minValue; // Min price sau discount
  final double? maxValue; // Max price sau discount

  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.supplierId,
    required this.name,
    this.description,
    required this.slug,
    this.isActive = true,
    this.isFeatured = false,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.mainImageUrl,
    this.sellNumber = 0,
    this.createdAt,
    this.updatedAt,
    this.variants = const [],
    this.images = const [],
    this.minValue,
    this.maxValue,
  });

  /// Factory constructor from JSON
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      categoryId:
          json['category_id'] as String? ?? json['categoryId'] as String? ?? '',
      supplierId:
          json['supplier_id'] as String? ?? json['supplierId'] as String? ?? '',
      name: json['name'] as String,
      description: json['description'] as String?,
      slug: json['slug'] as String,
      isActive: json['is_active'] as bool? ?? json['isActive'] as bool? ?? true,
      isFeatured:
          json['is_featured'] as bool? ?? json['isFeatured'] as bool? ?? false,
      averageRating: _parseDouble(
        json['average_rating'] ?? json['averageRating'],
      ),
      reviewCount:
          json['review_count'] as int? ?? json['reviewCount'] as int? ?? 0,
      mainImageUrl:
          json['main_image_url'] as String? ?? json['mainImageUrl'] as String?,
      sellNumber:
          json['sell_number'] as int? ?? json['sellNumber'] as int? ?? 0,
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
      variants: json['variants'] != null
          ? (json['variants'] as List)
                .map(
                  (v) =>
                      ProductVariantModel.fromJson(v as Map<String, dynamic>),
                )
                .toList()
          : json['product_variants'] != null
          ? (json['product_variants'] as List)
                .map(
                  (v) =>
                      ProductVariantModel.fromJson(v as Map<String, dynamic>),
                )
                .toList()
          : [],
      images: json['images'] != null
          ? (json['images'] as List)
                .map(
                  (i) => ProductImageModel.fromJson(i as Map<String, dynamic>),
                )
                .toList()
          : json['product_images'] != null
          ? (json['product_images'] as List)
                .map(
                  (i) => ProductImageModel.fromJson(i as Map<String, dynamic>),
                )
                .toList()
          : [],
      minValue: _parseDouble(json['min_value'] ?? json['minValue']),
      maxValue: _parseDouble(json['max_value'] ?? json['maxValue']),
    );
  }

  /// Helper: Parse double from various types
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'supplier_id': supplierId,
      'name': name,
      'description': description,
      'slug': slug,
      'is_active': isActive,
      'is_featured': isFeatured,
      'average_rating': averageRating,
      'review_count': reviewCount,
      'main_image_url': mainImageUrl,
      'sell_number': sellNumber,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'variants': variants.map((v) => v.toJson()).toList(),
      'images': images.map((i) => i.toJson()).toList(),
      if (minValue != null) 'min_value': minValue,
      if (maxValue != null) 'max_value': maxValue,
    };
  }

  /// Lấy ảnh chính - ưu tiên cached field, fallback sang images list
  String? getMainImageUrlResolved() {
    // Ưu tiên cached value
    if (mainImageUrl != null && mainImageUrl!.isNotEmpty) {
      return mainImageUrl;
    }

    // Fallback: tìm trong images
    if (images.isEmpty) {
      return null;
    }

    // Tìm ảnh có isMain = true
    final mainImage = images.where((img) => img.isMain).firstOrNull;
    if (mainImage != null) {
      return mainImage.mediaUrl;
    }

    // Fallback: lấy ảnh có displayOrder nhỏ nhất
    final sortedImages = [...images]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return sortedImages.firstOrNull?.mediaUrl;
  }

  /// Lấy default variant (variant có isDefault = true)
  ProductVariantModel? getDefaultVariant() {
    if (variants.isEmpty) return null;

    final defaultVariant = variants.where((v) => v.isDefault).firstOrNull;
    return defaultVariant ?? variants.first;
  }

  /// Copy with
  ProductModel copyWith({
    String? id,
    String? categoryId,
    String? supplierId,
    String? name,
    String? description,
    String? slug,
    bool? isActive,
    bool? isFeatured,
    double? averageRating,
    int? reviewCount,
    String? mainImageUrl,
    int? sellNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ProductVariantModel>? variants,
    List<ProductImageModel>? images,
    double? minValue,
    double? maxValue,
  }) {
    return ProductModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      supplierId: supplierId ?? this.supplierId,
      name: name ?? this.name,
      description: description ?? this.description,
      slug: slug ?? this.slug,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      averageRating: averageRating ?? this.averageRating,
      reviewCount: reviewCount ?? this.reviewCount,
      mainImageUrl: mainImageUrl ?? this.mainImageUrl,
      sellNumber: sellNumber ?? this.sellNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      variants: variants ?? this.variants,
      images: images ?? this.images,
      minValue: minValue ?? this.minValue,
      maxValue: maxValue ?? this.maxValue,
    );
  }

  @override
  List<Object?> get props => [
    id,
    categoryId,
    supplierId,
    name,
    description,
    slug,
    isActive,
    isFeatured,
    averageRating,
    reviewCount,
    mainImageUrl,
    sellNumber,
    createdAt,
    updatedAt,
    variants,
    images,
    minValue,
    maxValue,
  ];

  @override
  String toString() {
    return 'ProductModel(id: $id, name: $name, slug: $slug, variants: ${variants.length}, images: ${images.length})';
  }
}

// Extension để hỗ trợ firstOrNull (nếu chưa có trong Dart version hiện tại)
extension IterableExtension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
