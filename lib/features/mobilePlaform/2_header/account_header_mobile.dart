// lib/features/13_account/layout/account_header_mobile.dart
// (Bạn có thể điều chỉnh đường dẫn file này cho phù hợp)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';
import 'package:green_connect/features/mobilePlaform/5_checkout/checkout_mobile.dart';

class AccountHeaderMobile extends StatelessWidget
    implements PreferredSizeWidget {
  /// Tham số này sẽ được truyền từ trang cha (AccountScreenMobile)
  /// để quyết định có hiển thị border/shadow không
  final bool showBorder;

  const AccountHeaderMobile({super.key, required this.showBorder});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight); // Chiều cao AppBar tiêu chuẩn

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white, // Nền trắng
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 255, 255, 255),
            // SỬA ĐỔI: Border và BoxShadow chỉ hiển thị khi showBorder là true
            border: showBorder
                ? const Border(
                    bottom: BorderSide(
                      color: Color.fromARGB(255, 224, 224, 224),
                      width: 1.0,
                    ),
                  )
                : null, // Dùng 'null' để không có border
            boxShadow: showBorder
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08), // Màu của shadow
                      blurRadius: 10.0, // Độ mờ
                      offset: const Offset(0, 2), // Hướng đổ bóng
                    ),
                  ]
                : [], // Không có shadow khi không có border
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ✅ Spacer trái (để center tiêu đề)
              const Spacer(),

              // ✅ Tiêu đề nằm center
              const Text(
                "Tài khoản",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0000CD),
                  fontFamily: 'Montserrat',
                ),
              ),

              // ✅ Spacer phải (để center tiêu đề)
              const Spacer(),

              // ✅ Giỏ hàng với badge số lượng đồng bộ
              BlocBuilder<CartCubit, CartState>(
                builder: (context, state) {
                  int cartItemCount = 0;
                  if (state is CartLoaded) {
                    cartItemCount = state.cart.totalQuantity;
                  }

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFFFF),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color.fromARGB(255, 181, 181, 181),
                            width: 1.0,
                          ),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.shopping_cart_outlined,
                            size: 18,
                          ),
                          color: const Color.fromARGB(255, 39, 29, 146),
                          onPressed: () {
                            // Điều hướng đến trang giỏ hàng
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CheckoutMobile(),
                              ),
                            );
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                      // ✅ Badge số lượng
                      if (cartItemCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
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
            ],
          ),
        ),
      ),
    );
  }
}
