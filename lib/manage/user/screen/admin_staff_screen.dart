import 'dart:async'; // THÊM MỚI: Import để sử dụng StreamSubscription

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/BLoCPattern/blocs/staff/staff_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/staff/staff_state.dart';
import 'package:green_connect/BLoCPattern/core/mappers/status_mapper.dart';
import 'package:green_connect/BLoCPattern/core/mappers/role_mapper.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart'
    as api_user;
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';
import 'package:green_connect/manage/user/screen/staff_screen_state_manager.dart';

// Bảng màu (Giữ nguyên)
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

class AdminStaffScreen extends StatefulWidget {
  const AdminStaffScreen({super.key});

  @override
  State<AdminStaffScreen> createState() => _AdminStaffScreenState();
}

class _AdminStaffScreenState extends State<AdminStaffScreen> {
  final TextEditingController _searchController = TextEditingController();
  final LoggerService _logger = LoggerService();
  final StaffScreenStateManager _stateManager = StaffScreenStateManager();

  // THÊM MỚI: Biến để giữ subscription, giúp chúng ta hủy khi không cần
  late StreamSubscription _refreshSubscription;

  // ✅ THÊM MỚI: Flag để đảm bảo logic navigation chỉ chạy một lần
  bool _isFirstLoad = true;

  // Trạng thái tạm cho bộ lọc (chưa áp dụng) - Dùng String tiếng Việt
  String? _tempSelectedStatus;
  List<String> _tempSelectedRoles = [];
  DateTimeRange? _tempSelectedDateRange;

  // ✅ THÊM MỚI: Track email đang được resend để hiển thị loading
  String? _resendingEmail;

  @override
  void initState() {
    super.initState();
    _logger.info('[Init State] AdminStaffScreen initialized', 'STAFF_SCREEN');

    // ✅ THÊM MỚI: Đăng ký lắng nghe ngay từ đầu
    _refreshSubscription = _stateManager.onRefresh.listen((_) {
      _logger.info(
        '🔔 [Listener] Received refresh signal. Reloading data from Singleton.',
        'STAFF_SCREEN',
      );
      // Khi có tín hiệu, gọi lại hàm load data
      _loadInitialData();
    });

    // ❌ XÓA: Không gọi _loadInitialData ở đây nữa
    // didChangeDependencies sẽ xử lý logic navigation và load data
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ✅ THÊM MỚI: Chỉ chạy logic navigation một lần khi widget được tạo
    if (_isFirstLoad) {
      _handleNavigationLogic();
      _isFirstLoad = false;
    }
  }

  /// ✅ THÊM MỚI: Xử lý logic navigation dựa trên extra flag
  void _handleNavigationLogic() {
    // Lấy state hiện tại của GoRouter
    final state = GoRouterState.of(context);

    // Kiểm tra xem có cờ `extra` hay không
    final extra = state.extra as Map<String, dynamic>?;
    final bool isNavigatingBackFromChild = extra?['fromChild'] == true;

    _logger.info(
      '🔄 [Navigation Logic] Navigating to StaffScreen. Is from child? $isNavigatingBackFromChild',
      'STAFF_SCREEN',
    );

    if (isNavigatingBackFromChild) {
      // TRƯỜNG HỢP 1: Quay lại từ trang con (detail/add)
      // => Không reset, giữ nguyên Singleton
      _logger.info(
        '✅ [Navigation Logic] Restoring state from Singleton.',
        'STAFF_SCREEN',
      );
    } else {
      // TRƯỜNG HỢP 2: Đến từ trang khác (menu, dashboard,...)
      // => Reset Singleton về trạng thái ban đầu
      _logger.info(
        '🔄 [Navigation Logic] Direct navigation detected. Resetting Singleton.',
        'STAFF_SCREEN',
      );
      _stateManager.reset();

      // Clear UI filters
      setState(() {
        _searchController.clear();
        _tempSelectedStatus = null;
        _tempSelectedRoles = [];
        _tempSelectedDateRange = null;
      });
    }

    // Dù reset hay không, vẫn luôn load dữ liệu
    _loadInitialData();
  }

  /// Load dữ liệu ban đầu khi vào màn hình
  void _loadInitialData() {
    final cubit = context.read<StaffCubit>();

    // Kiểm tra xem có state được lưu trong Singleton không
    if (_stateManager.hasActiveFilters() || _stateManager.currentPage > 0) {
      _logger.info(
        '[Load Initial] Restoring from Singleton: ${_stateManager.copyState()}',
        'STAFF_SCREEN',
      );

      // Restore UI từ Singleton
      _restoreUIFromStateManager();

      // Gọi API với params từ Singleton
      _loadDataFromStateManager();
    } else {
      // Load trang đầu tiên
      cubit.getNonCustomerUsers(page: 0, pageSize: 10);
    }
  }

  /// Restore UI state từ StateManager
  void _restoreUIFromStateManager() {
    setState(() {
      // Restore search query
      if (_stateManager.searchQuery != null) {
        _searchController.text = _stateManager.searchQuery!;
      } else {
        _searchController.clear();
      }

      // Restore status (English → Vietnamese)
      if (_stateManager.status != null) {
        _tempSelectedStatus = StatusMapper.toVietnamese(_stateManager.status!);
      } else {
        _tempSelectedStatus = null;
      }

      // Restore roles (English → Vietnamese)
      if (_stateManager.roles != null && _stateManager.roles!.isNotEmpty) {
        _tempSelectedRoles = _stateManager.roles!
            .map((role) => RoleMapper.toVietnamese(role))
            .toList();
      } else {
        _tempSelectedRoles = [];
      }

      // Restore date range
      if (_stateManager.startDate != null && _stateManager.endDate != null) {
        _tempSelectedDateRange = DateTimeRange(
          start: _stateManager.startDate!,
          end: _stateManager.endDate!,
        );
      } else {
        _tempSelectedDateRange = null;
      }
    });
  }

  /// Load data từ StateManager
  void _loadDataFromStateManager() {
    final cubit = context.read<StaffCubit>();

    if (_stateManager.hasActiveFilters()) {
      // Có filter, gọi filterUsers
      cubit.filterUsers(
        searchQuery: _stateManager.searchQuery,
        status: _stateManager.status,
        roles: _stateManager.roles,
        startDate: _stateManager.startDate,
        endDate: _stateManager.endDate,
        page: _stateManager.currentPage,
        pageSize: 10,
      );
    } else {
      // Không có filter, chỉ gọi với page
      cubit.getNonCustomerUsers(page: _stateManager.currentPage, pageSize: 10);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    // QUAN TRỌNG: Hủy đăng ký lắng nghe để tránh memory leak
    _refreshSubscription.cancel();
    super.dispose();
  }

  /// Navigate tới detail screen (không cần giữ query params)
  String _buildDetailUrl(String userId) {
    return '/manage/staff/$userId';
  }

  // Gọi API tìm kiếm khi bấm Enter hoặc icon search
  void _performSearch() {
    final query = _searchController.text.trim();
    final cubit = context.read<StaffCubit>();

    // ✅ Lấy giá trị filter hiện tại từ UI
    final englishRoles = _tempSelectedRoles
        .map((role) => RoleMapper.toEnglish(role))
        .where((role) => role.isNotEmpty)
        .toList();

    final englishStatus = _tempSelectedStatus != null
        ? StatusMapper.toEnglish(_tempSelectedStatus!)
        : null;

    _logger.info(
      '[Search] Searching: "$query" with filters - Status: $englishStatus, Roles: $englishRoles, DateRange: $_tempSelectedDateRange',
      'STAFF_SCREEN',
    );

    // ✅ Kiểm tra xem có bất kỳ filter nào không (search, status, roles, date)
    final hasAnyFilter =
        query.isNotEmpty ||
        englishStatus != null ||
        englishRoles.isNotEmpty ||
        _tempSelectedDateRange != null;

    if (!hasAnyFilter) {
      // Không có filter nào → Load tất cả
      cubit.getNonCustomerUsers(page: 0, pageSize: 10);

      _stateManager.saveState(
        page: 0,
        searchQuery: null,
        status: null,
        roles: null,
        startDate: null,
        endDate: null,
      );

      _logger.info('[Search] No filters, loading all staff', 'STAFF_SCREEN');
    } else {
      // ✅ Có ít nhất 1 filter → Gọi filterUsers với TẤT CẢ filter hiện tại
      cubit.filterUsers(
        searchQuery: query.isEmpty ? null : query,
        status: englishStatus,
        roles: englishRoles.isEmpty ? null : englishRoles,
        startDate: _tempSelectedDateRange?.start,
        endDate: _tempSelectedDateRange?.end,
        page: 0,
        pageSize: 10,
      );

      _stateManager.saveState(
        page: 0,
        searchQuery: query.isEmpty ? null : query,
        status: englishStatus,
        roles: englishRoles.isEmpty ? null : englishRoles,
        startDate: _tempSelectedDateRange?.start,
        endDate: _tempSelectedDateRange?.end,
      );

      _logger.info('[Search] Searching with combined filters', 'STAFF_SCREEN');
    }
  }

  // Áp dụng filter từ các dropdown/date picker
  void _applyFilters() {
    final query = _searchController.text.trim();

    // Convert Vietnamese roles to English
    final englishRoles = _tempSelectedRoles
        .map((role) => RoleMapper.toEnglish(role))
        .where((role) => role.isNotEmpty)
        .toList();

    // Convert Vietnamese status to English
    final englishStatus = _tempSelectedStatus != null
        ? StatusMapper.toEnglish(_tempSelectedStatus!)
        : null;

    context.read<StaffCubit>().filterUsers(
      searchQuery: query.isEmpty ? null : query,
      status: englishStatus,
      roles: englishRoles.isEmpty ? null : englishRoles,
      startDate: _tempSelectedDateRange?.start,
      endDate: _tempSelectedDateRange?.end,
      page: 0,
      pageSize: 10,
    );

    // Lưu vào Singleton
    _stateManager.saveState(
      page: 0,
      searchQuery: query.isEmpty ? null : query,
      status: englishStatus,
      roles: englishRoles.isEmpty ? null : englishRoles,
      startDate: _tempSelectedDateRange?.start,
      endDate: _tempSelectedDateRange?.end,
    );

    _logger.info('[Apply Filters] Filters applied', 'STAFF_SCREEN');
  }

  // Xóa tất cả filter và load lại danh sách ban đầu
  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _tempSelectedStatus = null;
      _tempSelectedRoles.clear();
      _tempSelectedDateRange = null;
    });

    // Load lại danh sách không có filter
    context.read<StaffCubit>().clearFilters();

    // Reset Singleton
    _stateManager.reset();

    _logger.info('[Clear Filters] All filters cleared', 'STAFF_SCREEN');
  }

  // Chuyển trang và lưu vào Singleton
  void _goToPage(int page) {
    final cubit = context.read<StaffCubit>();
    final currentState = cubit.state;

    // Gọi cubit để load data
    cubit.goToPage(page);

    // Lưu page mới vào Singleton (giữ nguyên filter hiện tại)
    if (currentState is StaffLoaded) {
      final filterState = currentState.filterState;

      _stateManager.saveState(
        page: page,
        searchQuery: filterState.searchQuery,
        status: filterState.status,
        roles: filterState.roles,
        startDate: filterState.startDate,
        endDate: filterState.endDate,
      );

      _logger.info('[Go To Page] Moving to page $page', 'STAFF_SCREEN');
    } else {
      // Không có filter state, chỉ cập nhật page
      _stateManager.saveState(page: page);
    }
  }

  Future<void> _resendInvitation(api_user.UserModel user) async {
    // ⚠️ Ngăn spam click - chỉ cho phép 1 resend tại 1 thời điểm
    if (_resendingEmail != null) return;

    setState(() {
      _resendingEmail = user.email;
    });

    _logger.info(
      '📨 [Resend Invitation] Sending to ${user.email}',
      'STAFF_SCREEN',
    );

    // ✅ Hiển thị loading overlay toàn màn hình để chặn mọi thao tác
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false, // Không cho đóng bằng click outside
        builder: (BuildContext context) {
          return PopScope(
            canPop: false, // Không cho back button đóng dialog
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _AdminColors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      'Đang gửi lời mời...',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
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

    // ✅ Gọi StaffCubit để resend activation (không throw exception)
    final invitationResponse = await context
        .read<StaffCubit>()
        .resendActivation(email: user.email);

    setState(() {
      _resendingEmail = null;
    });

    // ✅ Đóng loading dialog
    if (mounted) {
      Navigator.of(context).pop();
    }

    // ✅ Kiểm tra tokenSent để xác định thành công hay thất bại
    if (mounted) {
      if (invitationResponse.tokenSent) {
        // ✅ THÀNH CÔNG
        _logger.info(
          '✅ [Resend Invitation] Success - Token sent to ${user.email}',
          'STAFF_SCREEN',
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã gửi lại lời mời thành công đến ${user.email}',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.success,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        // ❌ THẤT BẠI
        _logger.error(
          '❌ [Resend Invitation] Failed - ${invitationResponse.message}',
          null,
          null,
          'STAFF_SCREEN',
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              invitationResponse.message.isNotEmpty
                  ? invitationResponse.message
                  : 'Không thể gửi lại lời mời. Vui lòng thử lại sau.',
              style: GoogleFonts.montserrat(),
            ),
            backgroundColor: _AdminColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  // =========================================================================
  // ==                DIALOG LỌC (GIỮ NGUYÊN TỪ CODE THAM KHẢO)           ==
  // =========================================================================
  Future<void> _showRoleFilterDialog(BuildContext context) async {
    List<String> tempSelectedRoles = List.from(_tempSelectedRoles);
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // Lấy danh sách vai trò staff bằng tiếng Việt
            final staffRoles = [
              'Quản trị viên',
              'Quản lý đơn hàng',
              'Quản lý sản phẩm',
              'Quản lý Marketing',
              'Hỗ trợ khách hàng',
              // 'Shipper',
            ];
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: _AdminColors.white,
              child: Container(
                width: MediaQuery.of(context).size.width > 768
                    ? 400
                    : MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxHeight: 500),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chọn vai trò',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: staffRoles.map((role) {
                            final isSelected = tempSelectedRoles.contains(role);
                            return CheckboxListTile(
                              value: isSelected,
                              onChanged: (bool? value) {
                                setDialogState(() {
                                  if (value == true) {
                                    tempSelectedRoles.add(role);
                                  } else {
                                    tempSelectedRoles.remove(role);
                                  }
                                });
                              },
                              title: Text(
                                role,
                                style: GoogleFonts.montserrat(fontSize: 13),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                              dense: true,
                              activeColor: _AdminColors.primary,
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() => _tempSelectedRoles.clear());
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            'Xóa bộ lọc',
                            style: GoogleFonts.montserrat(
                              color: _AdminColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(
                              () => _tempSelectedRoles = tempSelectedRoles,
                            );
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _AdminColors.primary,
                            foregroundColor: _AdminColors.white,
                          ),
                          child: Text(
                            'Áp dụng',
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showDateRangePicker(BuildContext context) async {
    DateTime? tempStartDate = _tempSelectedDateRange?.start;
    DateTime? tempEndDate = _tempSelectedDateRange?.end;

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: _AdminColors.white,
              child: Container(
                width: MediaQuery.of(context).size.width > 768
                    ? 500
                    : MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxHeight: 500),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chọn khoảng thời gian',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _AdminColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Từ ngày',
                                style: GoogleFonts.montserrat(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate:
                                        tempStartDate ?? DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime.now(),
                                  );
                                  if (picked != null) {
                                    setDialogState(() {
                                      tempStartDate = picked;
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: _AdminColors.border,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        tempStartDate != null
                                            ? DateFormat(
                                                'dd/MM/yyyy',
                                              ).format(tempStartDate!)
                                            : 'Chọn ngày',
                                        style: GoogleFonts.montserrat(
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Đến ngày',
                                style: GoogleFonts.montserrat(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: tempEndDate ?? DateTime.now(),
                                    firstDate: tempStartDate ?? DateTime(2020),
                                    lastDate: DateTime.now(),
                                  );
                                  if (picked != null) {
                                    setDialogState(() {
                                      tempEndDate = picked;
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: _AdminColors.border,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        tempEndDate != null
                                            ? DateFormat(
                                                'dd/MM/yyyy',
                                              ).format(tempEndDate!)
                                            : 'Chọn ngày',
                                        style: GoogleFonts.montserrat(
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            setDialogState(() {
                              tempStartDate = null;
                              tempEndDate = null;
                            });
                          },
                          child: Text(
                            'Xóa',
                            style: GoogleFonts.montserrat(
                              color: _AdminColors.error,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Hủy',
                            style: GoogleFonts.montserrat(
                              color: _AdminColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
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
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _AdminColors.primary,
                            foregroundColor: _AdminColors.white,
                          ),
                          child: const Text('Áp dụng'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =========================================================================
  // ==                PHẦN GIAO DIỆN CHÍNH                             ==
  // =========================================================================
  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      pageTitle: 'Quản lý Nhân viên',
      currentRoute: '/manage/staff',
      child: BlocConsumer<StaffCubit, StaffState>(
        listener: (context, state) {
          if (state is StaffError) {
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
          if (state is StaffLoading) {
            return _buildLoadingSkeleton();
          }

          // Get data from current state (Loaded or Refreshing)
          List<api_user.UserModel> users;
          int totalElements;
          int totalPages;
          int currentPage;

          if (state is StaffLoaded) {
            users = state.staff;
            totalElements = state.totalElements;
            totalPages = state.totalPages;
            currentPage = state.currentPage;
          } else if (state is StaffRefreshing) {
            // Giữ UI cũ + pagination khi đang refresh (chuyển trang)
            users = state.currentStaff;
            totalElements = state.totalElements;
            totalPages = state.totalPages;
            currentPage = state.currentPage;
          } else {
            users = <api_user.UserModel>[];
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
                _buildResponsiveBody(users),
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
              'Danh sách nhân viên',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tổng: $totalElements nhân viên',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: _AdminColors.textSecondary,
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => context.go('/manage/staff/add'),
          icon: const Icon(Icons.add, size: 16),
          label: Text(
            'Mời nhân viên',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _AdminColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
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
            onSubmitted: (_) => _performSearch(), // Trigger search on Enter
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo Tên, Email, SĐT...',
              // prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.search),
                onPressed: _performSearch, // Trigger search on icon click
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
                // Màn hình nhỏ: chia thành 2 hàng
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hàng 1: Dropdown filters
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildStatusDropdown(),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.people_outline, size: 16),
                            label: Text(
                              _tempSelectedRoles.isEmpty
                                  ? 'Vai trò'
                                  : 'Vai trò (${_tempSelectedRoles.length})',
                              style: GoogleFonts.montserrat(fontSize: 12),
                            ),
                            onPressed: () => _showRoleFilterDialog(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Hàng 2: Lọc theo ngày và Action buttons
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
                              style: GoogleFonts.montserrat(fontSize: 12),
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
                // Màn hình lớn: giữ nguyên 1 hàng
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
                              icon: const Icon(Icons.people_outline, size: 16),
                              label: Text(
                                _tempSelectedRoles.isEmpty
                                    ? 'Vai trò'
                                    : 'Vai trò (${_tempSelectedRoles.length})',
                              ),
                              onPressed: () => _showRoleFilterDialog(context),
                            ),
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
    final statusList = StatusMapper.getAllVietnamese();

    return SizedBox(
      width: 180,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Tất cả trạng thái',
          labelStyle: GoogleFonts.montserrat(fontSize: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          floatingLabelBehavior: FloatingLabelBehavior.always,
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _tempSelectedStatus,
            hint: Text('Tất cả', style: GoogleFonts.montserrat(fontSize: 12)),
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: _AdminColors.textPrimary,
            ),
            isDense: true,
            isExpanded: true,
            items: [
              DropdownMenuItem<String>(
                value: null,
                child: const Text('Tất cả'),
              ),
              ...statusList.map(
                (status) => DropdownMenuItem<String>(
                  value: status,
                  child: Text(status),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() => _tempSelectedStatus = value);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveBody(List<api_user.UserModel> users) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) {
          return _buildStaffListView(users);
        } else {
          return _buildStaffTable(users);
        }
      },
    );
  }

  Widget _buildStaffTable(List<api_user.UserModel> users) {
    final columns = [
      {'label': 'Người dùng', 'flex': 3, 'align': 'left'},
      {'label': 'Liên hệ', 'flex': 3, 'align': 'left'},
      {'label': 'Trạng thái', 'flex': 2, 'align': 'center'},
      {'label': 'Vai trò', 'flex': 3, 'align': 'left'},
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
          if (users.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'Không có dữ liệu phù hợp.',
                style: GoogleFonts.montserrat(
                  color: _AdminColors.textSecondary,
                ),
              ),
            )
          else
            ...users.map((user) => _buildStaffTableRow(user)),
        ],
      ),
    );
  }

  Widget _buildStaffTableRow(api_user.UserModel user) {
    // Convert English status to Vietnamese for display
    final vietnameseStatus = StatusMapper.toVietnamese(user.status);

    // Convert English roles to Vietnamese
    final vietnameseRoles = user.roles
        .map((role) => RoleMapper.toVietnamese(role))
        .join(', ');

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
                  backgroundImage: user.avatarUrl != null
                      ? NetworkImage(user.avatarUrl!)
                      : null,
                  radius: 20,
                  child: user.avatarUrl == null
                      ? Text(user.fullName[0].toUpperCase())
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    user.fullName,
                    style: GoogleFonts.montserrat(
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
                Text(user.email, style: GoogleFonts.montserrat(fontSize: 12)),
                Text(
                  user.phoneNumber ?? 'Chưa có SĐT',
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    color: _AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(child: _buildStatusBadgeFromString(vietnameseStatus)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              vietnameseRoles,
              style: GoogleFonts.montserrat(fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              DateFormat('dd/MM/yyyy').format(DateTime.parse(user.createdAt)),
              style: GoogleFonts.montserrat(fontSize: 12),
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.settings_outlined,
                      size: 18,
                      color: _AdminColors.info,
                    ),
                    tooltip: 'Quản lý',
                    onPressed: () => context.go(_buildDetailUrl(user.id)),
                  ),
                  // ✅ Nút gửi lại cho user status PENDING_ACTIVATION
                  if (user.status == 'PENDING_ACTIVATION')
                    IconButton(
                      icon: const Icon(
                        Icons.send_outlined,
                        size: 18,
                        color: _AdminColors.success,
                      ),
                      tooltip: 'Gửi lại lời mời',
                      onPressed: () => _resendInvitation(user),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffListView(List<api_user.UserModel> users) {
    if (users.isEmpty) {
      return Center(
        child: Text(
          'Không có dữ liệu phù hợp.',
          style: GoogleFonts.montserrat(color: _AdminColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        final vietnameseStatus = StatusMapper.toVietnamese(user.status);
        final vietnameseRoles = user.roles
            .map((role) => RoleMapper.toVietnamese(role))
            .join(', ');

        return Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          color: _AdminColors.white, // Nền trắng cho Card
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
                      backgroundImage: user.avatarUrl != null
                          ? NetworkImage(user.avatarUrl!)
                          : null,
                      radius: 25,
                      child: user.avatarUrl == null
                          ? Text(user.fullName[0].toUpperCase())
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            user.email,
                            style: GoogleFonts.montserrat(
                              color: _AdminColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusBadgeFromString(vietnameseStatus),
                  ],
                ),
                const Divider(height: 24),
                _buildInfoRow(
                  Icons.phone_outlined,
                  user.phoneNumber ?? 'Chưa cập nhật',
                ),
                _buildInfoRow(
                  Icons.verified_user_outlined,
                  'Vai trò: $vietnameseRoles',
                ),
                _buildInfoRow(
                  Icons.calendar_today_outlined,
                  'Ngày tạo: ${DateFormat('dd/MM/yyyy').format(DateTime.parse(user.createdAt))}',
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (user.status == 'PENDING_ACTIVATION')
                      TextButton.icon(
                        icon: const Icon(Icons.send_outlined, size: 16),
                        label: const Text('Gửi lại'),
                        style: TextButton.styleFrom(
                          foregroundColor: _AdminColors.success,
                        ),
                        onPressed: () => _resendInvitation(user),
                      ),
                    TextButton.icon(
                      icon: const Icon(Icons.settings_outlined, size: 16),
                      label: const Text('Quản lý'),
                      onPressed: () => context.go(_buildDetailUrl(user.id)),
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
            child: Text(text, style: GoogleFonts.montserrat(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadgeFromString(String status) {
    Color color;
    // Status is already in Vietnamese
    if (status.contains('Hoạt động')) {
      color = _AdminColors.success;
    } else if (status.contains('Không hoạt động')) {
      color = _AdminColors.warning;
    } else if (status.contains('Chờ kích hoạt')) {
      color = _AdminColors.info;
    } else {
      color = _AdminColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: GoogleFonts.montserrat(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Text(
      text,
      style: GoogleFonts.montserrat(
        fontSize: 11,
        fontWeight: FontWeight.w700,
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
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: _AdminColors.textSecondary,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: currentPage > 0
                    ? () => _goToPage(currentPage - 1)
                    : null,
              ),
              ..._buildPageNumbers(totalPages, currentPage),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: currentPage < totalPages - 1
                    ? () => _goToPage(currentPage + 1)
                    : null,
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isCurrent ? _AdminColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '${page + 1}',
          style: GoogleFonts.montserrat(
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            color: isCurrent ? _AdminColors.white : _AdminColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
