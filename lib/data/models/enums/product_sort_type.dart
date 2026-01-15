/// Enum định nghĩa các kiểu sắp xếp sản phẩm
enum ProductSortType {
  PRICE_ASC,
  PRICE_DESC,
  NAME_ASC,
  NAME_DESC,
  NEWEST,
  OLDEST,
  RATING_ASC,
  RATING_DESC,
}

/// Extension để lấy label và giá trị API cho ProductSortType
extension ProductSortTypeExtension on ProductSortType {
  /// Lấy label hiển thị cho người dùng
  String get label {
    switch (this) {
      case ProductSortType.PRICE_ASC:
        return 'Giá thấp đến cao';
      case ProductSortType.PRICE_DESC:
        return 'Giá cao đến thấp';
      case ProductSortType.NAME_ASC:
        return 'Tên A-Z';
      case ProductSortType.NAME_DESC:
        return 'Tên Z-A';
      case ProductSortType.NEWEST:
        return 'Mới nhất';
      case ProductSortType.OLDEST:
        return 'Cũ nhất';
      case ProductSortType.RATING_ASC:
        return 'Đánh giá thấp đến cao';
      case ProductSortType.RATING_DESC:
        return 'Đánh giá cao đến thấp';
    }
  }

  /// ✅ Lấy giá trị enum name để gửi lên API (NEWEST, OLDEST, PRICE_ASC...)
  /// Backend Java sử dụng enum ProductSortType với các giá trị này
  String get apiValue {
    return name; // Trả về enum name: PRICE_ASC, NEWEST, OLDEST...
  }
}

/// Helper để parse từ string sang enum
ProductSortType? productSortTypeFromString(String? value) {
  if (value == null) return null;

  switch (value.toUpperCase()) {
    case 'PRICE_ASC':
      return ProductSortType.PRICE_ASC;
    case 'PRICE_DESC':
      return ProductSortType.PRICE_DESC;
    case 'NAME_ASC':
      return ProductSortType.NAME_ASC;
    case 'NAME_DESC':
      return ProductSortType.NAME_DESC;
    case 'NEWEST':
      return ProductSortType.NEWEST;
    case 'OLDEST':
      return ProductSortType.OLDEST;
    case 'RATING_ASC':
      return ProductSortType.RATING_ASC;
    case 'RATING_DESC':
      return ProductSortType.RATING_DESC;
    default:
      return null;
  }
}
