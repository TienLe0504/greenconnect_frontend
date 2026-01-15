/// 🔄 Request để cập nhật số lượng sản phẩm trong giỏ hàng
class UpdateCartItemRequest {
  final String cartItemId;
  final int quantity;

  const UpdateCartItemRequest({
    required this.cartItemId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {'cartItemId': cartItemId, 'quantity': quantity};
  }
}
