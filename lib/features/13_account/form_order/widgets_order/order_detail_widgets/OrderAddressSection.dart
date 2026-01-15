// lib/features/13_account/form_order/widgets_order/order_detail_widgets/OrderAddressSection.dart
import 'package:flutter/material.dart';

class OrderAddressSection extends StatelessWidget {
  final Map<String, dynamic>? addressInfo;

  const OrderAddressSection({Key? key, required this.addressInfo})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (addressInfo == null) return const SizedBox.shrink();

    // 📝 Parse from API response (matching OrderRepository structure)
    final recipientName = addressInfo!['recipientName'] ?? '';
    final recipientPhone = addressInfo!['recipientPhone'] ?? '';
    final deliveryAddress = addressInfo!['deliveryAddress'] ?? '';

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Địa Chỉ Nhận Hàng',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  Icons.location_on_outlined,
                  color: Colors.grey.shade600,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipientName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      recipientPhone,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      deliveryAddress,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
