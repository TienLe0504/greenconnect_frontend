import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';

/// Navbar cho Product Detail Mobile
/// - Nền trắng
/// - Icon back (trái), search, save (hiện khi scroll), support (viền tròn xanh), cart (phải)
/// - Icon save nằm giữa search và support khi actionButtons bị che
/// - Icon save tích hợp FavoritesCubit với Optimistic UI
class ProductDetailNavbarMobile extends StatelessWidget {
  final VoidCallback onBackPressed;
  final VoidCallback onSearchPressed;
  final VoidCallback onSupportPressed;
  final VoidCallback onCartPressed;
  final String productId; // ✅ Thay onSavePressed và isWishlisted bằng productId
  final bool
  showSaveInNavbar; // ✅ Hiện icon save trong navbar khi actionButtons bị che
  final int cartItemCount; // ✅ Số lượng sản phẩm trong giỏ hàng

  const ProductDetailNavbarMobile({
    super.key,
    required this.onBackPressed,
    required this.onSearchPressed,
    required this.onSupportPressed,
    required this.onCartPressed,
    required this.productId,
    this.showSaveInNavbar = false,
    this.cartItemCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ✅ Navbar chính (nền trắng)
            Container(
              height: 56,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                ),
              ),
              child: Row(
                children: [
                  // ✅ Icon back (trái ngoài cùng)
                  IconButton(
                    onPressed: onBackPressed,
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Color(0xFF263283),
                      size: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),

                  const Spacer(),

                  // ✅ Icon search
                  IconButton(
                    onPressed: onSearchPressed,
                    icon: const Icon(
                      Icons.search,
                      color: Color(0xFF263283),
                      size: 26,
                    ),
                  ),

                  const SizedBox(width: 4),

                  // ✅ Icon save (hiện khi actionButtons bị che) - Tích hợp FavoritesCubit
                  AnimatedOpacity(
                    opacity: showSaveInNavbar ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: showSaveInNavbar ? 40 : 0,
                      child: showSaveInNavbar
                          ? BlocBuilder<FavoritesCubit, FavoritesState>(
                              builder: (context, favState) {
                                final isFavorited = favState is FavoritesLoaded
                                    ? favState.isFavorite(productId)
                                    : false;

                                return IconButton(
                                  onPressed: () async {
                                    // 💖 Toggle favorite với Optimistic UI
                                    final favoritesCubit = context
                                        .read<FavoritesCubit>();
                                    try {
                                      await favoritesCubit.toggleFavorite(
                                        productId,
                                      );
                                    } catch (e) {
                                      if (context.mounted) {
                                        final errorMessage = e.toString();
                                        // ✅ Kiểm tra lỗi giới hạn 20 sản phẩm
                                        if (errorMessage.contains('giới hạn') ||
                                            errorMessage.contains('20')) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Đã đạt giới hạn 20 sản phẩm yêu thích',
                                              ),
                                              backgroundColor: Color(
                                                0xFFFF6F00,
                                              ),
                                              duration: Duration(seconds: 2),
                                            ),
                                          );
                                        }
                                      }
                                    }
                                  },
                                  icon: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color.fromARGB(
                                          255,
                                          228,
                                          232,
                                          255,
                                        ),
                                        width: 1.4,
                                      ),
                                    ),
                                    child: Icon(
                                      isFavorited
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      color: const Color(0xFF263283),
                                      size: 22,
                                    ),
                                  ),
                                  padding: EdgeInsets.zero,
                                );
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  const SizedBox(width: 4),

                  // ✅ Icon support (viền tròn xanh)
                  IconButton(
                    onPressed: onSupportPressed,
                    icon: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color.fromARGB(255, 228, 232, 255),
                          width: 1.4,
                        ),
                      ),
                      child: const Icon(
                        Icons.headset_mic_outlined,
                        color: Color(0xFF263283),
                        size: 22,
                      ),
                    ),
                  ),

                  const SizedBox(width: 4),

                  // ✅ Icon cart (phải ngoài cùng) với badge số lượng từ CartCubit
                  // ✅ onCartPressed đã xử lý logic check auth ở product_detail_screen_mobile.dart
                  BlocBuilder<CartCubit, CartState>(
                    builder: (context, cartState) {
                      int cartItemCount = 0;
                      if (cartState is CartLoaded) {
                        cartItemCount = cartState.cart.totalQuantity;
                      }

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            onPressed: onCartPressed,
                            icon: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color.fromARGB(
                                    255,
                                    228,
                                    232,
                                    255,
                                  ),
                                  width: 1.4,
                                ),
                              ),
                              child: const Icon(
                                Icons.shopping_cart_outlined,
                                color: Color(0xFF263283),
                                size: 22,
                              ),
                            ),
                            padding: const EdgeInsets.only(right: 16),
                          ),
                          // ✅ Badge số lượng
                          if (cartItemCount > 0)
                            Positioned(
                              right: 10,
                              top: 1,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE53935),
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 18,
                                  minHeight: 18,
                                ),
                                child: Text(
                                  cartItemCount > 99
                                      ? '99+'
                                      : cartItemCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Montserrat',
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
