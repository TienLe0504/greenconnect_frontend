// lib/features/13_account/Profile/form_order/cubit/form_order_state.dart

/// 🔄 Adapter State Pattern
///
/// States này giữ nguyên để không phá vỡ UI customer
/// Nhưng data bên trong đến từ MyOrdersLoaded (real state)

abstract class FormOrderState {}

class FormOrderInitial extends FormOrderState {}

// States cho danh sách đơn hàng
class FormOrderLoading extends FormOrderState {}

class FormOrderLoaded extends FormOrderState {
  final List<dynamic> orders;
  final String dateFilter; // 🔄 Changed from daysFilter to dateFilter
  final String statusFilter; // 🔄 Changed from selectedTab to statusFilter
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final bool isLastPage;
  final bool isFirstPage;
  final bool isFromCache; // 🔥 SWR flag

  FormOrderLoaded({
    required this.orders,
    required this.dateFilter,
    required this.statusFilter,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    this.pageSize = 20,
    this.isLastPage = false,
    this.isFirstPage = true,
    this.isFromCache = false,
  });

  /// Helper getter for backward compatibility
  bool get hasMore => !isLastPage;
  String get selectedTab => statusFilter; // Alias for old code
  int get totalOrders => totalElements; // Alias for old code

  FormOrderLoaded copyWith({
    List<dynamic>? orders,
    String? dateFilter,
    String? statusFilter,
    int? totalElements,
    int? totalPages,
    int? currentPage,
    int? pageSize,
    bool? isLastPage,
    bool? isFirstPage,
    bool? isFromCache,
  }) {
    return FormOrderLoaded(
      orders: orders ?? this.orders,
      dateFilter: dateFilter ?? this.dateFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      isLastPage: isLastPage ?? this.isLastPage,
      isFirstPage: isFirstPage ?? this.isFirstPage,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}

// State khi đang load thêm dữ liệu (infinite scroll)
class FormOrderLoadingMore extends FormOrderState {
  final List<dynamic> currentOrders;
  final String dateFilter;
  final String statusFilter;
  final int totalElements;
  final int currentPage;

  FormOrderLoadingMore({
    required this.currentOrders,
    required this.dateFilter,
    required this.statusFilter,
    required this.totalElements,
    required this.currentPage,
  });

  /// Helper getters for backward compatibility
  String get selectedTab => statusFilter;
  int get totalOrders => totalElements;
}

class FormOrderError extends FormOrderState {
  final String message;
  FormOrderError(this.message);
}

// States mới cho chi tiết đơn hàng
class FormOrderDetailLoading extends FormOrderState {
  final FormOrderLoaded? previousListState; // 💾 Lưu state list trước đó
  FormOrderDetailLoading({this.previousListState});
}

class FormOrderDetailLoaded extends FormOrderState {
  final Map<String, dynamic> order;
  final FormOrderLoaded? previousListState; // 💾 Lưu state list trước đó
  FormOrderDetailLoaded({required this.order, this.previousListState});
}
