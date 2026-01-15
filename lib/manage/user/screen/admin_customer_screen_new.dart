import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/BLoCPattern/blocs/customer/customer_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/customer/customer_state.dart';
import 'package:green_connect/BLoCPattern/core/mappers/status_mapper.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart'
    as api_user;
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';
import 'package:green_connect/manage/user/screen/customer_screen_state_manager.dart';

// Bảng màu
class _AdminColors {
  static const Color primary = Color(0xFF2196F3);
  static const Color background = Color(0xFFFAFAFA);
  static const Color white = Colors.white;
  static const Color border = Color(0xFFE0E0E0);

  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textHint = Color(0xFF999999);

  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
}

class AdminCustomerScreen extends StatefulWidget {
  const AdminCustomerScreen({super.key});

  @override
  State<AdminCustomerScreen> createState() => _AdminCustomerScreenState();
}

class _AdminCustomerScreenState extends State<AdminCustomerScreen> {
  final TextEditingController _searchController = TextEditingController();
  final LoggerService _logger = LoggerService();
  final CustomerScreenStateManager _stateManager = CustomerScreenStateManager();

  late StreamSubscription _refreshSubscription;

  bool _isFirstLoad = true;

  // Trạng thái tạm cho bộ lọc (chưa áp dụng) - Dùng String tiếng Việt
  String? _tempSelectedStatus;
  DateTimeRange? _tempSelectedDateRange;

  @override
  void initState() {
    super.initState();

    _logger.info('📍 [Customer Screen] Init', 'CUSTOMER_SCREEN');

    // Lắng nghe sự kiện refresh từ Detail Screen
    _refreshSubscription = _stateManager.onRefresh.listen((_) {
      _logger.info(
        '🔄 [Customer Screen] Refresh triggered từ Detail Screen',
        'CUSTOMER_SCREEN',
      );
      _loadDataFromStateManager();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isFirstLoad) {
      _handleNavigationLogic();
      _isFirstLoad = false;
    }
  }

  /// Xử lý logic navigation dựa trên extra flag
  void _handleNavigationLogic() {
    final extra = GoRouterState.of(context).extra;

    if (extra is Map<String, dynamic>) {
      final fromChild = extra['fromChild'] as bool? ?? false;

      if (fromChild) {
        _logger.info(
          '🔙 [Customer Screen] Quay lại từ Detail - Load data từ StateManager',
          'CUSTOMER_SCREEN',
        );
        _loadDataFromStateManager();
      } else {
        _logger.info(
          '🆕 [Customer Screen] Lần đầu vào - Load initial data',
          'CUSTOMER_SCREEN',
        );
        _loadInitialData();
      }
    } else {
      _logger.info(
        '🆕 [Customer Screen] No extra - Load initial data',
        'CUSTOMER_SCREEN',
      );
      _loadInitialData();
    }
  }

  /// Load dữ liệu ban đầu khi vào màn hình
  void _loadInitialData() {
    _logger.info(
      '📋 [Customer Screen] Loading initial customers...',
      'CUSTOMER_SCREEN',
    );
    context.read<CustomerCubit>().getCustomers();

    // Reset UI filters
    _tempSelectedStatus = null;
    _tempSelectedDateRange = null;
  }

  /// Restore UI state từ StateManager
  void _restoreUIFromStateManager() {
    // Restore UI filters
    final status = _stateManager.status;
    if (status != null) {
      _tempSelectedStatus = StatusMapper.toVietnamese(status);
    } else {
      // ✅ Khi không có filter status → hiển thị "Tất cả"
      _tempSelectedStatus = null; // null = "Tất cả" trong UI
    }

    // Restore date range
    if (_stateManager.startDate != null || _stateManager.endDate != null) {
      _tempSelectedDateRange = DateTimeRange(
        start: _stateManager.startDate ?? DateTime.now(),
        end: _stateManager.endDate ?? DateTime.now(),
      );
    } else {
      _tempSelectedDateRange = null;
    }

    // Restore search query
    _searchController.text = _stateManager.searchQuery ?? '';
  }

  /// Load data từ StateManager
  void _loadDataFromStateManager() {
    final hasFilters = _stateManager.hasActiveFilters();
    final page = _stateManager.currentPage;

    _logger.info(
      '🔄 [Customer Screen] Restoring state - Page: $page, HasFilters: $hasFilters',
      'CUSTOMER_SCREEN',
    );

    // Restore UI
    _restoreUIFromStateManager();

    // Load data với filters đã lưu
    if (hasFilters) {
      context.read<CustomerCubit>().filterCustomers(
        searchQuery: _stateManager.searchQuery,
        status: _stateManager.status,
        startDate: _stateManager.startDate,
        endDate: _stateManager.endDate,
        page: page,
      );
    } else {
      context.read<CustomerCubit>().getCustomers(page: page);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _refreshSubscription.cancel();
    super.dispose();
  }

  /// Navigate tới detail screen
  String _buildDetailUrl(String userId) {
    return '/manage/customers/$userId';
  }

  /// Lấy danh sách trạng thái cho Customer (không bao gồm Chờ kích hoạt)
  List<String> _getCustomerStatuses() {
    return [
      'Tất cả', // Option để load tất cả customer
      'Hoạt động',
      'Không hoạt động',
      // ❌ Không có 'Chờ kích hoạt' - chỉ dành cho Staff
    ];
  }

  // Gọi API tìm kiếm khi bấm Enter hoặc icon search
  void _performSearch() {
    final query = _searchController.text.trim();

    // ✅ Lấy giá trị filter hiện tại từ UI
    String? statusEnglish;
    if (_tempSelectedStatus != null && _tempSelectedStatus != 'Tất cả') {
      statusEnglish = StatusMapper.toEnglish(_tempSelectedStatus!);
    }

    _logger.info(
      '🔍 [Customer Screen] Searching: "$query" with filters - Status: $statusEnglish, DateRange: $_tempSelectedDateRange',
      'CUSTOMER_SCREEN',
    );

    // ✅ Kiểm tra xem có bất kỳ filter nào không (search, status, date)
    final hasAnyFilter =
        query.isNotEmpty ||
        statusEnglish != null ||
        _tempSelectedDateRange != null;

    if (!hasAnyFilter) {
      // Không có filter nào → Load tất cả
      context.read<CustomerCubit>().getCustomers(page: 0);

      _stateManager.saveState(
        page: 0,
        searchQuery: null,
        status: null,
        startDate: null,
        endDate: null,
      );

      _logger.info(
        '🔍 [Customer Screen] No filters, loading all customers',
        'CUSTOMER_SCREEN',
      );
    } else {
      // ✅ Có ít nhất 1 filter → Gọi filterCustomers với TẤT CẢ filter hiện tại
      context.read<CustomerCubit>().filterCustomers(
        searchQuery: query.isEmpty ? null : query,
        status: statusEnglish,
        startDate: _tempSelectedDateRange?.start,
        endDate: _tempSelectedDateRange?.end,
        page: 0,
      );

      _stateManager.saveState(
        page: 0,
        searchQuery: query.isEmpty ? null : query,
        status: statusEnglish,
        startDate: _tempSelectedDateRange?.start,
        endDate: _tempSelectedDateRange?.end,
      );

      _logger.info(
        '🔍 [Customer Screen] Searching with combined filters',
        'CUSTOMER_SCREEN',
      );
    }
  }

  // Áp dụng filter từ các dropdown/date picker
  void _applyFilters() {
    final query = _searchController.text.trim();

    // ✅ Convert Vietnamese status to English
    // Nếu _tempSelectedStatus = null hoặc "Tất cả" → không filter status
    String? statusEnglish;
    if (_tempSelectedStatus != null && _tempSelectedStatus != 'Tất cả') {
      statusEnglish = StatusMapper.toEnglish(_tempSelectedStatus!);
    }

    _logger.info(
      '🔽 [Customer Screen] Applying filters - Query: "$query", Status: $statusEnglish',
      'CUSTOMER_SCREEN',
    );

    // Gọi API
    context.read<CustomerCubit>().filterCustomers(
      searchQuery: query.isEmpty ? null : query,
      status: statusEnglish,
      startDate: _tempSelectedDateRange?.start,
      endDate: _tempSelectedDateRange?.end,
      page: 0,
    );

    // Lưu vào StateManager
    _stateManager.saveState(
      page: 0,
      searchQuery: query.isEmpty ? null : query,
      status: statusEnglish,
      startDate: _tempSelectedDateRange?.start,
      endDate: _tempSelectedDateRange?.end,
    );
  }

  // Xóa tất cả filter và load lại danh sách ban đầu
  void _clearAllFilters() {
    _logger.info(
      '🗑️ [Customer Screen] Clearing all filters',
      'CUSTOMER_SCREEN',
    );

    setState(() {
      _searchController.clear();
      _tempSelectedStatus = null;
      _tempSelectedDateRange = null;
    });

    _stateManager.reset();
    context.read<CustomerCubit>().clearFilters();
  }

  // Chuyển trang và lưu vào Singleton
  void _goToPage(int page) {
    _logger.info('📄 [Customer Screen] Go to page: $page', 'CUSTOMER_SCREEN');

    // Lưu state hiện tại
    _stateManager.saveState(
      page: page,
      searchQuery: _stateManager.searchQuery,
      status: _stateManager.status,
      startDate: _stateManager.startDate,
      endDate: _stateManager.endDate,
    );

    context.read<CustomerCubit>().goToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      currentRoute: '/manage/customers',
      pageTitle: 'Quản lý Khách hàng',
      child: BlocConsumer<CustomerCubit, CustomerState>(
        listener: (context, state) {
          if (state is CustomerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: _AdminColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          // Show loading skeleton ONLY on initial load
          if (state is CustomerLoading) {
            return _buildLoadingSkeleton();
          }

          // Get data from current state (Loaded or Refreshing)
          List<api_user.UserModel> customers;
          int totalElements;
          int totalPages;
          int currentPage;

          if (state is CustomerLoaded) {
            customers = state.customers;
            totalElements = state.totalElements;
            totalPages = state.totalPages;
            currentPage = state.currentPage;
          } else if (state is CustomerRefreshing) {
            // Giữ UI cũ + pagination khi đang refresh (chuyển trang)
            customers = state.currentCustomers;
            totalElements = state.totalElements;
            totalPages = state.totalPages;
            currentPage = state.currentPage;
          } else {
            customers = <api_user.UserModel>[];
            totalElements = 0;
            totalPages = 0;
            currentPage = 0;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            child: Column(
              children: [
                _buildHeader(totalElements),
                const SizedBox(height: 24),
                _buildSearchAndFilters(),
                const SizedBox(height: 20),
                _buildResponsiveBody(customers),
                const SizedBox(height: 20),
                if (totalPages > 1) _buildPagination(totalPages, currentPage),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      child: Column(
        children: [
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(
            5,
            (index) => Container(
              height: 60,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(int totalElements) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quản lý Khách hàng',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: _AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tổng số: $totalElements khách hàng',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                color: _AdminColors.textSecondary,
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
        color: _AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AdminColors.border),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onSubmitted: (_) => _performSearch(),
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo Tên, Email, SĐT...',
              // prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.search),
                onPressed: _performSearch,
                tooltip: 'Tìm kiếm',
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isSmallScreen = constraints.maxWidth < 768;

              if (isSmallScreen) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [_buildStatusDropdown()]),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          OutlinedButton.icon(
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: Text(
                              _tempSelectedDateRange == null
                                  ? 'Lọc theo ngày'
                                  : '${DateFormat('dd/MM/yy').format(_tempSelectedDateRange!.start)} - ${DateFormat('dd/MM/yy').format(_tempSelectedDateRange!.end)}',
                              style: GoogleFonts.plusJakartaSans(fontSize: 12),
                            ),
                            onPressed: () => _showDateRangePicker(context),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            icon: const Icon(
                              Icons.clear_all,
                              size: 16,
                              color: _AdminColors.error,
                            ),
                            label: const Text(
                              'Xóa tất cả',
                              style: TextStyle(color: _AdminColors.error),
                            ),
                            onPressed: _clearAllFilters,
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.check, size: 16),
                            label: const Text('Áp dụng'),
                            onPressed: _applyFilters,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _AdminColors.primary,
                              foregroundColor: _AdminColors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              } else {
                return Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildStatusDropdown(),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.calendar_today, size: 16),
                              label: Text(
                                _tempSelectedDateRange == null
                                    ? 'Lọc theo ngày'
                                    : '${DateFormat('dd/MM/yy').format(_tempSelectedDateRange!.start)} - ${DateFormat('dd/MM/yy').format(_tempSelectedDateRange!.end)}',
                              ),
                              onPressed: () => _showDateRangePicker(context),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              icon: const Icon(
                                Icons.clear_all,
                                size: 16,
                                color: _AdminColors.error,
                              ),
                              label: const Text(
                                'Xóa tất cả',
                                style: TextStyle(color: _AdminColors.error),
                              ),
                              onPressed: _clearAllFilters,
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.check, size: 16),
                              label: const Text('Áp dụng'),
                              onPressed: _applyFilters,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _AdminColors.primary,
                                foregroundColor: _AdminColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDropdown() {
    // ✅ Chỉ lấy trạng thái phù hợp với Customer: Tất cả, Hoạt động, Không hoạt động
    final statusList = _getCustomerStatuses();

    return SizedBox(
      width: 180,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Trạng thái',
          labelStyle: GoogleFonts.plusJakartaSans(fontSize: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          floatingLabelBehavior: FloatingLabelBehavior.always,
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            isDense: true,
            value: _tempSelectedStatus ?? 'Tất cả', // ✅ Default = Tất cả
            items: statusList.map((status) {
              return DropdownMenuItem<String>(
                value: status,
                child: Text(
                  status,
                  style: GoogleFonts.plusJakartaSans(fontSize: 12),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                // ✅ Nếu chọn "Tất cả" → set null để không filter
                _tempSelectedStatus = (value == 'Tất cả') ? null : value;
              });
            },
          ),
        ),
      ),
    );
  }

  Future<void> _showDateRangePicker(BuildContext context) async {
    DateTime? tempStartDate = _tempSelectedDateRange?.start;
    DateTime? tempEndDate = _tempSelectedDateRange?.end;

    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Chọn khoảng thời gian'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('Từ ngày'),
                    subtitle: Text(
                      tempStartDate != null
                          ? DateFormat('dd/MM/yyyy').format(tempStartDate!)
                          : 'Chưa chọn',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: tempStartDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        setStateDialog(() => tempStartDate = date);
                      }
                    },
                  ),
                  ListTile(
                    title: const Text('Đến ngày'),
                    subtitle: Text(
                      tempEndDate != null
                          ? DateFormat('dd/MM/yyyy').format(tempEndDate!)
                          : 'Chưa chọn',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: tempEndDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        setStateDialog(() => tempEndDate = date);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() => _tempSelectedDateRange = null);
                    Navigator.pop(context);
                  },
                  child: const Text('Xóa'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (tempStartDate != null && tempEndDate != null) {
                      setState(() {
                        _tempSelectedDateRange = DateTimeRange(
                          start: tempStartDate!,
                          end: tempEndDate!,
                        );
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Áp dụng'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildResponsiveBody(List<api_user.UserModel> customers) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) {
          return _buildCustomerListView(customers);
        } else {
          return _buildCustomerTable(customers);
        }
      },
    );
  }

  Widget _buildCustomerTable(List<api_user.UserModel> customers) {
    final columns = [
      {'label': 'Người dùng', 'flex': 3, 'align': 'left'},
      {'label': 'Liên hệ', 'flex': 3, 'align': 'left'},
      {'label': 'Trạng thái', 'flex': 2, 'align': 'center'},
      {'label': 'Ngày tạo', 'flex': 2, 'sortable': false, 'align': 'left'},
      {'label': 'Hành động', 'flex': 2, 'align': 'left'},
    ];
    return Container(
      decoration: BoxDecoration(
        color: _AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AdminColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: _AdminColors.background,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: _AdminColors.border)),
            ),
            child: Row(
              children: columns.asMap().entries.map((entry) {
                Map<String, dynamic> col = entry.value;
                return Expanded(
                  flex: col['flex'],
                  child: (col['sortable'] ?? false)
                      ? Row(
                          mainAxisAlignment: col['align'] == 'center'
                              ? MainAxisAlignment.center
                              : MainAxisAlignment.start,
                          children: [_buildHeaderCell(col['label'])],
                        )
                      : Align(
                          alignment: col['align'] == 'center'
                              ? Alignment.center
                              : Alignment.centerLeft,
                          child: _buildHeaderCell(col['label']),
                        ),
                );
              }).toList(),
            ),
          ),
          if (customers.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'Không có dữ liệu phù hợp.',
                style: GoogleFonts.plusJakartaSans(
                  color: _AdminColors.textSecondary,
                ),
              ),
            )
          else
            ...customers.map((customer) => _buildCustomerTableRow(customer)),
        ],
      ),
    );
  }

  Widget _buildCustomerTableRow(api_user.UserModel customer) {
    // Convert English status to Vietnamese for display
    final vietnameseStatus = StatusMapper.toVietnamese(customer.status);

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _AdminColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundImage: customer.avatarUrl != null
                      ? NetworkImage(customer.avatarUrl!)
                      : null,
                  radius: 20,
                  child: customer.avatarUrl == null
                      ? Text(customer.fullName[0].toUpperCase())
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    customer.fullName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.email,
                  style: GoogleFonts.plusJakartaSans(fontSize: 12),
                ),
                Text(
                  customer.phoneNumber ?? 'Chưa có SĐT',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: _AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(child: _buildStatusBadge(vietnameseStatus)),
          ),
          Expanded(
            flex: 2,
            child: Text(
              DateFormat(
                'dd/MM/yyyy',
              ).format(DateTime.parse(customer.createdAt)),
              style: GoogleFonts.plusJakartaSans(fontSize: 12),
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: IconButton(
                icon: const Icon(
                  Icons.settings_outlined,
                  size: 18,
                  color: _AdminColors.info,
                ),
                tooltip: 'Quản lý',
                onPressed: () => context.go(_buildDetailUrl(customer.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerListView(List<api_user.UserModel> customers) {
    if (customers.isEmpty) {
      return Center(
        child: Text(
          'Không có dữ liệu phù hợp.',
          style: GoogleFonts.plusJakartaSans(color: _AdminColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: customers.length,
      itemBuilder: (context, index) {
        final customer = customers[index];
        final vietnameseStatus = StatusMapper.toVietnamese(customer.status);

        return Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          color: _AdminColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: _AdminColors.border),
          ),
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundImage: customer.avatarUrl != null
                          ? NetworkImage(customer.avatarUrl!)
                          : null,
                      radius: 25,
                      child: customer.avatarUrl == null
                          ? Text(customer.fullName[0].toUpperCase())
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.fullName,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            customer.email,
                            style: GoogleFonts.plusJakartaSans(
                              color: _AdminColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusBadge(vietnameseStatus),
                  ],
                ),
                const Divider(height: 24),
                _buildInfoRow(
                  Icons.phone_outlined,
                  customer.phoneNumber ?? 'Chưa cập nhật',
                ),
                _buildInfoRow(
                  Icons.calendar_today_outlined,
                  'Ngày tạo: ${DateFormat('dd/MM/yyyy').format(DateTime.parse(customer.createdAt))}',
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.settings_outlined, size: 16),
                      label: const Text('Quản lý'),
                      onPressed: () => context.go(_buildDetailUrl(customer.id)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: _AdminColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String vietnameseStatus) {
    Color bgColor;
    Color textColor;

    // ✅ Customer chỉ có 3 trạng thái: ACTIVE, INACTIVE, BANNED
    // (Không có PENDING_ACTIVATION - chỉ dành cho Staff)
    if (vietnameseStatus.contains('Hoạt động')) {
      bgColor = _AdminColors.success.withOpacity(0.1);
      textColor = _AdminColors.success;
    } else if (vietnameseStatus.contains('Không hoạt động')) {
      bgColor = _AdminColors.warning.withOpacity(0.1);
      textColor = _AdminColors.warning;
    } else if (vietnameseStatus.contains('Bị cấm')) {
      bgColor = _AdminColors.error.withOpacity(0.1);
      textColor = _AdminColors.error;
    } else {
      // Default cho trạng thái không xác định
      bgColor = _AdminColors.textHint.withOpacity(0.1);
      textColor = _AdminColors.textHint;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        vietnameseStatus,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Text(
      text,
      style: GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.bold,
        fontSize: 14,
        color: _AdminColors.textSecondary,
      ),
    );
  }

  Widget _buildPagination(int totalPages, int currentPage) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Trang ${currentPage + 1} / $totalPages',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: _AdminColors.textSecondary,
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: currentPage > 0
                    ? () => _goToPage(currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              ..._buildPageNumbers(totalPages, currentPage),
              IconButton(
                onPressed: currentPage < totalPages - 1
                    ? () => _goToPage(currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPageNumbers(int totalPages, int currentPage) {
    List<Widget> pageWidgets = [];
    const int maxPagesToShow = 5;

    if (totalPages <= maxPagesToShow) {
      for (int i = 0; i < totalPages; i++) {
        pageWidgets.add(_buildPageNumber(i, currentPage));
      }
    } else {
      pageWidgets.add(_buildPageNumber(0, currentPage));
      if (currentPage > 2) {
        pageWidgets.add(const Text('...'));
      }

      int start = (currentPage - 1).clamp(1, totalPages - 2);
      int end = (currentPage + 1).clamp(1, totalPages - 2);

      if (currentPage < 2) {
        start = 1;
        end = 3;
      }
      if (currentPage > totalPages - 3) {
        start = totalPages - 4;
        end = totalPages - 2;
      }

      for (int i = start; i <= end; i++) {
        pageWidgets.add(_buildPageNumber(i, currentPage));
      }

      if (currentPage < totalPages - 3) {
        pageWidgets.add(const Text('...'));
      }
      pageWidgets.add(_buildPageNumber(totalPages - 1, currentPage));
    }

    return pageWidgets;
  }

  Widget _buildPageNumber(int page, int currentPage) {
    bool isCurrent = currentPage == page;
    return InkWell(
      onTap: () => _goToPage(page),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isCurrent ? _AdminColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${page + 1}',
          style: GoogleFonts.plusJakartaSans(
            color: isCurrent ? _AdminColors.white : _AdminColors.textPrimary,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
