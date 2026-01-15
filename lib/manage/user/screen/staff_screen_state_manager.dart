import 'dart:async'; // THÊM MỚI: Import để sử dụng StreamController

/// Singleton class để lưu trữ state của Staff Screen
/// Dùng để persist state khi navigate giữa danh sách và chi tiết
class StaffScreenStateManager {
  // Singleton instance
  static final StaffScreenStateManager _instance =
      StaffScreenStateManager._internal();

  factory StaffScreenStateManager() {
    return _instance;
  }

  StaffScreenStateManager._internal();

  // =========================================================================
  // ==                          STATE FIELDS                               ==
  // =========================================================================

  /// Trang hiện tại (0-indexed)
  int currentPage = 0;

  /// Search query
  String? searchQuery;

  /// Status filter (English value: 'ACTIVE', 'INACTIVE')
  String? status;

  /// Roles filter (English values: ['ADMIN', 'ORDER_MANAGER', ...])
  List<String>? roles;

  /// Start date filter
  DateTime? startDate;

  /// End date filter
  DateTime? endDate;

  // =========================================================================
  // ==                     STREAM COMMUNICATION                            ==
  // =========================================================================

  /// THÊM MỚI: Kênh giao tiếp để yêu cầu refresh
  /// Màn hình danh sách sẽ lắng nghe Stream này
  final _refreshController = StreamController<void>.broadcast();

  /// Stream để lắng nghe sự kiện refresh
  Stream<void> get onRefresh => _refreshController.stream;

  /// Gửi tín hiệu yêu cầu màn hình danh sách refresh
  void triggerRefresh() {
    print('✅ [StateManager] Refresh triggered!');
    _refreshController.add(null);
  }

  // =========================================================================
  // ==                          METHODS                                    ==
  // =========================================================================

  /// Lưu state hiện tại
  void saveState({
    required int page,
    String? searchQuery,
    String? status,
    List<String>? roles,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    this.currentPage = page;
    this.searchQuery = searchQuery;
    this.status = status;
    this.roles = roles != null ? List<String>.from(roles) : null;
    this.startDate = startDate;
    this.endDate = endDate;
  }

  /// Reset về trạng thái mặc định
  void reset() {
    currentPage = 0;
    searchQuery = null;
    status = null;
    roles = null;
    startDate = null;
    endDate = null;
  }

  /// Kiểm tra có filter nào đang active không
  bool hasActiveFilters() {
    return searchQuery != null ||
        status != null ||
        (roles != null && roles!.isNotEmpty) ||
        startDate != null ||
        endDate != null;
  }

  /// Copy state hiện tại
  StaffScreenState copyState() {
    return StaffScreenState(
      page: currentPage,
      searchQuery: searchQuery,
      status: status,
      roles: roles != null ? List<String>.from(roles!) : null,
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// QUAN TRỌNG: Hủy StreamController khi không cần nữa
  /// (Thường không cần gọi vì Singleton sống suốt vòng đời app)
  void dispose() {
    _refreshController.close();
  }
}

/// Data class để hold state
class StaffScreenState {
  final int page;
  final String? searchQuery;
  final String? status;
  final List<String>? roles;
  final DateTime? startDate;
  final DateTime? endDate;

  StaffScreenState({
    required this.page,
    this.searchQuery,
    this.status,
    this.roles,
    this.startDate,
    this.endDate,
  });

  @override
  String toString() {
    return 'StaffScreenState(page: $page, search: $searchQuery, status: $status, roles: $roles, dateRange: $startDate ~ $endDate)';
  }
}
