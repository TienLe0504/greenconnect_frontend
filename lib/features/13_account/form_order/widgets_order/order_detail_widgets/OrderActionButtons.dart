// lib/features/13_account/form_order/widgets_order/order_detail_widgets/OrderActionButtons.dart
import 'package:flutter/material.dart';

class OrderActionButtons extends StatelessWidget {
  const OrderActionButtons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ⚠️ COMMENTED: Nút Mua lại
    return const SizedBox.shrink();

    // return Align(
    //   alignment: Alignment.centerRight,
    //   child: SizedBox(
    //     width: 150,
    //     child: ElevatedButton(
    //       onPressed: () {},
    //       style: ElevatedButton.styleFrom(
    //         padding: const EdgeInsets.symmetric(vertical: 12),
    //         backgroundColor: const Color.fromARGB(255, 26, 53, 186),
    //         foregroundColor: Colors.white,
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadius.circular(4),
    //         ),
    //       ),
    //       child: const Text(
    //         'Mua Lại',
    //         style: TextStyle(
    //           fontSize: 14,
    //           fontWeight: FontWeight.w600,
    //           fontFamily: 'Montserrat',
    //         ),
    //       ),
    //     ),
    //   ),
    // );
  }
}
