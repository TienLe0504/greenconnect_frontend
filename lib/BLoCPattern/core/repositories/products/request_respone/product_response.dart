import 'package:equatable/equatable.dart';

/// 📦 Product Response - Response trả về từ API khi lấy thông tin sản phẩm
///
/// Tương ứng với ProductResponse.java
class ProductResponse extends Equatable {
  final String id; // UUID as String
  final String name;
  final String? description;
  final String slug;
  final bool isActive;
  final bool isFeatured;
  final double averageRating;
  final int reviewCount;
  final int? sellNumber; // ⚡ Số lượng đã bán (từ backend)
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Min/Max price across variants after discount
  final double? minValue;
  final double? maxValue;

  // Category info
  final CategoryInfo? category;

  // Supplier info
  final SupplierInfo? supplier;

  // Main image URL (cached field)
  final String? mainImageUrl;

  // Product images (dùng chung cho tất cả variants)
  final List<ProductImageInfo> images;

  // Product variants
  final List<ProductVariantInfo> variants;

  // Favorite status (runtime - tính theo userId)
  final bool? isFavorited;

  // ✅ Top review (for top-rated products endpoint)
  final TopReviewInfo? topReview;

  const ProductResponse({
    required this.id,
    required this.name,
    this.description,
    required this.slug,
    this.isActive = true,
    this.isFeatured = false,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.sellNumber, // ⚡ Số lượng đã bán
    this.createdAt,
    this.updatedAt,
    this.minValue,
    this.maxValue,
    this.category,
    this.supplier,
    this.mainImageUrl,
    this.images = const [],
    this.variants = const [],
    this.isFavorited,
    this.topReview,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Product',
      description: json['description'] as String?,
      slug: json['slug'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? json['isActive'] as bool? ?? true,
      isFeatured:
          json['is_featured'] as bool? ?? json['isFeatured'] as bool? ?? false,
      averageRating: _parseDouble(
        json['average_rating'] ?? json['averageRating'],
      ),
      reviewCount:
          json['review_count'] as int? ?? json['reviewCount'] as int? ?? 0,
      sellNumber: json['sell_number'] as int? ?? json['sellNumber'] as int?,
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
      minValue: _parseDouble(json['min_value'] ?? json['minValue']),
      maxValue: _parseDouble(json['max_value'] ?? json['maxValue']),
      category: json['category'] != null
          ? CategoryInfo.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      supplier: json['supplier'] != null
          ? SupplierInfo.fromJson(json['supplier'] as Map<String, dynamic>)
          : null,
      mainImageUrl:
          json['main_image_url'] as String? ?? json['mainImageUrl'] as String?,
      images: json['images'] != null
          ? (json['images'] as List)
                .map(
                  (i) => ProductImageInfo.fromJson(i as Map<String, dynamic>),
                )
                .toList()
          : [],
      variants: json['variants'] != null
          ? (json['variants'] as List)
                .map(
                  (v) => ProductVariantInfo.fromJson(v as Map<String, dynamic>),
                )
                .toList()
          : [],
      isFavorited:
          json['is_favorited'] as bool? ?? json['isFavorited'] as bool?,
      topReview: json['topReview'] != null
          ? TopReviewInfo.fromJson(json['topReview'] as Map<String, dynamic>)
          : null,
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
      'id': id,
      'name': name,
      'description': description,
      'slug': slug,
      'is_active': isActive,
      'is_featured': isFeatured,
      'average_rating': averageRating,
      'review_count': reviewCount,
      if (sellNumber != null) 'sell_number': sellNumber,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      if (minValue != null) 'min_value': minValue,
      if (maxValue != null) 'max_value': maxValue,
      if (category != null) 'category': category!.toJson(),
      if (supplier != null) 'supplier': supplier!.toJson(),
      'main_image_url': mainImageUrl,
      'images': images.map((i) => i.toJson()).toList(),
      'variants': variants.map((v) => v.toJson()).toList(),
      'is_favorited': isFavorited,
    };
  }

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
    minValue,
    maxValue,
    category,
    supplier,
    mainImageUrl,
    images,
    variants,
    isFavorited,
  ];
}

/// 📂 Category Info - Thông tin category trong ProductResponse
class CategoryInfo extends Equatable {
  final String id;
  final String name;
  final String? imageUrl;

  const CategoryInfo({required this.id, required this.name, this.imageUrl});

  factory CategoryInfo.fromJson(Map<String, dynamic> json) {
    return CategoryInfo(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Category',
      imageUrl: json['image_url'] as String? ?? json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'image_url': imageUrl};
  }

  @override
  List<Object?> get props => [id, name, imageUrl];
}

/// 🏢 Supplier Info - Thông tin supplier trong ProductResponse
class SupplierInfo extends Equatable {
  final String id;
  final String name;
  final String? contactEmail;
  final String? phoneNumber;

  const SupplierInfo({
    required this.id,
    required this.name,
    this.contactEmail,
    this.phoneNumber,
  });

  factory SupplierInfo.fromJson(Map<String, dynamic> json) {
    return SupplierInfo(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Supplier',
      contactEmail:
          json['contact_email'] as String? ?? json['contactEmail'] as String?,
      phoneNumber:
          json['phone_number'] as String? ?? json['phoneNumber'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contact_email': contactEmail,
      'phone_number': phoneNumber,
    };
  }

  @override
  List<Object?> get props => [id, name, contactEmail, phoneNumber];
}

/// 🎯 Product Variant Info - Thông tin variant trong ProductResponse
class ProductVariantInfo extends Equatable {
  final String id;
  final String name;
  final String? sku;
  final double price;
  final double? discountPercentage;
  final double? discountedPrice;
  final double? minValue;
  final double? maxValue;
  final double? discountAmount;
  final int stockQuantity;
  final String unit;
  final bool isActive;
  final bool isDefault;

  const ProductVariantInfo({
    required this.id,
    required this.name,
    this.sku,
    required this.price,
    this.discountPercentage,
    this.discountedPrice,
    this.minValue,
    this.maxValue,
    this.discountAmount,
    required this.stockQuantity,
    required this.unit,
    this.isActive = true,
    this.isDefault = false,
  });

  factory ProductVariantInfo.fromJson(Map<String, dynamic> json) {
    return ProductVariantInfo(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Variant',
      sku: json['sku'] as String?,
      price: ProductResponse._parseDouble(json['price']),
      discountPercentage: ProductResponse._parseDouble(
        json['discount_percentage'] ?? json['discountPercentage'],
      ),
      discountedPrice: ProductResponse._parseDouble(
        json['discounted_price'] ?? json['discountedPrice'],
      ),
      minValue: ProductResponse._parseDouble(
        json['min_value'] ?? json['minValue'],
      ),
      maxValue: ProductResponse._parseDouble(
        json['max_value'] ?? json['maxValue'],
      ),
      discountAmount: ProductResponse._parseDouble(
        json['discount_amount'] ?? json['discountAmount'],
      ),
      stockQuantity:
          json['stock_quantity'] as int? ?? json['stockQuantity'] as int? ?? 0,
      unit: json['unit'] as String? ?? 'unit',
      isActive: json['is_active'] as bool? ?? json['isActive'] as bool? ?? true,
      isDefault:
          json['is_default'] as bool? ?? json['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'price': price,
      'discount_percentage': discountPercentage,
      'discounted_price': discountedPrice,
      if (minValue != null) 'min_value': minValue,
      if (maxValue != null) 'max_value': maxValue,
      'discount_amount': discountAmount,
      'stock_quantity': stockQuantity,
      'unit': unit,
      'is_active': isActive,
      'is_default': isDefault,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    sku,
    price,
    discountPercentage,
    discountedPrice,
    minValue,
    maxValue,
    discountAmount,
    stockQuantity,
    unit,
    isActive,
    isDefault,
  ];
}

/// 📸 Product Image Info - Thông tin image trong ProductResponse
class ProductImageInfo extends Equatable {
  final String id;
  final String mediaType;
  final String mediaUrl;
  final int displayOrder;
  final bool isMain;

  const ProductImageInfo({
    required this.id,
    required this.mediaType,
    required this.mediaUrl,
    this.displayOrder = 0,
    this.isMain = false,
  });

  factory ProductImageInfo.fromJson(Map<String, dynamic> json) {
    return ProductImageInfo(
      id: json['id'] as String? ?? '',
      mediaType:
          json['media_type'] as String? ??
          json['mediaType'] as String? ??
          'IMAGE',
      mediaUrl:
          json['media_url'] as String? ?? json['mediaUrl'] as String? ?? '',
      displayOrder:
          json['display_order'] as int? ?? json['displayOrder'] as int? ?? 0,
      isMain: json['is_main'] as bool? ?? json['isMain'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'media_type': mediaType,
      'media_url': mediaUrl,
      'display_order': displayOrder,
      'is_main': isMain,
    };
  }

  @override
  List<Object?> get props => [id, mediaType, mediaUrl, displayOrder, isMain];
}

/// 🌟 Top Review Info - Review nổi bật của sản phẩm (dùng cho top-rated endpoint)
class TopReviewInfo extends Equatable {
  final String id;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final ReviewUserInfo user;
  final List<ReviewMediaInfo> reviewMedias;

  const TopReviewInfo({
    required this.id,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.user,
    this.reviewMedias = const [],
  });

  factory TopReviewInfo.fromJson(Map<String, dynamic> json) {
    // 🔍 DEBUG: Log incoming JSON to verify API response
    print('🔍 [TopReviewInfo.fromJson] Parsing: ${json.keys.toList()}');
    print('   - id: ${json['id']}');
    print('   - comment: ${json['comment']}');
    print('   - user: ${json['user']}');
    print('   - mediaList: ${json['mediaList']}');
    print('   - reviewMedias: ${json['reviewMedias']}');

    return TopReviewInfo(
      id: json['id'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      comment: json['comment'] as String? ?? '',
      createdAt: json['reviewTime'] != null
          ? DateTime.tryParse(json['reviewTime'] as String) ?? DateTime.now()
          : json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      user: json['user'] != null
          ? ReviewUserInfo.fromJson(json['user'] as Map<String, dynamic>)
          : const ReviewUserInfo(id: '', fullName: 'Unknown', role: 'CUSTOMER'),
      // ✅ API trả về "mediaList" thay vì "reviewMedias"
      reviewMedias: json['mediaList'] != null
          ? (json['mediaList'] as List)
                .map((m) => ReviewMediaInfo.fromJson(m as Map<String, dynamic>))
                .toList()
          : json['reviewMedias'] != null
          ? (json['reviewMedias'] as List)
                .map((m) => ReviewMediaInfo.fromJson(m as Map<String, dynamic>))
                .toList()
          : [],
    );
  }

  @override
  List<Object?> get props => [
    id,
    rating,
    comment,
    createdAt,
    user,
    reviewMedias,
  ];
}

/// 👤 Review User Info - Thông tin user đánh giá
class ReviewUserInfo extends Equatable {
  final String id;
  final String fullName;
  final String? avatarUrl;
  final String role;

  const ReviewUserInfo({
    required this.id,
    required this.fullName,
    this.avatarUrl,
    required this.role,
  });

  factory ReviewUserInfo.fromJson(Map<String, dynamic> json) {
    return ReviewUserInfo(
      // ✅ API trả về "userId" thay vì "id"
      id: json['userId'] as String? ?? json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? 'Unknown User',
      avatarUrl: json['avatarUrl'] as String?,
      role: json['role'] as String? ?? 'CUSTOMER',
    );
  }

  @override
  List<Object?> get props => [id, fullName, avatarUrl, role];
}

/// 📸 Review Media Info - Media của review
class ReviewMediaInfo extends Equatable {
  final String id;
  final String mediaType;
  final String mediaUrl;
  final int displayOrder;

  const ReviewMediaInfo({
    required this.id,
    required this.mediaType,
    required this.mediaUrl,
    this.displayOrder = 0,
  });

  factory ReviewMediaInfo.fromJson(Map<String, dynamic> json) {
    return ReviewMediaInfo(
      id: json['id'] as String? ?? '',
      mediaType: json['mediaType'] as String? ?? 'IMAGE',
      mediaUrl: json['mediaUrl'] as String? ?? '',
      displayOrder: json['displayOrder'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, mediaType, mediaUrl, displayOrder];
}
