// lib/features/13_account/form_order/widgets_order/order_detail_widgets/OrderDetailHeader.dart
import 'package:flutter/material.dart';

class OrderDetailHeader extends StatelessWidget {
  final String? orderId;
  final VoidCallback onBack;
  final String breadcrumbTitle;

  const OrderDetailHeader({
    Key? key,
    required this.orderId,
    required this.onBack,
    this.breadcrumbTitle = 'Đơn hàng của tôi',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 2.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Chuyển sang layout dọc khi width < 500px
          final isNarrow = constraints.maxWidth < 500;

          if (isNarrow) {
            return RepaintBoundary(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: onBack,
                    child: Text(
                      breadcrumbTitle,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: Color.fromARGB(255, 0, 0, 0),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Chi tiết đơn hàng',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color.fromARGB(221, 0, 0, 0),
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  if (orderId != null && orderId!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Mã đơn hàng: $orderId',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

          // Layout ngang cho desktop
          return RepaintBoundary(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: onBack,
                      child: Text(
                        breadcrumbTitle,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Text(
                      'Chi tiết đơn hàng',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color.fromARGB(221, 0, 0, 0),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
                if (orderId != null && orderId!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Mã đơn hàng: $orderId',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
