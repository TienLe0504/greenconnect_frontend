// lib/features/13_account/order/order_header_mobile.dart

import 'package:flutter/material.dart';
import 'package:green_connect/features/mobilePlaform/until/findpopup.dart';

class OrderHeaderMobile extends StatelessWidget implements PreferredSizeWidget {
  /// Tham số này sẽ được truyền từ trang cha
  /// để quyết định có hiển thị border/shadow không
  final bool showBorder;

  const OrderHeaderMobile({super.key, required this.showBorder});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 255, 255, 255),
            border: showBorder
                ? const Border(
                    bottom: BorderSide(
                      color: Color.fromARGB(255, 224, 224, 224),
                      width: 1.0,
                    ),
                  )
                : null,
            boxShadow: showBorder
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10.0,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Nút trở về (mũi tên)
              IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: Color(0xFF1951D2),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),

              // Chữ "Đơn hàng của tôi" ở giữa
              const Expanded(
                child: Center(
                  child: Text(
                    "Đơn hàng của tôi",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0000CD),
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
              ),

              // Nút tìm kiếm
              IconButton(
                icon: const Icon(
                  Icons.search_outlined,
                  size: 24,
                  color: Color(0xFF1951D2),
                ),
                onPressed: () {
                  // ✅ Mở popup tìm kiếm giống navbar_mobile_platform
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const FindPopup(
                            cartItemCount:
                                5, // TODO: Truyền số lượng giỏ hàng thực từ state
                          ),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                            return child; // Animation đã được xử lý trong FindPopup
                          },
                      opaque: false, // Cho phép hiển thị trong suốt
                      fullscreenDialog: true, // Hiển thị fullscreen
                    ),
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
