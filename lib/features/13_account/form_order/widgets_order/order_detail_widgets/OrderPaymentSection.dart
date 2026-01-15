// lib/features/13_account/form_order/widgets_order/order_detail_widgets/OrderPaymentSection.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderPaymentSection extends StatelessWidget {
  final Map<String, dynamic>? paymentInfo;

  const OrderPaymentSection({Key? key, required this.paymentInfo})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (paymentInfo == null) return const SizedBox.shrink();

    final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    // 📝 Parse data from API response (matching OrderRepository structure)
    final totalPayment = (paymentInfo!['totalPayment'] ?? 0).toDouble();
    final shippingFee = (paymentInfo!['shippingFee'] ?? 0).toDouble();
    final voucherDiscount = (paymentInfo!['voucherDiscount'] ?? 0).toDouble();
    final paymentMethod = paymentInfo!['paymentMethod'] ?? 'Chưa xác định';
    final paymentStatus = paymentInfo!['paymentStatus'] ?? 'CHUA_THANH_TOAN';

    // Calculate subtotal (totalPayment - shippingFee + voucherDiscount)
    final subtotal = totalPayment - shippingFee + voucherDiscount;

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
            'Thông tin thanh toán',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 12),
          _buildPaymentRow('Tổng tiền hàng:', formatCurrency.format(subtotal)),
          const SizedBox(height: 8),
          _buildPaymentRow(
            'Phí vận chuyển:',
            formatCurrency.format(shippingFee),
          ),
          if (voucherDiscount > 0) ...[
            const SizedBox(height: 8),
            _buildPaymentRow(
              'Giảm giá voucher:',
              '- ${formatCurrency.format(voucherDiscount)}',
              valueColor: Colors.green,
            ),
          ],
          const Divider(height: 24),
          _buildPaymentRow(
            'Thành tiền:',
            formatCurrency.format(totalPayment),
            isTotal: true,
          ),
          const SizedBox(height: 12),
          _buildPaymentRow(
            'Phương thức thanh toán:',
            _translatePaymentMethod(paymentMethod),
            valueColor: Colors.grey.shade700,
          ),
          const SizedBox(height: 8),
          _buildPaymentRow(
            'Trạng thái thanh toán:',
            _translatePaymentStatus(paymentStatus),
            valueColor: _getPaymentStatusColor(paymentStatus),
          ),
          if (paymentMethod == 'COD') ...[
            const SizedBox(height: 12),
            Text(
              'Vui lòng thanh toán ${formatCurrency.format(totalPayment)} khi nhận hàng.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
                fontFamily: 'Montserrat',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentRow(
    String label,
    String value, {
    bool isTotal = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: 3,
          child: Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 15 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
              color: Colors.grey.shade800,
              fontFamily: 'Montserrat',
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: valueColor ?? (isTotal ? Colors.red : Colors.black87),
              fontFamily: 'Montserrat',
            ),
          ),
        ),
      ],
    );
  }

  /// 🔄 Translate payment method
  String _translatePaymentMethod(String method) {
    switch (method) {
      case 'COD':
        return 'COD'; // ✅ Rút gọn để tránh tràn pixel
      case 'VNPAY':
        return 'VNPay';
      case 'BANKING':
        return 'Chuyển khoản NH';
      default:
        return method;
    }
  }

  /// 🔄 Translate payment status
  String _translatePaymentStatus(String status) {
    switch (status) {
      case 'DA_THANH_TOAN':
        return 'Đã thanh toán';
      case 'CHUA_THANH_TOAN':
        return 'Chưa thanh toán';
      case 'THAT_BAI':
        return 'Thanh toán thất bại';
      default:
        return status;
    }
  }

  /// 🎨 Get payment status color
  Color _getPaymentStatusColor(String status) {
    switch (status) {
      case 'DA_THANH_TOAN':
        return Colors.green;
      case 'CHUA_THANH_TOAN':
        return Colors.orange;
      case 'THAT_BAI':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
