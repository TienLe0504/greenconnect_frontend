import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:green_connect/features/18_payment/cubit/payment_cubit.dart';
import 'package:green_connect/features/18_payment/cubit/payment_state.dart';
import 'package:green_connect/features/mobilePlaform/6_payment/widgets/promo_code_drawer_mobile.dart';
import 'package:green_connect/features/mobilePlaform/5_checkout/checkout_mobile.dart'
    show CartItem;
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/18_payment/services/order_service.dart';

class PaymentRightSectionMobile extends StatefulWidget {
  final PaymentLoaded state;
  final List<CartItem> cartItems;
  final VoidCallback onPayment;

  const PaymentRightSectionMobile({
    Key? key,
    required this.state,
    required this.cartItems,
    required this.onPayment,
  }) : super(key: key);

  @override
  State<PaymentRightSectionMobile> createState() =>
      _PaymentRightSectionMobileState();
}

class _PaymentRightSectionMobileState extends State<PaymentRightSectionMobile> {
  late TextEditingController _pointsController;
  bool _usePoints = false; // ✅ State để track checkbox

  @override
  void initState() {
    super.initState();
    _pointsController = TextEditingController();
  }

  @override
  void dispose() {
    _pointsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Lắng nghe cả PaymentCubit và AuthCubit để tự động rebuild khi loyalty info thay đổi
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        return BlocBuilder<PaymentCubit, PaymentState>(
          builder: (context, paymentState) {
            if (paymentState is! PaymentLoaded) {
              return const SizedBox.shrink();
            }

            final state =
                paymentState; // ✅ Dùng state từ BlocBuilder để tự động update

            // ✅ Debug: Log loyalty info from AuthCubit
            if (authState is AuthAuthenticated) {
              debugPrint(
                '💰 [PaymentRightSectionMobile] AuthCubit loyalty info:',
              );
              debugPrint('   Loyalty Points: ${authState.user.loyaltyPoints}');
              debugPrint(
                '   Total Payment: ${authState.user.totalPaymentAmount}',
              );
            }

            // ✅ Debug: Log PaymentCubit state values
            debugPrint('💳 [PaymentRightSectionMobile] PaymentCubit state:');
            debugPrint('   availablePoints: ${state.availablePoints}');
            debugPrint('   appliedPointValue: ${state.appliedPointValue}');
            debugPrint('   _usePoints checkbox: $_usePoints');

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ✅ PHIẾU GIẢM GIÁ section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'PHIẾU GIẢM GIÁ',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6B7280),
                            letterSpacing: 0.5,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // ✅ Mở drawer từ bên phải
                            showGeneralDialog(
                              context: context,
                              barrierLabel: "PromoDrawer",
                              barrierDismissible: true,
                              barrierColor: Colors.black.withOpacity(0.5),
                              transitionDuration: const Duration(
                                milliseconds: 400,
                              ),
                              pageBuilder: (ctx, anim1, anim2) {
                                return Scaffold(
                                  backgroundColor: Colors.transparent,
                                  body: Stack(
                                    children: [
                                      GestureDetector(
                                        onTap: () => Navigator.pop(context),
                                        child: Container(
                                          color: Colors.transparent,
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: SlideTransition(
                                          position:
                                              Tween<Offset>(
                                                begin: const Offset(1, 0),
                                                end: Offset.zero,
                                              ).animate(
                                                CurvedAnimation(
                                                  parent: anim1,
                                                  curve: Curves.easeInOut,
                                                ),
                                              ),
                                          child: SizedBox(
                                            width: 300,
                                            height: double.infinity,
                                            child: BlocProvider.value(
                                              value: context
                                                  .read<PaymentCubit>(),
                                              child: PromoCodeDrawerMobile(
                                                subtotal:
                                                    state.pricing.subtotal,
                                                onClose: () =>
                                                    Navigator.pop(context),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              transitionBuilder: (ctx, anim1, anim2, child) =>
                                  child,
                            );
                          },
                          child: const Text(
                            '+ Thêm mã giảm giá',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0EA5E9),
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ✅ Hiển thị vouchers đã áp dụng với nút X
                    if (state.appliedVouchers.isNotEmpty) ...[
                      ...state.appliedVouchers.map((voucher) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF10B981)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_offer,
                                size: 16,
                                color: Color(0xFF10B981),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  voucher.voucherCode,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  // Xóa voucher này khỏi danh sách
                                  final updatedVouchers = state.appliedVouchers
                                      .where((v) => v.id != voucher.id)
                                      .toList();
                                  context
                                      .read<PaymentCubit>()
                                      .applyMultipleVouchers(updatedVouchers);
                                },
                                child: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      const SizedBox(height: 8),
                    ],

                    // ✅ Điểm Green Connect section
                    _buildPointsSection(state),
                    const SizedBox(height: 16), // ✅ CHI TIẾT ĐƠN HÀNG header
                    const Text(
                      'CHI TIẾT ĐƠN HÀNG',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6B7280),
                        letterSpacing: 0.5,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 10),

                    // ✅ Pricing breakdown
                    _buildPricingRow('Tạm tính', state.pricing.subtotal),
                    const SizedBox(height: 6),
                    _buildPricingRow(
                      'Thuế (10%)',
                      state.pricing.subtotal * 0.1,
                    ),
                    const SizedBox(height: 6),
                    _buildPricingRow(
                      'Phí vận chuyển',
                      state.pricing.shippingFee,
                    ),
                    const SizedBox(height: 6),

                    // ✅ Giảm giá theo rank (dựa vào tổng tiền của user)
                    ...() {
                      final rankDiscount = _calculateRankDiscount(
                        context,
                        state.pricing.subtotal,
                      );
                      if (rankDiscount > 0) {
                        return [
                          _buildPricingRow(
                            'Giảm giá theo rank (${_getRankPercentage(context)}%)',
                            -rankDiscount,
                            color: const Color(0xFFEAB308),
                          ),
                          const SizedBox(height: 6),
                        ];
                      }
                      return [];
                    }(),

                    // ✅ Giảm giá thành viên
                    if (state.membershipTier != null) ...[
                      _buildPricingRow(
                        'Giảm giá thành viên (${state.membershipTier?.discountPercent}%)',
                        -(state.pricing.subtotal *
                            (state.membershipTier?.discountPercent ?? 0) /
                            100),
                        color: const Color(0xFF10B981),
                      ),
                      const SizedBox(height: 6),
                    ],

                    // ✅ Áp dụng tiền tích lũy (chỉ hiển thị khi checkbox được tick)
                    if (_usePoints && state.appliedPointValue > 0) ...[
                      _buildPricingRow(
                        'Tiền tích lũy',
                        -state.appliedPointValue,
                        color: const Color(0xFF10B981),
                      ),
                      const SizedBox(height: 6),
                    ],

                    // ✅ Vouchers được áp dụng (VoucherWithUsageResponse)
                    if (state.appliedVouchers.isNotEmpty) ...[
                      ...state.appliedVouchers.map((voucher) {
                        // Calculate discount for this voucher
                        double discount = 0;
                        if (voucher.voucherType == 'PERCENTAGE') {
                          discount =
                              state.pricing.subtotal *
                              (voucher.discountValue / 100);
                          if (voucher.maxDiscountAmount != null &&
                              discount > voucher.maxDiscountAmount!) {
                            discount = voucher.maxDiscountAmount!;
                          }
                        } else {
                          discount = voucher.discountValue;
                        }

                        return Column(
                          children: [
                            _buildPricingRow(
                              'Voucher ${voucher.voucherCode}',
                              -discount,
                              color: const Color(0xFF10B981),
                            ),
                            const SizedBox(height: 6),
                          ],
                        );
                      }).toList(),
                    ],

                    const SizedBox(height: 10),
                    Container(height: 1, color: const Color(0xFFE5E7EB)),
                    const SizedBox(height: 10),

                    // ✅ Tổng cộng (luôn hiển thị 0đ nếu < 0, giống web)
                    _buildPricingRow(
                      'Tổng cộng',
                      () {
                        final total = _calculateFinalTotal(state);
                        // ✅ Nếu tổng < 0 → hiển thị 0đ (cả COD và Online) để UX đẹp hơn
                        if (total < 0) {
                          return 0.0;
                        }
                        return total;
                      }(),
                      isBold: true,
                      fontSize: 14,
                    ),
                    const SizedBox(height: 16),

                    // ✅ Phải thanh toán section
                    _buildPaymentInfoBox(),
                    const SizedBox(height: 16),

                    // ✅ Nút "Đặt hàng" xanh lá - dưới cùng
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () {
                          final finalTotal = _calculateFinalTotal(state);
                          final isCOD =
                              state.selectedPaymentMethod.id.toLowerCase() ==
                              'cash';

                          // ✅ Check nếu tổng tiền < 0
                          if (finalTotal < 0) {
                            if (isCOD) {
                              // COD: Tự động set về 0đ
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    '✅ Đơn hàng COD được giảm giá 100%. Bạn không cần thanh toán!',
                                  ),
                                  backgroundColor: Color(0xFF10B981),
                                  duration: Duration(seconds: 3),
                                ),
                              );
                              OrderService.createOrder(context, state);
                            } else {
                              // Online Payment (VNPAY): Hiển thị dialog cảnh báo
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text(
                                    '⚠️ Lỗi giảm giá',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'Montserrat',
                                    ),
                                  ),
                                  content: const Text(
                                    'Tổng tiền đã giảm xuống dưới 0đ. Vui lòng bỏ bớt voucher hoặc chọn phương thức COD.',
                                    style: TextStyle(fontFamily: 'Montserrat'),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text(
                                        'Đóng',
                                        style: TextStyle(
                                          fontFamily: 'Montserrat',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                          } else {
                            // Tổng tiền hợp lệ, tiếp tục đặt hàng
                            OrderService.createOrder(context, state);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Đặt hàng',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPointsSection(PaymentLoaded state) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDCFCE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Header với checkbox (giống web)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tiền tích lũy',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Bạn có: ${_formatVietnameseCurrency(state.availablePoints.toDouble())}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF10B981),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Text(
                    _usePoints ? 'Đang dùng' : 'Dùng tiền',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF10B981),
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  const SizedBox(width: 4),
                  Checkbox(
                    value: _usePoints,
                    onChanged: (value) {
                      setState(() {
                        _usePoints = value ?? false;
                      });

                      if (value == true) {
                        // ✅ Khi tick: availablePoints đã là tiền (VD: 500700đ), áp dụng trực tiếp
                        context.read<PaymentCubit>().applyPoints(
                          state.availablePoints,
                        );
                      } else {
                        // ✅ Khi bỏ tick: Xóa tiền tích lũy
                        context.read<PaymentCubit>().applyPoints(0);
                      }
                    },
                    activeColor: const Color(0xFF10B981),
                    side: const BorderSide(
                      color: Color(0xFFD1D5DB),
                      width: 1.5,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ✅ Chỉ hiển thị khi đã tick checkbox
          if (_usePoints) ...[
            const SizedBox(height: 10),

            // ✅ Hiển thị giá trị tiền đang dùng (giống web)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Đang dùng',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  Text(
                    _formatVietnameseCurrency(state.availablePoints.toDouble()),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF10B981),
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPricingRow(
    String label,
    double value, {
    bool isBold = false,
    double fontSize = 11,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: const Color(0xFF1F2937),
            fontFamily: 'Montserrat',
          ),
        ),
        Text(
          '${value < 0 ? '-' : ''}${NumberFormat('#,###', 'vi').format(value.abs())}₫',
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

  Widget _buildPaymentInfoBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Phải thanh toán',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Để đảm bảo chất lượng thực phẩm, vui lòng giữ thực phẩm nơi mát hoặc trong tủ lạnh nếu cần.',
            style: TextStyle(
              fontSize: 10,
              color: Color(0xFF6B7280),
              height: 1.4,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 8),
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: 'Khi đặt đơn hàng này, bạn đồng ý với ',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF6B7280),
                    fontFamily: 'Montserrat',
                  ),
                ),
                TextSpan(
                  text: 'Điều khoản dịch vụ của GreenConnect!',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF0EA5E9),
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Helper methods

  // ✅ Calculate rank-based discount (0.5% if >= 5M, 1.5% if >= 15M)
  double _calculateRankDiscount(BuildContext context, double subtotal) {
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      debugPrint('⚠️ [Mobile _calculateRankDiscount] User not authenticated');
      return 0;
    }

    final totalPaymentAmount = authState.user.totalPaymentAmount;
    debugPrint(
      '💰 [Mobile _calculateRankDiscount] Total Payment Amount: $totalPaymentAmount',
    );
    debugPrint('   Subtotal: $subtotal');

    // ✅ Handle null totalPaymentAmount
    if (totalPaymentAmount == null || totalPaymentAmount < 5000000) {
      debugPrint('   ⚠️ No rank discount (null or < 5M)');
      return 0;
    }

    // Calculate rank discount based on user's total payment history
    if (totalPaymentAmount >= 15000000) {
      final discount = subtotal * 0.015; // 1.5%
      debugPrint('   ✅ Rank 1.5%: $discount');
      return discount;
    } else if (totalPaymentAmount >= 5000000) {
      final discount = subtotal * 0.005; // 0.5%
      debugPrint('   ✅ Rank 0.5%: $discount');
      return discount;
    }
    return 0;
  }

  // ✅ Get rank percentage for display
  String _getRankPercentage(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      return '0';
    }

    final totalPaymentAmount = authState.user.totalPaymentAmount ?? 0.0;

    if (totalPaymentAmount >= 15000000) {
      return '1.5';
    } else if (totalPaymentAmount >= 5000000) {
      return '0.5';
    }
    return '0';
  }

  double _calculateFinalTotal(PaymentLoaded state) {
    double subtotal = state.pricing.subtotal;
    double tax = subtotal * 0.1;
    double shippingFee = state.pricing.shippingFee;
    double membershipDiscount = 0;
    double rankDiscount = _calculateRankDiscount(context, subtotal);

    if (state.membershipTier != null) {
      membershipDiscount =
          subtotal * (state.membershipTier!.discountPercent) / 100;
    }

    double totalVoucherDiscount = 0;
    for (final voucher in state.appliedVouchers) {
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

    // ✅ Tính tổng: subtotal + tax + shipping - membershipDiscount - rankDiscount - appliedPoints - voucherDiscount
    return subtotal +
        tax +
        shippingFee -
        membershipDiscount -
        rankDiscount -
        state.appliedPointValue -
        totalVoucherDiscount;
  }

  static String _formatVietnameseCurrency(double value) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return '${formatter.format(value.toInt())}đ';
  }
}
