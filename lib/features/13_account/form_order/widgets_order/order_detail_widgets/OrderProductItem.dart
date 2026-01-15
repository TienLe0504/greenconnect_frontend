// lib/features/13_account/form_order/widgets_order/order_detail_widgets/OrderProductItem.dart
import 'package:flutter/material.dart';

class OrderProductItem extends StatelessWidget {
  final Map<String, dynamic> product;

  const OrderProductItem({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasOriginalPrice =
        product['totalOriginalPrice'] != null &&
        product['totalOriginalPrice'] > product['sellingPricePerUnit'];
    final originalPrice = product['originalPricePerUnit']?.toDouble() ?? 0.0;
    final price = product['sellingPricePerUnit']?.toDouble() ?? 0.0;
    final quantity = product['quantity'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.grey.shade200),
              image: DecorationImage(
                image: NetworkImage(product['productImageUrl'] ?? ''),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Product info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['productName'] ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Montserrat',
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (product['variant'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    product['variant'],
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (hasOriginalPrice) ...[
                          Text(
                            '${originalPrice.toStringAsFixed(0)}đ',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                              decoration: TextDecoration.lineThrough,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          '${price.toStringAsFixed(0)}đ',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.red,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'x$quantity',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
