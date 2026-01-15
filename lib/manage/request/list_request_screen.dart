// lib/manage/requests/screens/order_requests_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';
import 'package:intl/intl.dart';

class OrderRequestsListScreen extends StatefulWidget {
  final String initialFilter; // 'all', 'DANG_XU_LY', 'HOAN_THANH'
  final int initialPage; // 0-indexed (matches backend API)

  const OrderRequestsListScreen({
    Key? key,
    this.initialFilter = 'all',
    this.initialPage = 0,
  }) : super(key: key);

  @override
  State<OrderRequestsListScreen> createState() =>
      _OrderRequestsListScreenState();
}

class _OrderRequestsListScreenState extends State<OrderRequestsListScreen> {
  final TextEditingController searchController = TextEditingController();
  int currentPage = 1;

  // ✅ Số items mỗi page
  static const int itemsPerPage = 20;

  // Trạng thái cho bộ lọc (3 filters: all, DANG_XU_LY, HOAN_THANH)
  String filterStatus = 'all';

  // 🔍 Search mode tracking
  bool isSearchMode = false;
  String lastSearchKeyword = '';

  @override
  void initState() {
    super.initState();

    // ✅ Khởi tạo state từ URL parameters
    currentPage = widget.initialPage;
    filterStatus = widget.initialFilter;

    // ✅ QUAN TRỌNG: Đồng bộ trạng thái search từ Cubit về UI
    // Khi quay lại từ Detail screen, Cubit vẫn giữ trạng thái search
    final cubit = context.read<OrderRequestCubit>();
    if (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty) {
      isSearchMode = true;
      lastSearchKeyword = cubit.lastSearchKeyword;
      searchController.text = cubit.lastSearchKeyword;
      // Restore page từ Cubit nếu có
      currentPage = cubit.currentPage;
      print(
        '[ListRequest] initState - RESTORED search mode: keyword="$lastSearchKeyword", page=$currentPage',
      );
    } else {
      print(
        '[ListRequest] initState - filter=$filterStatus, page=$currentPage',
      );
    }

    // ✅ Load data (WSR sẽ tự động: cache first → API background)
    _loadRequestsFromCubit();
  }

  /// Detect khi GoRouter navigate back với params mới
  @override
  void didUpdateWidget(OrderRequestsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final filterChanged = oldWidget.initialFilter != widget.initialFilter;
    final pageChanged = oldWidget.initialPage != widget.initialPage;

    if (filterChanged || pageChanged) {
      print(
        '[ListRequest] didUpdateWidget - filter changed: $filterChanged, page changed: $pageChanged',
      );
      filterStatus = widget.initialFilter;
      currentPage = widget.initialPage;
      _loadRequestsFromCubit();
    }
  }

  /// Load requests từ Cubit - WSR pattern
  /// Ưu tiên kiểm tra trạng thái search từ cả UI và Cubit
  void _loadRequestsFromCubit() {
    final cubit = context.read<OrderRequestCubit>();

    // ✅ Kiểm tra search mode từ cả UI state VÀ Cubit state
    // Điều này đảm bảo khi quay lại từ Detail, trạng thái search được giữ
    final shouldSearch =
        (isSearchMode && lastSearchKeyword.isNotEmpty) ||
        (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty);

    // Ưu tiên keyword từ UI, fallback sang Cubit
    final searchKeyword = lastSearchKeyword.isNotEmpty
        ? lastSearchKeyword
        : cubit.lastSearchKeyword;

    if (shouldSearch && searchKeyword.isNotEmpty) {
      print(
        '[ListRequest] _loadRequestsFromCubit - SEARCH mode: keyword="$searchKeyword"',
      );
      cubit.searchOrderRequests(
        keyword: searchKeyword,
        filter: filterStatus,
        page: currentPage,
        size: itemsPerPage,
      );
    } else {
      print(
        '[ListRequest] _loadRequestsFromCubit - FILTER mode: filter=$filterStatus',
      );
      cubit.loadAllOrderRequests(
        filter: filterStatus,
        page: currentPage,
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
          currentPage = 0;
        });
        // ✅ Đồng bộ exit search state vào Cubit
        context.read<OrderRequestCubit>().exitSearchMode();
        _loadRequestsFromCubit();
      }
      return;
    }

    if (keyword != lastSearchKeyword) {
      setState(() {
        currentPage = 0;
      });
    }

    setState(() {
      isSearchMode = true;
      lastSearchKeyword = keyword;
    });

    // ✅ Đồng bộ search state vào Cubit
    context.read<OrderRequestCubit>().enterSearchMode(keyword);
    print('[ListRequest] 🔍 Search triggered: keyword="$keyword"');
    _loadRequestsFromCubit();
  }

  /// Xử lý khi text search thay đổi
  void _handleSearchTextChanged(String value) {
    if (value.isEmpty && isSearchMode) {
      setState(() {
        isSearchMode = false;
        lastSearchKeyword = '';
        currentPage = 0;
      });
      // ✅ Đồng bộ exit search state vào Cubit
      context.read<OrderRequestCubit>().exitSearchMode();
      _loadRequestsFromCubit();
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ KHÔNG cần BlocListener reload - WSR tự động handle (giống supplier)
    // Khi user quay lại từ detail, didUpdateWidget sẽ trigger load
    // WSR sẽ emit cache ngay, không có loading flash
    return BlocBuilder<OrderRequestCubit, OrderRequestState>(
      builder: (context, state) {
        return AdminLayout(
          pageTitle: 'Quản lý Yêu cầu',
          currentRoute: '/manage/requests',
          child: _buildContentOrLoading(state),
        );
      },
    );
  }

  Widget _buildContentOrLoading(OrderRequestState state) {
    // ✅ Nếu có data (cache hoặc loaded) → hiển thị full page
    if (state is OrderRequestsPageLoaded) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(state),
            const SizedBox(height: 24),
            _buildSearchAndFilters(),
            const SizedBox(height: 20),
            _buildRequestsTable(state),
            const SizedBox(height: 20),
            _buildPagination(state),
          ],
        ),
      );
    }

    // ✅ Error state
    if (state is OrderRequestError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AdminColors.error),
            const SizedBox(height: 16),
            Text(
              state.message,
              style: GoogleFonts.montserrat(color: AdminColors.error),
            ),
          ],
        ),
      );
    }

    // ✅ Default fallback (Initial or loading)
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSkeleton(),
          const SizedBox(height: 24),
          _buildSearchAndFilters(),
          const SizedBox(height: 20),
          _buildSkeletonLoading(),
        ],
      ),
    );
  }

  Widget _buildHeader(OrderRequestsPageLoaded state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Danh sách Yêu cầu',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tổng: ${state.pageData.totalElements} yêu cầu',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderSkeleton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 200,
              height: 24,
              decoration: BoxDecoration(
                color: AdminColors.background,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 150,
              height: 16,
              decoration: BoxDecoration(
                color: AdminColors.background,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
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
            onChanged: _handleSearchTextChanged,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo Mã yêu cầu, Email, SĐT, Mã đơn hàng...',
              hintStyle: GoogleFonts.montserrat(
                color: AdminColors.textHint,
                fontSize: 12,
              ),
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () {
                        searchController.clear();
                        _handleSearchTextChanged('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: AdminColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            style: GoogleFonts.montserrat(fontSize: 12),
            onSubmitted: (_) => _handleSearch(),
          ),
          const SizedBox(height: 12),

          // Filter buttons (3 filters: Tất cả, Đang xử lý, Hoàn thành)
          Row(
            children: [
              _buildFilterButton('Tất cả', 'all'),
              const SizedBox(width: 8),
              _buildFilterButton('Đang xử lý', 'DANG_XU_LY'),
              const SizedBox(width: 8),
              _buildFilterButton('Hoàn thành', 'HOAN_THANH'),
              const Spacer(),
              if (isSearchMode)
                ElevatedButton.icon(
                  onPressed: _handleSearch,
                  icon: const Icon(Icons.search, size: 16),
                  label: Text(
                    'Tìm kiếm',
                    style: GoogleFonts.montserrat(fontSize: 11),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, String value) {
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
      onSelected: (selected) {
        setState(() {
          filterStatus = value;
          currentPage = 0;
          isSearchMode = false;
          lastSearchKeyword = '';
          searchController.clear();
        });
        // ✅ Xóa trạng thái search trong Cubit khi chuyển tab
        context.read<OrderRequestCubit>().exitSearchMode();
        context.go('/manage/requests/$value/0');
      },
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildRequestsTable(OrderRequestsPageLoaded state) {
    final requests = state.pageData.content;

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
              color: AdminColors.background.withOpacity(0.5),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: AdminColors.border)),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: _buildHeaderCell('Mã yêu cầu')),
                Expanded(flex: 2, child: _buildHeaderCell('Loại')),
                Expanded(flex: 2, child: _buildHeaderCell('Khách hàng')),
                Expanded(flex: 2, child: _buildHeaderCell('Mã đơn hàng')),
                Expanded(flex: 2, child: _buildHeaderCell('Trạng thái')),
                Expanded(flex: 3, child: _buildHeaderCell('Lý do')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày tạo')),
              ],
            ),
          ),

          // Table Rows
          ...requests.map((request) {
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: InkWell(
                onTap: () {
                  context.go(
                    '/manage/requests/detail/${request.id}/$filterStatus/$currentPage',
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AdminColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Mã yêu cầu
                      Expanded(
                        flex: 2,
                        child: Text(
                          request.requestId?.toString() ?? request.id ?? 'N/A',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.primary,
                          ),
                        ),
                      ),

                      // Loại yêu cầu
                      Expanded(
                        flex: 2,
                        child: _buildRequestTypeBadge(request.requestType),
                      ),

                      // Khách hàng
                      Expanded(
                        flex: 2,
                        child: Text(
                          request.email ?? 'N/A',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: AdminColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // Mã đơn hàng
                      Expanded(
                        flex: 2,
                        child: Text(
                          request.orderCode ?? 'N/A',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            fontWeight: request.orderCode != null
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: request.orderCode != null
                                ? AdminColors.textPrimary
                                : AdminColors.textHint,
                          ),
                        ),
                      ),

                      // Trạng thái
                      Expanded(
                        flex: 2,
                        child: _buildStatusBadge(request.status),
                      ),

                      // Lý do
                      Expanded(
                        flex: 3,
                        child: Text(
                          request.reason,
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: AdminColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // Ngày tạo
                      Expanded(
                        flex: 2,
                        child: Text(
                          request.createdAt != null
                              ? DateFormat(
                                  'dd/MM/yyyy HH:mm',
                                ).format(request.createdAt!)
                              : 'N/A',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: AdminColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  // Badge cho Loại yêu cầu
  Widget _buildRequestTypeBadge(String type) {
    Color color;
    String text;
    switch (type) {
      case RequestType.hoTro:
        color = AdminColors.info;
        text = 'Hỗ trợ';
        break;
      case RequestType.hoanTien:
        color = AdminColors.error;
        text = 'Hoàn tiền';
        break;
      case RequestType.tuVan:
        color = Colors.green;
        text = 'Tư vấn';
        break;
      case RequestType.loi:
        color = AdminColors.warning;
        text = 'Báo lỗi';
        break;
      case RequestType.gopY:
        color = AdminColors.textSecondary;
        text = 'Góp ý';
        break;
      default:
        color = AdminColors.textHint;
        text = type;
    }
    return _buildStatusTag(text, color);
  }

  // Badge cho Trạng thái
  Widget _buildStatusBadge(String status) {
    Color color;
    String text;
    switch (status) {
      case RequestStatus.dangXuLy:
        color = AdminColors.warning;
        text = 'Đang xử lý';
        break;
      case RequestStatus.hoanThanh:
        color = AdminColors.success;
        text = 'Hoàn thành';
        break;
      default:
        color = AdminColors.textHint;
        text = status;
    }
    return _buildStatusTag(text, color);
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

  // *** WIDGET PHÂN TRANG ***
  Widget _buildPagination(OrderRequestsPageLoaded state) {
    final totalPages = state.pageData.totalPages;
    final displayPage = currentPage + 1; // Display 1-based to users

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Trang $displayPage / $totalPages',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: AdminColors.textSecondary,
            ),
          ),
          Row(
            children: [
              // Previous button
              IconButton(
                onPressed: currentPage > 0
                    ? () {
                        setState(() => currentPage--);
                        context.go(
                          '/manage/requests/$filterStatus/$currentPage',
                        );
                      }
                    : null,
                icon: const Icon(Icons.chevron_left),
                color: AdminColors.primary,
                disabledColor: AdminColors.textHint,
              ),

              // Page numbers
              ...List.generate(totalPages, (index) {
                final page0 = index; // 0-based page for API
                final pageDisplay = index + 1; // 1-based for display
                if ((page0 - currentPage).abs() <= 2 ||
                    page0 == 0 ||
                    page0 == totalPages - 1) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () {
                        setState(() => currentPage = page0);
                        context.go('/manage/requests/$filterStatus/$page0');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: page0 == currentPage
                              ? AdminColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: page0 == currentPage
                                ? AdminColors.primary
                                : AdminColors.border,
                          ),
                        ),
                        child: Text(
                          '$pageDisplay',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: page0 == currentPage
                                ? Colors.white
                                : AdminColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                } else if ((page0 - currentPage).abs() == 3) {
                  return const Text('...');
                }
                return const SizedBox.shrink();
              }),

              // Next button
              IconButton(
                onPressed: currentPage < totalPages - 1
                    ? () {
                        setState(() => currentPage++);
                        context.go(
                          '/manage/requests/$filterStatus/$currentPage',
                        );
                      }
                    : null,
                icon: const Icon(Icons.chevron_right),
                color: AdminColors.primary,
                disabledColor: AdminColors.textHint,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Skeleton Loading
  Widget _buildSkeletonLoading() {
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
              color: AdminColors.background.withOpacity(0.5),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: AdminColors.border)),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: _buildHeaderCell('Mã yêu cầu')),
                Expanded(flex: 2, child: _buildHeaderCell('Loại')),
                Expanded(flex: 2, child: _buildHeaderCell('Khách hàng')),
                Expanded(flex: 2, child: _buildHeaderCell('Mã đơn hàng')),
                Expanded(flex: 2, child: _buildHeaderCell('Trạng thái')),
                Expanded(flex: 3, child: _buildHeaderCell('Lý do')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày tạo')),
              ],
            ),
          ),

          // Skeleton rows
          ...List.generate(5, (index) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AdminColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 80, height: 12, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 60, height: 20, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 100, height: 12, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 70, height: 12, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 60, height: 20, radius: 4),
                  ),
                  Expanded(
                    flex: 3,
                    child: _buildSkeletonBox(
                      width: double.infinity,
                      height: 12,
                      radius: 4,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 70, height: 12, radius: 4),
                  ),
                ],
              ),
            );
          }).toList(),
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
