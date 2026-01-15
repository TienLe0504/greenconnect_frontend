/// 🛒 Cart Repository Interface

abstract class CartRepository {
  // Get cart
  Future<List<dynamic>> getCartItems();
  Future<int> getCartCount();

  // Add/Update/Remove
  Future<dynamic> addToCart(String variantId, int quantity);
  Future<void> updateCartItem(String itemId, int quantity);
  Future<void> removeFromCart(String itemId);
  Future<void> clearCart();

  // Batch operations
  Future<void> updateMultipleItems(Map<String, int> items);

  // Cache
  Future<void> refreshCart();
  Future<void> clearCache();
}
