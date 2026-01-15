import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/cart_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/add_to_cart_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/update_cart_item_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/batch_update_cart_request.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'cart_state.dart';

/// 🛒 Cart Cubit
///
/// Quản lý state cho cart với SWR pattern và authentication check
class CartCubit extends Cubit<CartState> {
  final CartRepositoryImpl _repository;
  final AuthCubit _authCubit;
  final _logger = LoggerService();

  CartCubit({
    required CartRepositoryImpl repository,
    required AuthCubit authCubit,
  }) : _repository = repository,
       _authCubit = authCubit,
       super(const CartInitial()) {
    // Listen to auth changes
    _authCubit.stream.listen((authState) {
      if (authState is AuthUnauthenticated) {
        // User logged out - clear cart
        emit(const CartUnauthenticated());
      }
    });
  }

  /// 🔐 Check if user is authenticated
  bool get _isAuthenticated {
    final authState = _authCubit.state;
    return authState is AuthAuthenticated || authState is AuthLoginSuccess;
  }

  /// 📦 Load cart với SWR pattern
  ///
  /// [silent] = true: Không emit CartLoading (dùng khi refresh sau update/delete)
  /// [silent] = false: Emit CartLoading bình thường (dùng khi vào trang lần đầu)
  Future<void> loadCart({bool silent = false}) async {
    // Check authentication
    if (!_isAuthenticated) {
      _logger.info('[CartCubit] ❌ User not authenticated');
      emit(const CartUnauthenticated());
      return;
    }

    try {
      _logger.info('[CartCubit] 🔄 Loading cart with SWR... (silent: $silent)');

      // ✅ Chỉ emit loading state nếu KHÔNG phải silent mode
      if (!silent) {
        emit(const CartLoading());
      }

      // ✅ SWR: Repository sẽ emit cache trước (nếu có), sau đó revalidate
      final cart = await _repository.getCartWithSWR(
        onDataReceived: (cart, {required isFromCache}) {
          if (cart.items.isEmpty) {
            _logger.info('[CartCubit] 📭 Cart is empty');
            emit(const CartEmpty());
          } else {
            _logger.success(
              '[CartCubit] ✅ Cart loaded (${cart.totalItems} items) - ${isFromCache ? "CACHE" : "FRESH"}',
            );
            emit(CartLoaded(cart: cart, isFromCache: isFromCache));
          }
        },
      );

      // ✅ Đảm bảo luôn emit final state sau khi SWR hoàn thành
      // Repository đã luôn gọi callback với fresh data, nhưng check thêm cho an toàn
      if (state is! CartLoaded && state is! CartEmpty) {
        if (cart.items.isEmpty) {
          emit(const CartEmpty());
        } else {
          emit(CartLoaded(cart: cart, isFromCache: false));
        }
      }
    } catch (e, stackTrace) {
      _logger.error('[CartCubit] ❌ Error loading cart', e, stackTrace);

      if (e.toString().contains('đăng nhập')) {
        emit(const CartUnauthenticated());
      } else {
        emit(CartError(e.toString()));
      }
    }
  }

  /// ➕ Add to cart
  Future<void> addToCart({
    required String productVariantId,
    required int quantity,
  }) async {
    if (!_isAuthenticated) {
      emit(
        const CartUnauthenticated(
          message: 'Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng',
        ),
      );
      return;
    }

    final currentState = state;
    try {
      _logger.info(
        '[CartCubit] ➕ Adding to cart - Variant: $productVariantId, Qty: $quantity',
      );

      // Emit adding state
      emit(
        CartAdding(
          currentCart: currentState is CartLoaded ? currentState.cart : null,
        ),
      );

      final request = AddToCartRequest(
        productVariantId: productVariantId,
        quantity: quantity,
      );

      await _repository.addToCart(request);
      _logger.success('[CartCubit] ✅ Added to cart successfully');

      // Reload cart to get updated data (silent mode - không hiện skeleton)
      await loadCart(silent: true);
    } catch (e, stackTrace) {
      _logger.error('[CartCubit] ❌ Error adding to cart', e, stackTrace);

      // Restore previous state
      if (currentState is CartLoaded) {
        emit(currentState);
      } else if (e.toString().contains('đăng nhập')) {
        emit(const CartUnauthenticated());
      } else {
        emit(CartError(e.toString()));
      }
    }
  }

  /// ➕ Add or Update cart (Smart Add - Backend xử lý logic)
  ///
  /// Backend tự động kiểm tra:
  /// - Nếu sản phẩm chưa có → Thêm mới
  /// - Nếu sản phẩm đã có → Cộng dồn quantity
  Future<void> addOrUpdateCart({
    required String productVariantId,
    required int quantity,
  }) async {
    if (!_isAuthenticated) {
      emit(
        const CartUnauthenticated(
          message: 'Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng',
        ),
      );
      return;
    }

    final currentState = state;
    try {
      _logger.info(
        '[CartCubit] ➕ Add or Update cart - Variant: $productVariantId, Qty: $quantity',
      );

      // Emit adding state
      emit(
        CartAdding(
          currentCart: currentState is CartLoaded ? currentState.cart : null,
        ),
      );

      final request = AddToCartRequest(
        productVariantId: productVariantId,
        quantity: quantity,
      );

      await _repository.addOrUpdateCart(request);
      _logger.success('[CartCubit] ✅ Cart updated successfully');

      // Reload cart to get updated data (silent mode - không hiện skeleton)
      await loadCart(silent: true);
    } catch (e, stackTrace) {
      _logger.error('[CartCubit] ❌ Error add/update cart', e, stackTrace);

      // Restore previous state
      if (currentState is CartLoaded) {
        emit(currentState);
      } else if (e.toString().contains('đăng nhập')) {
        emit(const CartUnauthenticated());
      } else {
        emit(CartError(e.toString()));
      }
    }
  }

  /// 🔄 Update cart item quantity
  Future<void> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) async {
    if (!_isAuthenticated) {
      emit(const CartUnauthenticated());
      return;
    }

    final currentState = state;
    if (currentState is! CartLoaded) return;

    try {
      _logger.info(
        '[CartCubit] 🔄 Updating cart item - ID: $cartItemId, Qty: $quantity',
      );

      // Emit updating state
      emit(
        CartUpdating(currentCart: currentState.cart, cartItemId: cartItemId),
      );

      final request = UpdateCartItemRequest(
        cartItemId: cartItemId,
        quantity: quantity,
      );

      final updatedItem = await _repository.updateCartItem(request);

      if (updatedItem == null) {
        // Item was removed (quantity = 0)
        _logger.info('[CartCubit] ✅ Item removed (quantity = 0)');
      } else {
        _logger.success('[CartCubit] ✅ Item quantity updated');
      }

      // Reload cart (silent mode - không hiện skeleton)
      await loadCart(silent: true);
    } catch (e, stackTrace) {
      _logger.error('[CartCubit] ❌ Error updating cart item', e, stackTrace);
      emit(currentState); // Restore previous state
    }
  }

  /// 🔄 Batch update multiple cart items (for dispose scenario)
  ///
  /// When user edits 5-6 products then navigates away,
  /// send all pending updates in a single API call instead of losing data
  ///
  /// Fire-and-Forget pattern: No await, no state emission
  void batchUpdateCartItems(Map<String, int> updates) {
    if (!_isAuthenticated) {
      _logger.warning('[CartCubit] ⚠️ Cannot batch update - not authenticated');
      return;
    }

    if (updates.isEmpty) {
      _logger.info('[CartCubit] ℹ️ No pending updates to batch');
      return;
    }

    _logger.info(
      '[CartCubit] 🚀 Fire-and-Forget batch update (${updates.length} items)',
    );

    // Convert Map to BatchUpdateCartRequest
    final items = updates.entries
        .map((e) => CartItemUpdate(cartItemId: e.key, quantity: e.value))
        .toList();

    final request = BatchUpdateCartRequest(items: items);

    // 🔥 Fire and Forget - không await, không emit state
    // Chỉ ghi log để theo dõi
    _repository
        .batchUpdateCartItems(request)
        .then((_) {
          _logger.success('[CartCubit] ✅ Batch update completed in background');
        })
        .catchError((e, stackTrace) {
          _logger.error(
            '[CartCubit] ❌ Batch update failed in background',
            e,
            stackTrace,
          );
        });
  }

  /// ❌ Remove item from cart
  Future<void> removeItem(String cartItemId) async {
    if (!_isAuthenticated) {
      emit(const CartUnauthenticated());
      return;
    }

    final currentState = state;
    if (currentState is! CartLoaded) return;

    try {
      _logger.info('[CartCubit] ❌ Removing cart item: $cartItemId');

      emit(
        CartRemoving(currentCart: currentState.cart, cartItemId: cartItemId),
      );

      await _repository.removeCartItem(cartItemId);
      _logger.success('[CartCubit] ✅ Item removed');

      // Reload cart (silent mode - không hiện skeleton)
      await loadCart(silent: true);
    } catch (e, stackTrace) {
      _logger.error('[CartCubit] ❌ Error removing cart item', e, stackTrace);
      emit(currentState); // Restore previous state
    }
  }

  /// 🗑️ Remove multiple items from cart (batch delete)
  Future<void> removeItemsBatch(List<String> cartItemIds) async {
    if (!_isAuthenticated) {
      emit(const CartUnauthenticated());
      return;
    }

    if (cartItemIds.isEmpty) {
      _logger.warning('[CartCubit] ⚠️ No items to remove');
      return;
    }

    final currentState = state;
    if (currentState is! CartLoaded) return;

    try {
      _logger.info(
        '[CartCubit] 🗑️ Removing ${cartItemIds.length} cart items...',
      );

      emit(const CartClearing()); // Sử dụng clearing state cho batch delete

      await _repository.removeCartItemsBatch(cartItemIds);
      _logger.success('[CartCubit] ✅ ${cartItemIds.length} items removed');

      // Reload cart (silent mode - không hiện skeleton)
      await loadCart(silent: true);
    } catch (e, stackTrace) {
      _logger.error('[CartCubit] ❌ Error removing cart items', e, stackTrace);
      emit(currentState); // Restore previous state
    }
  }

  /// 🗑️ Clear entire cart (with API call)
  Future<void> clearCart() async {
    if (!_isAuthenticated) {
      emit(const CartUnauthenticated());
      return;
    }

    try {
      _logger.info('[CartCubit] 🗑️ Clearing cart...');
      emit(const CartClearing());

      await _repository.clearCart();
      _logger.success('[CartCubit] ✅ Cart cleared');

      emit(const CartEmpty());
    } catch (e, stackTrace) {
      _logger.error('[CartCubit] ❌ Error clearing cart', e, stackTrace);
      emit(CartError(e.toString()));
    }
  }

  /// 🗑️ Clear local cart data only (for logout - NO API call)
  ///
  /// Gọi khi logout để xóa cache và state mà không cần gọi API server
  Future<void> clearLocalCartData() async {
    try {
      _logger.info('[CartCubit] 🗑️ Clearing local cart data for logout...');

      // Xóa cache local
      await _repository.clearCartCache();

      // Reset state
      emit(const CartEmpty());

      _logger.success('[CartCubit] ✅ Local cart data cleared');
    } catch (e, stackTrace) {
      _logger.error(
        '[CartCubit] ❌ Error clearing local cart data',
        e,
        stackTrace,
      );
      // Vẫn emit Empty state dù có lỗi
      emit(const CartEmpty());
    }
  }

  /// 🔢 Get cart item count
  Future<int> getCartItemCount() async {
    if (!_isAuthenticated) return 0;

    try {
      final count = await _repository.getCartItemCount();
      _logger.info('[CartCubit] 🔢 Cart item count: $count');
      return count;
    } catch (e) {
      _logger.error('[CartCubit] ❌ Error getting cart count', e);
      return 0;
    }
  }

  /// 🔢 Get total quantity (for badge)
  Future<int> getTotalQuantity() async {
    if (!_isAuthenticated) return 0;

    try {
      final quantity = await _repository.getTotalQuantity();
      _logger.info('[CartCubit] 🔢 Total quantity: $quantity');
      return quantity;
    } catch (e) {
      _logger.error('[CartCubit] ❌ Error getting total quantity', e);
      return 0;
    }
  }

  /// 🔄 Refresh cart (clear cache and reload)
  Future<void> refresh() async {
    if (!_isAuthenticated) {
      emit(const CartUnauthenticated());
      return;
    }

    try {
      _logger.info('[CartCubit] 🔄 Refreshing cart...');
      await _repository.clearCartCache();
      await loadCart();
    } catch (e, stackTrace) {
      _logger.error('[CartCubit] ❌ Error refreshing cart', e, stackTrace);
      emit(CartError(e.toString()));
    }
  }
}
