import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';
import 'package:green_connect/features/18_payment/cubit/payment_cubit.dart';
import 'package:green_connect/features/18_payment/cubit/payment_state.dart';
import 'package:green_connect/features/18_payment/widgets/promo_code_drawer.dart'
    show DashedLine, formatVietnameseCurrency;
import 'package:shimmer/shimmer.dart';

class PromoCodeDrawerMobile extends StatefulWidget {
  final double subtotal;
  final VoidCallback onClose;

  const PromoCodeDrawerMobile({
    Key? key,
    required this.subtotal,
    required this.onClose,
  }) : super(key: key);

  @override
  State<PromoCodeDrawerMobile> createState() => _PromoCodeDrawerMobileState();
}

class _PromoCodeDrawerMobileState extends State<PromoCodeDrawerMobile> {
  late TextEditingController _promoController;
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 0;
  final int _pageSize = 10;

  // ✅ Cache để giữ danh sách vouchers khi đang load more
  List<VoucherWithUsageResponse> _cachedVouchers = [];
  List<String> _cachedSelectedIds = [];

  @override
  void initState() {
    super.initState();
    _promoController = TextEditingController();
    _scrollController.addListener(_onScroll);
    _loadVouchers();
    _syncAppliedVouchersWithPaymentState();
  }

  // ✅ Sync applied vouchers from PaymentState to VouchersCubit when drawer opens
  void _syncAppliedVouchersWithPaymentState() {
    final paymentState = context.read<PaymentCubit>().state;
    if (paymentState is PaymentLoaded &&
        paymentState.appliedVouchers.isNotEmpty) {
      final voucherCubit = context.read<VouchersCubit>();

      // Pre-select vouchers that are already applied in payment
      for (final voucher in paymentState.appliedVouchers) {
        voucherCubit.toggleVoucherSelection(voucher.id, voucher.voucherType);
      }
    }
  }

  void _loadVouchers() {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      context.read<VouchersCubit>().loadVouchersWithUserUsage(
        userId: authState.user.id,
        page: _currentPage,
        size: _pageSize,
      );
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final state = context.read<VouchersCubit>().state;
      if (state is PaginatedVouchersWithUsageLoaded && state.hasNextPage) {
        setState(() {
          _currentPage++;
        });
        _loadVouchers();
      }
    }
  }

  @override
  void dispose() {
    _promoController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool _isVoucherValid(VoucherWithUsageResponse voucher) {
    return voucher.isAvailable && widget.subtotal >= voucher.minOrderValue;
  }

  void _selectVoucher(String id, VoucherWithUsageResponse voucher) {
    if (!_isVoucherValid(voucher)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '❌ Đơn hàng không đủ điều kiện: Cần tối thiểu ${formatVietnameseCurrency(voucher.minOrderValue.toInt())}',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ Use Cubit to manage selection with type conflict validation
    context.read<VouchersCubit>().toggleVoucherSelection(
      id,
      voucher.voucherType,
    );
  }

  void _applySelectedVoucher() {
    final voucherState = context.read<VouchersCubit>().state;
    if (voucherState is! PaginatedVouchersWithUsageLoaded) return;

    // ✅ Get all selected vouchers from Cubit state
    final selectedVoucherIds = voucherState.appliedVoucherIds;

    // ✅ Allow empty selection to clear all vouchers
    final appliedVouchers = <VoucherWithUsageResponse>[];

    // ✅ CRITICAL: Use _cachedVouchers instead of state.vouchers
    // because state.vouchers only contains the last page loaded,
    // but user may have selected vouchers from previous pages
    for (final voucherId in selectedVoucherIds) {
      final voucher = _cachedVouchers.firstWhere((v) => v.id == voucherId);
      appliedVouchers.add(voucher);
    }

    // ✅ Apply selected vouchers (replaces current appliedVouchers in PaymentCubit)
    // If appliedVouchers is empty, this will clear all vouchers
    context.read<PaymentCubit>().applyMultipleVouchers(appliedVouchers);

    // ✅ Clear selection in VouchersCubit (but PaymentState will keep appliedPromos)
    // Next time drawer opens, it will sync from PaymentState again
    context.read<VouchersCubit>().clearVoucherSelections();

    widget.onClose();
  }

  Widget _buildSkeletonLoader() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            height: 120,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ✅ Header
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF9F3EC),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(16)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Text(
                    'Áp dụng phiếu giảm giá',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: widget.onClose,
                      child: const Icon(
                        Icons.close,
                        size: 24,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ✅ Content
            Flexible(
              child: BlocBuilder<VouchersCubit, VouchersState>(
                builder: (context, state) {
                  // ✅ SWR Pattern: Tích lũy data từ các pages (giống products_cubit)
                  if (state is PaginatedVouchersWithUsageLoaded) {
                    if (_currentPage == 0) {
                      // ✅ Page đầu tiên: THAY THẾ cache (refresh hoặc load lần đầu)
                      _cachedVouchers = state.vouchers;
                      _cachedSelectedIds = state.appliedVoucherIds.toList();
                      print(
                        '🔄 [PromoDrawer] Reset cache: ${state.vouchers.length} vouchers',
                      );
                    } else {
                      // ✅ Page tiếp theo: APPEND vào cache (loại bỏ duplicate)
                      final newVouchers = state.vouchers
                          .where(
                            (newVoucher) => !_cachedVouchers.any(
                              (cached) => cached.id == newVoucher.id,
                            ),
                          )
                          .toList();

                      _cachedVouchers = [..._cachedVouchers, ...newVouchers];

                      // ✅ Merge selected IDs (loại bỏ duplicate)
                      final newSelectedIds = state.appliedVoucherIds
                          .where((id) => !_cachedSelectedIds.contains(id))
                          .toList();

                      _cachedSelectedIds = [
                        ..._cachedSelectedIds,
                        ...newSelectedIds,
                      ];

                      print(
                        '➕ [PromoDrawer] Appended ${newVouchers.length} vouchers, total: ${_cachedVouchers.length}',
                      );
                    }
                  }

                  return ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    children: [
                      // ✅ Input section
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(horizontal: 12),
                      //   child: Column(
                      //     children: [
                      //       TextField(
                      //         controller: _promoController,
                      //         decoration: InputDecoration(
                      //           hintText: 'Nhập mã giảm giá',
                      //           hintStyle: const TextStyle(fontSize: 12),
                      //           border: OutlineInputBorder(
                      //             borderRadius: BorderRadius.circular(8),
                      //             borderSide: const BorderSide(
                      //               color: Color(0xFFDCDFE3),
                      //             ),
                      //           ),
                      //           enabledBorder: OutlineInputBorder(
                      //             borderRadius: BorderRadius.circular(8),
                      //             borderSide: const BorderSide(
                      //               color: Color(0xFFDCDFE3),
                      //             ),
                      //           ),
                      //           focusedBorder: OutlineInputBorder(
                      //             borderRadius: BorderRadius.circular(8),
                      //             borderSide: const BorderSide(
                      //               color: Color(0xFF0A34D8),
                      //               width: 1.5,
                      //             ),
                      //           ),
                      //           contentPadding: const EdgeInsets.symmetric(
                      //             horizontal: 10,
                      //           ),
                      //         ),
                      //         style: const TextStyle(fontSize: 12),
                      //       ),
                      //       const SizedBox(height: 10),
                      //       SizedBox(
                      //         width: double.infinity,
                      //         height: 36,
                      //         child: ElevatedButton(
                      //           onPressed: () {
                      //             // TODO: Implement custom voucher code validation
                      //             ScaffoldMessenger.of(context).showSnackBar(
                      //               const SnackBar(
                      //                 content: Text(
                      //                   'Chức năng đang phát triển',
                      //                 ),
                      //                 backgroundColor: Colors.orange,
                      //               ),
                      //             );
                      //           },
                      //           style: ElevatedButton.styleFrom(
                      //             backgroundColor: const Color.fromARGB(
                      //               255,
                      //               9,
                      //               37,
                      //               149,
                      //             ),
                      //             foregroundColor: Colors.white,
                      //             shape: RoundedRectangleBorder(
                      //               borderRadius: BorderRadius.circular(20),
                      //             ),
                      //             elevation: 0,
                      //           ),
                      //           child: const Text(
                      //             'Lấy',
                      //             style: TextStyle(
                      //               fontSize: 13,
                      //               fontWeight: FontWeight.bold,
                      //             ),
                      //           ),
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      // const SizedBox(height: 16),

                      // ✅ Or divider
                      // const Text(
                      //   'Hoặc là',
                      //   style: TextStyle(
                      //     fontSize: 12,
                      //     fontWeight: FontWeight.w700,
                      //     color: Colors.black54,
                      //   ),
                      // ),
                      const SizedBox(height: 12),
                      const Text(
                        'Chọn phiếu giảm giá bạn muốn áp dụng!',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ✅ Voucher list with states
                      // Hiển thị skeleton loader chỉ khi lần đầu load (_currentPage == 0)
                      if (state is PaginatedVouchersWithUsageLoading &&
                          _currentPage == 0)
                        _buildSkeletonLoader()
                      // Hiển thị danh sách vouchers (dùng cache để giữ lại khi load more)
                      else if (_cachedVouchers.isNotEmpty)
                        ..._buildVoucherList(
                          _cachedVouchers,
                          _cachedSelectedIds,
                          state is PaginatedVouchersWithUsageLoaded &&
                              state.hasNextPage,
                        )
                      else if (state is PaginatedVouchersWithUsageError)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Lỗi: ${state.message}',
                            style: const TextStyle(color: Colors.red),
                          ),
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Không có voucher nào'),
                        ),

                      // ✅ Loading more indicator (hiển thị khi đang load thêm)
                      if (state is PaginatedVouchersWithUsageLoading &&
                          _currentPage > 0)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),

            // ✅ Footer - Apply button
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 5,
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 10.0,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 36,
                child: ElevatedButton(
                  onPressed: _applySelectedVoucher,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Áp dụng',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildVoucherList(
    List<VoucherWithUsageResponse> vouchers,
    List<String> appliedVoucherIds,
    bool hasNextPage,
  ) {
    return vouchers.map((voucher) {
      final isValid = _isVoucherValid(voucher);
      final isSelected = appliedVoucherIds.contains(voucher.id);

      // Calculate display discount
      String displayDiscount;
      if (voucher.voucherType == 'PERCENTAGE') {
        displayDiscount = '${voucher.discountValue.toStringAsFixed(0)}%';
        if (voucher.maxDiscountAmount != null) {
          displayDiscount +=
              ' (max ${formatVietnameseCurrency(voucher.maxDiscountAmount!.toInt())})';
        }
      } else {
        displayDiscount = formatVietnameseCurrency(
          voucher.discountValue.toInt(),
        );
      }

      return GestureDetector(
        onTap: () => _selectVoucher(voucher.id, voucher),
        child: Opacity(
          opacity: isValid ? 1.0 : 0.6,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFE0F2FE)
                  : const Color(0xFFF6F7F9),
              borderRadius: BorderRadius.circular(8),
              border: isSelected
                  ? Border.all(color: const Color(0xFF0A34D8), width: 2)
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ Top row: Radio + Title + Discount
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: isSelected,
                      onChanged: isValid
                          ? (value) => _selectVoucher(voucher.id, voucher)
                          : null,
                      activeColor: const Color(0xFF0A34D8),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            voucher.description ?? voucher.voucherCode,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tối thiểu: ${formatVietnameseCurrency(voucher.minOrderValue.toInt())}',
                            style: const TextStyle(
                              fontSize: 9,
                              color: Colors.red,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (!voucher.isAvailable ||
                              voucher.isFullyUsedByUser) ...[
                            const SizedBox(height: 2),
                            Text(
                              voucher.isFullyUsedByUser
                                  ? 'Đã hết lượt sử dụng'
                                  : 'Không khả dụng',
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.orange,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      displayDiscount,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: DashedLine(),
                ),
                const SizedBox(height: 8),

                // ✅ Bottom info
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hết hạn: ${voucher.endDate.day}/${voucher.endDate.month}/${voucher.endDate.year}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Mã: ${voucher.voucherCode}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Đã dùng: ${voucher.userUsedCount}/${voucher.usageLimitPerUser}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }
}
