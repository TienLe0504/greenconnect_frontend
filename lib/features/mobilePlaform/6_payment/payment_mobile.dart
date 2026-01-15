import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/Profile/models/address_model.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/features/18_payment/cubit/payment_cubit.dart';
import 'package:green_connect/features/18_payment/cubit/payment_state.dart';
import 'package:green_connect/features/mobilePlaform/5_checkout/checkout_mobile.dart'
    show CartItem;
import 'package:green_connect/features/mobilePlaform/6_payment/widgets/payment_header_mobile.dart';
import 'package:green_connect/features/mobilePlaform/6_payment/widgets/payment_left_section_mobile.dart';
import 'package:green_connect/features/mobilePlaform/6_payment/widgets/payment_right_section_mobile.dart';

class PaymentMobile extends StatefulWidget {
  final List<CartItem> cartItems;
  final Address? defaultAddress;
  final int availablePoints;

  const PaymentMobile({
    Key? key,
    required this.cartItems,
    this.defaultAddress,
    this.availablePoints = 0,
  }) : super(key: key);

  @override
  State<PaymentMobile> createState() => _PaymentMobileState();
}

class _PaymentMobileState extends State<PaymentMobile> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  double _calculateTotal() {
    double total = 0.0; // ✅ Khởi tạo rõ ràng là double
    debugPrint(
      '💰 [PaymentMobile] _calculateTotal() - ${widget.cartItems.length} items',
    );

    for (final item in widget.cartItems) {
      try {
        // ✅ FIXED: Ép kiểu an toàn cho Web Release (JavaScript)
        // Dùng num để hứng cả int lẫn double, sau đó .toDouble()
        final rawPrice = item.finalPrice;
        final rawQty = item.quantity;

        // ✅ An toàn với JavaScript: ép kiểu qua num trước
        final double price = (rawPrice is num) ? rawPrice.toDouble() : 0.0;
        final int qty = (rawQty is num) ? rawQty.toInt() : 1;

        final double itemTotal = price * qty;
        total = total + itemTotal; // ✅ Tránh += với dynamic

        debugPrint('  - ${item.name}: price=$price x qty=$qty = $itemTotal');
        debugPrint(
          '    originalPrice=${item.originalPrice}, discountPrice=${item.discountPrice}',
        );
      } catch (e) {
        debugPrint('  ❌ Error calculating item: $e');
      }
    }

    debugPrint('💰 [PaymentMobile] Total calculated: $total');

    // ✅ Kiểm tra NaN (lỗi phổ biến trên Web Release)
    if (total.isNaN || total.isInfinite) {
      debugPrint('⚠️ [PaymentMobile] ERROR: Total is NaN or Infinite!');
      return 0.0;
    }

    // ✅ Chỉ cảnh báo nếu total = 0 nhưng có items
    if (total <= 0 && widget.cartItems.isNotEmpty) {
      debugPrint(
        '⚠️ [PaymentMobile] WARNING: Total is 0 but has items - check price data!',
      );
    }
    return total > 0 ? total : 0.0;
  }

  void _handlePayment() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Xử lý thanh toán...')));
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Tính tổng từ cartItems
    final cartTotal = _calculateTotal();

    return BlocProvider(
      create: (context) =>
          PaymentCubit(context.read<AuthCubit>())..initializePayment(
            subtotal: cartTotal,
            cartItems: widget.cartItems,
            defaultAddress: widget.defaultAddress,
            availablePoints: widget.availablePoints,
          ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocBuilder<PaymentCubit, PaymentState>(
          builder: (context, state) {
            if (state is PaymentInitial || state is PaymentLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is PaymentLoaded) {
              return _buildPaymentView(state);
            }

            return const Center(child: Text('Lỗi tải dữ liệu'));
          },
        ),
      ),
    );
  }

  Widget _buildPaymentView(PaymentLoaded state) {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header
          const PaymentHeaderMobile(),

          // 2. Content (Left Section + Right Section stacked for mobile)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              children: [
                // ✅ Left Section: Delivery Info + Payment Method + Time
                PaymentLeftSectionMobile(state: state),
                const SizedBox(height: 16),

                // ✅ Divider
                Container(
                  height: 2,
                  color: const Color(0xFFE6E7FF),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                ),
                const SizedBox(height: 8),

                // ✅ Right Section: Order Summary + Pricing + Button
                PaymentRightSectionMobile(
                  state: state,
                  cartItems: widget.cartItems,
                  onPayment: _handlePayment,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
