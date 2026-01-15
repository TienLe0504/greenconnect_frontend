import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/mobilePlaform/until/findpopup.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';
import 'package:green_connect/features/mobilePlaform/5_checkout/checkout_mobile.dart';

class NavbarFindMobile extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController searchController;
  final VoidCallback onFilterPressed;
  final VoidCallback onBackPressed;
  final int cartItemCount;
  final String searchQuery; // Query từ popup

  const NavbarFindMobile({
    Key? key,
    required this.searchController,
    required this.onFilterPressed,
    required this.onBackPressed,
    this.cartItemCount = 0,
    this.searchQuery = '',
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
        child: Container(
          height: kToolbarHeight,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1),
            ),
          ),
          child: Row(
            children: [
              // Nút quay lại
              Container(
                width: 36,
                height: 36,
                // decoration: BoxDecoration(
                //   color: Colors.white,
                //   borderRadius: BorderRadius.circular(18),
                //   border: Border.all(
                //     color: const Color.fromARGB(255, 228, 232, 255),
                //     width: 1.5,
                //   ),
                // ),
                child: IconButton(
                  onPressed: onBackPressed,
                  icon: const Icon(Icons.arrow_back, size: 20),
                  color: const Color.fromARGB(255, 39, 29, 146),
                  padding: EdgeInsets.zero,
                ),
              ),

              const SizedBox(width: 8),

              // Search bar
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    // Hiện FindPopup khi bấm vào thanh tìm kiếm
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        settings: const RouteSettings(name: 'FindPopup'),
                        pageBuilder: (context, animation, secondaryAnimation) {
                          return FindPopup(
                            cartItemCount: cartItemCount,
                            isFromFindScreen: true, // Đánh dấu là từ FindScreen
                          );
                        },
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                              return child; // Không có animation
                            },
                        transitionDuration: Duration.zero,
                        reverseTransitionDuration: Duration.zero,
                        opaque: true,
                      ),
                    );
                  },
                  child: AbsorbPointer(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20.0),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10.0,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: searchController,
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Bạn đang tìm gì?',
                          hintStyle: const TextStyle(
                            fontFamily: 'Montserrat',
                            color: Color(0xFF757575),
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Color(0xFF757575),
                            size: 20,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // ✅ Cart button với badge từ CartCubit
              BlocBuilder<CartCubit, CartState>(
                builder: (context, cartState) {
                  int cartItemCount = 0;
                  if (cartState is CartLoaded) {
                    cartItemCount = cartState.cart.totalQuantity;
                  }

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 228, 232, 255),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: () {
                            // ✅ Điều hướng đến giỏ hàng
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CheckoutMobile(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.shopping_cart_outlined,
                            color: Color(0xFF263283),
                            size: 22,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      if (cartItemCount > 0)
                        Positioned(
                          right: -4,
                          top: -10,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Center(
                              child: Text(
                                cartItemCount > 99
                                    ? '99+'
                                    : cartItemCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Montserrat',
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(width: 4),

              // Filter button
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 228, 232, 255),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: onFilterPressed,
                  icon: const Icon(Icons.tune),
                  color: const Color(0xFF263283),
                  iconSize: 24,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
