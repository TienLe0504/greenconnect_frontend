// lib/features/18_payment/widgets/payment_header.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PaymentHeader extends StatelessWidget {
  const PaymentHeader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      decoration: BoxDecoration(
        color: const Color.fromARGB(
          255,
          241,
          251,
          255,
        ), // ✅ Màu xanh dương rất nhạt giống "Wee!"
        border: Border(
          bottom: BorderSide(
            color: const Color.fromARGB(255, 230, 231, 255),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ✅ Back button + Title
            Row(
              children: [
                // ✅ Back button
                GestureDetector(
                  onTap: () {
                    context.go('/checkout');
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        Icons.arrow_back,
                        size: 24,
                        color: const Color.fromARGB(
                          255,
                          42,
                          47,
                          63,
                        ), // ✅ Xanh navy đậm
                      ),
                    ),
                  ),
                ),
                // ✅ Title - Căn giữa, màu xanh navy đậm
                Expanded(
                  child: Center(
                    child: Text(
                      'GreenConnect!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: const Color.fromARGB(
                          255,
                          42,
                          47,
                          63,
                        ), // ✅ Xanh navy đậm như ảnh
                        letterSpacing: 1.0,
                        fontStyle: FontStyle.italic,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ),
                ),
                // ✅ Spacer để cân bằng với back button
                SizedBox(width: 40),
              ],
            ),

            const SizedBox(height: 0),

            // ✅ Subtitle với icon khóa - màu xanh navy
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock,
                    size: 14,
                    color: const Color.fromARGB(
                      255,
                      57,
                      64,
                      88,
                    ), // ✅ Xanh navy đậm
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Thông tin của bạn được bảo mật bằng mã hóa.',
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color.fromARGB(
                        255,
                        57,
                        64,
                        88,
                      ), // ✅ Xanh navy đậm
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.2,
                      fontFamily: 'Montserrat',
                    ),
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
