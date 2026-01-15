import 'package:flutter/material.dart';

class PaymentHeaderMobile extends StatelessWidget {
  const PaymentHeaderMobile({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: const Color(0xFFE5E7EB), width: 1),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // ✅ Nút trở lại - xanh dương
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(4),
                child: const Icon(
                  Icons.arrow_back,
                  size: 22,
                  color: Color(0xFF0A34D8), // ✅ Xanh dương
                ),
              ),
            ),
            // ✅ Tiêu đề "Thanh toán" - xanh dương, ở giữa
            Expanded(
              child: Center(
                child: Text(
                  'Thanh toán',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0A34D8), // ✅ Xanh dương
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
            ),
            // ✅ Spacer để cân bằng
            const SizedBox(width: 32),
          ],
        ),
      ),
    );
  }
}
