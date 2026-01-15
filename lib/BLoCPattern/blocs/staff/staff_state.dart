import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

/// 👥 Staff State - Các trạng thái của quản lý nhân viên
///
/// State này lưu trữ:
/// - Danh sách staff
/// - Thông tin phân trang
/// - Các bộ lọc đang áp dụng
/// - Trạng thái loading/error

abstract class StaffState extends Equatable {
  const StaffState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Initial State
class StaffInitial extends StaffState {
  const StaffInitial();
}

/// ⏳ Loading State - Đang tải dữ liệu lần đầu (hiện skeleton)
class StaffLoading extends StaffState {
  const StaffLoading();
}

/// 🔄 Refreshing State - Đang refresh dữ liệu (không hiện skeleton)
class StaffRefreshing extends StaffState {
  final List<UserModel> currentStaff;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final StaffFilterState filterState;

  const StaffRefreshing({
    required this.currentStaff,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
    required this.filterState,
  });

  @override
  List<Object?> get props => [
    currentStaff,
    totalElements,
    totalPages,
    currentPage,
    pageSize,
    filterState,
  ];
}

/// ✅ Loaded State - Đã tải dữ liệu thành công
class StaffLoaded extends StaffState {
  final List<UserModel> staff;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final bool isLastPage;
  final StaffFilterState filterState;

  const StaffLoaded({
    required this.staff,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
    required this.isLastPage,
    required this.filterState,
  });

  @override
  List<Object?> get props => [
    staff,
    totalElements,
    totalPages,
    currentPage,
    pageSize,
    isLastPage,
    filterState,
  ];

  /// Copy with để giữ lại state hiện tại khi cập nhật
  StaffLoaded copyWith({
    List<UserModel>? staff,
    int? totalElements,
    int? totalPages,
    int? currentPage,
    int? pageSize,
    bool? isLastPage,
    StaffFilterState? filterState,
  }) {
    return StaffLoaded(
      staff: staff ?? this.staff,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      isLastPage: isLastPage ?? this.isLastPage,
      filterState: filterState ?? this.filterState,
    );
  }
}

/// ❌ Error State
class StaffError extends StaffState {
  final String message;
  final StaffFilterState? filterState;

  const StaffError({required this.message, this.filterState});

  @override
  List<Object?> get props => [message, filterState];
}

/// 📋 Staff Filter State - Lưu trữ các bộ lọc đang áp dụng
///
/// State này được giữ lại khi điều hướng đến các trang con
/// để user không mất dữ liệu đã lọc khi quay lại
class StaffFilterState extends Equatable {
  final String? searchQuery;
  final String?
  status; // English value: ACTIVE, INACTIVE, BANNED, PENDING_ACTIVATION
  final List<String>? roles; // English values: ADMIN, ORDER_MANAGER, etc.
  final DateTime? startDate;
  final DateTime? endDate;
  final String sortBy;
  final String sortDirection;

  const StaffFilterState({
    this.searchQuery,
    this.status,
    this.roles,
    this.startDate,
    this.endDate,
    this.sortBy = 'createdAt',
    this.sortDirection = 'DESC',
  });

  /// Check if có bộ lọc nào đang được áp dụng không
  bool get hasActiveFilters {
    return searchQuery != null && searchQuery!.isNotEmpty ||
        status != null ||
        roles != null && roles!.isNotEmpty ||
        startDate != null ||
        endDate != null;
  }

  /// Reset tất cả bộ lọc
  StaffFilterState reset() {
    return const StaffFilterState();
  }

  /// Copy with để cập nhật một phần filter
  StaffFilterState copyWith({
    String? searchQuery,
    String? status,
    List<String>? roles,
    DateTime? startDate,
    DateTime? endDate,
    String? sortBy,
    String? sortDirection,
    bool clearSearchQuery = false,
    bool clearStatus = false,
    bool clearRoles = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    return StaffFilterState(
      searchQuery: clearSearchQuery ? null : (searchQuery ?? this.searchQuery),
      status: clearStatus ? null : (status ?? this.status),
      roles: clearRoles ? null : (roles ?? this.roles),
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      sortBy: sortBy ?? this.sortBy,
      sortDirection: sortDirection ?? this.sortDirection,
    );
  }

  @override
  List<Object?> get props => [
    searchQuery,
    status,
    roles,
    startDate,
    endDate,
    sortBy,
    sortDirection,
  ];
}
