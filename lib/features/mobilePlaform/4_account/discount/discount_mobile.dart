import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/voucher_respository_impl.dart';
import 'package:green_connect/features/13_account/voucher/widgets/voucher_card_skeleton.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_state.dart';
import 'voucher_card_mobile.dart';

class DiscountMobile extends StatelessWidget {
  const DiscountMobile({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VouchersCubit(repository: VoucherRepositoryImpl()),
      child: const _DiscountMobileView(),
    );
  }
}

class _DiscountMobileView extends StatefulWidget {
  const _DiscountMobileView({Key? key}) : super(key: key);

  @override
  State<_DiscountMobileView> createState() => _DiscountMobileViewState();
}

class _DiscountMobileViewState extends State<_DiscountMobileView> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 0;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // ✅ Trigger load khi widget build xong
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileState = context.read<ProfileCubit>().state;
      // Nếu Profile đã load sẵn, load Vouchers ngay
      if (profileState is ProfileLoaded) {
        context.read<VouchersCubit>().loadVouchersWithUserUsage(
          userId: profileState.profile.id,
          page: 0,
          size: 20,
        );
      }
      // Nếu chưa, BlocListener sẽ xử lý khi Profile load xong
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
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

      // Get userId from ProfileCubit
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
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: BlocListener<ProfileCubit, ProfileState>(
        listener: (context, profileState) {
          // ✅ Khi Profile load xong, mới load Vouchers
          if (profileState is ProfileLoaded) {
            final voucherState = context.read<VouchersCubit>().state;
            // Chỉ load nếu chưa có data
            if (voucherState is VouchersInitial) {
              context.read<VouchersCubit>().loadVouchersWithUserUsage(
                userId: profileState.profile.id,
                page: 0,
                size: 20,
              );
            }
          }
        },
        child: RefreshIndicator(
          onRefresh: () async {
            // ✅ Reset page và reload vouchers từ đầu
            _currentPage = 0;
            final profileState = context.read<ProfileCubit>().state;
            if (profileState is ProfileLoaded) {
              await context.read<VouchersCubit>().loadVouchersWithUserUsage(
                userId: profileState.profile.id,
                page: 0,
                size: 20,
              );
            }
          },
          color: const Color(0xFF1951D2),
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // Content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _buildContent(),
                ),
                const SizedBox(height: 26),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF1951D2)),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Phiếu giảm giá',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1951D2),
          fontFamily: 'Montserrat',
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildContent() {
    return BlocBuilder<VouchersCubit, VouchersState>(
      builder: (context, state) {
        // ✅ Initial state - show skeleton on first load (tránh màn hình trắng)
        if (state is VouchersInitial) {
          return _buildSkeletonList();
        }

        // ✅ Loading state - show skeleton (FIX: dùng PaginatedVouchersWithUsageLoading)
        if (state is PaginatedVouchersWithUsageLoading) {
          return _buildSkeletonList();
        }

        // Loaded state - show vouchers
        if (state is PaginatedVouchersWithUsageLoaded) {
          final vouchers = state.vouchers;

          if (vouchers.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildVoucherList(vouchers),
              ),
              // Show skeleton when loading more
              if (_isLoadingMore)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _buildSkeletonList(count: 3),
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

  Widget _buildVoucherList(List<VoucherWithUsageResponse> vouchers) {
    return Column(
      children: vouchers
          .map(
            (voucher) => VoucherCardMobile(
              voucher: voucher,
              onTap: () {
                _showVoucherDetail(voucher);
              },
            ),
          )
          .toList(),
    );
  }

  Widget _buildSkeletonList({int count = 5}) {
    return Column(
      children: List.generate(
        count,
        (index) => const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: VoucherCardSkeleton(),
        ),
      ),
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
              'Chưa có phiếu giảm giá nào',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
                fontFamily: 'Montserrat',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bạn chưa có voucher nào',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade500,
                fontFamily: 'Montserrat',
              ),
            ),
          ],
        ),
      ),
    );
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
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
                fontFamily: 'Montserrat',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade500,
                fontFamily: 'Montserrat',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                final profileState = context.read<ProfileCubit>().state;
                if (profileState is ProfileLoaded) {
                  context.read<VouchersCubit>().loadVouchersWithUserUsage(
                    userId: profileState.profile.id,
                    page: 0,
                    size: 20,
                  );
                }
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text(
                'Thử lại',
                style: TextStyle(fontFamily: 'Montserrat'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1951D2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 10,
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
            const Icon(Icons.card_giftcard, color: Color(0xFF1951D2)),
            const SizedBox(width: 8),
            const Text(
              'Chi tiết Phiếu',
              style: TextStyle(fontFamily: 'Montserrat'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Mã', voucher.voucherCode),
              _buildDetailRow('Mô tả', voucher.description ?? 'N/A'),
              _buildDetailRow(
                'Giảm giá',
                voucher.voucherType == 'PERCENTAGE'
                    ? '${voucher.discountValue.toStringAsFixed(0)}%'
                    : '₫${(voucher.discountValue / 1000).toStringAsFixed(0)}K',
              ),
              _buildDetailRow(
                'Trạng thái',
                voucher.isAvailable && !voucher.isFullyUsedByUser
                    ? 'Khả dụng'
                    : voucher.isFullyUsedByUser
                    ? 'Đã dùng hết'
                    : 'Hết hạn',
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
                backgroundColor: const Color(0xFF1951D2),
              ),
              child: const Text(
                'Sử dụng',
                style: TextStyle(fontFamily: 'Montserrat', color: Colors.white),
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
              fontSize: 12,
              color: Colors.grey.shade600,
              fontFamily: 'Montserrat',
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1951D2),
              fontFamily: 'Montserrat',
            ),
          ),
        ],
      ),
    );
  }
}
