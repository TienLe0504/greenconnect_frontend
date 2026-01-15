// lib/manage/promotions/screens/promotions_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_response.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:intl/intl.dart';

class PromotionsListScreen extends StatefulWidget {
  final String initialTab; // 'all', 'active', 'inactive', 'valid', 'expired'
  final int initialPage; // 1-indexed

  const PromotionsListScreen({
    Key? key,
    this.initialTab = 'all',
    this.initialPage = 1,
  }) : super(key: key);

  @override
  State<PromotionsListScreen> createState() => _PromotionsListScreenState();
}

class _PromotionsListScreenState extends State<PromotionsListScreen> {
  final TextEditingController searchController = TextEditingController();
  int currentPage = 1;

  // ✅ Số items mỗi page
  static const int itemsPerPage = 20;

  // Trạng thái cho bộ lọc
  String filterStatus =
      'all'; // 'all', 'active', 'inactive', 'valid', 'expired'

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
    final cubit = context.read<CampaignsCubit>();
    if (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty) {
      isSearchMode = true;
      lastSearchKeyword = cubit.lastSearchKeyword;
      searchController.text = cubit.lastSearchKeyword;
      // Restore page từ Cubit nếu có
      currentPage = cubit.currentPage + 1; // API page 0-indexed -> UI 1-indexed
      print(
        '[ListPromotion] initState - RESTORED search mode: keyword="$lastSearchKeyword", page=$currentPage',
      );
    } else {
      print('[ListPromotion] initState - tab=$filterStatus, page=$currentPage');
    }

    // ✅ Load data (SWR sẽ tự động: cache first → API background)
    _loadCampaignsFromCubit();
  }

  /// Detect khi GoRouter navigate back với params mới
  @override
  void didUpdateWidget(PromotionsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final tabChanged = oldWidget.initialTab != widget.initialTab;
    final pageChanged = oldWidget.initialPage != widget.initialPage;

    if (tabChanged || pageChanged) {
      print(
        '[ListPromotion] didUpdateWidget - oldTab=${oldWidget.initialTab}, newTab=${widget.initialTab}, oldPage=${oldWidget.initialPage}, newPage=${widget.initialPage}',
      );
      filterStatus = widget.initialTab;
      currentPage = widget.initialPage;
      _loadCampaignsFromCubit();
    }
  }

  /// Load campaigns từ Cubit - SWR pattern
  /// Ưu tiên kiểm tra trạng thái search từ cả UI và Cubit
  void _loadCampaignsFromCubit() {
    final cubit = context.read<CampaignsCubit>();
    final apiPage = currentPage - 1;

    // ✅ Kiểm tra search mode từ cả UI state VÀ Cubit state
    // Điều này đảm bảo khi quay lại từ Edit/Add, trạng thái search được giữ
    final shouldSearch =
        (isSearchMode && lastSearchKeyword.isNotEmpty) ||
        (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty);

    // Ưu tiên keyword từ UI, fallback sang Cubit
    final searchKeyword = lastSearchKeyword.isNotEmpty
        ? lastSearchKeyword
        : cubit.lastSearchKeyword;

    if (shouldSearch && searchKeyword.isNotEmpty) {
      print(
        '[ListPromotion] _loadCampaignsFromCubit - SEARCH mode: keyword="$searchKeyword"',
      );
      cubit.searchCampaigns(
        keyword: searchKeyword,
        filter: filterStatus,
        page: apiPage,
        size: itemsPerPage,
      );
    } else {
      print(
        '[ListPromotion] _loadCampaignsFromCubit - FILTER mode: filter=$filterStatus',
      );
      cubit.loadCampaignsWithSWR(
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
        context.read<CampaignsCubit>().exitSearchMode();
        _loadCampaignsFromCubit();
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

    print('[ListPromotion] 🔍 Search triggered: keyword="$keyword"');
    _loadCampaignsFromCubit();
  }

  /// Xử lý khi text search thay đổi
  void _handleSearchTextChanged(String value) {
    if (value.isEmpty && isSearchMode) {
      setState(() {
        isSearchMode = false;
        lastSearchKeyword = '';
        currentPage = 1;
      });
      context.read<CampaignsCubit>().exitSearchMode();
      _loadCampaignsFromCubit();
    }
  }

  /// Toggle campaign status
  void _toggleCampaignStatus(
    PromotionCampaignResponse campaign,
    bool newStatus,
  ) {
    context.read<CampaignsCubit>().toggleCampaignStatus(campaign.id, newStatus);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CampaignsCubit, CampaignsState>(
      listener: (context, state) {
        // ✅ QUAN TRỌNG: CHỈ lắng nghe OperationSuccess từ Create/Update/Delete
        // KHÔNG reload cho toggle vì toggle tự động reload qua SWR
        if (state is CampaignOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Thao tác thành công'),
              backgroundColor: AdminColors.success,
              duration: Duration(seconds: 2),
            ),
          );
          // CHỈ reload khi OperationSuccess từ Create/Update/Delete (không phải toggle)
          _loadCampaignsFromCubit();
        }

        // ✅ Lắng nghe OperationError để hiển thị snackbar
        if (state is CampaignOperationError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AdminColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      child: BlocBuilder<CampaignsCubit, CampaignsState>(
        builder: (context, state) {
          // ✅ Check if any item is being updated (UI lock logic)
          final isUILocked =
              state is PaginatedCampaignsLoaded &&
              state.lockedCampaignId != null;

          return AdminLayout(
            pageTitle: 'Quản lý Khuyến mãi',
            currentRoute: '/manage/promotions',
            child: _buildContentOrLoading(state, isUILocked),
          );
        },
      ),
    );
  }

  Widget _buildContentOrLoading(CampaignsState state, bool isUILocked) {
    // ✅ Nếu có data (cache hoặc loaded) → hiển thị full page
    if (state is PaginatedCampaignsLoaded) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isUILocked),
            const SizedBox(height: 24),
            _buildSearchAndFilters(isUILocked),
            const SizedBox(height: 20),
            _buildCampaignsTable(state, isUILocked),
            const SizedBox(height: 20),
            _buildPagination(state),
          ],
        ),
      );
    }

    // ✅ Loading state → Hiển thị header/search + skeleton CHỈ cho table
    // ✅ KHÔNG có CircularProgressIndicator, chỉ skeleton table
    if (state is PaginatedCampaignsLoading) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, false),
            const SizedBox(height: 24),
            _buildSearchAndFilters(false),
            const SizedBox(height: 20),
            _buildSkeletonLoading(), // CHỈ skeleton table
          ],
        ),
      );
    }

    // ✅ Error state
    if (state is PaginatedCampaignsError) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, false),
            const SizedBox(height: 24),
            _buildSearchAndFilters(false),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(48),
              decoration: BoxDecoration(
                color: AdminColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminColors.border),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AdminColors.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: AdminColors.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadCampaignsFromCubit,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ✅ Default: Hiển thị skeleton thay vì CircularProgressIndicator
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, false),
          const SizedBox(height: 24),
          _buildSearchAndFilters(false),
          const SizedBox(height: 20),
          _buildSkeletonLoading(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isUILocked) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chiến dịch Khuyến mãi',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: isUILocked
              ? null
              : () {
                  // ✅ Lưu state trước khi navigate
                  context.read<CampaignsCubit>().savePageState(
                    page: currentPage - 1,
                    filter: filterStatus,
                  );
                  context.go(
                    '/manage/promotions/add/$filterStatus/$currentPage',
                  );
                },
          icon: const Icon(Icons.add),
          label: Text(
            'Tạo chiến dịch',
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
          TextField(
            controller: searchController,
            enabled: !isUILocked,
            onChanged: _handleSearchTextChanged,
            onSubmitted: (_) => _handleSearch(),
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo Tên chiến dịch...',
              hintStyle: GoogleFonts.montserrat(
                fontSize: 12,
                color: AdminColors.textSecondary,
              ),
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: isUILocked
                          ? null
                          : () {
                              searchController.clear();
                              _handleSearchTextChanged('');
                            },
                    )
                  : IconButton(
                      icon: const Icon(Icons.search, size: 18),
                      onPressed: isUILocked ? null : _handleSearch,
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AdminColors.border),
              ),
              enabledBorder: OutlineInputBorder(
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
                vertical: 12,
              ),
            ),
            style: GoogleFonts.montserrat(fontSize: 12),
          ),
          const SizedBox(height: 12),

          // Filter tabs
          Wrap(
            spacing: 8,
            children: [
              _buildFilterButton('Tất cả', 'all', isUILocked),
              _buildFilterButton('Hoạt động', 'active', isUILocked),
              _buildFilterButton('Đã ẩn', 'inactive', isUILocked),
              _buildFilterButton('Còn thời gian', 'valid', isUILocked),
              _buildFilterButton('Hết thời gian', 'expired', isUILocked),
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
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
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
              if (value != filterStatus) {
                context.go('/manage/promotions?tab=$value&page=1');
              }
            },
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildCampaignsTable(PaginatedCampaignsLoaded state, bool isUILocked) {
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
                Expanded(flex: 3, child: _buildHeaderCell('Tên chiến dịch')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày bắt đầu')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày kết thúc')),
                Expanded(flex: 2, child: _buildHeaderCell('Số sản phẩm')),
                Expanded(flex: 2, child: _buildHeaderCell('Trạng thái')),
                const SizedBox(width: 80), // Cho 2 nút Hành động
              ],
            ),
          ),

          // Table Rows
          if (state.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Text(
                  'Không có chiến dịch nào',
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    color: AdminColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ...state.campaigns.map((campaign) {
              // ✅ PATTERN SUPPLIER: Check locked cho TỪNG ROW
              final isLocked = state.lockedCampaignId == campaign.id;

              return Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: AdminColors.border)),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    // Tên chiến dịch
                    Expanded(
                      flex: 3,
                      child: Text(
                        campaign.campaignName,
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AdminColors.primary,
                        ),
                      ),
                    ),
                    // Ngày bắt đầu
                    Expanded(
                      flex: 2,
                      child: Text(
                        DateFormat('dd/MM/yyyy').format(campaign.startDate),
                        style: GoogleFonts.montserrat(fontSize: 12),
                      ),
                    ),
                    // Ngày kết thúc
                    Expanded(
                      flex: 2,
                      child: Text(
                        DateFormat('dd/MM/yyyy').format(campaign.endDate),
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: campaign.endDate.isBefore(DateTime.now())
                              ? AdminColors.error
                              : AdminColors.textPrimary,
                        ),
                      ),
                    ),
                    // Số sản phẩm
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${campaign.productCount} sản phẩm',
                        style: GoogleFonts.montserrat(fontSize: 12),
                      ),
                    ),
                    // Trạng thái (Toggle) - ✅ Lock TỪNG ROW
                    Expanded(
                      flex: 2,
                      child: Transform.scale(
                        scale: 0.7,
                        alignment: Alignment.centerLeft,
                        child: Switch(
                          value: campaign.isActive,
                          onChanged: isLocked
                              ? null // ✅ Disable CHỈ row này nếu đang toggle
                              : (newValue) {
                                  _toggleCampaignStatus(campaign, newValue);
                                },
                          activeColor: AdminColors.success,
                        ),
                      ),
                    ),
                    // Hành động (Edit button) - ✅ Lock toàn bộ UI khi có bất kỳ toggle nào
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
                                  ? AdminColors.disabled
                                  : AdminColors.textSecondary,
                            ),
                            tooltip: 'Sửa chiến dịch',
                            onPressed: isUILocked
                                ? null
                                : () {
                                    // ✅ Lưu state trước khi navigate
                                    context
                                        .read<CampaignsCubit>()
                                        .savePageState(
                                          page: currentPage - 1,
                                          filter: filterStatus,
                                        );
                                    context.go(
                                      '/manage/promotions/edit/${campaign.id}/$filterStatus/$currentPage',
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

  Widget _buildPagination(PaginatedCampaignsLoaded state) {
    final totalPages = state.totalPages;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Trang ${state.page + 1} / $totalPages',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: state.page > 0
                    ? () {
                        context.go(
                          '/manage/promotions?tab=$filterStatus&page=${state.page}',
                        );
                      }
                    : null,
                icon: const Icon(Icons.chevron_left, size: 20),
              ),
              ...List.generate(totalPages <= 5 ? totalPages : 5, (index) {
                final pageNum = index + 1;
                final isCurrentPage = (state.page + 1) == pageNum;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () {
                      context.go(
                        '/manage/promotions?tab=$filterStatus&page=$pageNum',
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isCurrentPage
                            ? AdminColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: isCurrentPage
                              ? AdminColors.primary
                              : AdminColors.border,
                        ),
                      ),
                      child: Text(
                        '$pageNum',
                        style: GoogleFonts.montserrat(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isCurrentPage
                              ? Colors.white
                              : AdminColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              IconButton(
                onPressed: !state.isLast
                    ? () {
                        context.go(
                          '/manage/promotions?tab=$filterStatus&page=${state.page + 2}',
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

  /// Skeleton Loading - CHỈ cho table, không bao gồm header/search
  Widget _buildSkeletonLoading() {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        children: [
          // Header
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
                Expanded(flex: 3, child: _buildHeaderCell('Tên chiến dịch')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày bắt đầu')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày kết thúc')),
                Expanded(flex: 2, child: _buildHeaderCell('Số sản phẩm')),
                Expanded(flex: 2, child: _buildHeaderCell('Trạng thái')),
                const SizedBox(width: 80),
              ],
            ),
          ),
          // Skeleton rows
          ...List.generate(10, (index) {
            return Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AdminColors.border)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildSkeletonBox(
                      width: double.infinity,
                      height: 12,
                      radius: 4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(
                      width: double.infinity,
                      height: 12,
                      radius: 4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(
                      width: double.infinity,
                      height: 12,
                      radius: 4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(
                      width: double.infinity,
                      height: 12,
                      radius: 4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 40, height: 20, radius: 10),
                  ),
                  const SizedBox(width: 80),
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
        color: AdminColors.border.withOpacity(0.3),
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
