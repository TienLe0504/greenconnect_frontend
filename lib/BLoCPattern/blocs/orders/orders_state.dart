/// 📝 Orders State
///
/// States cho OrdersCubit - quản lý đơn hàng

abstract class OrdersState {
  const OrdersState();
}

/// Initial state
class OrdersInitial extends OrdersState {
  const OrdersInitial();
}

/// Loading state
class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

/// Loaded state with orders
class OrdersLoaded extends OrdersState {
  final List<dynamic> orders;
  final bool hasMore;
  final int currentPage;
  final String? statusFilter;
  final int? daysFilter;

  const OrdersLoaded({
    required this.orders,
    this.hasMore = true,
    this.currentPage = 1,
    this.statusFilter,
    this.daysFilter,
  });

  OrdersLoaded copyWith({
    List<dynamic>? orders,
    bool? hasMore,
    int? currentPage,
    String? statusFilter,
    int? daysFilter,
  }) {
    return OrdersLoaded(
      orders: orders ?? this.orders,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      statusFilter: statusFilter ?? this.statusFilter,
      daysFilter: daysFilter ?? this.daysFilter,
    );
  }
}

/// 📊 Admin Orders Loaded State (SWR Pattern)
class AdminOrdersLoaded extends OrdersState {
  final List<dynamic> orders;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final bool isLastPage;
  final bool isFirstPage;
  final String dateFilter;
  final String statusFilter;
  final bool isLoadingMore;
  final bool isFromCache; // 🔥 Track if data is from cache
  final String? lockedOrderId; // 🔒 Track locked order during update

  const AdminOrdersLoaded({
    required this.orders,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    this.pageSize = 20,
    this.isLastPage = false,
    this.isFirstPage = true,
    this.dateFilter = 'all',
    this.statusFilter = 'all',
    this.isLoadingMore = false,
    this.isFromCache = false, // Default: from API
    this.lockedOrderId, // Default: no lock
  });

  AdminOrdersLoaded copyWith({
    List<dynamic>? orders,
    int? totalElements,
    int? totalPages,
    int? currentPage,
    int? pageSize,
    bool? isLastPage,
    bool? isFirstPage,
    String? dateFilter,
    String? statusFilter,
    bool? isLoadingMore,
    bool? isFromCache,
    String? lockedOrderId,
  }) {
    return AdminOrdersLoaded(
      orders: orders ?? this.orders,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      isLastPage: isLastPage ?? this.isLastPage,
      isFirstPage: isFirstPage ?? this.isFirstPage,
      dateFilter: dateFilter ?? this.dateFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFromCache: isFromCache ?? this.isFromCache,
      lockedOrderId: lockedOrderId,
    );
  }
}

/// 📱 Customer Orders Loaded State (SWR Pattern)
class MyOrdersLoaded extends OrdersState {
  final List<dynamic> orders;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final bool isLastPage;
  final bool isFirstPage;
  final String dateFilter;
  final String statusFilter;
  final bool isLoadingMore;
  final bool isFromCache; // 🔥 Track if data is from cache

  const MyOrdersLoaded({
    required this.orders,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    this.pageSize = 20,
    this.isLastPage = false,
    this.isFirstPage = true,
    this.dateFilter = 'all',
    this.statusFilter = 'all',
    this.isLoadingMore = false,
    this.isFromCache = false, // Default: from API
  });

  MyOrdersLoaded copyWith({
    List<dynamic>? orders,
    int? totalElements,
    int? totalPages,
    int? currentPage,
    int? pageSize,
    bool? isLastPage,
    bool? isFirstPage,
    String? dateFilter,
    String? statusFilter,
    bool? isLoadingMore,
    bool? isFromCache,
  }) {
    return MyOrdersLoaded(
      orders: orders ?? this.orders,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      isLastPage: isLastPage ?? this.isLastPage,
      isFirstPage: isFirstPage ?? this.isFirstPage,
      dateFilter: dateFilter ?? this.dateFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}

/// Loading more orders
class OrdersLoadingMore extends OrdersState {
  final List<dynamic> currentOrders;
  final int currentPage;

  const OrdersLoadingMore({
    required this.currentOrders,
    required this.currentPage,
  });
}

/// Error state
class OrdersError extends OrdersState {
  final String message;

  const OrdersError(this.message);
}

/// Empty state
class OrdersEmpty extends OrdersState {
  const OrdersEmpty();
}

/// Order detail loading
class OrderDetailLoading extends OrdersState {
  const OrderDetailLoading();
}

/// Order detail loaded
class OrderDetailLoaded extends OrdersState {
  final Map<String, dynamic> orderDetail;

  const OrderDetailLoaded(this.orderDetail);
}
