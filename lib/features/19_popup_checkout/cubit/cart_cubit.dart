import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';

/// State cho Cart Cubit
class CartState {
  final List<CartItem> items;
  final bool isLoading;

  CartState({required this.items, this.isLoading = false});

  CartState copyWith({List<CartItem>? items, bool? isLoading}) {
    return CartState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Cubit để quản lý cart items từ CheckOutScreen
class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState(items: []));

  /// Cập nhật danh sách cart items từ CheckOutScreen
  void updateCartItems(List<CartItem> items) {
    emit(state.copyWith(items: items));
  }

  /// Thêm item vào giỏ hàng
  void addItem(CartItem item) {
    final items = [...state.items];
    items.add(item);
    emit(state.copyWith(items: items));
  }

  /// Xóa item khỏi giỏ hàng
  void removeItem(String itemId) {
    final items = state.items.where((item) => item.id != itemId).toList();
    emit(state.copyWith(items: items));
  }

  /// Cập nhật số lượng item
  void updateItemQuantity(String itemId, int quantity) {
    final items = state.items.map((item) {
      if (item.id == itemId) {
        item.quantity = quantity;
      }
      return item;
    }).toList();
    emit(state.copyWith(items: items));
  }

  /// Clear tất cả items
  void clearCart() {
    emit(state.copyWith(items: []));
  }

  /// Get tổng số lượng items
  int getTotalItemCount() {
    return state.items.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Get tổng giá
  double getTotalPrice() {
    return state.items.fold(0, (sum, item) => sum + item.totalPrice);
  }
}
