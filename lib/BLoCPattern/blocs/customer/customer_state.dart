import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

/// 👥 Customer State - Các trạng thái của quản lý khách hàng
///
/// State này lưu trữ:
/// - Danh sách customers
/// - Thông tin phân trang
/// - Các bộ lọc đang áp dụng
/// - Trạng thái loading/error

abstract class CustomerState extends Equatable {
  const CustomerState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Initial State
class CustomerInitial extends CustomerState {
  const CustomerInitial();
}

/// ⏳ Loading State - Đang tải dữ liệu lần đầu (hiện skeleton)
class CustomerLoading extends CustomerState {
  const CustomerLoading();
}

/// 🔄 Refreshing State - Đang refresh dữ liệu (không hiện skeleton)
class CustomerRefreshing extends CustomerState {
  final List<UserModel> currentCustomers;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final CustomerFilterState filterState;

  const CustomerRefreshing({
    required this.currentCustomers,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
    required this.filterState,
  });

  @override
  List<Object?> get props => [
    currentCustomers,
    totalElements,
    totalPages,
    currentPage,
    pageSize,
    filterState,
  ];
}

/// ✅ Loaded State - Đã tải dữ liệu thành công
class CustomerLoaded extends CustomerState {
  final List<UserModel> customers;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final bool isLastPage;
  final CustomerFilterState filterState;

  const CustomerLoaded({
    required this.customers,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
    required this.isLastPage,
    required this.filterState,
  });

  @override
  List<Object?> get props => [
    customers,
    totalElements,
    totalPages,
    currentPage,
    pageSize,
    isLastPage,
    filterState,
  ];

  /// Copy with để giữ lại state hiện tại khi cập nhật
  CustomerLoaded copyWith({
    List<UserModel>? customers,
    int? totalElements,
    int? totalPages,
    int? currentPage,
    int? pageSize,
    bool? isLastPage,
    CustomerFilterState? filterState,
  }) {
    return CustomerLoaded(
      customers: customers ?? this.customers,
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
class CustomerError extends CustomerState {
  final String message;
  final CustomerFilterState? filterState;

  const CustomerError({required this.message, this.filterState});

  @override
  List<Object?> get props => [message, filterState];
}

/// 📋 Customer Filter State - Lưu trữ các bộ lọc đang áp dụng
///
/// State này được giữ lại khi điều hướng đến các trang con
/// để user không mất dữ liệu đã lọc khi quay lại
class CustomerFilterState extends Equatable {
  final String? searchQuery;
  final String?
  status; // English value: ACTIVE, INACTIVE, BANNED, PENDING_ACTIVATION
  final DateTime? startDate;
  final DateTime? endDate;
  final String sortBy;
  final String sortDirection;

  const CustomerFilterState({
    this.searchQuery,
    this.status,
    this.startDate,
    this.endDate,
    this.sortBy = 'createdAt',
    this.sortDirection = 'DESC',
  });

  /// Check if có bộ lọc nào đang được áp dụng không
  bool get hasActiveFilters {
    return searchQuery != null && searchQuery!.isNotEmpty ||
        status != null && status!.isNotEmpty ||
        startDate != null ||
        endDate != null;
  }

  /// Reset tất cả bộ lọc
  CustomerFilterState reset() {
    return const CustomerFilterState();
  }

  /// Copy with để cập nhật một phần filter
  CustomerFilterState copyWith({
    String? searchQuery,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    String? sortBy,
    String? sortDirection,
    bool clearSearchQuery = false,
    bool clearStatus = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    return CustomerFilterState(
      searchQuery: clearSearchQuery ? null : (searchQuery ?? this.searchQuery),
      status: clearStatus ? null : (status ?? this.status),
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
    startDate,
    endDate,
    sortBy,
    sortDirection,
  ];
}
