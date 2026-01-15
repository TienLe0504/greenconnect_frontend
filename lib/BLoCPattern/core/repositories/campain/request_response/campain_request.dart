import 'package:equatable/equatable.dart';
import '../model/campain_product.dart';

/// 📝 PromotionCampaignCreateRequest - Request để tạo campaign mới
///
/// Validation Rules:
/// - campaignName: không được để trống
/// - startDate: phải là ngày hiện tại hoặc tương lai
/// - endDate: phải là ngày hiện tại hoặc tương lai
/// - products: phải có ít nhất 1 sản phẩm
class PromotionCampaignCreateRequest extends Equatable {
  // --- Thông tin chiến dịch ---
  final String campaignName;
  final String? description;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String slug;
  final String? coverBannerUrl;
  final String? urlViewAll;
  final String? campaignType; // SEASONAL, PROMOTIONAL, CLEARANCE, BUNDLED
  final int?
  displayOrder; // ✅ Nullable - server sẽ tự thêm order lớn nhất nếu null
  final double? discountPercentage; // % giảm giá chung cho campaign (0-100)

  // --- Danh sách sản phẩm được thêm vào ---
  final List<ProductDiscountRequest> products;

  const PromotionCampaignCreateRequest({
    required this.campaignName,
    this.description,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    required this.slug,
    this.coverBannerUrl,
    this.urlViewAll,
    this.campaignType,
    this.displayOrder, // ✅ Không còn default = 0
    this.discountPercentage,
    required this.products,
  });

  /// Validate request trước khi gửi
  bool validate() {
    if (campaignName.isEmpty) return false;
    if (slug.isEmpty) return false;
    if (startDate.isAfter(endDate)) return false;
    if (products.isEmpty) return false;
    return true;
  }

  /// Convert to JSON (for sending to server)
  Map<String, dynamic> toJson() {
    // Format date without timezone (remove Z) to match server format
    String formatDate(DateTime date) {
      return date.toIso8601String().split('.')[0]; // "2025-11-15T00:00:00"
    }

    // ✅ Sắp xếp theo đúng thứ tự như Postman example
    return {
      'campaignName': campaignName,
      'description': description,
      'slug': slug,
      'coverBannerUrl': coverBannerUrl,
      'urlViewAll': urlViewAll,
      'campaignType': campaignType,
      'displayOrder': displayOrder,
      'discountPercentage': discountPercentage,
      'startDate': formatDate(startDate),
      'endDate': formatDate(endDate),
      'isActive': isActive,
      'promotionProducts': products.map((p) => p.toJson()).toList(),
    };
  }

  /// Copy with modifications
  PromotionCampaignCreateRequest copyWith({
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
    List<ProductDiscountRequest>? products,
  }) {
    return PromotionCampaignCreateRequest(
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
      products: products ?? this.products,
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
    products,
  ];
}

/// 💰 ProductDiscountRequest - Thông tin giảm giá cho mỗi sản phẩm
class ProductDiscountRequest extends Equatable {
  final String productId;
  final DiscountType discountType; // PERCENTAGE hoặc FIXED_AMOUNT
  final double discountValue;

  const ProductDiscountRequest({
    required this.productId,
    required this.discountType,
    required this.discountValue,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'discountType': discountType.value,
    'discountValue': discountValue,
  };

  /// Copy with modifications
  ProductDiscountRequest copyWith({
    String? productId,
    DiscountType? discountType,
    double? discountValue,
  }) {
    return ProductDiscountRequest(
      productId: productId ?? this.productId,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
    );
  }

  @override
  List<Object?> get props => [productId, discountType, discountValue];
}
