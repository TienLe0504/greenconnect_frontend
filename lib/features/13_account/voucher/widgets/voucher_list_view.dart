// lib/features/13_account/voucher/widgets/voucher_list_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_state.dart';
import '../widgets/voucher_card.dart';
import '../widgets/voucher_card_skeleton.dart';

class VoucherListView extends StatefulWidget {
  final ScrollController scrollController;

  const VoucherListView({Key? key, required this.scrollController})
    : super(key: key);

  @override
  State<VoucherListView> createState() => _VoucherListViewState();
}

class _VoucherListViewState extends State<VoucherListView> {
  // Cache để tránh tính toán lại crossAxisCount mỗi lần
  int? _cachedCrossAxisCount;
  double? _cachedWidth;
  int _currentPage = 0;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    // ✅ Load vouchers from API (already loaded in FormDiscount BlocProvider)
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom && !_isLoadingMore) {
      _loadMoreVouchers();
    }
  }

  void _loadMoreVouchers() {
    final state = context.read<VouchersCubit>().state;
    if (state is PaginatedVouchersWithUsageLoaded && state.hasNextPage) {
      setState(() => _isLoadingMore = true);
      _currentPage++;

      // ✅ Get userId from ProfileCubit
      final profileState = context.read<ProfileCubit>().state;
      final userId = profileState is ProfileLoaded
          ? profileState.profile.id
          : '';

      context
          .read<VouchersCubit>()
          .loadVouchersWithUserUsage(
            userId: userId,
            page: _currentPage,
            size: 20,
          )
          .then((_) {
            if (mounted) setState(() => _isLoadingMore = false);
          });
    }
  }

  bool get _isBottom {
    if (!widget.scrollController.hasClients) return false;
    final maxScroll = widget.scrollController.position.maxScrollExtent;
    final currentScroll = widget.scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_buildHeader(), const SizedBox(height: 16), _buildContent()],
    );
  }

  Widget _buildHeader() {
    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mã giảm giá',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Montserrat',
                ),
              ),
              // ✅ Show voucher count from VouchersCubit
              BlocBuilder<VouchersCubit, VouchersState>(
                builder: (context, state) {
                  if (state is PaginatedVouchersWithUsageLoaded) {
                    return Text(
                      '${state.vouchers.length} voucher',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                        fontFamily: 'Montserrat',
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<VouchersCubit, VouchersState>(
      builder: (context, state) {
        // ✅ Loading state - show skeleton (FIX: dùng PaginatedVouchersWithUsageLoading)
        if (state is PaginatedVouchersWithUsageLoading) {
          return _buildSkeletonGrid();
        }

        // ✅ Loaded state - show vouchers
        if (state is PaginatedVouchersWithUsageLoaded) {
          final vouchers = state.vouchers;

          if (vouchers.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              _buildVoucherGrid(vouchers),
              // Show loading indicator when loading more
              if (_isLoadingMore)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFFF6B35),
                    ),
                  ),
                ),
              // End of list indicator
              if (vouchers.length >= 20 && !_isLoadingMore)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: Colors.grey.shade400,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Đã hiển thị tất cả voucher',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 14,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        }

        // ✅ Error state (FIX: thêm PaginatedVouchersWithUsageError)
        if (state is VouchersError ||
            state is PaginatedVouchersWithUsageError) {
          final message = state is VouchersError
              ? state.message
              : (state as PaginatedVouchersWithUsageError).message;
          return _buildErrorState(message);
        }

        return const SizedBox.shrink();
      },
    );
  }

  // Helper method để tính crossAxisCount với caching
  int _getCrossAxisCount(double width) {
    // Chỉ tính lại nếu width thay đổi đáng kể (>50px)
    if (_cachedWidth != null && (width - _cachedWidth!).abs() < 50) {
      return _cachedCrossAxisCount!;
    }

    _cachedWidth = width;
    if (width < 600) {
      _cachedCrossAxisCount = 1;
    } else if (width < 900) {
      _cachedCrossAxisCount = 2;
    } else {
      _cachedCrossAxisCount = 3;
    }
    return _cachedCrossAxisCount!;
  }

  Widget _buildVoucherGrid(List<VoucherWithUsageResponse> vouchers) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = _getCrossAxisCount(constraints.maxWidth);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          // Thêm key để Flutter biết khi nào cần rebuild
          key: ValueKey('grid_${crossAxisCount}_${vouchers.length}'),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 0,
            childAspectRatio: constraints.maxWidth / (crossAxisCount * 150),
          ),
          itemCount: vouchers.length,
          itemBuilder: (context, index) {
            // Wrap với RepaintBoundary để tránh repaint không cần thiết
            return RepaintBoundary(
              child: VoucherCard(
                key: ValueKey(vouchers[index].voucherCode),
                voucher: vouchers[index],
                onTap: () {
                  _showVoucherDetail(vouchers[index]);
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSkeletonGrid({int count = 6}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = _getCrossAxisCount(constraints.maxWidth);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          key: ValueKey('skeleton_${crossAxisCount}_$count'),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 0,
            childAspectRatio: constraints.maxWidth / (crossAxisCount * 150),
          ),
          itemCount: count,
          itemBuilder: (context, index) {
            // const để Flutter cache widget này
            return const RepaintBoundary(child: VoucherCardSkeleton());
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(
              Icons.card_giftcard_outlined,
              size: 80,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có voucher nào',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
                fontFamily: 'Montserrat',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getEmptyMessage(),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
                fontFamily: 'Montserrat',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getEmptyMessage() {
    return 'Bạn chưa có voucher nào';
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Có lỗi xảy ra',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
                fontFamily: 'Montserrat',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
                fontFamily: 'Montserrat',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                final profileState = context.read<ProfileCubit>().state;
                final userId = profileState is ProfileLoaded
                    ? profileState.profile.id
                    : '';
                context.read<VouchersCubit>().loadVouchersWithUserUsage(
                  userId: userId,
                  page: 0,
                  size: 20,
                );
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text(
                'Thử lại',
                style: TextStyle(fontFamily: 'Montserrat'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1976D2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVoucherDetail(VoucherWithUsageResponse voucher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.card_giftcard, color: Color(0xFF1976D2)),
            const SizedBox(width: 8),
            const Text(
              'Chi tiết Voucher',
              style: TextStyle(fontFamily: 'Montserrat'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Mã voucher', voucher.voucherCode),
              _buildDetailRow(
                'Giảm giá',
                '${voucher.discountValue.toStringAsFixed(0)}${voucher.voucherType == 'PERCENTAGE' ? '%' : '₫'}',
              ),
              _buildDetailRow(
                'Đơn tối thiểu',
                voucher.minOrderValue > 0
                    ? '₫${(voucher.minOrderValue / 1000).toStringAsFixed(0)}K'
                    : 'Không yêu cầu',
              ),
              if (voucher.maxDiscountAmount != null)
                _buildDetailRow(
                  'Giảm tối đa',
                  '₫${(voucher.maxDiscountAmount! / 1000).toStringAsFixed(0)}K',
                ),
              _buildDetailRow(
                'Còn lại',
                '${voucher.usageLimitPerUser - voucher.userUsedCount} lượt',
              ),
              const Divider(height: 24),
              Text(
                voucher.description ?? 'Không có mô tả',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Đóng',
              style: TextStyle(fontFamily: 'Montserrat'),
            ),
          ),
          if (voucher.isAvailable && !voucher.isFullyUsedByUser)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // TODO: Apply voucher
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1976D2),
              ),
              child: const Text(
                'Sử dụng ngay',
                style: TextStyle(fontFamily: 'Montserrat'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              fontFamily: 'Montserrat',
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1976D2),
              fontFamily: 'Montserrat',
            ),
          ),
        ],
      ),
    );
  }
}
