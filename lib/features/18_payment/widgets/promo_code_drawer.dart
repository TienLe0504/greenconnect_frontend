// lib/features/18_payment/widgets/promo_code_drawer.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../cubit/payment_cubit.dart';
import '../cubit/payment_state.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';

enum PromoType { shop, platform, shipping }

class PromoCodeDrawer extends StatefulWidget {
  final double subtotal;
  final VoidCallback onClose;

  const PromoCodeDrawer({
    Key? key,
    required this.subtotal,
    required this.onClose,
  }) : super(key: key);

  @override
  State<PromoCodeDrawer> createState() => _PromoCodeDrawerState();
}

class _PromoCodeDrawerState extends State<PromoCodeDrawer> {
  late TextEditingController _promoController;
  late ScrollController _scrollController;
  int _currentPage = 0;
  final int _pageSize = 20;
  bool _isLoadingMore = false;

  // ✅ Cache để tích lũy vouchers từ nhiều pages (SWR Pattern)
  List<VoucherWithUsageResponse> _cachedVouchers = [];
  List<String> _cachedSelectedIds = [];

  @override
  void initState() {
    super.initState();
    _promoController = TextEditingController();
    _scrollController = ScrollController();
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
      final userId = authState.user.id;
      context.read<VouchersCubit>().loadVouchersWithUserUsage(
        userId: userId,
        page: _currentPage,
        size: _pageSize,
      );
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreVouchers();
    }
  }

  void _loadMoreVouchers() {
    if (_isLoadingMore) return;

    final voucherState = context.read<VouchersCubit>().state;
    if (voucherState is PaginatedVouchersWithUsageLoaded) {
      if (!voucherState.hasNextPage) return;

      setState(() {
        _isLoadingMore = true;
        _currentPage++;
      });

      final authState = context.read<AuthCubit>().state;
      if (authState is AuthAuthenticated) {
        context.read<VouchersCubit>().loadVouchersWithUserUsage(
          userId: authState.user.id,
          page: _currentPage,
          size: _pageSize,
        );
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
    return widget.subtotal >= voucher.minOrderValue && voucher.isAvailable;
  }

  void _toggleVoucher(String id, VoucherWithUsageResponse voucher) {
    if (!_isVoucherValid(voucher)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '❌ Đơn hàng không đủ điều kiện. Cần tối thiểu: ${formatVietnameseCurrency(voucher.minOrderValue.toInt())}',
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

  void _applySelectedPromos() {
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

  // Logic áp dụng mã nhập tay không đổi
  void _applyCustomPromo() {
    final code = _promoController.text.trim();
    debugPrint('🎫 [PromoCodeDrawer] _applyCustomPromo: code=$code');

    if (code.isEmpty) {
      debugPrint('❌ Code trống');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Vui lòng nhập mã giảm giá'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // TODO: Validate code from API
    debugPrint('❌ Code không hợp lệ: $code');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('❌ Mã giảm giá không hợp lệ'),
        backgroundColor: Colors.red,
      ),
    );
  }

  // ✅ Helper method to build skeleton loading card
  Widget _buildSkeletonCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: double.infinity, height: 16, color: Colors.white),
            const SizedBox(height: 8),
            Container(width: 150, height: 20, color: Colors.white),
            const SizedBox(height: 8),
            Container(width: 100, height: 12, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildVoucherIcon(String voucherType) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: voucherType == 'PERCENTAGE'
            ? const Color(0xFFDCFCE7)
            : const Color(0xFFDCEAFC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        voucherType == 'PERCENTAGE' ? Icons.percent : Icons.money,
        color: voucherType == 'PERCENTAGE'
            ? const Color(0xFF10B981)
            : const Color(0xFF0EA5E9),
        size: 24,
      ),
    );
  }

  String _getDiscountText(VoucherWithUsageResponse voucher) {
    if (voucher.voucherType == 'PERCENTAGE') {
      return 'Giảm ${voucher.discountValue.toStringAsFixed(0)}%';
    } else {
      return 'Giảm ${formatVietnameseCurrency(voucher.discountValue.toInt())}';
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yy HH:mm').format(date);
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
                      fontSize: 18,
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
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ✅ Section 1: Input mã + Nút Lấy
                    // Padding(
                    //   padding: const EdgeInsets.symmetric(horizontal: 16),
                    //   child: Column(
                    //     children: [
                    //       TextField(
                    //         controller: _promoController,
                    //         decoration: InputDecoration(
                    //           hintText: 'Nhập mã để áp dụng phiếu giảm giá',
                    //           border: OutlineInputBorder(
                    //             borderRadius: BorderRadius.circular(12),
                    //             borderSide: const BorderSide(
                    //               color: Color(0xFFDCDFE3),
                    //             ),
                    //           ),
                    //           enabledBorder: OutlineInputBorder(
                    //             borderRadius: BorderRadius.circular(12),
                    //             borderSide: const BorderSide(
                    //               color: Color(0xFFDCDFE3),
                    //             ),
                    //           ),
                    //           focusedBorder: OutlineInputBorder(
                    //             borderRadius: BorderRadius.circular(12),
                    //             borderSide: const BorderSide(
                    //               color: Color(0xFF0A34D8),
                    //               width: 1.5,
                    //             ),
                    //           ),
                    //         ),
                    //       ),
                    //       const SizedBox(height: 16),
                    //       SizedBox(
                    //         width: double.infinity,
                    //         height: 40,
                    //         child: ElevatedButton(
                    //           onPressed: _applyCustomPromo,
                    //           style: ElevatedButton.styleFrom(
                    //             backgroundColor: const Color.fromARGB(
                    //               255,
                    //               9,
                    //               37,
                    //               149,
                    //             ),
                    //             foregroundColor: Colors.white,
                    //             shape: RoundedRectangleBorder(
                    //               borderRadius: BorderRadius.circular(24),
                    //             ),
                    //             elevation: 0,
                    //           ),
                    //           child: const Text(
                    //             'Lấy',
                    //             style: TextStyle(
                    //               fontSize: 16,
                    //               fontWeight: FontWeight.bold,
                    //             ),
                    //           ),
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    // const SizedBox(height: 24),

                    // ✅ Section 2: Hoặc là + Chọn phiếu
                    // const Center(
                    //   child: Text(
                    //     'Hoặc là',
                    //     style: TextStyle(
                    //       fontSize: 14,
                    //       fontWeight: FontWeight.w900,
                    //       color: Colors.black54,
                    //     ),
                    //   ),
                    // ),
                    const SizedBox(height: 10),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'Chọn phiếu giảm giá bạn muốn áp dụng!',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ✅ Section 3: Danh sách voucher cards (real data with SWR)
                    BlocBuilder<VouchersCubit, VouchersState>(
                      builder: (context, voucherState) {
                        // ✅ SWR Pattern: Tích lũy data từ các pages (giống products_cubit)
                        if (voucherState is PaginatedVouchersWithUsageLoaded) {
                          // Reset _isLoadingMore flag khi nhận được data
                          if (_isLoadingMore) {
                            _isLoadingMore = false;
                          }

                          if (_currentPage == 0) {
                            // ✅ Page đầu tiên: THAY THẾ cache (refresh hoặc load lần đầu)
                            _cachedVouchers = voucherState.vouchers;
                            _cachedSelectedIds = voucherState.appliedVoucherIds
                                .toList();
                            print(
                              '🔄 [PromoDrawer Web] Reset cache: ${voucherState.vouchers.length} vouchers',
                            );
                          } else {
                            // ✅ Page tiếp theo: APPEND vào cache (loại bỏ duplicate)
                            final newVouchers = voucherState.vouchers
                                .where(
                                  (newVoucher) => !_cachedVouchers.any(
                                    (cached) => cached.id == newVoucher.id,
                                  ),
                                )
                                .toList();

                            _cachedVouchers = [
                              ..._cachedVouchers,
                              ...newVouchers,
                            ];

                            // ✅ Merge selected IDs (loại bỏ duplicate)
                            final newSelectedIds = voucherState
                                .appliedVoucherIds
                                .where((id) => !_cachedSelectedIds.contains(id))
                                .toList();

                            _cachedSelectedIds = [
                              ..._cachedSelectedIds,
                              ...newSelectedIds,
                            ];

                            print(
                              '➕ [PromoDrawer Web] Appended ${newVouchers.length} vouchers, total: ${_cachedVouchers.length}',
                            );
                          }
                        }

                        // Loading state with skeleton
                        if (voucherState is PaginatedVouchersWithUsageLoading &&
                            _currentPage == 0) {
                          return Column(
                            children: List.generate(
                              3,
                              (index) => _buildSkeletonCard(),
                            ),
                          );
                        }

                        // Error state
                        if (voucherState is PaginatedVouchersWithUsageError) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              'Lỗi tải voucher: ${voucherState.message}',
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        }

                        // Loaded state - use cached vouchers
                        if (_cachedVouchers.isNotEmpty) {
                          return Column(
                            children: [
                              ..._cachedVouchers.map((voucher) {
                                final isValid = _isVoucherValid(voucher);
                                // ✅ Check if voucher is selected from cached state
                                final isSelected = _cachedSelectedIds.contains(
                                  voucher.id,
                                );

                                return GestureDetector(
                                  onTap: () =>
                                      _toggleVoucher(voucher.id, voucher),
                                  child: Opacity(
                                    opacity: isValid ? 1.0 : 0.6,
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFFDCFCE7)
                                            : const Color(0xFFF6F7F9),
                                        borderRadius: BorderRadius.circular(8),
                                        border: isSelected
                                            ? Border.all(
                                                color: const Color(0xFF10B981),
                                                width: 2,
                                              )
                                            : null,
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              _buildVoucherIcon(
                                                voucher.voucherType,
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      voucher.description ??
                                                          'Phiếu giảm giá',
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Color(
                                                          0xFF1F2937,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      _getDiscountText(voucher),
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: Color(
                                                          0xFFEF4444,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      'Đơn tối thiểu: ${formatVietnameseCurrency(voucher.minOrderValue.toInt())}',
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        color: Color(
                                                          0xFF6B7280,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      'HSD: ${_formatDate(voucher.endDate)}',
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        color: Color(
                                                          0xFF6B7280,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              // ✅ Show checkmark for selected vouchers
                                              Container(
                                                width: 24,
                                                height: 24,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: isSelected
                                                      ? const Color(0xFF10B981)
                                                      : Colors.grey.shade300,
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? const Color(
                                                            0xFF10B981,
                                                          )
                                                        : Colors.grey.shade400,
                                                    width: 2,
                                                  ),
                                                ),
                                                child: isSelected
                                                    ? const Icon(
                                                        Icons.check,
                                                        color: Colors.white,
                                                        size: 16,
                                                      )
                                                    : null,
                                              ),
                                            ],
                                          ),
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 8.0,
                                            ),
                                            child: DashedLine(),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8.0,
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  'Đã dùng: ${voucher.userUsedCount}/${voucher.usageLimitPerUser}',
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Color(0xFF6B7280),
                                                  ),
                                                ),
                                                Text(
                                                  voucher.isFullyUsedByUser
                                                      ? 'Đã hết lượt'
                                                      : (isValid
                                                            ? 'Khả dụng'
                                                            : 'Chưa đủ điều kiện'),
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        voucher
                                                            .isFullyUsedByUser
                                                        ? Colors.red
                                                        : (isValid
                                                              ? const Color(
                                                                  0xFF10B981,
                                                                )
                                                              : Colors.orange),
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
                              }).toList(),
                              // Loading more indicator
                              if (voucherState
                                      is PaginatedVouchersWithUsageLoading &&
                                  _currentPage > 0)
                                const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFF10B981),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }

                        // Empty state
                        if (voucherState is PaginatedVouchersWithUsageLoaded &&
                            _cachedVouchers.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Text(
                              'Không có voucher khả dụng',
                              style: TextStyle(color: Colors.grey),
                            ),
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
            ),

            // ✅ Footer - Nút Áp dụng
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
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: _applySelectedPromos,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00AA44),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Áp dụng',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ Format tiền Việt Nam
String formatVietnameseCurrency(int amount) {
  final formatter = NumberFormat('#,##0', 'vi_VN');
  return '${formatter.format(amount)}đ';
}

// ✅ Widget vẽ đường kẻ đứt
class DashedLine extends StatelessWidget {
  const DashedLine({Key? key, this.height = 1, this.color = Colors.grey})
    : super(key: key);
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 5.0;
        final dashHeight = height;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
              child: DecoratedBox(decoration: BoxDecoration(color: color)),
            );
          }),
        );
      },
    );
  }
}
