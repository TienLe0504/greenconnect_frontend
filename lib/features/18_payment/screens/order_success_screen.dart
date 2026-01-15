// lib/features/18_payment/screens/order_success_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../BLoCPattern/blocs/cart/cart_cubit.dart';
import '../widgets/payment_header.dart';

class OrderSuccessScreen extends StatelessWidget {
  final Map<String, dynamic> orderData;

  const OrderSuccessScreen({Key? key, required this.orderData})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 🔄 Refresh cart sau khi thanh toán thành công
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartCubit>().loadCart(silent: true);
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // Header
          const PaymentHeader(),

          // Body - Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    children: [
                      // Success Icon
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 80,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Success Message
                      const Text(
                        'Đặt hàng thành công!',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F2937),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        'Mã đơn hàng: ${orderData['orderCode'] ?? 'N/A'}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Order Details Card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Thông tin đơn hàng',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F2937),
                                fontFamily: 'Montserrat',
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),

                            // Delivery Info
                            _buildInfoRow(
                              'Người nhận',
                              orderData['recipientName'] ?? 'N/A',
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              'Số điện thoại',
                              orderData['recipientPhone'] ?? 'N/A',
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              'Địa chỉ giao hàng',
                              orderData['deliveryAddress'] ?? 'N/A',
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              'Ngày giao dự kiến',
                              _formatDate(orderData['deliveryDate']),
                            ),

                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),

                            // Financial Info
                            _buildPriceRow(
                              'Tổng tiền sản phẩm',
                              _parsePrice(orderData['totalProductAmount']),
                            ),
                            const SizedBox(height: 8),
                            _buildPriceRow(
                              'Phí vận chuyển',
                              _parsePrice(orderData['shippingFee']),
                            ),
                            const SizedBox(height: 8),
                            _buildPriceRow(
                              'Giảm giá',
                              -_parsePrice(orderData['discountAmount']),
                              color: const Color(0xFF10B981),
                            ),
                            const SizedBox(height: 8),
                            _buildPriceRow(
                              'Thuế (10%)',
                              _parsePrice(orderData['tax']),
                            ),

                            const SizedBox(height: 16),
                            const Divider(thickness: 2),
                            const SizedBox(height: 16),

                            _buildPriceRow(
                              'Tổng thanh toán',
                              _parsePrice(orderData['totalPayment']),
                              isBold: true,
                              fontSize: 20,
                            ),

                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),

                            // Payment Method
                            _buildInfoRow(
                              'Phương thức thanh toán',
                              _getPaymentMethodText(orderData['paymentMethod']),
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              'Trạng thái thanh toán',
                              _getPaymentStatusText(orderData['paymentStatus']),
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              'Trạng thái đơn hàng',
                              _getOrderStatusText(orderData['orderStatus']),
                            ),

                            // Order Items
                            if (orderData['orderItems'] != null &&
                                (orderData['orderItems'] as List)
                                    .isNotEmpty) ...[
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 16),
                              const Text(
                                'Sản phẩm đã đặt',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1F2937),
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...(orderData['orderItems'] as List).map((item) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Product Image
                                      if (item['productImageUrl'] != null)
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Image.network(
                                            item['productImageUrl'],
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return Container(
                                                    width: 60,
                                                    height: 60,
                                                    color: Colors.grey[200],
                                                    child: const Icon(
                                                      Icons.image_not_supported,
                                                      color: Colors.grey,
                                                    ),
                                                  );
                                                },
                                          ),
                                        ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item['productName'] ?? 'N/A',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF1F2937),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'SL: ${item['quantity']} x ${_formatCurrency(_parsePrice(item['sellingPricePerUnit']))}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        _formatCurrency(
                                          _parsePrice(item['totalPrice']),
                                        ),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF1F2937),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Home Button
                          SizedBox(
                            width: 200,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                context.go('/');
                              },
                              icon: const Icon(Icons.home, size: 20),
                              label: const Text(
                                'Về trang chủ',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                elevation: 0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),

                          // View Orders Button
                          SizedBox(
                            width: 200,
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                context.go('/profile/orders');
                              },
                              icon: const Icon(Icons.receipt_long, size: 20),
                              label: const Text(
                                'Xem đơn hàng',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF10B981),
                                side: const BorderSide(
                                  color: Color(0xFF10B981),
                                  width: 2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 180,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
              fontFamily: 'Montserrat',
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
              fontFamily: 'Montserrat',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(
    String label,
    double amount, {
    Color? color,
    bool isBold = false,
    double fontSize = 14,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: color ?? const Color(0xFF6B7280),
            fontFamily: 'Montserrat',
          ),
        ),
        Text(
          amount >= 0
              ? _formatCurrency(amount)
              : '-${_formatCurrency(amount.abs())}',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: color ?? const Color(0xFF1F2937),
            fontFamily: 'Montserrat',
          ),
        ),
      ],
    );
  }

  String _formatCurrency(double value) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return '${formatter.format(value.toInt())}đ';
  }

  double _parsePrice(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      if (date is String) {
        final parsedDate = DateTime.parse(date);
        return DateFormat('dd/MM/yyyy').format(parsedDate);
      }
      return date.toString();
    } catch (e) {
      return date.toString();
    }
  }

  String _getPaymentMethodText(dynamic method) {
    if (method == null) return 'N/A';
    switch (method.toString().toUpperCase()) {
      case 'COD':
        return 'Thanh toán khi nhận hàng';
      case 'VNPAY':
        return 'Thanh toán qua VNPay';
      case 'MOMO':
        return 'Thanh toán qua MoMo';
      case 'VIETQR':
        return 'Thanh toán qua VietQR';
      default:
        return method.toString();
    }
  }

  String _getPaymentStatusText(dynamic status) {
    if (status == null) return 'N/A';
    switch (status.toString().toUpperCase()) {
      case 'CHUA_THANH_TOAN':
        return 'Chưa thanh toán';
      case 'DA_THANH_TOAN':
        return 'Đã thanh toán';
      case 'THAT_BAI':
        return 'Thanh toán thất bại';
      default:
        return status.toString();
    }
  }

  String _getOrderStatusText(dynamic status) {
    if (status == null) return 'N/A';
    switch (status.toString().toUpperCase()) {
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
      default:
        return status.toString();
    }
  }
}
