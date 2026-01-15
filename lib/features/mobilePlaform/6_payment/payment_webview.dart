import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'package:green_connect/BLoCPattern/blocs/orders/orders_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/user/user_repository.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/features/mobilePlaform/6_payment/order_success_mobile.dart';
import 'package:intl/intl.dart';

/// 💳 Payment WebView - Xử lý thanh toán VNPAY cho Mobile
///
/// Luồng:
/// 1. Load VNPAY payment URL trong WebView
/// 2. User nhập thông tin thanh toán trên VNPAY
/// 3. VNPAY redirect về: http://localhost:3000/payment-result?vnp_TxnRef=...
/// 4. WebView "chặn" URL đó → Đóng WebView → Hiển thị PaymentResultMobile
/// 5. PaymentResultMobile polling API để lấy kết quả thanh toán
class PaymentWebView extends StatefulWidget {
  final String paymentUrl;
  final String orderId;
  final String? orderCode;

  const PaymentWebView({
    Key? key,
    required this.paymentUrl,
    required this.orderId,
    this.orderCode,
  }) : super(key: key);

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (progress == 100) {
              setState(() {
                _isLoading = false;
              });
            }
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
            print('🌐 [PaymentWebView] Page started: $url');
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            print('✅ [PaymentWebView] Page finished: $url');
          },
          onWebResourceError: (WebResourceError error) {
            print('❌ [PaymentWebView] Error: ${error.description}');
            setState(() {
              _isLoading = false;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            print('\n🎯 [PaymentWebView] Navigation request: ${request.url}');

            // 🛑 CHẶN URL RETURN TỪ VNPAY
            // VNPAY sẽ redirect về: http://localhost:3000/payment-result?vnp_TxnRef=...
            if (request.url.contains('/payment-result')) {
              print('🔍 [PaymentWebView] Detected payment result URL');

              // Parse URL parameters
              final uri = Uri.parse(request.url);
              final vnpTxnRef = uri.queryParameters['vnp_TxnRef'];
              final vnpResponseCode = uri.queryParameters['vnp_ResponseCode'];

              print('  vnp_TxnRef: $vnpTxnRef');
              print('  vnp_ResponseCode: $vnpResponseCode');
              print('  Order ID: ${widget.orderId}');
              print('  Order Code: ${widget.orderCode}');

              // Đóng WebView và hiển thị PaymentResultMobile
              if (mounted) {
                print('✅ [PaymentWebView] Navigating to payment result screen');

                // Ưu tiên dùng orderCode (vnp_TxnRef), fallback về orderId
                final identifier =
                    vnpTxnRef ?? widget.orderCode ?? widget.orderId;

                // Pop WebView
                Navigator.of(context).pop();

                // Navigate to payment result screen (fullscreen dialog)
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) => WillPopScope(
                    onWillPop: () async => false,
                    child: PaymentResultMobile(
                      orderId: widget.orderId,
                      orderCode: identifier,
                    ),
                  ),
                );
              }

              // ⛔ Chặn navigation, không cho load trang localhost
              return NavigationDecision.prevent;
            }

            // ✅ Các URL khác (VNPAY portal) → Cho phép load bình thường
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));

    print('\n💳 [PaymentWebView] Initialized');
    print('  Payment URL: ${widget.paymentUrl}');
    print('  Order ID: ${widget.orderId}');
    print('  Order Code: ${widget.orderCode}');
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      // Cho phép back để thoát khỏi thanh toán
      onWillPop: () async {
        final shouldPop = await _showCancelDialog();
        return shouldPop ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color(0xFF10B981),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () async {
              final shouldClose = await _showCancelDialog();
              if (shouldClose == true && mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          title: const Text(
            'Thanh toán VNPay',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontFamily: 'Montserrat',
            ),
          ),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            // WebView
            WebViewWidget(controller: _controller),

            // Loading indicator
            if (_isLoading)
              Container(
                color: Colors.white,
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Color(0xFF10B981)),
                      SizedBox(height: 16),
                      Text(
                        'Đang tải trang thanh toán...',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Hiển thị dialog xác nhận hủy thanh toán
  Future<bool?> _showCancelDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Hủy thanh toán?',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Montserrat',
          ),
        ),
        content: const Text(
          'Bạn có chắc chắn muốn hủy thanh toán? Đơn hàng sẽ chưa được thanh toán.',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'Montserrat',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Tiếp tục thanh toán',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text(
              'Hủy thanh toán',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 🔄 Payment Result Screen for Mobile (Polling-based)
///
/// Tái sử dụng logic từ web PaymentResultScreen
/// Polling API mỗi 2 giây để kiểm tra trạng thái thanh toán
class PaymentResultMobile extends StatefulWidget {
  final String orderId;
  final String? orderCode;

  const PaymentResultMobile({Key? key, required this.orderId, this.orderCode})
    : super(key: key);

  @override
  State<PaymentResultMobile> createState() => _PaymentResultMobileState();
}

class _PaymentResultMobileState extends State<PaymentResultMobile> {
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

    print('\n🔄 [PaymentResultMobile] Bắt đầu polling cho order: $identifier');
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
    print(
      '\n🔍 [PaymentResultMobile] Polling attempt $_attempts/$_maxAttempts',
    );

    try {
      final ordersCubit = context.read<OrdersCubit>();

      // Gọi API khác nhau tùy theo có orderCode hay orderId
      final response = widget.orderCode != null
          ? await ordersCubit.checkOrderPaymentStatusByCode(widget.orderCode!)
          : await ordersCubit.checkOrderPaymentStatus(widget.orderId);

      print('  Response: $response');

      if (response != null && response['paymentStatus'] != null) {
        final paymentStatus = response['paymentStatus'] as String;
        print('  Payment Status: $paymentStatus');

        if (paymentStatus == 'DA_THANH_TOAN') {
          // ✅ THÀNH CÔNG
          print('✅ [PaymentResultMobile] Payment successful!');
          _pollingTimer?.cancel();

          // Cập nhật loyalty info
          await _updateUserLoyaltyInfo();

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
          print('❌ [PaymentResultMobile] Payment failed!');
          _pollingTimer?.cancel();
          setState(() {
            _isLoading = false;
            _status = 'FAILED';
            _message = 'Thanh toán thất bại';
            _orderData = response;
          });
        } else if (_attempts >= _maxAttempts) {
          // ⏱️ TIMEOUT
          print('⏱️ [PaymentResultMobile] Polling timeout');
          _pollingTimer?.cancel();
          setState(() {
            _isLoading = false;
            _status = 'TIMEOUT';
            _message = 'Đang xử lý thanh toán. Vui lòng kiểm tra lại sau.';
            _orderData = response;
          });
        } else {
          // 🔄 VẪN PENDING - Tiếp tục polling
          print('🔄 [PaymentResultMobile] Still pending, continue polling...');
          setState(() {
            _message =
                'Đang xác nhận thanh toán... (${_attempts}s/${_maxAttempts * 2}s)';
          });
        }
      } else {
        throw Exception('Invalid response format');
      }
    } catch (e) {
      print('❌ [PaymentResultMobile] Polling error: $e');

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

  /// 💰 Cập nhật loyalty info mới nhất từ API
  Future<void> _updateUserLoyaltyInfo() async {
    try {
      final authState = context.read<AuthCubit>().state;
      if (authState is! AuthAuthenticated) return;

      final userId = authState.user.id;
      print(
        '🔄 [PaymentResultMobile] Fetching latest loyalty info for user: $userId',
      );

      // Delay nhỏ để đảm bảo backend đã update xong
      await Future.delayed(const Duration(milliseconds: 500));

      final userRepository = UserRepository();
      final response = await userRepository.getUserLoyaltyInfo(userId);

      if (response.success && response.data != null) {
        print(
          '✅ [PaymentResultMobile] Loyalty info received: ${response.data}',
        );

        final data = response.data!;
        final loyaltyPoints = data['loyaltyPoints'] as int?;
        final totalPaymentAmount = data['totalPaymentAmount'] as num?;

        if (loyaltyPoints != null && totalPaymentAmount != null) {
          // Update cache (storage)
          final authCacheService = AuthCacheService();
          await authCacheService.updateLoyaltyInfo(
            loyaltyPoints: loyaltyPoints.toDouble(),
            totalPaymentAmount: totalPaymentAmount.toDouble(),
          );

          print('✅ [PaymentResultMobile] Loyalty info updated successfully');
          print('  Loyalty Points: $loyaltyPoints');
          print('  Total Payment Amount: $totalPaymentAmount');
        }
      }
    } catch (e) {
      print('❌ [PaymentResultMobile] Error updating loyalty info: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF10B981),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Kết quả thanh toán',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFamily: 'Montserrat',
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: _isLoading ? _buildLoadingView() : _buildResultView(),
        ),
      ),
    );
  }

  /// 🔄 Loading view khi đang polling
  Widget _buildLoadingView() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              strokeWidth: 6,
              color: Color(0xFF10B981),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            _message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Vui lòng không tắt ứng dụng',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6B7280),
              fontFamily: 'Montserrat',
            ),
          ),
        ],
      ),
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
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
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: iconColor,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 12),

          // Message
          Text(
            _message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6B7280),
              fontFamily: 'Montserrat',
            ),
          ),

          // Order Info
          if (_orderData != null) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_orderData!['orderCode'] != null)
                    _buildInfoRow(
                      'Mã đơn hàng',
                      _orderData!['orderCode'].toString(),
                    ),
                  if (_orderData!['totalPayment'] != null) ...[
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      'Tổng tiền',
                      _formatCurrency(_orderData!['totalPayment']),
                    ),
                  ],
                  if (_orderData!['paymentMethod'] != null) ...[
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      'Phương thức',
                      _getPaymentMethodText(_orderData!['paymentMethod']),
                    ),
                  ],
                ],
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Actions
          if (isSuccess) ...[
            // Hiển thị OrderSuccessMobile đầy đủ nếu thanh toán thành công
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Close dialog và pop tất cả màn hình payment
                  Navigator.of(context).popUntil((route) => route.isFirst);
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
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ] else ...[
            // Nút về trang chủ và thử lại nếu thất bại
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF6B7280),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      side: const BorderSide(
                        color: Color(0xFFD1D5DB),
                        width: 1.5,
                      ),
                    ),
                    child: const Text(
                      'Về trang chủ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7280),
            fontFamily: 'Montserrat',
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
            fontFamily: 'Montserrat',
          ),
        ),
      ],
    );
  }

  String _formatCurrency(dynamic value) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    if (value is num) {
      return '${formatter.format(value.toInt())}đ';
    }
    return value.toString();
  }

  String _getPaymentMethodText(dynamic method) {
    if (method == null) return 'N/A';
    switch (method.toString().toUpperCase()) {
      case 'VNPAY':
        return 'VNPay';
      case 'MOMO':
        return 'MoMo';
      case 'VIETQR':
        return 'VietQR';
      case 'COD':
        return 'COD';
      default:
        return method.toString();
    }
  }
}
