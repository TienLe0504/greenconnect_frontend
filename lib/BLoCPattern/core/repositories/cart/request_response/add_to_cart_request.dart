/// 🛒 Request để thêm sản phẩm vào giỏ hàng
class AddToCartRequest {
  final String productVariantId;
  final int quantity;

  const AddToCartRequest({
    required this.productVariantId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {'productVariantId': productVariantId, 'quantity': quantity};
  }
}
