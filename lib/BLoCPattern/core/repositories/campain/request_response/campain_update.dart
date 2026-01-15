import 'package:equatable/equatable.dart';
import '../model/campain_product.dart';

/// 📝 PromotionCampaignUpdateRequest - Request để cập nhật campaign
///
/// Cho phép cập nhật:
/// - Thông tin campaign (tên, mô tả, ngày, trạng thái, v.v.)
/// - Thêm sản phẩm mới vào campaign
class PromotionCampaignUpdateRequest extends Equatable {
  final String? campaignName;
  final String? description;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? isActive;
  final String? slug;
  final String? coverBannerUrl;
  final String? urlViewAll;
  final String? campaignType;
  final int? displayOrder;
  final double? discountPercentage; // % giảm giá chung cho campaign (0-100)

  // Danh sách sản phẩm để thêm vào campaign (không có id trên promotion-product)
  final List<ProductDiscountItem>? productsToAdd;

  const PromotionCampaignUpdateRequest({
    this.campaignName,
    this.description,
    this.startDate,
    this.endDate,
    this.isActive,
    this.slug,
    this.coverBannerUrl,
    this.urlViewAll,
    this.campaignType,
    this.displayOrder,
    this.discountPercentage,
    this.productsToAdd,
  });

  /// Check if there's any change to update
  bool hasChanges() {
    return campaignName != null ||
        description != null ||
        startDate != null ||
        endDate != null ||
        isActive != null ||
        slug != null ||
        coverBannerUrl != null ||
        urlViewAll != null ||
        campaignType != null ||
        displayOrder != null ||
        discountPercentage != null ||
        (productsToAdd != null && productsToAdd!.isNotEmpty);
  }

  /// Convert to JSON (for sending to server)
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};

    if (campaignName != null) map['campaignName'] = campaignName;
    if (description != null) map['description'] = description;
    if (startDate != null) map['startDate'] = startDate!.toIso8601String();
    if (endDate != null) map['endDate'] = endDate!.toIso8601String();
    if (isActive != null) map['isActive'] = isActive;
    if (slug != null) map['slug'] = slug;
    if (coverBannerUrl != null) map['coverBannerUrl'] = coverBannerUrl;
    if (urlViewAll != null) map['urlViewAll'] = urlViewAll;
    if (campaignType != null) map['campaignType'] = campaignType;
    if (displayOrder != null) map['displayOrder'] = displayOrder;
    if (discountPercentage != null)
      map['discountPercentage'] = discountPercentage;
    if (productsToAdd != null) {
      map['promotionProducts'] = productsToAdd!.map((p) => p.toJson()).toList();
    }

    return map;
  }

  /// Copy with modifications
  PromotionCampaignUpdateRequest copyWith({
    String? campaignName,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    String? slug,
    String? coverBannerUrl,
    String? urlViewAll,
    String? campaignType,
    int? displayOrder,
    double? discountPercentage,
    List<ProductDiscountItem>? productsToAdd,
  }) {
    return PromotionCampaignUpdateRequest(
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
      productsToAdd: productsToAdd ?? this.productsToAdd,
    );
  }

  @override
  List<Object?> get props => [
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
    productsToAdd,
  ];
}

/// 💰 ProductDiscountItem - Item định nghĩa thông tin giảm giá cho mỗi sản phẩm
class ProductDiscountItem extends Equatable {
  final String productId;
  final DiscountType discountType;
  final double discountValue;

  const ProductDiscountItem({
    required this.productId,
    required this.discountType,
    required this.discountValue,
  });

  /// Convert from JSON
  factory ProductDiscountItem.fromJson(Map<String, dynamic> json) {
    return ProductDiscountItem(
      productId: json['productId'] as String,
      discountType: DiscountType.fromString(
        json['discountType'] as String? ?? 'PERCENTAGE',
      ),
      discountValue: _parseDouble(json['discountValue']) ?? 0.0,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'discountType': discountType.value,
    'discountValue': discountValue,
  };

  /// Copy with modifications
  ProductDiscountItem copyWith({
    String? productId,
    DiscountType? discountType,
    double? discountValue,
  }) {
    return ProductDiscountItem(
      productId: productId ?? this.productId,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
    );
  }

  @override
  List<Object?> get props => [productId, discountType, discountValue];
}

/// Helper function to parse double from various types
double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
