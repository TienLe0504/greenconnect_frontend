// Models cho Product Management

class ProductVariant {
  final String id;
  final String productId;
  final String name;
  final String? sku;
  final double price;
  final double? discountPercentage;
  final int stockQuantity;
  final String unit;
  final bool isActive;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductVariant({
    required this.id,
    required this.productId,
    required this.name,
    this.sku,
    required this.price,
    this.discountPercentage,
    required this.stockQuantity,
    required this.unit,
    this.isActive = true,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Tính giá sau giảm
  double getDiscountedPrice() {
    if (discountPercentage == null || discountPercentage == 0) {
      return price;
    }
    return price * (1 - (discountPercentage! / 100));
  }

  /// Kiểm tra có giảm giá
  bool hasDiscount() => discountPercentage != null && discountPercentage! > 0;

  /// Trả về "Product Name - Variant Name"
  String getFullName(String productName) => '$productName - $name';

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'] ?? '',
      productId: json['product_id'] ?? json['productId'] ?? '',
      name: json['name'] ?? '',
      sku: json['sku'],
      price: (json['price'] ?? 0).toDouble(),
      discountPercentage: json['discount_percentage'] != null
          ? (json['discount_percentage'] as num).toDouble()
          : null,
      stockQuantity: json['stock_quantity'] ?? json['stockQuantity'] ?? 0,
      unit: json['unit'] ?? 'cái',
      isActive: json['is_active'] ?? json['isActive'] ?? true,
      isDefault: json['is_default'] ?? json['isDefault'] ?? false,
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toString(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toString(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'name': name,
      'sku': sku,
      'price': price,
      'discount_percentage': discountPercentage,
      'stock_quantity': stockQuantity,
      'unit': unit,
      'is_active': isActive,
      'is_default': isDefault,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class ProductImage {
  final String id;
  final String productId;
  final String mediaType; // IMAGE, VIDEO
  final String mediaUrl;
  final int displayOrder;
  final bool isMain;

  ProductImage({
    required this.id,
    required this.productId,
    required this.mediaType,
    required this.mediaUrl,
    required this.displayOrder,
    this.isMain = false,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      id: json['id'] ?? '',
      productId: json['product_id'] ?? json['productId'] ?? '',
      mediaType: json['media_type'] ?? json['mediaType'] ?? 'IMAGE',
      mediaUrl: json['media_url'] ?? json['mediaUrl'] ?? '',
      displayOrder: json['display_order'] ?? json['displayOrder'] ?? 0,
      isMain: json['is_main'] ?? json['isMain'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'media_type': mediaType,
      'media_url': mediaUrl,
      'display_order': displayOrder,
      'is_main': isMain,
    };
  }
}

class Product {
  final String id;
  final String categoryId;
  final String supplierId;
  final String name;
  final String? description;
  final String slug;
  final bool isActive;
  final bool isFeatured;
  final double averageRating;
  final int reviewCount;
  final String? mainImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? sellNumber;
  final List<ProductVariant> variants;
  final List<ProductImage> images;

  Product({
    required this.id,
    required this.categoryId,
    required this.supplierId,
    required this.name,
    this.description,
    required this.slug,
    this.isActive = true,
    this.isFeatured = false,
    this.averageRating = 0,
    this.reviewCount = 0,
    this.mainImageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.sellNumber,
    this.variants = const [],
    this.images = const [],
  });

  /// Lấy tất cả ảnh của sản phẩm
  List<ProductImage> getImages() => images;

  /// Lấy ảnh chính
  ProductImage? getMainImage() {
    try {
      return images.firstWhere((img) => img.isMain);
    } catch (e) {
      return images.isNotEmpty ? images.first : null;
    }
  }

  /// Tính giá min-max của variants
  String getPriceRange() {
    if (variants.isEmpty) return 'N/A';
    final prices = variants.map((v) => v.getDiscountedPrice()).toList();
    prices.sort();
    final minPrice = prices.first;
    final maxPrice = prices.last;
    if (minPrice == maxPrice) {
      return '${(minPrice).toStringAsFixed(0)} đ';
    }
    return '${(minPrice).toStringAsFixed(0)} - ${(maxPrice).toStringAsFixed(0)} đ';
  }

  /// Tính tổng tồn kho
  int getTotalStock() => variants.fold(0, (sum, v) => sum + v.stockQuantity);

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      categoryId: json['category_id'] ?? json['categoryId'] ?? '',
      supplierId: json['supplier_id'] ?? json['supplierId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      slug: json['slug'] ?? '',
      isActive: json['is_active'] ?? json['isActive'] ?? true,
      isFeatured: json['is_featured'] ?? json['isFeatured'] ?? false,
      averageRating: (json['average_rating'] ?? json['averageRating'] ?? 0)
          .toDouble(),
      reviewCount: json['review_count'] ?? json['reviewCount'] ?? 0,
      mainImageUrl: json['main_image_url'] ?? json['mainImageUrl'],
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toString(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toString(),
      ),
      sellNumber: json['sell_number'] ?? json['sellNumber'],
      variants:
          (json['variants'] as List?)
              ?.map((v) => ProductVariant.fromJson(v))
              .toList() ??
          [],
      images:
          (json['images'] as List?)
              ?.map((img) => ProductImage.fromJson(img))
              .toList() ??
          [],
    );
  }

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
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'sell_number': sellNumber,
      'variants': variants.map((v) => v.toJson()).toList(),
      'images': images.map((img) => img.toJson()).toList(),
    };
  }
}
