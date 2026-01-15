// lib/features/13_account/form_order/widgets_order/order_card_widgets/OrderCardFooter.dart
import 'package:flutter/material.dart';

class OrderCardFooter extends StatelessWidget {
  final int totalItems;
  final double totalAmount;
  final bool isHovering;
  final String? reviewStatus; // 'CHUA_DANH_GIA', 'DA_DANH_GIA', or null
  final String?
  orderStatus; // 🆕 Trạng thái đơn hàng: 'DANG_CHO', 'DA_XAC_NHAN', etc.
  final String?
  paymentMethod; // 🆕 Phương thức thanh toán: 'COD', 'VNPAY', etc.
  final String?
  currentTab; // ⭐ Add currentTab to hide review button when DA_DANH_GIA
  final String? orderCode; // 🆕 Mã đơn hàng để điền sẵn khi yêu cầu trả hàng
  final DateTime? actualDeliveryDate; // 🆕 Ngày giao hàng thực tế
  final VoidCallback? onReviewTap;
  final VoidCallback? onCancelTap; // 🆕 Callback khi nhấn nút Hủy
  final VoidCallback?
  onConfirmReceivedTap; // 🆕 Callback khi xác nhận đã nhận hàng
  final VoidCallback? onReturnRequestTap; // 🆕 Callback khi yêu cầu trả hàng
  final VoidCallback? onRepurchase; // 🆕 Callback khi mua lại

  const OrderCardFooter({
    Key? key,
    required this.totalItems,
    required this.totalAmount,
    this.isHovering = false,
    this.reviewStatus,
    this.orderStatus,
    this.paymentMethod,
    this.currentTab,
    this.orderCode,
    this.actualDeliveryDate,
    this.onReviewTap,
    this.onCancelTap,
    this.onConfirmReceivedTap,
    this.onReturnRequestTap,
    this.onRepurchase,
  }) : super(key: key);

  // Format số với dấu phân cách
  String _formatPrice(double price) {
    return price
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Tổng sản phẩm - gom lại gần tổng thanh toán
        Text(
          '$totalItems sản phẩm',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade800,
            fontWeight: FontWeight.w600,
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 12),
        // Nhãn "Tổng thanh toán"
        Text(
          'Tổng thanh toán',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w600,
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 8),
        // Tổng tiền - format với dấu phân cách, font size nhỏ hơn
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                '${_formatPrice(totalAmount)}',
                style: const TextStyle(
                  color: Color.fromARGB(255, 204, 0, 0),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  fontFamily: 'Montserrat',
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 1),
              child: Text(
                'đ',
                style: const TextStyle(
                  color: Color.fromARGB(255, 204, 0, 0),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // ⚠️ COMMENTED: Nút Mua lại - hiện ở các tab thông thường (không phải tab đánh giá)
        // if (currentTab != 'CHUA_DANH_GIA' && currentTab != 'DA_DANH_GIA')
        //   OutlinedButton.icon(
        //     onPressed: onRepurchase,
        //     icon: const Icon(Icons.shopping_cart_outlined, size: 18),
        //     label: const Text(
        //       'Mua lại',
        //       style: TextStyle(
        //         fontSize: 14,
        //         fontWeight: FontWeight.w700,
        //         fontFamily: 'Montserrat',
        //       ),
        //     ),
        //     style: OutlinedButton.styleFrom(
        //       foregroundColor: const Color(0xFF1E40AF),
        //       side: const BorderSide(color: Color(0xFF1E40AF), width: 1.5),
        //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        //       shape: RoundedRectangleBorder(
        //         borderRadius: BorderRadius.circular(8),
        //       ),
        //     ),
        //   ),

        // 🆕 Nút "Đã nhận hàng" - hiện khi trạng thái DANG_GIAO (không nổi bật)
        if (orderStatus == 'DANG_GIAO' &&
            currentTab != 'CHUA_DANH_GIA' &&
            currentTab != 'DA_DANH_GIA') ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: onConfirmReceivedTap,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                'Đã nhận hàng',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.green.shade600,
                  fontFamily: 'Montserrat',
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.green.shade600,
                ),
              ),
            ),
          ),
        ],

        // 🆕 Nút "Yêu cầu trả hàng" - hiện khi trạng thái DA_GIAO và còn trong thời hạn 24h
        if (orderStatus == 'DA_GIAO' &&
            currentTab != 'CHUA_DANH_GIA' &&
            currentTab != 'DA_DANH_GIA' &&
            actualDeliveryDate != null &&
            DateTime.now().isBefore(
              actualDeliveryDate!.add(const Duration(hours: 24)),
            )) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: onReturnRequestTap,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                'Yêu cầu trả hàng',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.orange.shade700,
                  fontFamily: 'Montserrat',
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.orange.shade700,
                ),
              ),
            ),
          ),
        ],

        // Nút Hủy đơn hàng - nhỏ gọn, chỉ hiện khi trạng thái DANG_CHO
        if (orderStatus == 'DANG_CHO') ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: onCancelTap,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                'Hủy đơn hàng',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.red.shade600,
                  fontFamily: 'Montserrat',
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.red.shade600,
                ),
              ),
            ),
          ),
        ],

        // ⭐ Nút Đánh giá hoặc Mua lại
        // Logic:
        // - Tab "Chưa đánh giá" (CHUA_DANH_GIA): LUÔN hiện nút đánh giá
        // - Tab khác (Tất cả, Đã giao, Đã đánh giá...): KHÔNG hiện nút đánh giá
        if (currentTab == 'CHUA_DANH_GIA')
          OutlinedButton.icon(
            onPressed: onReviewTap,
            icon: const Icon(Icons.star_border, size: 18),
            label: const Text(
              'Đánh giá',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                fontFamily: 'Montserrat',
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color.fromARGB(255, 255, 152, 0),
              side: const BorderSide(
                color: Color.fromARGB(255, 255, 152, 0),
                width: 1.5,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
      ],
    );
  }
}
