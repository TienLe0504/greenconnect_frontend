import 'package:equatable/equatable.dart';

/// 📄 Response cho danh sách sản phẩm trong campaign với thông tin đã được thêm vào campaign hay chưa
///
/// Dùng để hiển thị danh sách sản phẩm có sẵn (từ catalog) khi thêm sản phẩm vào campaign
/// Mỗi item chứa thông tin: sản phẩm đã trong campaign chưa, discount riêng (nếu có)
class ProductInCampaignResponse extends Equatable {
  /// 🆔 ID sản phẩm (từ Product table)
  final String id;

  /// 📝 Tên sản phẩm
  final String name;

  /// 📋 Mô tả sản phẩm
  final String? description;

  /// 🔗 Slug sản phẩm
  final String? slug;

  /// ✅ Sản phẩm có active hay không
  final bool? isActive;

  /// ⭐ Sản phẩm có nổi bật hay không
  final bool? isFeatured;

  /// 📊 Rating trung bình
  final double? averageRating;

  /// 💬 Số lượng review
  final int? reviewCount;

  /// 🕐 Thời gian tạo
  final DateTime? createdAt;

  /// 🕑 Thời gian cập nhật
  final DateTime? updatedAt;

  /// 💰 Giá tối thiểu
  final double? minValue;

  /// 💰 Giá tối đa
  final double? maxValue;

  /// 📂 Danh mục sản phẩm
  final Map<String, dynamic>? category;

  /// 🏪 Nhà cung cấp
  final Map<String, dynamic>? supplier;

  /// 🖼️ URL hình ảnh chính
  final String? mainImageUrl;

  /// 🖼️ Danh sách hình ảnh
  final List<Map<String, dynamic>>? images;

  /// 🎨 Biến thể sản phẩm (size, màu sắc)
  final List<Map<String, dynamic>>? variants;

  /// ❤️ Sản phẩm có được yêu thích hay không
  final bool? isFavorited;

  /// ⭐ Sản phẩm này đã được thêm vào campaign hay chưa
  final bool? isInCampaign;

  /// 🔑 UUID của PromotionProduct nếu sản phẩm đã trong campaign
  final String? promotionProductId;

  /// 💰 Discount riêng của product trong campaign (nếu có override)
  /// Giá trị có thể là phần trăm (0-100) hoặc số tiền cụ thể
  final double? productDiscountValue;

  ProductInCampaignResponse({
    required this.id,
    required this.name,
    this.description,
    this.slug,
    this.isActive,
    this.isFeatured,
    this.averageRating,
    this.reviewCount,
    this.createdAt,
    this.updatedAt,
    this.minValue,
    this.maxValue,
    this.category,
    this.supplier,
    this.mainImageUrl,
    this.images,
    this.variants,
    this.isFavorited,
    this.isInCampaign,
    this.promotionProductId,
    this.productDiscountValue,
  });

  /// Convert từ JSON response
  factory ProductInCampaignResponse.fromJson(Map<String, dynamic> json) {
    return ProductInCampaignResponse(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      slug: json['slug'] as String?,
      isActive: json['isActive'] as bool?,
      isFeatured: json['isFeatured'] as bool?,
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      reviewCount: json['reviewCount'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      minValue: (json['minValue'] as num?)?.toDouble(),
      maxValue: (json['maxValue'] as num?)?.toDouble(),
      category: json['category'] as Map<String, dynamic>?,
      supplier: json['supplier'] as Map<String, dynamic>?,
      mainImageUrl: json['mainImageUrl'] as String?,
      images: (json['images'] as List<dynamic>?)?.cast<Map<String, dynamic>>(),
      variants: (json['variants'] as List<dynamic>?)
          ?.cast<Map<String, dynamic>>(),
      isFavorited: json['isFavorited'] as bool?,
      isInCampaign: json['isInCampaign'] as bool?,
      promotionProductId: json['promotionProductId'] as String?,
      productDiscountValue: (json['productDiscountValue'] as num?)?.toDouble(),
    );
  }

  /// Convert sang JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'slug': slug,
    'isActive': isActive,
    'isFeatured': isFeatured,
    'averageRating': averageRating,
    'reviewCount': reviewCount,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'minValue': minValue,
    'maxValue': maxValue,
    'category': category,
    'supplier': supplier,
    'mainImageUrl': mainImageUrl,
    'images': images,
    'variants': variants,
    'isFavorited': isFavorited,
    'isInCampaign': isInCampaign,
    'promotionProductId': promotionProductId,
    'productDiscountValue': productDiscountValue,
  };

  /// Copy with - tạo bản copy với một số field được thay đổi
  ProductInCampaignResponse copyWith({
    String? id,
    String? name,
    String? description,
    String? slug,
    bool? isActive,
    bool? isFeatured,
    double? averageRating,
    int? reviewCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? minValue,
    double? maxValue,
    Map<String, dynamic>? category,
    Map<String, dynamic>? supplier,
    String? mainImageUrl,
    List<Map<String, dynamic>>? images,
    List<Map<String, dynamic>>? variants,
    bool? isFavorited,
    bool? isInCampaign,
    String? promotionProductId,
    double? productDiscountValue,
  }) => ProductInCampaignResponse(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    slug: slug ?? this.slug,
    isActive: isActive ?? this.isActive,
    isFeatured: isFeatured ?? this.isFeatured,
    averageRating: averageRating ?? this.averageRating,
    reviewCount: reviewCount ?? this.reviewCount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    minValue: minValue ?? this.minValue,
    maxValue: maxValue ?? this.maxValue,
    category: category ?? this.category,
    supplier: supplier ?? this.supplier,
    mainImageUrl: mainImageUrl ?? this.mainImageUrl,
    images: images ?? this.images,
    variants: variants ?? this.variants,
    isFavorited: isFavorited ?? this.isFavorited,
    isInCampaign: isInCampaign ?? this.isInCampaign,
    promotionProductId: promotionProductId ?? this.promotionProductId,
    productDiscountValue: productDiscountValue ?? this.productDiscountValue,
  );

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
    isInCampaign,
    promotionProductId,
    productDiscountValue,
  ];
}
