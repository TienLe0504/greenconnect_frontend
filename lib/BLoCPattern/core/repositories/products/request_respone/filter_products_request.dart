import 'package:json_annotation/json_annotation.dart';

part 'filter_products_request.g.dart';

/// 🔍 Filter Products Request - Lọc sản phẩm theo nhiều tiêu chí
@JsonSerializable()
class FilterProductsRequest {
  /// Lọc theo danh mục (list UUID as String)
  @JsonKey(name: 'categoryIds')
  final List<String>? categoryIds;

  /// Lọc theo nhà cung cấp (list UUID as String)
  @JsonKey(name: 'supplierIds')
  final List<String>? supplierIds;

  /// Lọc theo khoảng giá
  @JsonKey(name: 'priceRange')
  final String? priceRange; // 'UNDER_50K', 'FROM_50K_TO_100K', etc.

  /// Sản phẩm mới nhất
  @JsonKey(name: 'isNew')
  final bool? isNew;

  /// Sản phẩm bán chạy nhất
  @JsonKey(name: 'isBestSeller')
  final bool? isBestSeller;

  /// Sản phẩm đang khuyến mãi (Flash Sale)
  @JsonKey(name: 'isOnSale')
  final bool? isOnSale;

  /// Sản phẩm nổi bật
  @JsonKey(name: 'isFeatured')
  final bool? isFeatured;

  /// Sản phẩm đánh giá cao
  @JsonKey(name: 'isHighRating')
  final bool? isHighRating;

  /// Slug của campaign promotion
  @JsonKey(name: 'campaignSlug')
  final String? campaignSlug;

  /// Kiểu sắp xếp (PRICE_ASC, PRICE_DESC, NAME_ASC, NEWEST, etc.)
  @JsonKey(name: 'sortBy')
  final String? sortBy;

  /// Chỉ lấy sản phẩm đang hoạt động (mặc định true)
  @JsonKey(name: 'isActive')
  final bool? isActive;

  /// Page number (0-indexed)
  @JsonKey(name: 'page')
  final int page;

  /// Page size
  @JsonKey(name: 'size')
  final int size;

  FilterProductsRequest({
    this.categoryIds,
    this.supplierIds,
    this.priceRange,
    this.isNew,
    this.isBestSeller,
    this.isOnSale,
    this.isFeatured,
    this.isHighRating,
    this.campaignSlug,
    this.sortBy,
    this.isActive = true,
    this.page = 0,
    this.size = 10,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$FilterProductsRequestToJson(this);

  /// Convert from JSON
  factory FilterProductsRequest.fromJson(Map<String, dynamic> json) =>
      _$FilterProductsRequestFromJson(json);

  @override
  String toString() {
    return 'FilterProductsRequest(categoryIds: $categoryIds, supplierIds: $supplierIds, '
        'priceRange: $priceRange, isNew: $isNew, isBestSeller: $isBestSeller, '
        'isOnSale: $isOnSale, isFeatured: $isFeatured, isHighRating: $isHighRating, '
        'campaignSlug: $campaignSlug, sortBy: $sortBy, isActive: $isActive, '
        'page: $page, size: $size)';
  }

  /// Copy with method for easy modification
  FilterProductsRequest copyWith({
    List<String>? categoryIds,
    List<String>? supplierIds,
    String? priceRange,
    bool? isNew,
    bool? isBestSeller,
    bool? isOnSale,
    bool? isFeatured,
    bool? isHighRating,
    String? campaignSlug,
    String? sortBy,
    bool? isActive,
    int? page,
    int? size,
  }) {
    return FilterProductsRequest(
      categoryIds: categoryIds ?? this.categoryIds,
      supplierIds: supplierIds ?? this.supplierIds,
      priceRange: priceRange ?? this.priceRange,
      isNew: isNew ?? this.isNew,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      isOnSale: isOnSale ?? this.isOnSale,
      isFeatured: isFeatured ?? this.isFeatured,
      isHighRating: isHighRating ?? this.isHighRating,
      campaignSlug: campaignSlug ?? this.campaignSlug,
      sortBy: sortBy ?? this.sortBy,
      isActive: isActive ?? this.isActive,
      page: page ?? this.page,
      size: size ?? this.size,
    );
  }
}
