import 'package:equatable/equatable.dart';
import 'campain_product.dart';

// 🎁 Enum for Campaign Type
enum CampaignType {
  SEASONAL('SEASONAL', 'Chiến dịch theo mùa'),
  FLASH_SALE('FLASH_SALE', 'Bán giảm giá nhanh'),
  CLEARANCE('CLEARANCE', 'Xóa hàng tồn kho'),
  BRAND_COLLABORATION('BRAND_COLLABORATION', 'Hợp tác thương hiệu'),
  LOYALTY_PROGRAM('LOYALTY_PROGRAM', 'Chương trình thân thiết'),
  SEASONAL_HOLIDAY('SEASONAL_HOLIDAY', 'Ngày lễ đặc biệt'),
  FIRST_TIME_BUYER('FIRST_TIME_BUYER', 'Ưu đãi khách mới'),
  BULK_PURCHASE('BULK_PURCHASE', 'Ưu đãi mua nhiều');

  final String value; // Giá trị gửi lên server (FLASH_SALE, SEASONAL, ...)
  final String displayName; // Tên hiển thị tiếng Việt
  const CampaignType(this.value, this.displayName);

  factory CampaignType.fromString(String value) {
    return CampaignType.values.firstWhere(
      (e) => e.value.toUpperCase() == value.toUpperCase(),
      orElse: () => CampaignType.SEASONAL,
    );
  }
}

/// 🎁 PromotionCampaign Model - Biểu diễn một chiến dịch khuyến mãi
///
/// Mối quan hệ:
/// - 1 Campaign : Many PromotionProducts (OneToMany)
/// - 1 Campaign : Many HomepageLayouts (ManyToMany)
class PromotionCampaign extends Equatable {
  final String id;
  final String campaignName;
  final String? description;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String slug;
  final String? coverBannerUrl;
  final String? urlViewAll;
  final CampaignType? campaignType;
  final int displayOrder;
  final double? discountPercentage; // % giảm giá chung cho campaign (0-100)
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<PromotionProduct>? promotionProducts;

  const PromotionCampaign({
    required this.id,
    required this.campaignName,
    this.description,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    required this.slug,
    this.coverBannerUrl,
    this.urlViewAll,
    this.campaignType,
    this.displayOrder = 0,
    this.discountPercentage,
    this.createdAt,
    this.updatedAt,
    this.promotionProducts,
  });

  /// Convert from JSON (server response)
  factory PromotionCampaign.fromJson(Map<String, dynamic> json) {
    return PromotionCampaign(
      id: (json['id'] ?? '') as String,
      campaignName: (json['campaignName'] ?? '') as String,
      description: json['description'] as String?,
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : DateTime.now().add(const Duration(days: 30)),
      isActive:
          (json['isActive'] ?? json['active']) as bool? ??
          true, // ✅ Support both 'isActive' and 'active'
      slug: (json['slug'] ?? '') as String,
      coverBannerUrl: json['coverBannerUrl'] as String?,
      urlViewAll: json['urlViewAll'] as String?,
      campaignType: json['campaignType'] != null
          ? CampaignType.fromString(json['campaignType'] as String)
          : null,
      displayOrder: json['displayOrder'] as int? ?? 0,
      discountPercentage: _parseDouble(json['discountPercentage']),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      promotionProducts: json['promotionProducts'] != null
          ? (json['promotionProducts'] as List)
                .map(
                  (p) => PromotionProduct.fromJson(p as Map<String, dynamic>),
                )
                .toList()
          : null,
    );
  }

  /// Convert to JSON (for sending to server)
  Map<String, dynamic> toJson() => {
    'id': id,
    'campaignName': campaignName,
    'description': description,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'isActive': isActive,
    'slug': slug,
    'coverBannerUrl': coverBannerUrl,
    'urlViewAll': urlViewAll,
    'campaignType': campaignType?.value,
    'displayOrder': displayOrder,
    'discountPercentage': discountPercentage,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'promotionProducts': promotionProducts?.map((p) => p.toJson()).toList(),
  };

  /// Copy with modifications
  PromotionCampaign copyWith({
    String? id,
    String? campaignName,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    String? slug,
    String? coverBannerUrl,
    String? urlViewAll,
    CampaignType? campaignType,
    int? displayOrder,
    double? discountPercentage,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<PromotionProduct>? promotionProducts,
  }) {
    return PromotionCampaign(
      id: id ?? this.id,
      campaignName: campaignName ?? this.campaignName,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      slug: slug ?? this.slug,
      coverBannerUrl: coverBannerUrl ?? this.coverBannerUrl,
      urlViewAll: urlViewAll ?? this.urlViewAll,
      campaignType: campaignType ?? this.campaignType,
      displayOrder: displayOrder ?? this.displayOrder,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      promotionProducts: promotionProducts ?? this.promotionProducts,
    );
  }

  @override
  List<Object?> get props => [
    id,
    campaignName,
    description,
    startDate,
    endDate,
    isActive,
    slug,
    coverBannerUrl,
    urlViewAll,
    campaignType,
    displayOrder,
    discountPercentage,
    createdAt,
    updatedAt,
    promotionProducts,
  ];

  @override
  String toString() =>
      'PromotionCampaign(id: $id, campaignName: $campaignName, isActive: $isActive, startDate: $startDate, endDate: $endDate)';
}

/// Helper function to parse double from various types
double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
