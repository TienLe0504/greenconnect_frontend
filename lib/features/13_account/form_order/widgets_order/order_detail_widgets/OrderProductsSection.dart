// lib/features/13_account/form_order/widgets_order/order_detail_widgets/OrderProductsSection.dart
import 'package:flutter/material.dart';
import 'OrderProductItem.dart';

class OrderProductsSection extends StatefulWidget {
  final Map<String, dynamic> order;

  const OrderProductsSection({Key? key, required this.order}) : super(key: key);

  @override
  State<OrderProductsSection> createState() => _OrderProductsSectionState();
}

class _OrderProductsSectionState extends State<OrderProductsSection> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final List<dynamic> products = widget.order['orderItems'] ?? [];
    final shopName = widget.order['shopName'] ?? 'Green Connect';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Shop header
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: const Text(
                    'Mall',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    shopName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
                Icon(
                  Icons.chat_bubble_outline,
                  size: 20,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ),
          // Products (collapse long lists)
          ...((_showAll ? products : products.take(3).toList())
              .map((product) => OrderProductItem(product: product))
              .toList()),
          if (products.length > 3)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _showAll = !_showAll;
                  });
                },
                child: Text(
                  _showAll ? 'Thu gọn' : 'Xem thêm',
                  style: TextStyle(
                    color: Colors.blue.shade600,
                    fontSize: 14,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
