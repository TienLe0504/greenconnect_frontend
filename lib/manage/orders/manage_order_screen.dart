import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/blocs/orders/orders_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/orders/orders_state.dart';
import 'package:intl/intl.dart';

class OrdersListScreen extends StatefulWidget {
  final String initialDateFilter;
  final String initialStatusFilter;
  final int initialPage;

  const OrdersListScreen({
    super.key,
    this.initialDateFilter = 'all',
    this.initialStatusFilter = 'all',
    this.initialPage = 0,
  });

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  final TextEditingController searchController = TextEditingController();

  // 🗂️ Tab filters
  late String _currentDateFilter;
  late String _currentStatusFilter;
  late int _currentPage;
  final int _pageSize = 10;

  // 🔍 Search mode tracking
  bool _isSearchMode = false;
  String _lastSearchKeyword = '';

  @override
  void initState() {
    super.initState();
    // 📍 Initialize from widget parameters (from URL)
    _currentDateFilter = widget.initialDateFilter;
    _currentStatusFilter = widget.initialStatusFilter;
    _currentPage = widget.initialPage;

    // ✅ QUAN TRỌNG: Đồng bộ trạng thái search từ Cubit về UI
    // Khi quay lại từ Order Detail screen, Cubit vẫn giữ trạng thái search
    final cubit = context.read<OrdersCubit>();
    if (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty) {
      _isSearchMode = true;
      _lastSearchKeyword = cubit.lastSearchKeyword;
      searchController.text = cubit.lastSearchKeyword;
      print(
        '[OrdersList] initState - RESTORED search mode: keyword="$_lastSearchKeyword"',
      );
    } else {
      print(
        '[OrdersList] initState - dateFilter=$_currentDateFilter, statusFilter=$_currentStatusFilter, page=$_currentPage',
      );
    }

    // 🚀 Load initial data with SWR pattern
    _loadOrdersFromCubit();
  }

  /// Detect khi GoRouter navigate back với params mới
  @override
  void didUpdateWidget(OrdersListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final dateChanged = oldWidget.initialDateFilter != widget.initialDateFilter;
    final statusChanged =
        oldWidget.initialStatusFilter != widget.initialStatusFilter;
    final pageChanged = oldWidget.initialPage != widget.initialPage;

    if (dateChanged || statusChanged || pageChanged) {
      print(
        '[OrdersList] didUpdateWidget - date: $dateChanged, status: $statusChanged, page: $pageChanged',
      );
      _currentDateFilter = widget.initialDateFilter;
      _currentStatusFilter = widget.initialStatusFilter;
      _currentPage = widget.initialPage;
      _loadOrdersFromCubit();
    }
  }

  /// Load orders từ Cubit - SWR pattern
  /// Ưu tiên kiểm tra trạng thái search từ cả UI và Cubit
  void _loadOrdersFromCubit() {
    final cubit = context.read<OrdersCubit>();

    // ✅ Kiểm tra search mode từ cả UI state VÀ Cubit state
    // Điều này đảm bảo khi quay lại từ Order Detail, trạng thái search được giữ
    final shouldSearch =
        (_isSearchMode && _lastSearchKeyword.isNotEmpty) ||
        (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty);

    // Ưu tiên keyword từ UI, fallback sang Cubit
    final searchKeyword = _lastSearchKeyword.isNotEmpty
        ? _lastSearchKeyword
        : cubit.lastSearchKeyword;

    if (shouldSearch && searchKeyword.isNotEmpty) {
      print(
        '[OrdersList] _loadOrdersFromCubit - SEARCH mode: keyword="$searchKeyword"',
      );
      cubit.searchAdminOrders(
        keyword: searchKeyword,
        tab: _currentStatusFilter,
        dateFilter: _currentDateFilter,
        page: _currentPage,
        size: _pageSize,
      );
    } else {
      print(
        '[OrdersList] _loadOrdersFromCubit - FILTER mode: dateFilter=$_currentDateFilter, statusFilter=$_currentStatusFilter',
      );
      cubit.loadAdminOrders(
        dateFilter: _currentDateFilter,
        statusFilter: _currentStatusFilter,
        page: _currentPage,
        size: _pageSize,
      );
    }
  }

  /// Handle search
  void _handleSearch() {
    final keyword = searchController.text.trim();

    if (keyword.isEmpty) {
      // Exit search mode if keyword empty
      if (_isSearchMode) {
        setState(() {
          _isSearchMode = false;
          _lastSearchKeyword = '';
          _currentPage = 0;
        });
        context.read<OrdersCubit>().exitSearchMode();
        _loadOrdersFromCubit();
      }
      return;
    }

    // Enter/update search mode
    if (keyword != _lastSearchKeyword) {
      setState(() {
        _currentPage = 0; // Reset to first page on new search
      });
    }

    setState(() {
      _isSearchMode = true;
      _lastSearchKeyword = keyword;
    });

    print('[OrdersList] 🔍 Search triggered: keyword="$keyword"');
    _loadOrdersFromCubit();
  }

  /// Handle search text changed
  void _handleSearchTextChanged(String value) {
    if (value.isEmpty && _isSearchMode) {
      setState(() {
        _isSearchMode = false;
        _lastSearchKeyword = '';
        _currentPage = 0;
      });
      context.read<OrdersCubit>().exitSearchMode();
      _loadOrdersFromCubit();
    }
  }

  // 🗂️ Switch date filter dropdown
  void _onDateFilterChanged(String? dateFilter) {
    if (dateFilter == null || dateFilter == _currentDateFilter) return;
    // 🔄 Update URL → didUpdateWidget sẽ tự động reload
    context.go('/manage/orders/$dateFilter/$_currentStatusFilter/0');
  }

  // 🗂️ Switch status filter dropdown
  void _onStatusFilterChanged(String? statusFilter) {
    if (statusFilter == null || statusFilter == _currentStatusFilter) return;
    // 🔄 Update URL → didUpdateWidget sẽ tự động reload
    context.go('/manage/orders/$_currentDateFilter/$statusFilter/0');
  }

  // 📄 Load specific page
  void _onPageChanged(int page) {
    // 🔄 Update URL → didUpdateWidget sẽ tự động reload
    context.go(
      '/manage/orders/$_currentDateFilter/$_currentStatusFilter/$page',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      pageTitle: 'Quản lý Đơn hàng',
      currentRoute: '/manage/orders',
      child: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          return _buildContentOrLoading(state);
        },
      ),
    );
  }

  Widget _buildContentOrLoading(OrdersState state) {
    // ✅ Nếu có data (cache hoặc loaded) → hiển thị full page
    if (state is AdminOrdersLoaded) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, state),
            const SizedBox(height: 20),
            _buildSearchAndFilters(),
            const SizedBox(height: 20),
            _buildOrdersTable(state.orders, state),
            const SizedBox(height: 20),
            _buildPagination(state),
          ],
        ),
      );
    }

    // ✅ Loading state → Hiển thị header/search + skeleton CHỈ cho table
    if (state is OrdersLoading) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, OrdersInitial()),
            const SizedBox(height: 20),
            _buildSearchAndFilters(),
            const SizedBox(height: 20),
            _buildSkeletonLoading(),
          ],
        ),
      );
    }

    // ✅ Error state
    if (state is OrdersError) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, OrdersInitial()),
            const SizedBox(height: 20),
            _buildSearchAndFilters(),
            const SizedBox(height: 20),
            _buildErrorState(state.message),
          ],
        ),
      );
    }

    // ✅ Empty state
    if (state is OrdersEmpty || state is AdminOrdersLoaded) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, state),
            const SizedBox(height: 20),
            _buildSearchAndFilters(),
            const SizedBox(height: 20),
            _buildEmptyState(),
          ],
        ),
      );
    }

    // ✅ Default fallback
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, OrdersInitial()),
          const SizedBox(height: 20),
          _buildSearchAndFilters(),
          const SizedBox(height: 20),
          _buildSkeletonLoading(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, OrdersState state) {
    int totalOrders = 0;
    if (state is AdminOrdersLoaded) {
      totalOrders = state.totalElements;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Danh sách Đơn hàng',
              style: GoogleFonts.montserrat(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tổng: $totalOrders đơn hàng',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 🔍 Search & Filters Dropdowns
  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Row(
        children: [
          // Search bar
          Expanded(
            flex: 3,
            child: TextField(
              controller: searchController,
              onChanged: _handleSearchTextChanged,
              onSubmitted: (_) => _handleSearch(),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm mã đơn, tên khách hàng, SĐT...',
                // prefixIcon: const Icon(Icons.search),
                suffixIcon: _isSearchMode
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          _handleSearchTextChanged('');
                        },
                      )
                    : IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: _handleSearch,
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AdminColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AdminColors.border),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Date filter dropdown
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: _currentDateFilter,
              decoration: InputDecoration(
                labelText: 'Thời gian',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
              ),
              items:
                  [
                    {'value': 'all', 'label': 'Tất cả'},
                    {'value': 'today', 'label': 'Hôm nay'},
                    {'value': 'this_week', 'label': '7 ngày qua'},
                    {'value': 'this_month', 'label': '30 ngày qua'},
                  ].map((item) {
                    return DropdownMenuItem<String>(
                      value: item['value'],
                      child: Text(
                        item['label']!,
                        style: GoogleFonts.montserrat(fontSize: 14),
                      ),
                    );
                  }).toList(),
              onChanged: _onDateFilterChanged,
            ),
          ),
          const SizedBox(width: 12),
          // Status filter dropdown
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: _currentStatusFilter,
              decoration: InputDecoration(
                labelText: 'Trạng thái',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
              ),
              items:
                  [
                    {'value': 'all', 'label': 'Tất cả'},
                    {'value': 'DANG_CHO', 'label': 'Đang chờ'},
                    {'value': 'DA_XAC_NHAN', 'label': 'Đã xác nhận'},
                    {'value': 'DANG_GIAO', 'label': 'Đang giao'},
                    {'value': 'DA_GIAO', 'label': 'Đã giao'},
                    {'value': 'DA_HUY', 'label': 'Đã hủy'},
                    {'value': 'DA_THANH_TOAN', 'label': 'Đã thanh toán'},
                    {'value': 'CHUA_THANH_TOAN', 'label': 'Chưa thanh toán'},
                  ].map((item) {
                    return DropdownMenuItem<String>(
                      value: item['value'],
                      child: Text(
                        item['label']!,
                        style: GoogleFonts.montserrat(fontSize: 14),
                      ),
                    );
                  }).toList(),
              onChanged: _onStatusFilterChanged,
            ),
          ),
        ],
      ),
    );
  }

  // 📋 Orders Table
  Widget _buildOrdersTable(List<dynamic> orders, AdminOrdersLoaded state) {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AdminColors.primary.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: _buildHeaderCell('Mã đơn')),
                Expanded(flex: 2, child: _buildHeaderCell('Khách hàng')),
                Expanded(flex: 2, child: _buildHeaderCell('Tổng tiền')),
                Expanded(flex: 2, child: _buildHeaderCell('Thanh toán')),
                Expanded(flex: 2, child: _buildHeaderCell('TT Thanh toán')),
                Expanded(flex: 2, child: _buildHeaderCell('TT Đơn hàng')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày đặt')),
                Expanded(flex: 1, child: _buildHeaderCell('Thao tác')),
              ],
            ),
          ),
          // Body
          ...orders.map((order) {
            final orderMap = order as Map<String, dynamic>;
            final orderId = orderMap['id'] as String;
            final isLocked = state.lockedOrderId == orderId;

            return InkWell(
              onTap: isLocked
                  ? null
                  : () {
                      context.go(
                        '/manage/orders/detail/${orderMap['id']}/$_currentDateFilter/$_currentStatusFilter/$_currentPage',
                      );
                    },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: AdminColors.border)),
                  color: isLocked ? Colors.grey.shade100 : null,
                ),
                child: Row(
                  children: [
                    // Order Code
                    Expanded(
                      flex: 2,
                      child: Text(
                        orderMap['orderCode'] ?? '',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                          color: isLocked ? Colors.grey : AdminColors.primary,
                        ),
                      ),
                    ),
                    // Customer
                    Expanded(
                      flex: 2,
                      child: Text(
                        orderMap['recipientName'] ?? 'N/A',
                        style: GoogleFonts.montserrat(
                          color: isLocked ? Colors.grey : null,
                        ),
                      ),
                    ),
                    // Total
                    Expanded(
                      flex: 2,
                      child: Text(
                        NumberFormat.currency(
                          locale: 'vi_VN',
                          symbol: '₫',
                        ).format(orderMap['totalPayment'] ?? 0),
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                          color: isLocked ? Colors.grey : null,
                        ),
                      ),
                    ),
                    // Payment Method
                    Expanded(
                      flex: 2,
                      child: Text(
                        orderMap['paymentMethod'] ?? '',
                        style: GoogleFonts.montserrat(
                          color: isLocked ? Colors.grey : null,
                        ),
                      ),
                    ),
                    // Payment Status Dropdown
                    Expanded(
                      flex: 2,
                      child: _buildPaymentStatusDropdown(
                        orderMap['paymentStatus'] ?? '',
                        orderId,
                        isLocked,
                      ),
                    ),
                    // Order Status Dropdown
                    Expanded(
                      flex: 2,
                      child: _buildOrderStatusDropdown(
                        orderMap['orderStatus'] ?? '',
                        orderId,
                        isLocked,
                      ),
                    ),
                    // Order Date
                    Expanded(
                      flex: 2,
                      child: Text(
                        orderMap['orderDate'] != null
                            ? DateFormat(
                                'dd/MM/yyyy HH:mm',
                              ).format(DateTime.parse(orderMap['orderDate']))
                            : '',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: isLocked ? Colors.grey : null,
                        ),
                      ),
                    ),
                    // Actions
                    Expanded(
                      flex: 1,
                      child: IconButton(
                        icon: Icon(
                          Icons.visibility,
                          size: 20,
                          color: isLocked ? Colors.grey : null,
                        ),
                        onPressed: isLocked
                            ? null
                            : () {
                                context.go(
                                  '/manage/orders/detail/${orderMap['id']}/$_currentDateFilter/$_currentStatusFilter/$_currentPage',
                                );
                              },
                        tooltip: 'Xem chi tiết',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // 📄 Pagination (giống supplier pattern)
  Widget _buildPagination(AdminOrdersLoaded state) {
    // ✅ SỬA: Dùng _currentPage (local state) thay vì state.currentPage (Cubit state chậm hơn)
    // Vì _currentPage được cập nhật ngay lập tức từ URL trong didUpdateWidget
    final currentPageDisplay = _currentPage + 1; // 0-based → 1-based
    final totalPages = state.totalPages;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Trang $currentPageDisplay / $totalPages',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
          Row(
            children: [
              // Previous button
              IconButton(
                onPressed: _currentPage > 0
                    ? () => _onPageChanged(_currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left, size: 20),
                tooltip: 'Trang trước',
              ),
              // Page numbers (max 5 buttons)
              ...List.generate(totalPages <= 5 ? totalPages : 5, (index) {
                int page1Based;
                if (totalPages <= 5) {
                  page1Based = index + 1;
                } else if (currentPageDisplay <= 3) {
                  page1Based = index + 1;
                } else if (currentPageDisplay >= totalPages - 2) {
                  page1Based = totalPages - 4 + index;
                } else {
                  page1Based = currentPageDisplay - 2 + index;
                }

                // ✅ So sánh với _currentPage (0-based) + 1
                final isActive = page1Based == currentPageDisplay;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: TextButton(
                    onPressed: () => _onPageChanged(
                      page1Based - 1,
                    ), // Convert back to 0-based
                    style: TextButton.styleFrom(
                      backgroundColor: isActive
                          ? AdminColors.primary
                          : Colors.transparent,
                      foregroundColor: isActive
                          ? Colors.white
                          : AdminColors.textPrimary,
                      minimumSize: const Size(36, 36),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: BorderSide(
                          color: isActive
                              ? AdminColors.primary
                              : AdminColors.border,
                        ),
                      ),
                    ),
                    child: Text(
                      '$page1Based',
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }),
              // Next button
              IconButton(
                onPressed: _currentPage < totalPages - 1
                    ? () => _onPageChanged(_currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right, size: 20),
                tooltip: 'Trang sau',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 🎨 Status Badges
  Widget _buildOrderStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'DANG_CHO':
        color = AdminColors.warning;
        text = 'Đang chờ';
        break;
      case 'DA_XAC_NHAN':
        color = Colors.blue;
        text = 'Đã xác nhận';
        break;
      case 'DANG_GIAO':
        color = Colors.indigo;
        text = 'Đang giao';
        break;
      case 'DA_GIAO':
        color = AdminColors.success;
        text = 'Đã giao';
        break;
      case 'YEU_CAU_TRA_HANG':
        color = Colors.orange;
        text = 'Yêu cầu trả hàng';
        break;
      case 'TRA_HANG_THANH_CONG':
        color = Colors.teal;
        text = 'Trả hàng thành công';
        break;
      case 'TRA_HANG_THAT_BAI':
        color = Colors.deepOrange;
        text = 'Trả hàng thất bại';
        break;
      case 'DA_HUY':
        color = AdminColors.error;
        text = 'Đã hủy';
        break;
      default:
        color = AdminColors.textHint;
        text = status;
    }

    return _buildStatusTag(text, color);
  }

  Widget _buildPaymentStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'DA_THANH_TOAN':
        color = AdminColors.success;
        text = 'Đã thanh toán';
        break;
      case 'CHUA_THANH_TOAN':
        color = AdminColors.warning;
        text = 'Chưa thanh toán';
        break;
      case 'THAT_BAI':
        color = AdminColors.error;
        text = 'Thất bại';
        break;
      default:
        color = AdminColors.textHint;
        text = status;
    }

    return _buildStatusTag(text, color);
  }

  // 🎨 Payment Status Dropdown
  Widget _buildPaymentStatusDropdown(
    String currentStatus,
    String orderId,
    bool isLocked,
  ) {
    final statusOptions = {
      'CHUA_THANH_TOAN': 'Chưa thanh toán',
      'DA_THANH_TOAN': 'Đã thanh toán',
      'THAT_BAI': 'Thất bại',
    };

    Color getStatusColor(String status) {
      switch (status) {
        case 'CHUA_THANH_TOAN':
          return Colors.orange;
        case 'DA_THANH_TOAN':
          return AdminColors.success;
        case 'THAT_BAI':
          return AdminColors.error;
        default:
          return Colors.grey;
      }
    }

    if (isLocked) {
      return _buildStatusTag(
        statusOptions[currentStatus] ?? currentStatus,
        Colors.grey,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: getStatusColor(currentStatus).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: getStatusColor(currentStatus)),
      ),
      child: DropdownButton<String>(
        value: currentStatus,
        isExpanded: true,
        underline: const SizedBox(),
        isDense: true,
        style: GoogleFonts.montserrat(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: getStatusColor(currentStatus),
        ),
        items: statusOptions.entries.map((entry) {
          return DropdownMenuItem<String>(
            value: entry.key,
            child: Text(
              entry.value,
              style: GoogleFonts.montserrat(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: getStatusColor(entry.key),
              ),
            ),
          );
        }).toList(),
        onChanged: (newStatus) {
          if (newStatus != null && newStatus != currentStatus) {
            _handlePaymentStatusChange(orderId, newStatus);
          }
        },
      ),
    );
  }

  // 🎨 Order Status Dropdown
  Widget _buildOrderStatusDropdown(
    String currentStatus,
    String orderId,
    bool isLocked,
  ) {
    final statusOptions = {
      'DANG_CHO': 'Đang chờ',
      'DA_XAC_NHAN': 'Đã xác nhận',
      'DANG_GIAO': 'Đang giao',
      'DA_GIAO': 'Đã giao',
      'YEU_CAU_TRA_HANG': 'Yêu cầu trả hàng',
      'TRA_HANG_THANH_CONG': 'Trả hàng thành công',
      'TRA_HANG_THAT_BAI': 'Trả hàng thất bại',
      'DA_HUY': 'Đã hủy',
    };

    Color getStatusColor(String status) {
      switch (status) {
        case 'DANG_CHO':
          return AdminColors.warning;
        case 'DA_XAC_NHAN':
          return Colors.blue;
        case 'DANG_GIAO':
          return Colors.indigo;
        case 'DA_GIAO':
          return AdminColors.success;
        case 'YEU_CAU_TRA_HANG':
          return Colors.orange;
        case 'TRA_HANG_THANH_CONG':
          return Colors.teal;
        case 'TRA_HANG_THAT_BAI':
          return Colors.deepOrange;
        case 'DA_HUY':
          return AdminColors.error;
        default:
          return Colors.grey;
      }
    }

    if (isLocked) {
      return _buildStatusTag(
        statusOptions[currentStatus] ?? currentStatus,
        Colors.grey,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: getStatusColor(currentStatus).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: getStatusColor(currentStatus)),
      ),
      child: DropdownButton<String>(
        value: currentStatus,
        isExpanded: true,
        underline: const SizedBox(),
        isDense: true,
        style: GoogleFonts.montserrat(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: getStatusColor(currentStatus),
        ),
        items: statusOptions.entries.map((entry) {
          return DropdownMenuItem<String>(
            value: entry.key,
            child: Text(
              entry.value,
              style: GoogleFonts.montserrat(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: getStatusColor(entry.key),
              ),
            ),
          );
        }).toList(),
        onChanged: (newStatus) {
          if (newStatus != null && newStatus != currentStatus) {
            _handleOrderStatusChange(orderId, newStatus);
          }
        },
      ),
    );
  }

  // 🔄 Handle payment status change
  void _handlePaymentStatusChange(String orderId, String newStatus) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Xác nhận thay đổi',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Bạn có chắc muốn thay đổi trạng thái thanh toán?',
          style: GoogleFonts.montserrat(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Hủy',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await context.read<OrdersCubit>().updateOrderPaymentStatus(
                  orderId: orderId,
                  newPaymentStatus: newStatus,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ Cập nhật trạng thái thanh toán thành công',
                        style: GoogleFonts.montserrat(),
                      ),
                      backgroundColor: AdminColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '❌ Lỗi: ${e.toString()}',
                        style: GoogleFonts.montserrat(),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
            ),
            child: Text(
              'Xác nhận',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔄 Handle order status change
  void _handleOrderStatusChange(String orderId, String newStatus) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Xác nhận thay đổi',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Bạn có chắc muốn thay đổi trạng thái đơn hàng?',
          style: GoogleFonts.montserrat(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Hủy',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await context.read<OrdersCubit>().updateOrderStatusWithCashback(
                  orderId: orderId,
                  newStatus: newStatus,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ Cập nhật trạng thái đơn hàng thành công',
                        style: GoogleFonts.montserrat(),
                      ),
                      backgroundColor: AdminColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '❌ Lỗi: ${e.toString()}',
                        style: GoogleFonts.montserrat(),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
            ),
            child: Text(
              'Xác nhận',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: GoogleFonts.montserrat(
          fontSize: 12,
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
        fontWeight: FontWeight.w600,
        color: AdminColors.textSecondary,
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
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Table Header (giống real)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AdminColors.primary.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: _buildHeaderCell('Mã đơn')),
                Expanded(flex: 2, child: _buildHeaderCell('Khách hàng')),
                Expanded(flex: 2, child: _buildHeaderCell('Tổng tiền')),
                Expanded(flex: 2, child: _buildHeaderCell('Thanh toán')),
                Expanded(flex: 2, child: _buildHeaderCell('TT Thanh toán')),
                Expanded(flex: 2, child: _buildHeaderCell('TT Đơn hàng')),
                Expanded(flex: 2, child: _buildHeaderCell('Ngày đặt')),
                Expanded(flex: 1, child: _buildHeaderCell('Thao tác')),
              ],
            ),
          ),
          // Skeleton rows (10 hàng)
          ...List.generate(10, (index) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AdminColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 80, height: 16, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 100, height: 16, radius: 4),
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
                    flex: 2,
                    child: _buildSkeletonBox(width: 80, height: 20, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 80, height: 20, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 100, height: 16, radius: 4),
                  ),
                  Expanded(
                    flex: 1,
                    child: _buildSkeletonBox(width: 32, height: 32, radius: 4),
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
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  // 📭 Empty State
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: AdminColors.textHint),
            const SizedBox(height: 16),
            Text(
              'Không có đơn hàng nào',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ❌ Error State
  Widget _buildErrorState(String message) {
    return Container(
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 64, color: AdminColors.error),
            const SizedBox(height: 16),
            Text(
              'Có lỗi xảy ra',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AdminColors.error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: GoogleFonts.montserrat(color: AdminColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadOrdersFromCubit,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
