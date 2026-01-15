// lib/features/13_account/form_order/widgets_order/order_card_widgets/OrderCardHeader.dart
import 'package:flutter/material.dart';

class OrderCardHeader extends StatelessWidget {
  final Map<String, dynamic> orderData;
  final String?
  currentTab; // ⭐ Add currentTab to hide orderCode when DA_DANH_GIA

  const OrderCardHeader({Key? key, required this.orderData, this.currentTab})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ⭐ Hide orderCode when in DA_DANH_GIA tab
    final shouldShowOrderCode = currentTab != 'DA_DANH_GIA';

    return Row(
      children: [
        // Mã đơn hàng - ẩn khi tab DA_DANH_GIA
        if (shouldShowOrderCode)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  color: const Color.fromARGB(255, 97, 97, 97),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  orderData['orderCode'] ?? orderData['id'] ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade800,
                    letterSpacing: 0.5,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ],
            ),
          ),
        const Spacer(),
        // Trạng thái đơn hàng - chỉ text màu xanh dương
        Text(
          _getStatusLabel(orderData['orderStatus']),
          style: const TextStyle(
            color: Color.fromARGB(255, 17, 63, 172),
            fontWeight: FontWeight.w600,
            fontSize: 14,
            fontFamily: 'Montserrat',
          ),
        ),
      ],
    );
  }

  String _getStatusLabel(String? status) {
    switch (status) {
      case 'DANG_CHO':
        return 'Đang chờ xác nhận';
      case 'DA_XAC_NHAN':
        return 'Đã xác nhận';
      case 'DANG_GIAO':
        return 'Đang giao hàng';
      case 'DA_GIAO':
        return 'Đã giao hàng';
      case 'YEU_CAU_TRA_HANG':
        return 'Yêu cầu trả hàng';
      case 'TRA_HANG_THANH_CONG':
        return 'Trả hàng thành công';
      case 'TRA_HANG_THAT_BAI':
        return 'Trả hàng thất bại';
      case 'DA_HUY':
        return 'Đã hủy';
      case 'CHUA_DANH_GIA':
        return 'Chưa đánh giá';
      case 'DA_DANH_GIA':
        return 'Đã đánh giá';
      default:
        return status ?? 'Không xác định';
    }
  }
}
