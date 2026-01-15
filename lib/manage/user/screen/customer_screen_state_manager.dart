import 'dart:async';

/// Singleton class để lưu trữ state của Customer Screen
/// Dùng để persist state khi navigate giữa danh sách và chi tiết
class CustomerScreenStateManager {
  // Singleton instance
  static final CustomerScreenStateManager _instance =
      CustomerScreenStateManager._internal();

  factory CustomerScreenStateManager() {
    return _instance;
  }

  CustomerScreenStateManager._internal();

  // =========================================================================
  // ==                          STATE FIELDS                               ==
  // =========================================================================

  /// Trang hiện tại (0-indexed)
  int currentPage = 0;

  /// Search query
  String? searchQuery;

  /// Status filter (English value: 'ACTIVE', 'INACTIVE', 'BANNED', 'PENDING_ACTIVATION')
  String? status;

  /// Start date filter
  DateTime? startDate;

  /// End date filter
  DateTime? endDate;

  // =========================================================================
  // ==                     STREAM COMMUNICATION                            ==
  // =========================================================================

  /// Stream để yêu cầu refresh
  /// Màn hình danh sách sẽ lắng nghe Stream này
  final _refreshController = StreamController<void>.broadcast();

  /// Stream để lắng nghe sự kiện refresh
  Stream<void> get onRefresh => _refreshController.stream;

  /// Gửi tín hiệu yêu cầu màn hình danh sách refresh
  void triggerRefresh() {
    print('✅ [CustomerStateManager] Refresh triggered!');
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
    DateTime? startDate,
    DateTime? endDate,
  }) {
    this.currentPage = page;
    this.searchQuery = searchQuery;
    this.status = status;
    this.startDate = startDate;
    this.endDate = endDate;
  }

  /// Reset về trạng thái mặc định
  void reset() {
    currentPage = 0;
    searchQuery = null;
    status = null;
    startDate = null;
    endDate = null;
  }

  /// Kiểm tra có filter nào đang active không
  bool hasActiveFilters() {
    return searchQuery != null ||
        status != null ||
        startDate != null ||
        endDate != null;
  }

  /// Copy state hiện tại
  CustomerScreenState copyState() {
    return CustomerScreenState(
      page: currentPage,
      searchQuery: searchQuery,
      status: status,
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Hủy StreamController khi không cần nữa
  /// (Thường không cần gọi vì Singleton sống suốt vòng đời app)
  void dispose() {
    _refreshController.close();
  }
}

/// Data class để hold state
class CustomerScreenState {
  final int page;
  final String? searchQuery;
  final String? status;
  final DateTime? startDate;
  final DateTime? endDate;

  CustomerScreenState({
    required this.page,
    this.searchQuery,
    this.status,
    this.startDate,
    this.endDate,
  });

  @override
  String toString() {
    return 'CustomerScreenState(page: $page, search: $searchQuery, status: $status, dateRange: $startDate ~ $endDate)';
  }
}
