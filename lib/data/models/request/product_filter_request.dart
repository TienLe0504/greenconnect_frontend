import 'package:green_connect/data/models/enums/price_range.dart';
import 'package:green_connect/data/models/enums/product_sort_type.dart';

/// Request model để filter và search sản phẩm theo danh mục
class ProductFilterRequest {
  final String? keyword;
  final String? categoryId;
  final String? supplierId;
  final PriceRange? priceRange;
  final bool? isOnSale;
  final bool? isFeatured;
  final bool? inStock;
  final ProductSortType? sortBy;

  const ProductFilterRequest({
    this.keyword,
    this.categoryId,
    this.supplierId,
    this.priceRange,
    this.isOnSale,
    this.isFeatured,
    this.inStock,
    this.sortBy,
  });

  /// Chuyển đổi object thành Map để gửi trong API request
  /// Loại bỏ các giá trị null
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (keyword != null && keyword!.isNotEmpty) {
      data['keyword'] = keyword;
    }
    if (categoryId != null && categoryId!.isNotEmpty) {
      data['categoryId'] = categoryId;
    }
    if (supplierId != null && supplierId!.isNotEmpty) {
      data['supplierId'] = supplierId;
    }
    if (priceRange != null && priceRange != PriceRange.ALL) {
      data['priceRange'] = priceRange!.apiValue;
    }
    if (isOnSale != null) {
      data['isOnSale'] = isOnSale;
    }
    if (isFeatured != null) {
      data['isFeatured'] = isFeatured;
    }
    if (inStock != null) {
      data['inStock'] = inStock;
    }
    if (sortBy != null) {
      data['sortBy'] = sortBy!.apiValue;
    }

    return data;
  }

  /// Tạo bản sao với các giá trị mới
  ProductFilterRequest copyWith({
    String? keyword,
    String? categoryId,
    String? supplierId,
    PriceRange? priceRange,
    bool? isOnSale,
    bool? isFeatured,
    bool? inStock,
    ProductSortType? sortBy,
  }) {
    return ProductFilterRequest(
      keyword: keyword ?? this.keyword,
      categoryId: categoryId ?? this.categoryId,
      supplierId: supplierId ?? this.supplierId,
      priceRange: priceRange ?? this.priceRange,
      isOnSale: isOnSale ?? this.isOnSale,
      isFeatured: isFeatured ?? this.isFeatured,
      inStock: inStock ?? this.inStock,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  /// Parse từ JSON
  factory ProductFilterRequest.fromJson(Map<String, dynamic> json) {
    return ProductFilterRequest(
      keyword: json['keyword'] as String?,
      categoryId: json['categoryId'] as String?,
      supplierId: json['supplierId'] as String?,
      priceRange: priceRangeFromString(json['priceRange'] as String?),
      isOnSale: json['isOnSale'] as bool?,
      isFeatured: json['isFeatured'] as bool?,
      inStock: json['inStock'] as bool?,
      sortBy: productSortTypeFromString(json['sortBy'] as String?),
    );
  }

  /// Tạo cache key duy nhất cho filter này
  String toCacheKey() {
    return 'product_filter_${hashCode}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductFilterRequest &&
        other.keyword == keyword &&
        other.categoryId == categoryId &&
        other.supplierId == supplierId &&
        other.priceRange == priceRange &&
        other.isOnSale == isOnSale &&
        other.isFeatured == isFeatured &&
        other.inStock == inStock &&
        other.sortBy == sortBy;
  }

  @override
  int get hashCode {
    return Object.hash(
      keyword,
      categoryId,
      supplierId,
      priceRange,
      isOnSale,
      isFeatured,
      inStock,
      sortBy,
    );
  }

  @override
  String toString() {
    return 'ProductFilterRequest(keyword: $keyword, categoryId: $categoryId, supplierId: $supplierId, priceRange: $priceRange, isOnSale: $isOnSale, isFeatured: $isFeatured, inStock: $inStock, sortBy: $sortBy)';
  }
}
