import 'package:equatable/equatable.dart';

/// 🎁 PromotionCampaignResponse - Response từ server khi lấy campaign detail
class PromotionCampaignResponse extends Equatable {
  final String id;
  final String campaignName;
  final String? description;
  final String slug;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String? coverBannerUrl;
  final String? urlViewAll;
  final String? campaignType;
  final int displayOrder;
  final double? discountPercentage;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int productCount; // Thay đổi từ List<ProductDiscountResponse> thành int

  const PromotionCampaignResponse({
    required this.id,
    required this.campaignName,
    this.description,
    required this.slug,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.coverBannerUrl,
    this.urlViewAll,
    this.campaignType,
    this.displayOrder = 0,
    this.discountPercentage,
    this.createdAt,
    this.updatedAt,
    this.productCount = 0, // Default 0 products
  });

  /// Convert from JSON (server response)
  factory PromotionCampaignResponse.fromJson(Map<String, dynamic> json) {
    return PromotionCampaignResponse(
      id: (json['id'] ?? '') as String,
      campaignName: (json['campaignName'] ?? '') as String,
      description: json['description'] as String?,
      slug: (json['slug'] ?? '') as String,
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : DateTime.now().add(const Duration(days: 30)),
      isActive:
          (json['isActive'] ?? json['active']) as bool? ??
          true, // ✅ Support both 'isActive' and 'active'
      coverBannerUrl: json['coverBannerUrl'] as String?,
      urlViewAll: json['urlViewAll'] as String?,
      campaignType: json['campaignType'] as String?,
      displayOrder: json['displayOrder'] as int? ?? 0,
      discountPercentage: _parseDouble(json['discountPercentage']),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      productCount: json['productCount'] as int? ?? 0, // Parse productCount
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'campaignName': campaignName,
    'description': description,
    'slug': slug,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'isActive': isActive,
    'coverBannerUrl': coverBannerUrl,
    'urlViewAll': urlViewAll,
    'campaignType': campaignType,
    'displayOrder': displayOrder,
    'discountPercentage': discountPercentage,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'productCount': productCount,
  };

  /// Copy with modifications
  PromotionCampaignResponse copyWith({
    String? id,
    String? campaignName,
    String? description,
    String? slug,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    String? coverBannerUrl,
    String? urlViewAll,
    String? campaignType,
    int? displayOrder,
    double? discountPercentage,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? productCount,
  }) {
    return PromotionCampaignResponse(
      id: id ?? this.id,
      campaignName: campaignName ?? this.campaignName,
      description: description ?? this.description,
      slug: slug ?? this.slug,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      coverBannerUrl: coverBannerUrl ?? this.coverBannerUrl,
      urlViewAll: urlViewAll ?? this.urlViewAll,
      campaignType: campaignType ?? this.campaignType,
      displayOrder: displayOrder ?? this.displayOrder,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      productCount: productCount ?? this.productCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    campaignName,
    description,
    slug,
    startDate,
    endDate,
    isActive,
    coverBannerUrl,
    urlViewAll,
    campaignType,
    displayOrder,
    discountPercentage,
    createdAt,
    updatedAt,
    productCount,
  ];
}

/// Helper function to parse double from various types
double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
