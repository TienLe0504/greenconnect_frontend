// lib/features/18_payment/widgets/payment_left_section.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:green_connect/features/18_payment/widgets/QuarterCirclePainter.dart';
import 'package:green_connect/features/18_payment/widgets/delivery_info_section.dart';
import 'package:green_connect/features/18_payment/widgets/payment_method_section.dart';
import 'package:green_connect/features/18_payment/widgets/delivery_time_section.dart';
import '../cubit/payment_cubit.dart';
import '../cubit/payment_state.dart';
import '../utils/responsive_utils.dart';
import '../services/order_service.dart';

class PaymentLeftSection extends StatelessWidget {
  final PaymentLoaded state;

  const PaymentLeftSection({Key? key, required this.state}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✅ Lắng nghe state từ PaymentCubit để tự động rebuild
    return BlocBuilder<PaymentCubit, PaymentState>(
      builder: (context, paymentState) {
        if (paymentState is! PaymentLoaded) {
          return const SizedBox.shrink();
        }

        final state = paymentState;
        debugPrint(
          '🎨 [PaymentLeftSection] Build với ${state.cartItems.length} sản phẩm',
        );

        // ✅ Get device type for responsive spacing
        final screenWidth = MediaQuery.of(context).size.width;
        final deviceType = ResponsiveUtils.getDeviceType(screenWidth);
        final isMobile = deviceType == DeviceType.mobile;

        // ✅ Responsive spacing - reduce on mobile
        final topSpacing = isMobile ? 12.0 : 16.0;
        final sectionSpacing = isMobile ? 16.0 : 20.0;
        final bottomSpacing = isMobile ? 12.0 : 16.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: topSpacing),
            // ✅ Avatar/Badge Green Connect
            _buildHeader(),
            SizedBox(height: sectionSpacing),

            // 1. Thông tin giao hàng
            DeliveryInfoSection(state: state),
            SizedBox(height: sectionSpacing),

            // 2. Phương thức thanh toán
            PaymentMethodSection(state: state),
            SizedBox(height: sectionSpacing),

            // 3. Kiểm tra đơn hàng
            DeliveryTimeSection(state: state),
            SizedBox(height: sectionSpacing),

            // ✅ Section hoàn tất đặt hàng
            _buildOrderSummary(state),
            SizedBox(height: bottomSpacing),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Builder(
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isMobile = ResponsiveUtils.isMobile(screenWidth);

        final avatarSize = isMobile ? 50.0 : 60.0;
        final titleFontSize = isMobile ? 20.0 : 24.0;
        final subtitleFontSize = isMobile ? 12.0 : 13.0;
        final gFontSize = isMobile ? 32.0 : 38.0;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: avatarSize,
              height: avatarSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    painter: QuarterCirclePainter(
                      topLeftColor: darkTan,
                      bottomRightColor: lightTan,
                      topRightColor: darkTan,
                      bottomLeftColor: lightTan,
                    ),
                    size: Size.infinite,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: borderColor, width: 2),
                    ),
                    width: avatarSize,
                    height: avatarSize,
                  ),
                  Text(
                    'G',
                    style: TextStyle(
                      fontSize: gFontSize,
                      fontWeight: FontWeight.bold,
                      color: letterColor,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Thanh toán',
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937),
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Cảm ơn bạn đã trở thành thành viên Green Connect',
                    style: TextStyle(
                      fontSize: subtitleFontSize,
                      color: const Color.fromARGB(255, 102, 62, 3),
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ✅ Section hoàn tất đặt hàng - giống ảnh tham khảo
  Widget _buildOrderSummary(PaymentLoaded state) {
    return Builder(
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final deviceType = ResponsiveUtils.getDeviceType(screenWidth);
        final isMobile = deviceType == DeviceType.mobile;
        final isTablet = deviceType == DeviceType.tablet;

        final containerPadding = isMobile
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 12)
            : const EdgeInsets.symmetric(horizontal: 20, vertical: 16);

        final titleFontSize = isMobile ? 14.0 : 16.0;
        final subtitleFontSize = isMobile ? 11.0 : 13.0;
        final priceFontSize = isMobile ? 16.0 : 18.0;
        final buttonWidth = isMobile ? double.infinity : 220.0;
        final buttonHeight = isMobile ? 36.0 : 40.0;

        if (isMobile) {
          // ✅ Mobile: Stack layout (text trên, button dưới)
          return Container(
            padding: containerPadding,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ Text phía trên
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bạn đã làm xong?',
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F2937),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hãy hoàn tất đặt hàng và tận hưởng ngày hôm nay nào!',
                      style: TextStyle(
                        fontSize: subtitleFontSize,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B7280),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ✅ Tổng tiền
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tổng cộng',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B7280),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatVietnameseCurrency(_calculateFinalTotal(state)),
                      style: TextStyle(
                        fontSize: priceFontSize,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ✅ Nút đặt hàng xanh lá - fullwidth
                SizedBox(
                  width: double.infinity,
                  height: buttonHeight,
                  child: ElevatedButton(
                    onPressed: () => _validateAndCreateOrder(context, state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      elevation: 0,
                      side: BorderSide.none,
                    ),
                    child: Text(
                      'Đặt hàng',
                      style: TextStyle(
                        fontSize: isMobile ? 14.0 : 16.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        } else {
          // ✅ Desktop/Tablet: Row layout (original)
          return Container(
            padding: containerPadding,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ✅ Text phía trái
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bạn đã làm xong?',
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1F2937),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hãy hoàn tất đặt hàng và tận hưởng ngày hôm nay nào!',
                        style: TextStyle(
                          fontSize: subtitleFontSize,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF6B7280),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isTablet) const SizedBox(width: 20),

                // ✅ Tổng tiền ở giữa (tablet ẩn, desktop hiển thị)
                if (!isTablet)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Tổng cộng',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF6B7280),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatVietnameseCurrency(_calculateFinalTotal(state)),
                        style: TextStyle(
                          fontSize: priceFontSize,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                    ],
                  ),

                if (!isTablet) const SizedBox(width: 30),

                // ✅ Nút đặt hàng xanh lá
                SizedBox(
                  width: buttonWidth,
                  height: buttonHeight,
                  child: ElevatedButton(
                    onPressed: () => _validateAndCreateOrder(context, state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      elevation: 0,
                      side: BorderSide.none,
                    ),
                    child: Text(
                      'Đặt hàng',
                      style: TextStyle(
                        fontSize: isMobile ? 14.0 : 16.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  String _formatVietnameseCurrency(double value) {
    final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return formatCurrency.format(value);
  }

  // ✅ Validate payment và hiển thị dialog nếu cần
  void _validateAndCreateOrder(BuildContext context, PaymentLoaded state) {
    final finalTotal = _calculateRawFinalTotal(state);
    final isCOD = state.selectedPaymentMethod.id.toLowerCase() == 'cash';

    // ✅ Nếu là Online Payment và tổng tiền <= 0 → Cảnh báo
    if (!isCOD && finalTotal <= 0) {
      _showOnlinePaymentWarningDialog(context);
      return;
    }

    // ✅ Tất cả hợp lệ → Tạo đơn hàng
    OrderService.createOrder(context, state);
  }

  // ✅ Hiển thị dialog cảnh báo cho online payment
  void _showOnlinePaymentWarningDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon cảnh báo
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFEF4444),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Tiêu đề
                  const Text(
                    'Không thể thanh toán online',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                      fontFamily: 'Montserrat',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),

                  // Nội dung
                  const Text(
                    'Tổng tiền thanh toán không hợp lệ khi sử dụng VNPay. Vui lòng giảm số tiền tích lũy hoặc mã giảm giá đã áp dụng.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                      fontFamily: 'Montserrat',
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Nút Đóng
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Đã hiểu',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ✅ Tính toán tổng tiền RAW (chưa xử lý COD = 0)
  double _calculateRawFinalTotal(PaymentLoaded state) {
    double subtotal = state.itemsTotal;
    double tax = subtotal * 0.1; // Thuế 10%
    double shippingFee = state.pricing.shippingFee;
    double membershipDiscount = 0;

    // Giảm giá thành viên
    if (state.membershipTier != null) {
      membershipDiscount =
          subtotal * (state.membershipTier!.discountPercent) / 100;
    }

    // Tính tổng discount từ vouchers (VoucherWithUsageResponse)
    double totalVoucherDiscount = 0;
    for (final voucher in state.appliedVouchers) {
      // Calculate based on voucher type
      if (voucher.voucherType == 'PERCENTAGE') {
        double discount = subtotal * (voucher.discountValue / 100);
        if (voucher.maxDiscountAmount != null &&
            discount > voucher.maxDiscountAmount!) {
          discount = voucher.maxDiscountAmount!;
        }
        totalVoucherDiscount += discount;
      } else {
        totalVoucherDiscount += voucher.discountValue;
      }
    }

    // Tính tổng: subtotal + tax + shipping - membershipDiscount - appliedPoints - voucherDiscount
    return subtotal +
        tax +
        shippingFee -
        membershipDiscount -
        state.appliedPointValue -
        totalVoucherDiscount;
  }

  // ✅ Tính toán tổng tiền trả cuối cùng (hiển thị trong UI)
  // Luôn trả về 0 nếu tổng âm (cả COD và Online) để UX đẹp hơn
  double _calculateFinalTotal(PaymentLoaded state) {
    double rawTotal = _calculateRawFinalTotal(state);
    final paymentMethodId = state.selectedPaymentMethod.id.toLowerCase();

    debugPrint('💰 [_calculateFinalTotal] Payment Method ID: $paymentMethodId');
    debugPrint('   Raw Total: $rawTotal');

    // ✅ Nếu tổng < 0 → hiển thị 0 (cả COD và Online)
    if (rawTotal < 0) {
      debugPrint('   ✅ Tổng âm → hiển thị 0');
      return 0;
    }

    debugPrint('   → Final Total: $rawTotal');
    return rawTotal;
  }
}
