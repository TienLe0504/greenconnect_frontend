import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/cart_response.dart';

/// 🛒 Cart State
///
/// States cho CartCubit - quản lý giỏ hàng với SWR pattern

abstract class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Initial state
class CartInitial extends CartState {
  const CartInitial();
}

/// ⏳ Loading state (chỉ khi không có cache)
class CartLoading extends CartState {
  const CartLoading();
}

/// ✅ Loaded state with cart
class CartLoaded extends CartState {
  final CartResponse cart;
  final bool
  isFromCache; // True nếu đang hiển thị cache, false nếu là fresh data

  const CartLoaded({required this.cart, this.isFromCache = false});

  CartLoaded copyWith({CartResponse? cart, bool? isFromCache}) {
    return CartLoaded(
      cart: cart ?? this.cart,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  @override
  List<Object?> get props => [cart, isFromCache];
}

/// 📭 Empty cart state
class CartEmpty extends CartState {
  const CartEmpty();
}

/// ❌ Error state
class CartError extends CartState {
  final String message;

  const CartError(this.message);

  @override
  List<Object?> get props => [message];
}

/// 🔐 Unauthenticated state
class CartUnauthenticated extends CartState {
  final String message;

  const CartUnauthenticated({
    this.message = 'Vui lòng đăng nhập để xem giỏ hàng',
  });

  @override
  List<Object?> get props => [message];
}

/// ➕ Adding to cart state
class CartAdding extends CartState {
  final CartResponse? currentCart; // Cart hiện tại (nếu có)

  const CartAdding({this.currentCart});

  @override
  List<Object?> get props => [currentCart];
}

/// 🔄 Updating item state
class CartUpdating extends CartState {
  final CartResponse currentCart;
  final String cartItemId;

  const CartUpdating({required this.currentCart, required this.cartItemId});

  @override
  List<Object?> get props => [currentCart, cartItemId];
}

/// ❌ Removing item state
class CartRemoving extends CartState {
  final CartResponse currentCart;
  final String cartItemId;

  const CartRemoving({required this.currentCart, required this.cartItemId});

  @override
  List<Object?> get props => [currentCart, cartItemId];
}

/// 🗑️ Clearing cart state
class CartClearing extends CartState {
  const CartClearing();
}
