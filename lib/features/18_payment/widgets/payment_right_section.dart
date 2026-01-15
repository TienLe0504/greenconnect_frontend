// lib/features/18_payment/widgets/payment_right_section.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/payment_cubit.dart';
import '../cubit/payment_state.dart';
import 'promo_code_drawer.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import '../utils/delivery_date_calculator.dart';
import '../services/order_service.dart';

// ✅ Extension để thêm Montserrat font vào TextStyle
extension MontserratStyle on TextStyle {
  TextStyle get montserrat => copyWith(fontFamily: 'Montserrat');
}

class PaymentRightSection extends StatefulWidget {
  final PaymentLoaded state;
  final bool usePoints;
  final ValueChanged<bool> onUsePointsChanged;
  final List<dynamic> products; // ✅ Danh sách sản phẩm

  const PaymentRightSection({
    Key? key,
    required this.state,
    this.usePoints = false,
    required this.onUsePointsChanged,
    required this.products, // ✅ Required
  }) : super(key: key);

  @override
  State<PaymentRightSection> createState() => _PaymentRightSectionState();
}

class _PaymentRightSectionState extends State<PaymentRightSection> {
  late TextEditingController _pointsController;

  @override
  void initState() {
    super.initState();
    _pointsController = TextEditingController();

    // ✅ Gọi API để cập nhật tiền tích lũy mới nhất (chỉ 2 trường: loyaltyPoints, totalPaymentAmount)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthCubit>().fetchAndUpdateLoyaltyInfo();
    });
  }

  @override
  void dispose() {
    _pointsController.dispose();
    super.dispose();
  }

  void _applyPoints() {
    final points = int.tryParse(_pointsController.text) ?? 0;
    if (points > 0 && points <= widget.state.availablePoints) {
      context.read<PaymentCubit>().applyPoints(points);
    }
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

            final state = paymentState;

            // ✅ Debug: Log loyalty info from AuthCubit
            if (authState is AuthAuthenticated) {
              debugPrint('💰 [PaymentRightSection] AuthCubit loyalty info:');
              debugPrint('   Loyalty Points: ${authState.user.loyaltyPoints}');
              debugPrint(
                '   Total Payment: ${authState.user.totalPaymentAmount}',
              );
            }

            // ✅ Get responsive values - simplified
            final containerPadding = const EdgeInsets.all(16);

            return Container(
              padding: containerPadding,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ✅ Nút "Đặt hàng" xanh lá ở trên cùng
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: ElevatedButton(
                      onPressed: () => _validateAndCreateOrder(context, state),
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
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // // ✅ Danh sách sản phẩm
                  // ...widget.products
                  //     .map((item) => _buildProductItem(item))
                  //     .toList(),

                  // if (widget.products.isNotEmpty) const SizedBox(height: 16),
                  // if (widget.products.isNotEmpty)
                  //   Container(height: 1, color: const Color(0xFFE5E7EB)),
                  // if (widget.products.isNotEmpty) const SizedBox(height: 16),

                  // ✅ Số tiền trả cuối cùng
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Số tiền trả cuối cùng',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F2937),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      Text(
                        _formatVietnameseCurrency(_calculateFinalTotal(state)),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F2937),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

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
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          // ✅ Mở drawer từ bên phải bằng custom animation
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
                                    // ✅ Barrier (backdrop)
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      child: Container(
                                        color: Colors.transparent,
                                      ),
                                    ),
                                    // ✅ Drawer nằm sát bên phải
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
                                          width: 350,
                                          height: double.infinity,
                                          child: BlocProvider.value(
                                            value: context.read<PaymentCubit>(),
                                            child: PromoCodeDrawer(
                                              subtotal: state.pricing.subtotal,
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

                  // ✅ Điểm Green Connect section (interactive)
                  _buildLoyaltyPointsSection(context, state),
                  const SizedBox(height: 16),

                  // ✅ THỜI GIAN GIAO HÀNG (nếu có estimated date)
                  if (state.estimatedDeliveryDate != null) ...[
                    const Text(
                      'THỜI GIAN GIAO HÀNG',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6B7280),
                        letterSpacing: 0.5,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFDCFCE7)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_shipping_outlined,
                            size: 20,
                            color: Color(0xFF10B981),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Dự kiến giao hàng',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF6B7280),
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DeliveryDateCalculator.formatDeliveryDate(
                                    state.estimatedDeliveryDate!,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF10B981),
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ✅ CHI TIẾT ĐƠN HÀNG header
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
                  _buildPricingRow('Tổng cộng', state.pricing.subtotal),
                  const SizedBox(height: 6),
                  _buildPricingRow('Thuế (10%)', state.pricing.subtotal * 0.1),
                  const SizedBox(height: 6),
                  _buildPricingRow('Phí vận chuyển', state.pricing.shippingFee),
                  const SizedBox(height: 6),

                  // ✅ Áp dụng tiền tích lũy (chỉ hiển thị khi checkbox được tick)
                  if (widget.usePoints && state.appliedPointValue > 0) ...[
                    _buildPricingRow(
                      'Tiền tích lũy',
                      -state.appliedPointValue,
                      color: const Color(0xFF10B981),
                    ),
                    const SizedBox(height: 6),
                  ],

                  // ✅ Giảm giá theo rank (dựa vào tổng tiền của user trong auth cache)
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

                  // ✅ Giảm giá thành viên (tính theo tier)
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

                  // ✅ Hiển thị các voucher được áp dụng (VoucherWithUsageResponse)
                  // ✅ Hiển thị các voucher được áp dụng với nút X để xóa
                  if (state.appliedVouchers.isNotEmpty)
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Voucher ${voucher.voucherCode}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.w500,
                                        fontFamily: 'Montserrat',
                                      ),
                                    ),
                                    Text(
                                      '-${_formatVietnameseCurrency(discount)}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color.fromRGBO(16, 185, 129, 1),
                                        fontWeight: FontWeight.w600,
                                        fontFamily: 'Montserrat',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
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
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    size: 16,
                                    color: Colors.red.shade400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                        ],
                      );
                    }).toList(),
                  const SizedBox(height: 10),

                  // ✅ Divider
                  Container(height: 1, color: const Color(0xFFE5E7EB)),
                  const SizedBox(height: 10),

                  // ✅ Tổng cộng
                  _buildPricingRow(
                    'Tổng cộng',
                    _calculateFinalTotal(state),
                    isBold: true,
                    fontSize: 14,
                  ),
                  const SizedBox(height: 16),

                  // ✅ Phải thanh toán section
                  Container(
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
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Để đảm bảo chất lượng thực phẩm, vui lòng giữ thực phẩm nơi mát hoặc trong tủ lạnh nếu cần.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6B7280),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        RichText(
                          text: TextSpan(
                            children: [
                              const TextSpan(
                                text: 'Khi đặt đơn hàng này, bạn đồng ý với ',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                              TextSpan(
                                text: 'Điều khoản dịch vụ của GreenConnect!',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF0EA5E9),
                                  fontWeight: FontWeight.w600,
                                ),
                                recognizer: null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ✅ Product Item - Hiển thị từng sản phẩm
  Widget _buildProductItem(dynamic item) {
    String name = '';
    String imageUrl = '';
    int quantity = 1;
    double price = 0.0;

    debugPrint('🔍 [_buildProductItem] Parsing item type: ${item.runtimeType}');

    // ✅ Hỗ trợ CartItem từ CheckOut (class với properties)
    if (item.runtimeType.toString().contains('CartItem')) {
      try {
        // Access properties directly (CartItem class)
        name = (item as dynamic).name ?? 'Unknown Product';
        imageUrl = item.imageUrl ?? '';
        quantity = item.quantity ?? 1;
        price = item.finalPrice ?? 0.0;

        debugPrint('   ✅ CartItem parsed:');
        debugPrint('      name: $name');
        debugPrint('      imageUrl: $imageUrl');
        debugPrint('      quantity: $quantity');
        debugPrint('      price: $price');
      } catch (e) {
        debugPrint('⚠️ Error parsing CartItem: $e');
        debugPrint('   Item details: $item');
      }
    }
    // ✅ Hỗ trợ Map từ JSON (Buy Now, Repurchase)
    else if (item is Map) {
      name = item['name'] ?? 'Unknown Product';
      imageUrl = item['imageUrl'] ?? '';
      quantity = item['quantity'] ?? 1;
      price =
          (item['finalPrice'] ??
                  item['discountPrice'] ??
                  item['originalPrice'] ??
                  0.0)
              as double;

      debugPrint('   ✅ Map parsed:');
      debugPrint('      name: $name');
      debugPrint('      imageUrl: $imageUrl');
      debugPrint('      quantity: $quantity');
      debugPrint('      price: $price');
    } else {
      debugPrint('   ⚠️ Unknown item type, cannot parse');
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Ảnh sản phẩm
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 50,
                      height: 50,
                      color: Colors.grey[200],
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 24,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : Container(
                    width: 50,
                    height: 50,
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.image,
                      size: 24,
                      color: Colors.grey,
                    ),
                  ),
          ),
          const SizedBox(width: 12),

          // ✅ Thông tin sản phẩm
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                    fontFamily: 'Montserrat',
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Số lượng: $quantity',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                    fontFamily: 'Montserrat',
                  ),
                ),
              ],
            ),
          ),

          // ✅ Giá
          Text(
            _formatVietnameseCurrency(price * quantity),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF10B981),
              fontFamily: 'Montserrat',
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Loyalty Points Section - Compact with checkbox
  Widget _buildLoyaltyPointsSection(BuildContext context, PaymentLoaded state) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDCFCE7)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tiền tích lũy',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bạn có: ${_formatVietnameseCurrency(state.availablePoints.toDouble())}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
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
                widget.usePoints ? 'Đang dùng' : 'Dùng tiền',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: widget.usePoints
                      ? const Color(0xFF10B981)
                      : const Color(0xFF6B7280),
                  fontFamily: 'Montserrat',
                ),
              ),
              const SizedBox(width: 4),
              Checkbox(
                value: widget.usePoints,
                onChanged: (value) {
                  widget.onUsePointsChanged(value ?? false);
                  if (value == true) {
                    // ✅ availablePoints đã là tiền (VD: 500700 = 500.700đ), áp dụng trực tiếp
                    context.read<PaymentCubit>().applyPoints(
                      state.availablePoints,
                    );
                  } else {
                    // Bỏ áp dụng
                    context.read<PaymentCubit>().applyPoints(0);
                  }
                },
                activeColor: const Color(0xFF10B981),
                side: const BorderSide(color: Color(0xFFD1D5DB), width: 1.5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ Calculate rank-based discount (0.5% if >= 5M, 1.5% if >= 15M)
  // ✅ FIXED: Use totalPaymentAmount from user auth cache, not order subtotal
  double _calculateRankDiscount(BuildContext context, double subtotal) {
    // Get user's total payment amount from auth cache
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      debugPrint('⚠️ [_calculateRankDiscount] User not authenticated');
      return 0;
    }

    final totalPaymentAmount = authState.user.totalPaymentAmount;
    debugPrint(
      '💰 [_calculateRankDiscount] Total Payment Amount: $totalPaymentAmount',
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
  // ✅ FIXED: Use totalPaymentAmount from user auth cache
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

  // ✅ Old unused function - kept for reference only
  Widget _buildPointsSection(
    BuildContext context,
    PaymentLoaded state,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 10.0 : 12.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDCFCE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Header: Điểm Green Connect + Bạn có X điểm
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Điểm Green Connect',
                    style: TextStyle(
                      fontSize: isMobile ? 11.0 : 12.0,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  SizedBox(height: isMobile ? 2.0 : 4.0),
                  Text(
                    'Bạn có: ${state.availablePoints} điểm',
                    style: TextStyle(
                      fontSize: isMobile ? 10.0 : 11.0,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
              Checkbox(
                value: widget.usePoints,
                onChanged: (value) {
                  widget.onUsePointsChanged(value ?? false);
                  if (!(value ?? false)) {
                    _pointsController.clear();
                    context.read<PaymentCubit>().applyPoints(0);
                  }
                },
                activeColor: const Color(0xFF10B981),
                side: const BorderSide(color: Color(0xFFD1D5DB), width: 1.5),
              ),
            ],
          ),

          // ✅ 2 options (chỉ hiển thị khi tick checkbox)
          if (widget.usePoints) ...[
            SizedBox(height: isMobile ? 10.0 : 12.0),
            // ✅ Option 1: Áp dụng tất cả
            SizedBox(
              width: double.infinity,
              height: isMobile ? 32.0 : 36.0,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _pointsController.text = '${state.availablePoints}';
                  });
                  context.read<PaymentCubit>().applyPoints(
                    state.availablePoints,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Áp dụng tất cả ${state.availablePoints} điểm (${state.availablePoints * 50}đ)',
                  style: TextStyle(
                    fontSize: isMobile ? 10.0 : 11.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: isMobile ? 6.0 : 8.0),

            // ✅ Option 2: Nhập số điểm
            Text(
              'Hoặc nhập số điểm muốn đổi:',
              style: TextStyle(
                fontSize: isMobile ? 10.0 : 11.0,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B7280),
              ),
            ),
            SizedBox(height: isMobile ? 6.0 : 8.0),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _pointsController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final points = int.tryParse(value) ?? 0;
                      if (points > widget.state.availablePoints) {
                        _pointsController.text =
                            '${widget.state.availablePoints}';
                        _pointsController
                            .selection = TextSelection.fromPosition(
                          TextPosition(offset: _pointsController.text.length),
                        );
                      }
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'Max ${widget.state.availablePoints} điểm',
                      hintStyle: TextStyle(
                        fontSize: isMobile ? 10.0 : 11.0,
                        color: const Color(0xFF9CA3AF),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(
                          color: Color(0xFFD1D5DB),
                          width: 1,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(
                          color: Color(0xFFD1D5DB),
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(
                          color: Color(0xFF10B981),
                          width: 1.5,
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: isMobile ? 6.0 : 8.0,
                      ),
                    ),
                    style: TextStyle(fontSize: isMobile ? 11.0 : 12.0),
                  ),
                ),
                SizedBox(width: isMobile ? 6.0 : 8.0),
                SizedBox(
                  height: isMobile ? 32.0 : 36.0,
                  child: ElevatedButton(
                    onPressed: _applyPoints,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 8.0 : 12.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Áp dụng',
                      style: TextStyle(
                        fontSize: isMobile ? 10.0 : 11.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if ((int.tryParse(_pointsController.text) ?? 0) > 0)
              Padding(
                padding: EdgeInsets.only(top: isMobile ? 6.0 : 8.0),
                child: Text(
                  '= ${_formatVietnameseCurrency(((int.tryParse(_pointsController.text) ?? 0) * 50).toDouble())}',
                  style: TextStyle(
                    fontSize: isMobile ? 10.0 : 11.0,
                    color: const Color(0xFF10B981),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ] else ...[
            SizedBox(height: isMobile ? 2.0 : 4.0),
            Text(
              '${_formatVietnameseCurrency(50)}/điểm',
              style: TextStyle(
                fontSize: isMobile ? 10.0 : 11.0,
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPricingRow(
    String label,
    double amount, {
    bool isMobile = false,
    Color? color,
    bool isBold = false,
    double fontSize = 14,
  }) {
    final labelFontSize = isMobile ? fontSize - 2 : fontSize - 1;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: labelFontSize,
            color: Colors.grey.shade700,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            fontFamily: 'Montserrat',
          ),
        ),
        Text(
          amount == 0
              ? _formatVietnameseCurrency(0)
              : (amount > 0
                    ? _formatVietnameseCurrency(amount)
                    : '-${_formatVietnameseCurrency(amount.abs())}'),
          style: TextStyle(
            fontSize: fontSize,
            color: color ?? Colors.grey.shade700,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            fontFamily: 'Montserrat',
          ),
        ),
      ],
    );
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
    double subtotal = state.pricing.subtotal;
    double tax = subtotal * 0.1; // Thuế 10%
    double shippingFee = state.pricing.shippingFee;
    double membershipDiscount = 0;
    double rankDiscount = _calculateRankDiscount(context, subtotal);

    // Giảm giá thành viên
    if (state.membershipTier != null) {
      membershipDiscount =
          subtotal * (state.membershipTier!.discountPercent) / 100;
    }

    // ✅ Tính tổng discount từ các vouchers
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

    // Tính tổng: subtotal + tax + shipping - membershipDiscount - rankDiscount - appliedPoints - voucherDiscount
    return subtotal +
        tax +
        shippingFee -
        membershipDiscount -
        rankDiscount -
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

  // ✅ Format tiền Việt Nam (1.000.000đ)
  static String _formatVietnameseCurrency(double value) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return '${formatter.format(value.toInt())}đ';
  }
}
