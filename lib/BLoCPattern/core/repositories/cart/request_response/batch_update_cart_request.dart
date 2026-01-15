/// 🔄 Request DTO for batch updating multiple cart items
///
/// Used when user edits multiple products then navigates away.
/// All pending updates are sent in a single API call.
class BatchUpdateCartRequest {
  final List<CartItemUpdate> items;

  BatchUpdateCartRequest({required this.items});

  Map<String, dynamic> toJson() => {
    'items': items.map((item) => item.toJson()).toList(),
  };

  @override
  String toString() => 'BatchUpdateCartRequest(items: ${items.length})';
}

/// Single cart item update in batch request
class CartItemUpdate {
  final String cartItemId;
  final int quantity;

  CartItemUpdate({required this.cartItemId, required this.quantity});

  Map<String, dynamic> toJson() => {
    'cartItemId': cartItemId,
    'quantity': quantity,
  };

  @override
  String toString() => 'CartItemUpdate(id: $cartItemId, qty: $quantity)';
}
