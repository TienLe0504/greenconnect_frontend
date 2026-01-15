import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';

/// Domain entity representing a product (matches backend Product + default ProductVariant)
class Product extends Equatable {
  // From Product table
  final String id;
  final String name;
  final String description;
  final String slug;
  final String categoryId;
  final String categoryName;
  final String supplierId;
  final String supplierName;
  final bool isActive;
  final bool isFeatured; // Backend: is_featured (replaces isHot)
  final double averageRating; // Backend: average_rating (already calculated)
  final int reviewCount; // Backend: review_count
  final int? sellNumber; // Backend: sell_number (⚡ Số lượng đã bán)
  final String? mainImageUrl; // Backend: main_image_url (cached)
  final DateTime createdAt;
  final DateTime updatedAt;

  // From default ProductVariant
  final String variantId;
  final String variantName;
  final String? sku;
  final double price; // Backend: ProductVariant.price
  final double?
  discountPercentage; // Backend: ProductVariant.discount_percentage
  final int stockQuantity; // Backend: ProductVariant.stock_quantity
  final String unit; // Backend: ProductVariant.unit (kg, piece, pack)
  final bool variantIsActive;

  // Additional images (from ProductImage table)
  final List<String> imageUrls;

  // ✅ Top review (for top-rated products)
  final TopReviewInfo? topReview;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.slug,
    required this.categoryId,
    required this.categoryName,
    required this.supplierId,
    required this.supplierName,
    this.isActive = true,
    this.isFeatured = false,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.sellNumber, // ⚡ Số lượng đã bán (nullable)
    this.mainImageUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.variantId,
    required this.variantName,
    this.sku,
    required this.price,
    this.discountPercentage,
    required this.stockQuantity,
    required this.unit,
    this.variantIsActive = true,
    this.imageUrls = const [],
    this.topReview,
  });

  // Computed properties

  /// Get discounted price (final price after discount)
  /// Backend logic: ProductVariant.getDiscountedPrice()
  double get discountedPrice {
    if (discountPercentage == null || discountPercentage! <= 0) {
      return price;
    }
    return price - (price * discountPercentage! / 100);
  }

  /// Get discount amount in currency
  double get discountAmount {
    if (discountPercentage == null || discountPercentage! <= 0) {
      return 0;
    }
    return price * discountPercentage! / 100;
  }

  /// Check if product has discount
  bool get hasDiscount => discountPercentage != null && discountPercentage! > 0;

  /// Check if product is in stock
  bool get inStock => stockQuantity > 0;

  /// Get primary image URL with fallback
  String get primaryImageUrl {
    if (mainImageUrl != null && mainImageUrl!.isNotEmpty) {
      return mainImageUrl!;
    }
    if (imageUrls.isNotEmpty) {
      return imageUrls.first;
    }
    return ''; // Placeholder will be shown by widget
  }

  /// Get full variant name (Product name + Variant name)
  /// Backend logic: ProductVariant.getFullName()
  String get fullName => '$name - $variantName';

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    slug,
    categoryId,
    categoryName,
    supplierId,
    supplierName,
    isActive,
    isFeatured,
    averageRating,
    reviewCount,
    sellNumber, // ⚡ Số lượng đã bán
    mainImageUrl,
    createdAt,
    updatedAt,
    variantId,
    variantName,
    sku,
    price,
    discountPercentage,
    stockQuantity,
    unit,
    variantIsActive,
    imageUrls,
    topReview,
  ];
}
