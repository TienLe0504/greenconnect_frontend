import 'dart:convert';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/add_to_cart_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/update_cart_item_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/batch_update_cart_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/batch_update_cart_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/cart_item_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/cart_response.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';

/// 🛒 Callback khi nhận được dữ liệu giỏ hàng (SWR pattern)
typedef OnCartDataReceived =
    void Function(CartResponse cart, {required bool isFromCache});

/// 🛒 Cart Repository Implementation với SWR Pattern
///
/// ⚠️ REQUIRES AUTHENTICATION - Tất cả endpoints cần đăng nhập
///
/// Features:
/// - SWR (Stale-While-Revalidate) pattern
/// - Auth check trước khi gọi API
/// - Cache management per user
class CartRepositoryImpl {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;
  final AuthCubit _authCubit;

  CartRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
    required AuthCubit authCubit,
  }) : _apiClient = apiClient ?? ApiClient(),
       _cacheManager = cacheManager ?? CacheManager(),
       _authCubit = authCubit;

  /// 🔐 Kiểm tra authentication
  bool _isAuthenticated() {
    final state = _authCubit.state;
    return state is AuthAuthenticated || state is AuthLoginSuccess;
  }

  /// 🔐 Lấy userId từ auth state
  String? _getUserId() {
    final state = _authCubit.state;
    if (state is AuthAuthenticated) {
      return state.user.id;
    } else if (state is AuthLoginSuccess) {
      return state.user.id;
    }
    return null;
  }

  /// 🔑 Tạo cache key cho user
  String _getCacheKey() {
    final userId = _getUserId();
    if (userId == null) throw Exception('User not authenticated');
    return 'cart_$userId';
  }

  // ============================================
  // 🗑️ REMOVE CART ITEMS BATCH
  // ============================================

  /// 🗑️ Xóa nhiều items khỏi giỏ hàng (batch delete)
  Future<void> removeCartItemsBatch(List<String> cartItemIds) async {
    // 🔐 Check authentication
    if (!_isAuthenticated()) {
      throw Exception('Vui lòng đăng nhập');
    }

    print(
      '[CartRepo] 🗑️ removeCartItemsBatch - Deleting ${cartItemIds.length} items',
    );

    try {
      final response = await _apiClient.delete(
        ApiEndpoints.removeCartItemsBatch,
        data: cartItemIds, // Gửi list UUID
      );

      print('[CartRepo] ✅ Batch delete successful: ${response.data}');

      // Clear cache để force refresh
      final cacheKey = _getCacheKey();
      await _cacheManager.delete(cacheKey);
      print('[CartRepo] 🗑️ Cache cleared after batch delete');
    } catch (e) {
      print('[CartRepo] ❌ Batch delete failed: $e');
      rethrow;
    }
  }

  // ============================================
  // 📦 GET CART WITH SWR
  // ============================================

  /// 📦 Lấy giỏ hàng với SWR pattern
  Future<CartResponse> getCartWithSWR({
    required OnCartDataReceived onDataReceived,
  }) async {
    // 🔐 Check authentication
    if (!_isAuthenticated()) {
      print('[CartRepo] ❌ User not authenticated');
      throw Exception('Vui lòng đăng nhập để xem giỏ hàng');
    }

    print('[CartRepo] 🛒 getCartWithSWR - User authenticated');

    final cacheKey = _getCacheKey();

    // ✅ Step 1: STALE - Check cache và emit ngay lập tức
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedCart = CartResponse.fromJson(cachedData);
        print(
          '[CartRepo] ✅ STALE: Cache hit! Emitting cached cart (${cachedCart.totalItems} items)',
        );
        onDataReceived(cachedCart, isFromCache: true);
      } catch (e) {
        print('[CartRepo] ❌ Cache parse error: $e');
      }
    } else {
      print('[CartRepo] ❌ Cache miss - Will show loading');
    }

    // ✅ Step 2: REVALIDATE - API call in background
    try {
      print('[CartRepo] 🌐 API call for cart...');

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.getCart,
      );

      if (!response.success || response.data == null) {
        print('[CartRepo] ❌ API failed: ${response.message}');
        if (cachedData != null) return CartResponse.fromJson(cachedData);
        throw Exception(response.message ?? 'Failed to load cart');
      }

      print('[CartRepo] 📥 Response received successfully');

      // ✅ Extract 'data' field from API response wrapper
      final responseData = response.data!;
      final cartData = responseData['data'] as Map<String, dynamic>;

      final freshCart = CartResponse.fromJson(cartData);
      print(
        '[CartRepo] ✅ Cart parsed: ${freshCart.totalItems} items, Total: \$${freshCart.totalAmount}',
      );

      // ✅ Step 3: So sánh với cache
      bool shouldUpdate = cachedData == null;
      if (!shouldUpdate) {
        final cachedJson = jsonEncode(cachedData);
        final freshJson = jsonEncode(cartData);
        shouldUpdate = cachedJson != freshJson;
      }

      // ✅ Step 4: Update cache và LUÔN emit fresh data
      if (shouldUpdate) {
        print('[CartRepo] 🔄 REVALIDATE: Data changed - Updating cache');
        await _cacheManager.set(
          cacheKey,
          cartData,
          CachePolicy.cart, // 7 days persistence
        );
      } else {
        print('[CartRepo] ✨ REVALIDATE: Data unchanged - Cache still valid');
      }

      // ✅ LUÔN emit fresh data để đảm bảo UI luôn nhận được CartLoaded state
      onDataReceived(freshCart, isFromCache: false);

      return freshCart;
    } catch (e, stackTrace) {
      print('[CartRepo] ❌ API error: $e');
      print('[CartRepo] ❌ Stack trace: $stackTrace');
      rethrow;
    }
  }

  // ============================================
  // ➕ ADD TO CART
  // ============================================

  Future<CartItemResponse> addToCart(AddToCartRequest request) async {
    // 🔐 Check authentication
    if (!_isAuthenticated()) {
      throw Exception('Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng');
    }

    print(
      '[CartRepo] ➕ Adding to cart - Variant: ${request.productVariantId}, Qty: ${request.quantity}',
    );

    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.addToCart,
        data: request.toJson(),
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message ?? 'Failed to add to cart');
      }

      final responseData = response.data!;
      final itemData = responseData['data'] as Map<String, dynamic>;
      final cartItem = CartItemResponse.fromJson(itemData);

      print('[CartRepo] ✅ Item added to cart: ${cartItem.id}');

      // 🗑️ Clear cache để force reload
      await clearCartCache();

      return cartItem;
    } catch (e) {
      print('[CartRepo] ❌ Add to cart error: $e');
      rethrow;
    }
  }

  // ============================================
  // ➕ ADD OR UPDATE CART (Smart Add - Backend xử lý logic)
  // ============================================

  /// ➕ Thêm hoặc cập nhật giỏ hàng (Backend tự động kiểm tra)
  ///
  /// Backend logic:
  /// - Nếu sản phẩm chưa có → Thêm mới
  /// - Nếu sản phẩm đã có → Cộng dồn quantity (current + new)
  Future<CartItemResponse> addOrUpdateCart(AddToCartRequest request) async {
    // 🔐 Check authentication
    if (!_isAuthenticated()) {
      throw Exception('Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng');
    }

    print(
      '[CartRepo] ➕ Add or Update cart - Variant: ${request.productVariantId}, Qty: ${request.quantity}',
    );

    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.addOrUpdateCart,
        data: request.toJson(),
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message ?? 'Failed to add/update cart');
      }

      final responseData = response.data!;
      final itemData = responseData['data'] as Map<String, dynamic>;
      final cartItem = CartItemResponse.fromJson(itemData);

      print('[CartRepo] ✅ Cart item added/updated: ${cartItem.id}');

      // 🗑️ Clear cache để force reload
      await clearCartCache();

      return cartItem;
    } catch (e) {
      print('[CartRepo] ❌ Add or update cart error: $e');
      rethrow;
    }
  }

  // ============================================
  // 🔄 UPDATE CART ITEM
  // ============================================

  Future<CartItemResponse?> updateCartItem(
    UpdateCartItemRequest request,
  ) async {
    // 🔐 Check authentication
    if (!_isAuthenticated()) {
      throw Exception('Vui lòng đăng nhập để cập nhật giỏ hàng');
    }

    print(
      '[CartRepo] 🔄 Updating cart item - ID: ${request.cartItemId}, Qty: ${request.quantity}',
    );

    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        ApiEndpoints.updateCartItem,
        data: request.toJson(),
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message ?? 'Failed to update cart item');
      }

      final responseData = response.data!;
      final itemData = responseData['data'];

      // Nếu quantity = 0, backend trả về null (đã xóa item)
      if (itemData == null) {
        print('[CartRepo] ✅ Item removed (quantity = 0)');
        await clearCartCache();
        return null;
      }

      final cartItem = CartItemResponse.fromJson(
        itemData as Map<String, dynamic>,
      );
      print('[CartRepo] ✅ Item updated: ${cartItem.quantity}');

      // 🗑️ Clear cache để force reload
      await clearCartCache();

      return cartItem;
    } catch (e) {
      print('[CartRepo] ❌ Update cart item error: $e');
      rethrow;
    }
  }

  // ============================================
  // 🔄 BATCH UPDATE CART ITEMS
  // ============================================

  /// 🔄 Batch update multiple cart items (for dispose scenario)
  ///
  /// When user edits multiple products then navigates away,
  /// send all pending updates in a single API call
  Future<BatchUpdateCartResponse> batchUpdateCartItems(
    BatchUpdateCartRequest request,
  ) async {
    // 🔐 Check authentication
    if (!_isAuthenticated()) {
      throw Exception('Vui lòng đăng nhập để cập nhật giỏ hàng');
    }

    print('[CartRepo] 🔄 Batch updating ${request.items.length} cart items...');

    // 🗑️ CRITICAL: Clear cache BEFORE API call
    // Đảm bảo khi user quay lại -> Cache Miss -> Load fresh data
    final cacheKey = _getCacheKey();
    await _cacheManager.delete(cacheKey);
    print('[CartRepo] 🗑️ Cache cleared BEFORE batch update');

    try {
      final response = await _apiClient.put<Map<String, dynamic>>(
        ApiEndpoints.batchUpdateCartItems,
        data: request.toJson(),
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message ?? 'Failed to batch update cart');
      }

      final responseData = response.data!;
      final batchResponse = BatchUpdateCartResponse.fromJson(
        responseData['data'] as Map<String, dynamic>,
      );

      print('[CartRepo] ✅ Batch update complete: ${batchResponse.result}');

      return batchResponse;
    } catch (e) {
      print('[CartRepo] ❌ Batch update error: $e');
      rethrow;
    }
  }

  // ============================================
  // ❌ REMOVE CART ITEM
  // ============================================

  Future<void> removeCartItem(String cartItemId) async {
    // 🔐 Check authentication
    if (!_isAuthenticated()) {
      throw Exception('Vui lòng đăng nhập để xóa sản phẩm');
    }

    print('[CartRepo] ❌ Removing cart item: $cartItemId');

    try {
      final endpoint = ApiEndpoints.removeCartItem.replaceAll(
        '{cartItemId}',
        cartItemId,
      );

      final response = await _apiClient.delete<Map<String, dynamic>>(endpoint);

      if (!response.success) {
        throw Exception(response.message ?? 'Failed to remove cart item');
      }

      print('[CartRepo] ✅ Item removed successfully');

      // 🗑️ Clear cache để force reload
      await clearCartCache();
    } catch (e) {
      print('[CartRepo] ❌ Remove cart item error: $e');
      rethrow;
    }
  }

  // ============================================
  // 🗑️ CLEAR CART
  // ============================================

  Future<void> clearCart() async {
    // 🔐 Check authentication
    if (!_isAuthenticated()) {
      throw Exception('Vui lòng đăng nhập');
    }

    print('[CartRepo] 🗑️ Clearing cart');

    try {
      final response = await _apiClient.delete<Map<String, dynamic>>(
        ApiEndpoints.clearCart,
      );

      if (!response.success) {
        throw Exception(response.message ?? 'Failed to clear cart');
      }

      print('[CartRepo] ✅ Cart cleared successfully');

      // 🗑️ Clear cache
      await clearCartCache();
    } catch (e) {
      print('[CartRepo] ❌ Clear cart error: $e');
      rethrow;
    }
  }

  // ============================================
  // 🔢 GET COUNTS
  // ============================================

  Future<int> getCartItemCount() async {
    if (!_isAuthenticated()) return 0;

    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.getCartItemCount,
      );

      if (!response.success || response.data == null) return 0;

      final count = response.data!['data'] as int? ?? 0;
      return count;
    } catch (e) {
      print('[CartRepo] ❌ Get cart count error: $e');
      return 0;
    }
  }

  Future<int> getTotalQuantity() async {
    if (!_isAuthenticated()) return 0;

    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.getTotalQuantity,
      );

      if (!response.success || response.data == null) return 0;

      final quantity = response.data!['data'] as int? ?? 0;
      return quantity;
    } catch (e) {
      print('[CartRepo] ❌ Get total quantity error: $e');
      return 0;
    }
  }

  // ============================================
  // 🗑️ CLEAR CACHE
  // ============================================

  Future<void> clearCartCache() async {
    try {
      final cacheKey = _getCacheKey();
      await _cacheManager.delete(cacheKey);
      print('[CartRepo] ✅ Cache cleared');
    } catch (e) {
      print('[CartRepo] ❌ Clear cache error: $e');
    }
  }
}
