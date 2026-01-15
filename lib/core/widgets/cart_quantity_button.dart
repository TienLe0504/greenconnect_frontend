// lib/core/widgets/cart_quantity_button.dart
// Widget tái sử dụng để hiển thị nút + hoặc - số lượng + dựa vào CartState
// Đồng bộ qua BLoC broadcast cho tất cả các thẻ sản phẩm

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';

/// Widget hiển thị nút thêm giỏ hàng với đồng bộ số lượng
/// - Nếu sản phẩm chưa có trong giỏ: hiển thị nút +
/// - Nếu sản phẩm đã có trong giỏ (biến thể default): hiển thị - số lượng +
/// Tự động đồng bộ qua BLoC broadcast
/// ✅ Tối ưu: chỉ rebuild khi quantity của variantId này thay đổi
class CartQuantityButton extends StatelessWidget {
  /// ID của product variant (biến thể default)
  final String variantId;

  /// ID của product (để check trong giỏ hàng)
  final String productId;

  /// Số lượng tồn kho
  final int stockQuantity;

  /// Kích thước của button
  final CartButtonSize size;

  /// Có hiển thị text "Thêm" khi hover không (chỉ cho web)
  final bool showHoverText;

  /// Trạng thái hover (từ parent widget)
  final bool isHovered;

  /// Callback khi không đăng nhập (optional)
  final VoidCallback? onUnauthenticated;

  /// Callback khi không phải customer (optional)
  final VoidCallback? onNotCustomer;

  const CartQuantityButton({
    super.key,
    required this.variantId,
    required this.productId,
    required this.stockQuantity,
    this.size = CartButtonSize.medium,
    this.showHoverText = false,
    this.isHovered = false,
    this.onUnauthenticated,
    this.onNotCustomer,
  });

  /// ✅ Helper: Lấy quantity của variantId từ BẤT KỲ CartState nào có chứa cart data
  int _getQuantityFromState(CartState state) {
    // CartLoaded - state chính
    if (state is CartLoaded) {
      for (final item in state.cart.items) {
        if (item.productVariant.id == variantId) {
          return item.quantity;
        }
      }
      return 0;
    }

    // CartAdding - có currentCart
    if (state is CartAdding && state.currentCart != null) {
      for (final item in state.currentCart!.items) {
        if (item.productVariant.id == variantId) {
          return item.quantity;
        }
      }
      return 0;
    }

    // CartUpdating - có currentCart
    if (state is CartUpdating) {
      for (final item in state.currentCart.items) {
        if (item.productVariant.id == variantId) {
          return item.quantity;
        }
      }
      return 0;
    }

    // CartRemoving - có currentCart
    if (state is CartRemoving) {
      for (final item in state.currentCart.items) {
        if (item.productVariant.id == variantId) {
          return item.quantity;
        }
      }
      return 0;
    }

    // CartEmpty, CartInitial, CartLoading, CartError...
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      // ✅ Chỉ rebuild khi quantity của ĐÚNG variantId này thay đổi
      buildWhen: (previous, current) {
        final prevQty = _getQuantityFromState(previous);
        final currQty = _getQuantityFromState(current);

        // Chỉ rebuild nếu quantity thực sự thay đổi
        return prevQty != currQty;
      },
      builder: (context, cartState) {
        // Tìm số lượng của biến thể này trong giỏ hàng
        int quantityInCart = _getQuantityFromState(cartState);
        String? cartItemId;

        if (cartState is CartLoaded) {
          for (final item in cartState.cart.items) {
            if (item.productVariant.id == variantId) {
              cartItemId = item.id;
              break;
            }
          }
        }

        // Nếu đã có trong giỏ hàng → hiển thị - số lượng +
        if (quantityInCart > 0 && cartItemId != null) {
          return _buildQuantityControls(context, quantityInCart, cartItemId);
        }

        // Chưa có trong giỏ → hiển thị nút +
        return _buildAddButton(context);
      },
    );
  }

  /// Nút + đơn giản khi chưa có sản phẩm trong giỏ
  Widget _buildAddButton(BuildContext context) {
    final dimensions = _getDimensions();

    return GestureDetector(
      onTap: () => _handleAdd(context),
      child: Material(
        color: Colors.transparent,
        elevation: 0,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE0F2F7), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5A6BFF).withOpacity(0.1),
                blurRadius: 6,
                offset: const Offset(0, 0),
              ),
            ],
          ),
          child: showHoverText && isHovered
              ? Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: dimensions['paddingH']!,
                    vertical: dimensions['paddingV']!,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Thêm',
                        style: TextStyle(
                          color: const Color.fromARGB(255, 39, 29, 146),
                          fontSize: dimensions['textSize']!,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      SizedBox(width: dimensions['spacing']!),
                      Icon(
                        Icons.add,
                        color: const Color.fromARGB(255, 39, 29, 146),
                        size: dimensions['iconSize']!,
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: EdgeInsets.all(dimensions['iconPadding']!),
                  child: Icon(
                    Icons.add,
                    color: const Color.fromARGB(255, 39, 29, 146),
                    size: dimensions['iconSize']!,
                  ),
                ),
        ),
      ),
    );
  }

  /// Widget - số lượng + khi đã có sản phẩm trong giỏ
  Widget _buildQuantityControls(
    BuildContext context,
    int quantity,
    String cartItemId,
  ) {
    final dimensions = _getDimensions();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE0F2F7), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5A6BFF).withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Nút -
          _buildControlButton(
            icon: Icons.remove,
            onTap: () => _handleDecrease(context, quantity, cartItemId),
            dimensions: dimensions,
          ),
          // Số lượng
          Container(
            constraints: BoxConstraints(minWidth: dimensions['quantityWidth']!),
            padding: EdgeInsets.symmetric(
              horizontal: dimensions['quantityPaddingH']!,
            ),
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color.fromARGB(255, 39, 29, 146),
                fontSize: dimensions['quantityFontSize']!,
                fontWeight: FontWeight.w700,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
          // Nút +
          _buildControlButton(
            icon: Icons.add,
            onTap: () => _handleIncrease(context, quantity, cartItemId),
            dimensions: dimensions,
            enabled: quantity < stockQuantity,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
    required Map<String, double> dimensions,
    bool enabled = true,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: EdgeInsets.all(dimensions['controlPadding']!),
        child: Icon(
          icon,
          color: enabled
              ? const Color.fromARGB(255, 39, 29, 146)
              : const Color.fromARGB(255, 39, 29, 146).withOpacity(0.3),
          size: dimensions['controlIconSize']!,
        ),
      ),
    );
  }

  /// Xử lý thêm sản phẩm vào giỏ
  void _handleAdd(BuildContext context) {
    // Kiểm tra authentication
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      onUnauthenticated?.call();
      return;
    }

    // Kiểm tra role customer
    if (authState.user.primaryRole != 'CUSTOMER') {
      onNotCustomer?.call();
      return;
    }

    // Kiểm tra stock
    if (stockQuantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sản phẩm đã hết hàng'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Thêm vào giỏ hàng
    context.read<CartCubit>().addOrUpdateCart(
      productVariantId: variantId,
      quantity: 1,
    );
  }

  /// Xử lý tăng số lượng
  void _handleIncrease(
    BuildContext context,
    int currentQuantity,
    String cartItemId,
  ) {
    if (currentQuantity >= stockQuantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Chỉ còn $stockQuantity sản phẩm trong kho'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    context.read<CartCubit>().updateQuantity(
      cartItemId: cartItemId,
      quantity: currentQuantity + 1,
    );
  }

  /// Xử lý giảm số lượng
  void _handleDecrease(
    BuildContext context,
    int currentQuantity,
    String cartItemId,
  ) {
    if (currentQuantity <= 1) {
      // Xóa khỏi giỏ hàng
      context.read<CartCubit>().removeItem(cartItemId);
    } else {
      context.read<CartCubit>().updateQuantity(
        cartItemId: cartItemId,
        quantity: currentQuantity - 1,
      );
    }
  }

  Map<String, double> _getDimensions() {
    switch (size) {
      case CartButtonSize.small:
        return {
          'iconSize': 18,
          'iconPadding': 6,
          'paddingH': 10,
          'paddingV': 6,
          'textSize': 12,
          'spacing': 4,
          'quantityWidth': 24,
          'quantityPaddingH': 4,
          'quantityFontSize': 12,
          'controlPadding': 6,
          'controlIconSize': 16,
        };
      case CartButtonSize.medium:
        return {
          'iconSize': 22,
          'iconPadding': 8,
          'paddingH': 14,
          'paddingV': 8,
          'textSize': 14,
          'spacing': 6,
          'quantityWidth': 28,
          'quantityPaddingH': 6,
          'quantityFontSize': 14,
          'controlPadding': 8,
          'controlIconSize': 18,
        };
      case CartButtonSize.large:
        return {
          'iconSize': 26,
          'iconPadding': 10,
          'paddingH': 16,
          'paddingV': 10,
          'textSize': 16,
          'spacing': 8,
          'quantityWidth': 32,
          'quantityPaddingH': 8,
          'quantityFontSize': 16,
          'controlPadding': 10,
          'controlIconSize': 20,
        };
    }
  }
}

enum CartButtonSize { small, medium, large }

/// Widget đơn giản hơn cho mobile - không có hover effect
/// ✅ Tối ưu: chỉ rebuild khi quantity của variantId này thay đổi
class CartQuantityButtonMobile extends StatelessWidget {
  final String variantId;
  final String productId;
  final int stockQuantity;
  final double buttonSize;
  final double iconSize;

  const CartQuantityButtonMobile({
    super.key,
    required this.variantId,
    required this.productId,
    required this.stockQuantity,
    this.buttonSize = 36,
    this.iconSize = 26,
  });

  /// ✅ Helper: Lấy quantity của variantId từ BẤT KỲ CartState nào có chứa cart data
  int _getQuantityFromState(CartState state) {
    // CartLoaded - state chính
    if (state is CartLoaded) {
      for (final item in state.cart.items) {
        if (item.productVariant.id == variantId) {
          return item.quantity;
        }
      }
      return 0;
    }

    // CartAdding - có currentCart
    if (state is CartAdding && state.currentCart != null) {
      for (final item in state.currentCart!.items) {
        if (item.productVariant.id == variantId) {
          return item.quantity;
        }
      }
      return 0;
    }

    // CartUpdating - có currentCart
    if (state is CartUpdating) {
      for (final item in state.currentCart.items) {
        if (item.productVariant.id == variantId) {
          return item.quantity;
        }
      }
      return 0;
    }

    // CartRemoving - có currentCart
    if (state is CartRemoving) {
      for (final item in state.currentCart.items) {
        if (item.productVariant.id == variantId) {
          return item.quantity;
        }
      }
      return 0;
    }

    // CartEmpty, CartInitial, CartLoading, CartError...
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      // ✅ Chỉ rebuild khi quantity của ĐÚNG variantId này thay đổi
      buildWhen: (previous, current) {
        final prevQty = _getQuantityFromState(previous);
        final currQty = _getQuantityFromState(current);

        // Chỉ rebuild nếu quantity thực sự thay đổi
        return prevQty != currQty;
      },
      builder: (context, cartState) {
        // Tìm số lượng của biến thể này trong giỏ hàng
        int quantityInCart = _getQuantityFromState(cartState);
        String? cartItemId;

        if (cartState is CartLoaded) {
          for (final item in cartState.cart.items) {
            if (item.productVariant.id == variantId) {
              cartItemId = item.id;
              break;
            }
          }
        }

        // Nếu đã có trong giỏ hàng → hiển thị - số lượng +
        if (quantityInCart > 0 && cartItemId != null) {
          return _buildQuantityControls(context, quantityInCart, cartItemId);
        }

        // Chưa có trong giỏ → hiển thị nút +
        return _buildAddButton(context);
      },
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _handleAdd(context),
      child: Container(
        width: buttonSize,
        height: buttonSize,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color.fromARGB(255, 228, 232, 255),
            width: 1.65,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF5A6BFF).withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Icon(Icons.add, color: const Color(0xFF263283), size: iconSize),
      ),
    );
  }

  Widget _buildQuantityControls(
    BuildContext context,
    int quantity,
    String cartItemId,
  ) {
    return Container(
      height: buttonSize,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(buttonSize / 2),
        border: Border.all(
          color: const Color.fromARGB(255, 228, 232, 255),
          width: 1.65,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5A6BFF).withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Nút -
          GestureDetector(
            onTap: () => _handleDecrease(context, quantity, cartItemId),
            child: Container(
              width: buttonSize,
              height: buttonSize,
              alignment: Alignment.center,
              child: Icon(
                Icons.remove,
                color: const Color(0xFF263283),
                size: iconSize * 0.8,
              ),
            ),
          ),
          // Số lượng
          Container(
            constraints: const BoxConstraints(minWidth: 28),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF263283),
                fontSize: 14,
                fontWeight: FontWeight.w700,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
          // Nút +
          GestureDetector(
            onTap: quantity < stockQuantity
                ? () => _handleIncrease(context, quantity, cartItemId)
                : null,
            child: Container(
              width: buttonSize,
              height: buttonSize,
              alignment: Alignment.center,
              child: Icon(
                Icons.add,
                color: quantity < stockQuantity
                    ? const Color(0xFF263283)
                    : const Color(0xFF263283).withOpacity(0.3),
                size: iconSize * 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleAdd(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final isAuthenticated =
        authState is AuthAuthenticated || authState is AuthLoginSuccess;

    if (!isAuthenticated) {
      return;
    }

    if (stockQuantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sản phẩm đã hết hàng'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<CartCubit>().addOrUpdateCart(
      productVariantId: variantId,
      quantity: 1,
    );
  }

  void _handleIncrease(
    BuildContext context,
    int currentQuantity,
    String cartItemId,
  ) {
    if (currentQuantity >= stockQuantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Chỉ còn $stockQuantity sản phẩm trong kho'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    context.read<CartCubit>().updateQuantity(
      cartItemId: cartItemId,
      quantity: currentQuantity + 1,
    );
  }

  void _handleDecrease(
    BuildContext context,
    int currentQuantity,
    String cartItemId,
  ) {
    if (currentQuantity <= 1) {
      context.read<CartCubit>().removeItem(cartItemId);
    } else {
      context.read<CartCubit>().updateQuantity(
        cartItemId: cartItemId,
        quantity: currentQuantity - 1,
      );
    }
  }
}
