// lib/manage/vouchers/screens/vouchers_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:intl/intl.dart';

class VouchersListScreen extends StatefulWidget {
  final String initialTab; // 'all', 'active', 'inactive'
  final int initialPage; // 1-indexed

  const VouchersListScreen({
    Key? key,
    this.initialTab = 'all',
    this.initialPage = 1,
  }) : super(key: key);

  @override
  State<VouchersListScreen> createState() => _VouchersListScreenState();
}

class _VouchersListScreenState extends State<VouchersListScreen> {
  final TextEditingController searchController = TextEditingController();
  int currentPage = 1;

  // ✅ Số items mỗi page
  static const int itemsPerPage = 20;

  // Trạng thái cho bộ lọc
  String filterStatus = 'all'; // 'all', 'active', 'inactive'

  // 🔍 Search mode tracking
  bool isSearchMode = false;
  String lastSearchKeyword = '';

  @override
  void initState() {
    super.initState();

    // ✅ Khởi tạo state từ URL parameters
    currentPage = widget.initialPage;
    filterStatus = widget.initialTab;

    // ✅ QUAN TRỌNG: Đồng bộ trạng thái search từ Cubit về UI
    // Khi quay lại từ Edit/Add screen, Cubit vẫn giữ trạng thái search
    final cubit = context.read<VouchersCubit>();
    if (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty) {
      isSearchMode = true;
      lastSearchKeyword = cubit.lastSearchKeyword;
      searchController.text = cubit.lastSearchKeyword;
      // Restore page từ Cubit nếu có
      currentPage = cubit.currentPage + 1; // API page 0-indexed -> UI 1-indexed
      print(
        '[VoucherList] initState - RESTORED search mode: keyword="$lastSearchKeyword", page=$currentPage',
      );
    } else {
      print('[VoucherList] initState - tab=$filterStatus, page=$currentPage');
    }

    // ✅ Load data (SWR sẽ tự động: cache first → API background)
    _loadVouchersFromCubit();
  }

  /// Detect khi GoRouter navigate back với params mới
  @override
  void didUpdateWidget(VouchersListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final tabChanged = oldWidget.initialTab != widget.initialTab;
    final pageChanged = oldWidget.initialPage != widget.initialPage;

    if (tabChanged || pageChanged) {
      print(
        '[VoucherList] didUpdateWidget - tab changed: $tabChanged, page changed: $pageChanged',
      );
      filterStatus = widget.initialTab;
      currentPage = widget.initialPage;
      _loadVouchersFromCubit();
    }
  }

  /// Load vouchers từ Cubit - SWR pattern
  /// Ưu tiên kiểm tra trạng thái search từ cả UI và Cubit
  void _loadVouchersFromCubit() {
    final cubit = context.read<VouchersCubit>();
    final apiPage = currentPage - 1;

    // ✅ Kiểm tra search mode từ cả UI state VÀ Cubit state
    // Điều này đảm bảo khi quay lại từ Edit, trạng thái search được giữ
    final shouldSearch =
        (isSearchMode && lastSearchKeyword.isNotEmpty) ||
        (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty);

    // Ưu tiên keyword từ UI, fallback sang Cubit
    final searchKeyword = lastSearchKeyword.isNotEmpty
        ? lastSearchKeyword
        : cubit.lastSearchKeyword;

    if (shouldSearch && searchKeyword.isNotEmpty) {
      print(
        '[VoucherList] _loadVouchersFromCubit - SEARCH mode: keyword="$searchKeyword"',
      );
      cubit.searchVouchers(
        keyword: searchKeyword,
        filter: filterStatus,
        page: apiPage,
        size: itemsPerPage,
      );
    } else {
      print(
        '[VoucherList] _loadVouchersFromCubit - FILTER mode: filter=$filterStatus',
      );
      cubit.loadVouchersWithSWR(
        filter: filterStatus,
        page: apiPage,
        size: itemsPerPage,
      );
    }
  }

  /// Xử lý search
  void _handleSearch() {
    final keyword = searchController.text.trim();

    if (keyword.isEmpty) {
      if (isSearchMode) {
        setState(() {
          isSearchMode = false;
          lastSearchKeyword = '';
          currentPage = 1;
        });
        context.read<VouchersCubit>().exitSearchMode();
        _loadVouchersFromCubit();
      }
      return;
    }

    if (keyword != lastSearchKeyword) {
      setState(() {
        currentPage = 1;
      });
    }

    setState(() {
      isSearchMode = true;
      lastSearchKeyword = keyword;
    });

    context.read<VouchersCubit>().enterSearchMode(keyword);
    print('[VoucherList] 🔍 Search triggered: keyword="$keyword"');
    _loadVouchersFromCubit();
  }

  /// Xử lý khi text search thay đổi
  void _handleSearchTextChanged(String value) {
    if (value.isEmpty && isSearchMode) {
      setState(() {
        isSearchMode = false;
        lastSearchKeyword = '';
        currentPage = 1;
      });
      context.read<VouchersCubit>().exitSearchMode();
      _loadVouchersFromCubit();
    }
  }

  /// Toggle voucher status
  void _toggleVoucherStatus(VoucherModel voucher, bool newStatus) {
    context.read<VouchersCubit>().toggleVoucherStatus(voucher.id, newStatus);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VouchersCubit, VouchersState>(
      listener: (context, state) {
        // ✅ Lắng nghe VoucherOperationSuccess để trigger SWR reload
        if (state is VoucherOperationSuccess) {
          print(
            '[VoucherList] ✅ Received VoucherOperationSuccess → Force reload SWR',
          );
          _loadVouchersFromCubit();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Thao tác thành công'),
              backgroundColor: AdminColors.success,
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }

        // ✅ Hiển thị lỗi
        if (state is VoucherOperationError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AdminColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      child: BlocBuilder<VouchersCubit, VouchersState>(
        builder: (context, state) {
          final isUILocked =
              state is PaginatedVouchersLoaded && state.lockedVoucherId != null;

          return AdminLayout(
            pageTitle: 'Quản lý Voucher',
            currentRoute: '/manage/vouchers',
            child: _buildContentOrLoading(state, isUILocked),
          );
        },
      ),
    );
  }

  Widget _buildContentOrLoading(VouchersState state, bool isUILocked) {
    // ✅ Nếu có data (cache hoặc loaded) → hiển thị full page
    if (state is PaginatedVouchersLoaded) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isUILocked, state),
            const SizedBox(height: 24),
            _buildSearchAndFilters(isUILocked),
            const SizedBox(height: 20),
            _buildVouchersTable(state.vouchers, isUILocked, state),
            const SizedBox(height: 20),
            _buildPagination(state),
          ],
        ),
      );
    }

    // ✅ Loading state → Hiển thị header/search + skeleton CHỈ cho table
    if (state is PaginatedVouchersLoading) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isUILocked, null),
            const SizedBox(height: 24),
            _buildSearchAndFilters(isUILocked),
            const SizedBox(height: 20),
            _buildSkeletonLoading(),
          ],
        ),
      );
    }

    // ✅ Error state
    if (state is PaginatedVouchersError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AdminColors.error),
            const SizedBox(height: 16),
            Text('Lỗi: ${state.message}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadVouchersFromCubit,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildHeader(
    BuildContext context,
    bool isUILocked,
    PaginatedVouchersLoaded? state,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Danh sách Voucher',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            if (state != null)
              Text(
                'Tổng: ${state.totalElements} voucher',
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  color: AdminColors.textSecondary,
                ),
              ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: isUILocked
              ? null
              : () {
                  context.read<VouchersCubit>().savePageState(
                    page: currentPage - 1,
                    filter: filterStatus,
                  );
                  context.go('/manage/vouchers/add/$filterStatus/$currentPage');
                },
          icon: const Icon(Icons.add),
          label: Text(
            'Thêm voucher',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters(bool isUILocked) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search bar
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  enabled: !isUILocked,
                  onChanged: _handleSearchTextChanged,
                  onSubmitted: (_) => _handleSearch(),
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm theo Mã voucher...',
                    hintStyle: GoogleFonts.montserrat(
                      color: AdminColors.textHint,
                      fontSize: 12,
                    ),
                    // prefixIcon: const Icon(
                    //   Icons.search,
                    //   color: AdminColors.textSecondary,
                    // ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AdminColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AdminColors.border),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AdminColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AdminColors.primary,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  style: GoogleFonts.montserrat(fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: isUILocked ? null : _handleSearch,
                icon: const Icon(Icons.search, size: 18),
                label: Text(
                  'Tìm',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Filter chips - Tất cả, Hoạt động, Đã ẩn
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterButton('Tất cả', 'all', isUILocked),
                      const SizedBox(width: 8),
                      _buildFilterButton('Hoạt động', 'active', isUILocked),
                      const SizedBox(width: 8),
                      _buildFilterButton('Đã ẩn', 'inactive', isUILocked),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, String value, bool isUILocked) {
    final isActive = filterStatus == value;
    return FilterChip(
      label: Text(
        label,
        style: GoogleFonts.montserrat(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.white : AdminColors.textSecondary,
        ),
      ),
      backgroundColor: isActive ? AdminColors.primary : Colors.transparent,
      side: BorderSide(
        color: isActive ? AdminColors.primary : AdminColors.border,
      ),
      onSelected: isUILocked
          ? null
          : (selected) {
              setState(() {
                filterStatus = value;
                currentPage = 1;
                isSearchMode = false;
                lastSearchKeyword = '';
                searchController.clear();
              });
              context.read<VouchersCubit>().exitSearchMode();
              context.go('/manage/vouchers/$value/1');
            },
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildVouchersTable(
    List<VoucherModel> vouchers,
    bool isUILocked,
    PaginatedVouchersLoaded state,
  ) {
    final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AdminColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: AdminColors.border)),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: _buildHeaderCell('Mã voucher')),
                Expanded(flex: 2, child: _buildHeaderCell('Loại')),
                Expanded(flex: 2, child: _buildHeaderCell('Giá trị giảm')),
                Expanded(flex: 2, child: _buildHeaderCell('Đơn tối thiểu')),
                Expanded(flex: 2, child: _buildHeaderCell('Sử dụng')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày bắt đầu')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày kết thúc')),
                Expanded(flex: 1, child: _buildHeaderCell('Trạng thái')),
                const SizedBox(width: 80), // Cho 2 nút Hành động
              ],
            ),
          ),

          // Table Rows
          ...state.vouchers.map((voucher) {
            final isLocked = state.lockedVoucherId == voucher.id;
            final usagePercentage = voucher.maxUsageCount > 0
                ? voucher.usedCount / voucher.maxUsageCount
                : 0.0;

            return Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AdminColors.border)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Mã voucher
                  Expanded(
                    flex: 2,
                    child: Text(
                      voucher.voucherCode,
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.primary,
                      ),
                    ),
                  ),
                  // Loại
                  Expanded(
                    flex: 2,
                    child: _buildTypeBadge(voucher.voucherType),
                  ),
                  // Giá trị giảm
                  Expanded(
                    flex: 2,
                    child: Text(
                      _formatDiscount(voucher, formatCurrency),
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Đơn tối thiểu
                  Expanded(
                    flex: 2,
                    child: Text(
                      formatCurrency.format(voucher.minOrderValue),
                      style: GoogleFonts.montserrat(fontSize: 12),
                    ),
                  ),
                  // Sử dụng
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${voucher.usedCount} / ${voucher.maxUsageCount}',
                          style: GoogleFonts.montserrat(fontSize: 11),
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: usagePercentage,
                          backgroundColor: AdminColors.border,
                          color: usagePercentage > 0.8
                              ? AdminColors.error
                              : AdminColors.success,
                        ),
                      ],
                    ),
                  ),
                  // Ngày bắt đầu
                  Expanded(
                    flex: 2,
                    child: Text(
                      DateFormat('dd/MM/yyyy').format(voucher.startDate),
                      style: GoogleFonts.montserrat(fontSize: 12),
                    ),
                  ),
                  // Ngày kết thúc
                  Expanded(
                    flex: 2,
                    child: Text(
                      DateFormat('dd/MM/yyyy').format(voucher.endDate),
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: voucher.endDate.isBefore(DateTime.now())
                            ? AdminColors.error
                            : AdminColors.textPrimary,
                      ),
                    ),
                  ),
                  // Trạng thái (Toggle)
                  Expanded(
                    flex: 1,
                    child: Transform.scale(
                      scale: 0.7, // Thu nhỏ Switch
                      child: Switch(
                        value: voucher.isActive,
                        onChanged: isUILocked || isLocked
                            ? null
                            : (newValue) {
                                _toggleVoucherStatus(voucher, newValue);
                              },
                        activeColor: AdminColors.success,
                      ),
                    ),
                  ),
                  // Hành động
                  SizedBox(
                    width: 80,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.edit,
                            size: 16,
                            color: isUILocked
                                ? AdminColors.textHint
                                : AdminColors.textSecondary,
                          ),
                          tooltip: 'Sửa voucher',
                          onPressed: isUILocked
                              ? null
                              : () {
                                  context.read<VouchersCubit>().savePageState(
                                    page: currentPage - 1,
                                    filter: filterStatus,
                                  );
                                  context.go(
                                    '/manage/vouchers/${voucher.id}/edit/$filterStatus/$currentPage',
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  // Badge cho Loại voucher
  Widget _buildTypeBadge(String type) {
    Color color;
    String text;
    switch (type) {
      case 'FIXED_AMOUNT':
        color = AdminColors.info;
        text = 'Giảm thẳng';
        break;
      case 'PERCENTAGE':
        color = AdminColors.success;
        text = 'Giảm %';
        break;
      default:
        color = AdminColors.textHint;
        text = type;
    }
    return _buildStatusTag(text, color);
  }

  // Format hiển thị giá trị giảm
  String _formatDiscount(VoucherModel voucher, NumberFormat formatCurrency) {
    if (voucher.voucherType == 'FIXED_AMOUNT') {
      return formatCurrency.format(voucher.discountValue);
    } else {
      String text = '${voucher.discountValue.toStringAsFixed(0)}%';
      if (voucher.maxDiscountAmount != null) {
        text += ' (Tối đa ${formatCurrency.format(voucher.maxDiscountAmount)})';
      }
      return text;
    }
  }

  // Widget Tag cơ bản
  Widget _buildStatusTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: GoogleFonts.montserrat(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Text(
      text,
      style: GoogleFonts.montserrat(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AdminColors.textSecondary,
      ),
    );
  }

  // *** WIDGET PHÂN TRANG (Giống file ProductsListScreen) ***
  Widget _buildPagination(PaginatedVouchersLoaded state) {
    final totalPages = state.totalPages;
    final hasPrevious = state.hasPreviousPage;
    final hasNext = state.hasNextPage;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Trang $currentPage / $totalPages',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: hasPrevious
                    ? () {
                        context.go(
                          '/manage/vouchers/$filterStatus/${currentPage - 1}',
                        );
                      }
                    : null,
                icon: const Icon(Icons.chevron_left, size: 20),
              ),
              ...List.generate(totalPages <= 5 ? totalPages : 5, (index) {
                final pageNum = index + 1;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () {
                      context.go('/manage/vouchers/$filterStatus/$pageNum');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: currentPage == pageNum
                            ? AdminColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: currentPage == pageNum
                              ? AdminColors.primary
                              : AdminColors.border,
                        ),
                      ),
                      child: Text(
                        '$pageNum',
                        style: GoogleFonts.montserrat(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: currentPage == pageNum
                              ? Colors.white
                              : AdminColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              IconButton(
                onPressed: hasNext
                    ? () {
                        context.go(
                          '/manage/vouchers/$filterStatus/${currentPage + 1}',
                        );
                      }
                    : null,
                icon: const Icon(Icons.chevron_right, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoading() {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        children: [
          // Table Header (same as real header)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AdminColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: AdminColors.border)),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: _buildHeaderCell('Mã voucher')),
                Expanded(flex: 2, child: _buildHeaderCell('Loại')),
                Expanded(flex: 2, child: _buildHeaderCell('Giá trị giảm')),
                Expanded(flex: 2, child: _buildHeaderCell('Đơn tối thiểu')),
                Expanded(flex: 2, child: _buildHeaderCell('Sử dụng')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày bắt đầu')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày kết thúc')),
                Expanded(flex: 1, child: _buildHeaderCell('Trạng thái')),
                const SizedBox(width: 80),
              ],
            ),
          ),

          // Skeleton rows (5 rows)
          ...List.generate(5, (index) {
            return Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AdminColors.border)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 100, height: 16, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 80, height: 20, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 90, height: 16, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 90, height: 16, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSkeletonBox(width: 60, height: 12, radius: 4),
                        const SizedBox(height: 4),
                        _buildSkeletonBox(
                          width: double.infinity,
                          height: 4,
                          radius: 2,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 80, height: 16, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 80, height: 16, radius: 4),
                  ),
                  Expanded(
                    flex: 1,
                    child: _buildSkeletonBox(width: 40, height: 20, radius: 10),
                  ),
                  SizedBox(
                    width: 80,
                    child: _buildSkeletonBox(width: 32, height: 32, radius: 4),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSkeletonBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
