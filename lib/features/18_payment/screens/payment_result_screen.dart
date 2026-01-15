// lib/features/18_payment/screens/payment_result_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import '../../../BLoCPattern/blocs/orders/orders_cubit.dart';
import '../../../BLoCPattern/blocs/cart/cart_cubit.dart';
import '../widgets/payment_header.dart';

/// 🔄 Payment Result Screen - VNPay Return URL Handler
///
/// Luồng xử lý:
/// 1. VNPay redirect về: /payment-result?vnp_TxnRef=ORD-xxx&vnp_ResponseCode=00&...
/// 2. Parse orderCode từ vnp_TxnRef (hoặc orderId nếu có)
/// 3. Hiển thị loading "Đang xác nhận thanh toán..."
/// 4. Bắt đầu polling GET /orders/by-code/{orderCode}/payment-status mỗi 2 giây
/// 5. Khi nhận DA_THANH_TOAN → Hiển thị success
/// 6. Khi nhận THAT_BAI → Hiển thị failure
/// 7. Timeout sau 60 giây → Hiển thị "Vui lòng kiểm tra lại sau"
class PaymentResultScreen extends StatefulWidget {
  final String? orderId;
  final String? orderCode; // vnp_TxnRef from VNPay

  const PaymentResultScreen({Key? key, this.orderId, this.orderCode})
    : super(key: key);

  @override
  State<PaymentResultScreen> createState() => _PaymentResultScreenState();
}

class _PaymentResultScreenState extends State<PaymentResultScreen> {
  Timer? _pollingTimer;
  int _attempts = 0;
  static const int _maxAttempts = 30; // 30 lần x 2 giây = 60 giây
  static const Duration _pollingInterval = Duration(seconds: 2);

  bool _isLoading = true;
  String _status = 'PENDING';
  String _message = 'Đang xác nhận thanh toán...';
  Map<String, dynamic>? _orderData;

  @override
  void initState() {
    super.initState();
    _startPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  /// 🔄 Bắt đầu polling để kiểm tra trạng thái thanh toán
  void _startPolling() {
    // Ưu tiên orderCode (từ vnp_TxnRef), fallback về orderId
    final identifier = widget.orderCode ?? widget.orderId;

    if (identifier == null) {
      setState(() {
        _isLoading = false;
        _status = 'ERROR';
        _message = 'Không tìm thấy thông tin đơn hàng';
      });
      return;
    }

    print('\n🔄 [PaymentResult] Bắt đầu polling cho order: $identifier');
    print('  Type: ${widget.orderCode != null ? "orderCode" : "orderId"}');
    print('  Max attempts: $_maxAttempts');
    print('  Interval: ${_pollingInterval.inSeconds}s');

    // Gọi ngay lần đầu
    _checkPaymentStatus();

    // Sau đó polling mỗi 2 giây
    _pollingTimer = Timer.periodic(_pollingInterval, (timer) {
      _checkPaymentStatus();
    });
  }

  /// 🔍 Kiểm tra trạng thái thanh toán từ backend
  Future<void> _checkPaymentStatus() async {
    _attempts++;
    print('\n🔍 [PaymentResult] Polling attempt $_attempts/$_maxAttempts');

    try {
      final ordersCubit = context.read<OrdersCubit>();

      // Gọi API khác nhau tùy theo có orderCode hay orderId
      final response = widget.orderCode != null
          ? await ordersCubit.checkOrderPaymentStatusByCode(widget.orderCode!)
          : await ordersCubit.checkOrderPaymentStatus(widget.orderId!);

      print('  Response: $response');

      if (response != null && response['paymentStatus'] != null) {
        final paymentStatus = response['paymentStatus'] as String;
        print('  Payment Status: $paymentStatus');

        if (paymentStatus == 'DA_THANH_TOAN') {
          // ✅ THÀNH CÔNG
          print('✅ [PaymentResult] Payment successful!');
          _pollingTimer?.cancel();

          // 🔄 Refresh cart sau khi thanh toán thành công
          if (mounted) {
            context.read<CartCubit>().loadCart(silent: true);
          }

          setState(() {
            _isLoading = false;
            _status = 'SUCCESS';
            _message = 'Thanh toán thành công!';
            _orderData = response;
          });
        } else if (paymentStatus == 'THAT_BAI') {
          // ❌ THẤT BẠI
          print('❌ [PaymentResult] Payment failed!');
          _pollingTimer?.cancel();
          setState(() {
            _isLoading = false;
            _status = 'FAILED';
            _message = 'Thanh toán thất bại';
            _orderData = response;
          });
        } else if (_attempts >= _maxAttempts) {
          // ⏱️ TIMEOUT
          print('⏱️ [PaymentResult] Polling timeout');
          _pollingTimer?.cancel();
          setState(() {
            _isLoading = false;
            _status = 'TIMEOUT';
            _message = 'Đang xử lý thanh toán. Vui lòng kiểm tra lại sau.';
            _orderData = response;
          });
        } else {
          // 🔄 VẪN PENDING - Tiếp tục polling
          print('🔄 [PaymentResult] Still pending, continue polling...');
          setState(() {
            _message =
                'Đang xác nhận thanh toán... (${_attempts}s/${_maxAttempts * 2}s)';
          });
        }
      } else {
        throw Exception('Invalid response format');
      }
    } catch (e) {
      print('❌ [PaymentResult] Polling error: $e');

      if (_attempts >= _maxAttempts) {
        _pollingTimer?.cancel();
        setState(() {
          _isLoading = false;
          _status = 'ERROR';
          _message = 'Có lỗi xảy ra. Vui lòng kiểm tra lại đơn hàng.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // Header
          const PaymentHeader(),

          // Body
          Expanded(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                padding: const EdgeInsets.all(24),
                child: _isLoading ? _buildLoadingView() : _buildResultView(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 🔄 Loading view khi đang polling
  Widget _buildLoadingView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 60,
          height: 60,
          child: CircularProgressIndicator(
            strokeWidth: 4,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Vui lòng không đóng trang này',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontFamily: 'Montserrat',
          ),
        ),
      ],
    );
  }

  /// ✅❌ Result view sau khi có kết quả
  Widget _buildResultView() {
    final isSuccess = _status == 'SUCCESS';
    final isFailed = _status == 'FAILED';
    final isTimeout = _status == 'TIMEOUT';

    IconData icon;
    Color iconColor;
    String title;

    if (isSuccess) {
      icon = Icons.check_circle;
      iconColor = const Color(0xFF10B981);
      title = 'Thanh toán thành công!';
    } else if (isFailed) {
      icon = Icons.cancel;
      iconColor = const Color(0xFFEF4444);
      title = 'Thanh toán thất bại';
    } else if (isTimeout) {
      icon = Icons.access_time;
      iconColor = const Color(0xFFF59E0B);
      title = 'Đang xử lý';
    } else {
      icon = Icons.error;
      iconColor = Colors.grey;
      title = 'Có lỗi xảy ra';
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Icon
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 60, color: iconColor),
        ),
        const SizedBox(height: 24),

        // Title
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 12),

        // Message
        Text(
          _message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
            fontFamily: 'Montserrat',
          ),
        ),

        // Order Code
        if (_orderData != null && _orderData!['orderCode'] != null) ...[
          const SizedBox(height: 16),
          Text(
            'Mã đơn hàng: ${_orderData!['orderCode']}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
              fontFamily: 'Montserrat',
            ),
          ),
        ],

        const SizedBox(height: 40),

        // Actions
        SizedBox(
          width: 200,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.home, size: 20),
            label: const Text(
              'Về trang chủ',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                fontFamily: 'Montserrat',
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }
}
