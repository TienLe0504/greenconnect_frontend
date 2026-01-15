/// Model cho sản phẩm trong giỏ hàng (dùng chung checkout & payment)
class CartItem {
  final String id; // Cart item ID
  final String? variantId; // Product variant ID (UUID)
  final String name;
  final String imageUrl; // ✅ Chỉ dùng imageUrl (ảnh tải sau)
  final double originalPrice;
  final double? discountPrice;
  final String unit; // "2/kg", "1 can", etc.
  int quantity; // Mutable
  bool isSelected; // Mutable
  final int? minPurchase;
  final int stockQuantity; // ⭐ Tồn kho từ backend (đồng bộ với checkout)

  CartItem({
    required this.id,
    this.variantId,
    required this.name,
    required this.imageUrl,
    required this.originalPrice,
    this.discountPrice,
    required this.unit,
    required this.quantity,
    this.minPurchase,
    this.isSelected = true,
    required this.stockQuantity, // ⭐ Required parameter
  });

  /// Giá cuối cùng (có giảm giá hoặc gốc)
  double get finalPrice => discountPrice ?? originalPrice;

  /// Tổng tiền sản phẩm này
  double get totalPrice => finalPrice * quantity;

  /// Tổng tiền gốc sản phẩm này
  double get totalOriginalPrice => originalPrice * quantity;

  /// Tổng tiền giảm
  double get totalDiscount => totalOriginalPrice - totalPrice;

  /// Copy with để update fields
  CartItem copyWith({
    String? id,
    String? variantId,
    String? name,
    String? imageUrl,
    double? originalPrice,
    double? discountPrice,
    String? unit,
    int? quantity,
    int? minPurchase,
    bool? isSelected,
    int? stockQuantity,
  }) {
    return CartItem(
      id: id ?? this.id,
      variantId: variantId ?? this.variantId,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPrice: discountPrice ?? this.discountPrice,
      unit: unit ?? this.unit,
      quantity: quantity ?? this.quantity,
      minPurchase: minPurchase ?? this.minPurchase,
      isSelected: isSelected ?? this.isSelected,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );
  }

  /// Chuyển thành Map (để serialize nếu cần)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'variantId': variantId,
      'name': name,
      'imageUrl': imageUrl,
      'originalPrice': originalPrice,
      'discountPrice': discountPrice,
      'unit': unit,
      'quantity': quantity,
      'minPurchase': minPurchase,
      'isSelected': isSelected,
      'stockQuantity': stockQuantity,
    };
  }

  /// Từ Map tạo CartItem
  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'] ?? '',
      variantId: map['variantId'],
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      originalPrice: (map['originalPrice'] ?? 0.0).toDouble(),
      discountPrice: map['discountPrice'] != null
          ? (map['discountPrice']).toDouble()
          : null,
      unit: map['unit'] ?? '',
      quantity: map['quantity'] ?? 1,
      minPurchase: map['minPurchase'],
      isSelected: map['isSelected'] ?? true,
      stockQuantity: map['stockQuantity'] ?? 0, // ⭐ Default 0 nếu không có
    );
  }
}
