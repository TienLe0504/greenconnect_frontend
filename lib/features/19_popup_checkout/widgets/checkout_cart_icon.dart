import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/19_popup_checkout/widgets/checkout_popup.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';

/// Widget hiển thị icon giỏ hàng với badge số lượng và popup
class CheckoutCartIcon extends StatefulWidget {
  /// Callback khi nhấn nút "Đi đến giỏ hàng"
  final VoidCallback? onCheckoutPressed;

  /// Kích thước icon (default: 24)
  final double iconSize;

  /// Độ trễ trước khi ẩn popup (mặc định 3 giây)
  final Duration hoverDelay;

  const CheckoutCartIcon({
    Key? key,
    this.onCheckoutPressed,
    this.iconSize = 24,
    this.hoverDelay = const Duration(seconds: 3),
  }) : super(key: key);

  @override
  State<CheckoutCartIcon> createState() => _CheckoutCartIconState();
}

class _CheckoutCartIconState extends State<CheckoutCartIcon> {
  OverlayEntry? _overlayEntry;
  bool _isPopupVisible = false;

  @override
  void dispose() {
    _overlayEntry?.remove();
    super.dispose();
  }

  /// Kiểm tra xem có đang ở trang checkout không
  bool _isOnCheckoutPage() {
    final router = GoRouter.of(context);
    return router.routerDelegate.currentConfiguration.uri.path == '/checkout';
  }

  /// Hiển thị popup checkout
  void _showCheckoutPopup() {
    if (_isPopupVisible) return;
    // ✅ Không hiển thị popup nếu đang ở trang checkout
    if (_isOnCheckoutPage()) return;

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        right: 20,
        top: position.dy + renderBox.size.height + 8,
        child: Material(
          color: Colors.transparent,
          child: MouseRegion(
            onExit: (_) {
              // Delay để user có thời gian di chuột vào popup
              Future.delayed(widget.hoverDelay, () {
                if (_isPopupVisible && mounted) {
                  _hideCheckoutPopup();
                }
              });
            },
            child: CheckoutPopup(
              onCheckoutPressed: () {
                _hideCheckoutPopup();
                widget.onCheckoutPressed?.call();
                context.go('/checkout');
              },
              hoverDelay: widget.hoverDelay,
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isPopupVisible = true);
  }

  /// Ẩn popup checkout
  void _hideCheckoutPopup() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _isPopupVisible = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        int totalItemCount = 0;
        if (state is CartLoaded) {
          totalItemCount = state.cart.totalQuantity;
        }

        return MouseRegion(
          onEnter: (_) {
            // Chỉ hiển thị popup khi có items trong giỏ
            if (totalItemCount > 0) {
              _showCheckoutPopup();
            }
          },
          onExit: (_) {
            // Delay trước khi ẩn popup để user có thời gian di chuột vào popup
            Future.delayed(const Duration(milliseconds: 100), () {
              if (_isPopupVisible && mounted) {
                _hideCheckoutPopup();
              }
            });
          },
          child: Stack(
            clipBehavior: Clip.none, // ✅ Cho phép badge hiển thị bên ngoài
            children: [
              /// Icon giỏ hàng
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: totalItemCount > 0
                      ? const Color.fromARGB(255, 39, 29, 146)
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.shopping_cart_outlined,
                    size: widget.iconSize,
                  ),
                  color: totalItemCount > 0
                      ? Colors.white
                      : Colors.grey.shade600,
                  onPressed: () {
                    context.go('/checkout');
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),

              /// Badge số lượng
              if (totalItemCount > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade500,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.shade500.withOpacity(0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        totalItemCount > 99 ? '99+' : '$totalItemCount',
                        style: const TextStyle(
                          fontSize: 11,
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
          ),
        );
      },
    );
  }
}
