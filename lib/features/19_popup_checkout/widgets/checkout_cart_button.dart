import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/19_popup_checkout/widgets/checkout_popup.dart';
import 'package:green_connect/features/0_auth/hover_popup.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';

/// Widget hiển thị nút "Giỏ hàng" với badge số lượng (giữ nguyên giao diện cũ) + popup hover
///
/// Giao diện: Nút dài xanh dương với icon giỏ + chữ "Giỏ hàng" + badge cam bao bọc số lượng
/// Khi hover: Hiển thị popup nhỏ dưới nút với thông tin giỏ hàng (sử dụng HoverPopup wrapper giống avatar)
class CheckoutCartButton extends StatefulWidget {
  /// Callback khi nhấn nút
  final VoidCallback? onPressed;

  const CheckoutCartButton({Key? key, this.onPressed}) : super(key: key);

  @override
  State<CheckoutCartButton> createState() => _CheckoutCartButtonState();
}

class _CheckoutCartButtonState extends State<CheckoutCartButton> {
  /// Kiểm tra xem có đang ở trang checkout không
  bool _isOnCheckoutPage() {
    final router = GoRouter.of(context);
    return router.routerDelegate.currentConfiguration.uri.path == '/checkout';
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Kiểm tra nếu đang ở trang checkout thì không hiển thị popup
    final isOnCheckout = _isOnCheckoutPage();

    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        // Lấy số lượng từ CartCubit
        int totalItemCount = 0;

        if (state is CartLoaded) {
          totalItemCount = state.cart.totalQuantity;
        }

        // ✅ Dùng offsetX khác nhau tùy theo trạng thái
        final offsetX = totalItemCount == 0 ? -90.0 : -150.0;

        return HoverPopup(
          offsetX: offsetX,
          offsetY: 12,
          // ✅ Không hiển thị popup nếu đang ở trang checkout
          popup: isOnCheckout
              ? const SizedBox.shrink()
              : (totalItemCount == 0
                    ? _buildEmptyCartPopup()
                    : CheckoutPopup(
                        onCheckoutPressed: () {
                          widget.onPressed?.call();
                          context.go('/checkout');
                        },
                        hoverDelay: const Duration(seconds: 3),
                      )),
          // ✅ Giao diện nút bấm và badge vẫn giữ nguyên bên trong child
          child: _buildButton(totalItemCount),
        );
      },
    );
  }

  Widget _buildButton(int totalItemCount) {
    return Stack(
      clipBehavior: Clip.none, // Cho phép badge hiển thị bên ngoài
      children: [
        // Nút "Giỏ hàng" chính
        ElevatedButton(
          onPressed: () {
            widget.onPressed?.call();
            context.go('/checkout');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 39, 29, 146),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.shopping_cart_outlined, size: 18),
              SizedBox(width: 6),
              Text(
                "Giỏ hàng",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ),
        ),

        // Badge số lượng - sử dụng totalItemCount đã truyền vào
        if (totalItemCount > 0)
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.orange.shade500,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.shade500.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  totalItemCount > 99 ? '99+' : '$totalItemCount',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFamily: 'Montserrat',
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ✅ Thêm hàm helper này vào trong class CheckoutCartButton
  /// Widget đơn giản để hiển thị khi giỏ hàng rỗng
  Widget _buildEmptyCartPopup() {
    return Card(
      color: Colors.white,
      elevation: 8.0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 40,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Giỏ hàng của bạn đang trống',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
