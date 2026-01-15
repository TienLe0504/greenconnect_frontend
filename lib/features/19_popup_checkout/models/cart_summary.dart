/// Model cho Cart Item hiển thị trong popup
class CartItemSummary {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;
  final String unit;

  CartItemSummary({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.unit,
  });

  /// Tính tổng giá của item này
  double get totalPrice => price * quantity;
}

/// Model cho tóm tắt giỏ hàng
class CheckoutSummary {
  final List<CartItemSummary> items;
  final int totalItems;
  final double totalPrice;
  final int? discountPercentage;

  CheckoutSummary({
    required this.items,
    required this.totalItems,
    required this.totalPrice,
    this.discountPercentage,
  });

  /// Tính số sản phẩm duy nhất
  int get uniqueProducts => items.length;

  /// Tính tổng số lượng từ tất cả items
  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);
}
