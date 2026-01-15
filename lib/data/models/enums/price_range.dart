/// Enum định nghĩa các khoảng giá sản phẩm
enum PriceRange {
  ALL,
  UNDER_100K,
  FROM_100K_TO_200K,
  FROM_200K_TO_500K,
  FROM_500K_TO_1M,
  FROM_1M_TO_3M,
  OVER_3M,
}

/// Extension để lấy label và giá trị API cho PriceRange
extension PriceRangeExtension on PriceRange {
  /// Lấy label hiển thị cho người dùng
  String get label {
    switch (this) {
      case PriceRange.ALL:
        return 'Tất cả';
      case PriceRange.UNDER_100K:
        return 'Dưới 100.000đ';
      case PriceRange.FROM_100K_TO_200K:
        return '100.000đ - 200.000đ';
      case PriceRange.FROM_200K_TO_500K:
        return '200.000đ - 500.000đ';
      case PriceRange.FROM_500K_TO_1M:
        return '500.000đ - 1.000.000đ';
      case PriceRange.FROM_1M_TO_3M:
        return '1.000.000đ - 3.000.000đ';
      case PriceRange.OVER_3M:
        return 'Trên 3.000.000đ';
    }
  }

  /// Lấy giá trị gửi lên API
  String get apiValue {
    switch (this) {
      case PriceRange.ALL:
        return 'ALL';
      case PriceRange.UNDER_100K:
        return 'UNDER_100K';
      case PriceRange.FROM_100K_TO_200K:
        return 'FROM_100K_TO_200K';
      case PriceRange.FROM_200K_TO_500K:
        return 'FROM_200K_TO_500K';
      case PriceRange.FROM_500K_TO_1M:
        return 'FROM_500K_TO_1M';
      case PriceRange.FROM_1M_TO_3M:
        return 'FROM_1M_TO_3M';
      case PriceRange.OVER_3M:
        return 'OVER_3M';
    }
  }

  /// Lấy giá trị min (nullable)
  double? get minPrice {
    switch (this) {
      case PriceRange.ALL:
        return null;
      case PriceRange.UNDER_100K:
        return null;
      case PriceRange.FROM_100K_TO_200K:
        return 100000;
      case PriceRange.FROM_200K_TO_500K:
        return 200000;
      case PriceRange.FROM_500K_TO_1M:
        return 500000;
      case PriceRange.FROM_1M_TO_3M:
        return 1000000;
      case PriceRange.OVER_3M:
        return 3000000;
    }
  }

  /// Lấy giá trị max (nullable)
  double? get maxPrice {
    switch (this) {
      case PriceRange.ALL:
        return null;
      case PriceRange.UNDER_100K:
        return 100000;
      case PriceRange.FROM_100K_TO_200K:
        return 200000;
      case PriceRange.FROM_200K_TO_500K:
        return 500000;
      case PriceRange.FROM_500K_TO_1M:
        return 1000000;
      case PriceRange.FROM_1M_TO_3M:
        return 3000000;
      case PriceRange.OVER_3M:
        return null;
    }
  }
}

/// Helper để parse từ string sang enum
PriceRange? priceRangeFromString(String? value) {
  if (value == null) return null;

  switch (value.toUpperCase()) {
    case 'ALL':
      return PriceRange.ALL;
    case 'UNDER_100K':
      return PriceRange.UNDER_100K;
    case 'FROM_100K_TO_200K':
      return PriceRange.FROM_100K_TO_200K;
    case 'FROM_200K_TO_500K':
      return PriceRange.FROM_200K_TO_500K;
    case 'FROM_500K_TO_1M':
      return PriceRange.FROM_500K_TO_1M;
    case 'FROM_1M_TO_3M':
      return PriceRange.FROM_1M_TO_3M;
    case 'OVER_3M':
      return PriceRange.OVER_3M;
    default:
      return null;
  }
}
