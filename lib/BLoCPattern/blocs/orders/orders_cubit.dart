import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/logger_service.dart';
import 'orders_state.dart';

/// 📝 Orders Cubit
///
/// Quản lý state cho orders
/// Note: Uses FormOrderRepository from existing codebase
class OrdersCubit extends Cubit<OrdersState> {
  final dynamic _repository; // Will be FormOrderRepository
  final _logger = LoggerService();

  static const int _pageSize = 10;
  int _currentPage = 1;
  bool _hasMore = true;
  String? _statusFilter;
  int? _daysFilter;

  OrdersCubit({required dynamic repository})
    : _repository = repository,
      super(const OrdersInitial());

  /// Load orders with filters
  Future<void> loadOrders({String? status, int? daysFilter}) async {
    try {
      _logger.info('🔄 Loading orders...');
      emit(const OrdersLoading());

      _currentPage = 1;
      _hasMore = true;
      _statusFilter = status;
      _daysFilter = daysFilter;

      final result = await _repository.getOrders(
        status: status ?? 'all',
        daysFilter: daysFilter ?? 0,
      );

      final List<dynamic> orders = result['orders'] ?? [];

      if (orders.isEmpty) {
        _logger.warning('⚠️ No orders found');
        emit(const OrdersEmpty());
      } else {
        // Take first page
        final paginatedOrders = orders.take(_pageSize).toList();
        _logger.success('✅ Loaded ${orders.length} orders');

        emit(
          OrdersLoaded(
            orders: paginatedOrders,
            hasMore: orders.length > _pageSize,
            currentPage: _currentPage,
            statusFilter: status,
            daysFilter: daysFilter,
          ),
        );
        _hasMore = orders.length > _pageSize;
      }
    } catch (e, stackTrace) {
      _logger.error('❌ Error loading orders', e, stackTrace);
      emit(OrdersError(e.toString()));
    }
  }

  /// Load more orders (pagination)
  Future<void> loadMore() async {
    final currentState = state;
    if (currentState is! OrdersLoaded || !_hasMore) return;

    try {
      _logger.info('🔄 Loading more orders...');
      emit(
        OrdersLoadingMore(
          currentOrders: currentState.orders,
          currentPage: _currentPage,
        ),
      );

      _currentPage++;

      final result = await _repository.getOrders(
        status: _statusFilter ?? 'all',
        daysFilter: _daysFilter ?? 0,
      );

      final List<dynamic> allOrders = result['orders'] ?? [];
      final startIndex = (_currentPage - 1) * _pageSize;
      final endIndex = _currentPage * _pageSize;

      final moreOrders = allOrders.skip(startIndex).take(_pageSize).toList();

      if (moreOrders.isEmpty) {
        _logger.warning('⚠️ No more orders');
        _hasMore = false;
        emit(currentState.copyWith(hasMore: false));
      } else {
        _logger.success('✅ Loaded ${moreOrders.length} more orders');
        final updatedOrders = [...currentState.orders, ...moreOrders];
        emit(
          currentState.copyWith(
            orders: updatedOrders,
            hasMore: endIndex < allOrders.length,
            currentPage: _currentPage,
          ),
        );
        _hasMore = endIndex < allOrders.length;
      }
    } catch (e, stackTrace) {
      _logger.error('❌ Error loading more orders', e, stackTrace);
      _currentPage--;
      emit(currentState);
    }
  }

  /// Load order detail
  Future<void> loadOrderDetail(String orderId) async {
    try {
      _logger.info('🔄 Loading order detail: $orderId');
      emit(const OrderDetailLoading());

      final result = await _repository.getOrderDetails(orderId);

      if (result['success'] == true) {
        _logger.success('✅ Loaded order detail');
        emit(OrderDetailLoaded(result['data']));
      } else {
        _logger.error('❌ Failed to load order detail');
        emit(OrdersError(result['error'] ?? 'Không tìm thấy đơn hàng'));
      }
    } catch (e, stackTrace) {
      _logger.error('❌ Error loading order detail', e, stackTrace);
      emit(OrdersError(e.toString()));
    }
  }

  /// Switch status filter
  Future<void> switchStatus(String status) async {
    await loadOrders(status: status, daysFilter: _daysFilter);
  }

  /// Change days filter
  Future<void> changeDaysFilter(int days) async {
    await loadOrders(status: _statusFilter, daysFilter: days);
  }

  /// Refresh orders
  Future<void> refresh() async {
    await loadOrders(status: _statusFilter, daysFilter: _daysFilter);
  }

  /// Create new order
  Future<Map<String, dynamic>?> createOrder(
    Map<String, dynamic> orderData,
  ) async {
    try {
      _logger.info('📦 Creating order...');
      emit(const OrdersLoading());

      final result = await _repository.createOrder(orderData);

      if (result != null) {
        _logger.success('✅ Order created successfully');
        // Refresh orders list
        await loadOrders();
        return result;
      }

      throw Exception('Failed to create order');
    } catch (e, stackTrace) {
      _logger.error('❌ Error creating order', e, stackTrace);
      emit(OrdersError(e.toString()));
      return null;
    }
  }

  /// 💳 Create VNPay order (online payment)
  Future<Map<String, dynamic>?> createVnpayOrder(
    Map<String, dynamic> orderData,
  ) async {
    try {
      _logger.info('💳 Creating VNPay order...');
      emit(const OrdersLoading());

      final result = await _repository.createVnpayOrder(orderData);

      if (result != null) {
        _logger.success('✅ VNPay order created successfully');
        _logger.info('  Order ID: ${result['orderId']}');
        _logger.info('  Payment URL: ${result['paymentUrl']}');
        return result;
      }

      throw Exception('Failed to create VNPay order');
    } catch (e, stackTrace) {
      _logger.error('❌ Error creating VNPay order', e, stackTrace);
      emit(OrdersError(e.toString()));
      return null;
    }
  }

  /// 🔍 Check order payment status (for polling after VNPay redirect)
  Future<Map<String, dynamic>?> checkOrderPaymentStatus(String orderId) async {
    try {
      _logger.info('🔍 Checking payment status for order: $orderId');

      final result = await _repository.checkOrderPaymentStatus(orderId);

      if (result != null) {
        final paymentStatus = result['paymentStatus'];
        _logger.info('  Payment Status: $paymentStatus');
        return result;
      }

      throw Exception('Failed to check payment status');
    } catch (e, stackTrace) {
      _logger.error('❌ Error checking payment status', e, stackTrace);
      return null;
    }
  }

  /// 🔍 Check order payment status by orderCode (for VNPay vnp_TxnRef)
  Future<Map<String, dynamic>?> checkOrderPaymentStatusByCode(
    String orderCode,
  ) async {
    try {
      _logger.info('🔍 Checking payment status by orderCode: $orderCode');

      final result = await _repository.checkOrderPaymentStatusByCode(orderCode);

      if (result != null) {
        final paymentStatus = result['paymentStatus'];
        _logger.info('  Payment Status: $paymentStatus');
        return result;
      }

      throw Exception('Failed to check payment status');
    } catch (e, stackTrace) {
      _logger.error('❌ Error checking payment status by code', e, stackTrace);
      return null;
    }
  }

  /// 📊 Load admin orders with SWR pattern
  Future<void> loadAdminOrders({
    String dateFilter = 'all',
    String statusFilter = 'all',
    int page = 0,
    int size = 10,
  }) async {
    try {
      _logger.info('📊 Loading admin orders (SWR)...');
      _logger.info('  dateFilter: $dateFilter, statusFilter: $statusFilter');
      _logger.info('  page: $page, size: $size');

      // ✅ Emit loading first (will be replaced by cache if available)
      emit(const OrdersLoading());

      await _repository.getAdminOrders(
        dateFilter: dateFilter,
        statusFilter: statusFilter,
        page: page,
        size: size,
        onDataReceived:
            (Map<String, dynamic> data, {required bool isFromCache}) {
              _logger.info('📥 Received data - isFromCache: $isFromCache');

              final content = data['content'] as List<dynamic>? ?? [];
              final totalElements = data['totalElements'] as int? ?? 0;
              final totalPages = data['totalPages'] as int? ?? 0;
              final pageNumber = data['pageNumber'] as int? ?? 0;
              final pageSize = data['pageSize'] as int? ?? 10;
              final isLast = data['last'] as bool? ?? true;
              final isFirst = data['first'] as bool? ?? true;

              _logger.info('✅ Admin orders loaded');
              _logger.info('  Source: ${isFromCache ? "CACHE" : "API"}');
              _logger.info('  Total: $totalElements orders');
              _logger.info('  Page: $pageNumber/$totalPages');
              _logger.info('  Content: ${content.length} orders');

              if (content.isEmpty && page == 0) {
                emit(const OrdersEmpty());
              } else {
                emit(
                  AdminOrdersLoaded(
                    orders: content,
                    totalElements: totalElements,
                    totalPages: totalPages,
                    currentPage: pageNumber,
                    pageSize: pageSize,
                    isLastPage: isLast,
                    isFirstPage: isFirst,
                    dateFilter: dateFilter,
                    statusFilter: statusFilter,
                    isFromCache: isFromCache,
                  ),
                );
              }
            },
      );
    } catch (e, stackTrace) {
      _logger.error('❌ Error loading admin orders', e, stackTrace);
      emit(OrdersError(e.toString()));
    }
  }

  // Note: loadMoreAdminOrders removed - we use pagination buttons instead of infinite scroll

  // 🔍 Search mode tracking
  bool _isSearchMode = false;
  String _lastSearchKeyword = '';

  bool get isSearchMode => _isSearchMode;
  String get lastSearchKeyword => _lastSearchKeyword;

  /// 🔍 Search admin orders with SWR pattern
  Future<void> searchAdminOrders({
    required String keyword,
    required String tab,
    String dateFilter = 'all',
    int page = 0,
    int size = 10,
  }) async {
    try {
      _logger.info('🔍 Searching admin orders (SWR)...');
      _logger.info('  keyword: "$keyword", tab: $tab, dateFilter: $dateFilter');
      _logger.info('  page: $page, size: $size');

      // Track search mode
      _isSearchMode = true;
      _lastSearchKeyword = keyword;

      // ✅ ALWAYS emit loading first
      emit(const OrdersLoading());

      await _repository.searchAdminOrders(
        keyword: keyword,
        tab: tab,
        dateFilter: dateFilter,
        page: page,
        size: size,
        onDataReceived:
            (Map<String, dynamic> data, {required bool isFromCache}) {
              _logger.info(
                '📥 Received search data - isFromCache: $isFromCache',
              );

              final content = data['content'] as List<dynamic>? ?? [];
              final totalElements = data['totalElements'] as int? ?? 0;
              final totalPages = data['totalPages'] as int? ?? 0;
              final pageNumber = data['pageNumber'] as int? ?? 0;
              final pageSize = data['pageSize'] as int? ?? 10;
              final isLast = data['last'] as bool? ?? true;
              final isFirst = data['first'] as bool? ?? true;

              _logger.info('✅ Search results loaded');
              _logger.info('  Source: ${isFromCache ? "CACHE" : "API"}');
              _logger.info('  Total: $totalElements orders');
              _logger.info('  Page: $pageNumber/$totalPages');
              _logger.info('  Content: ${content.length} orders');

              if (content.isEmpty && page == 0) {
                emit(const OrdersEmpty());
              } else {
                emit(
                  AdminOrdersLoaded(
                    orders: content,
                    totalElements: totalElements,
                    totalPages: totalPages,
                    currentPage: pageNumber,
                    pageSize: pageSize,
                    isLastPage: isLast,
                    isFirstPage: isFirst,
                    dateFilter: dateFilter,
                    statusFilter: tab,
                    isFromCache: isFromCache,
                  ),
                );
              }
            },
      );
    } catch (e, stackTrace) {
      _logger.error('❌ Error searching admin orders', e, stackTrace);
      emit(OrdersError(e.toString()));
    }
  }

  /// Exit search mode
  void exitSearchMode() {
    _isSearchMode = false;
    _lastSearchKeyword = '';
    _logger.info('🚪 Exited search mode');
  }

  /// 🔄 Refresh admin orders
  Future<void> refreshAdminOrders({
    String? dateFilter,
    String? statusFilter,
  }) async {
    final currentState = state;
    if (currentState is AdminOrdersLoaded) {
      await loadAdminOrders(
        dateFilter: dateFilter ?? currentState.dateFilter,
        statusFilter: statusFilter ?? currentState.statusFilter,
        page: 0,
        size: currentState.pageSize,
      );
    } else {
      await loadAdminOrders(
        dateFilter: dateFilter ?? 'all',
        statusFilter: statusFilter ?? 'all',
      );
    }
  }

  /// 🗂️ Switch date filter
  Future<void> switchDateFilter(String dateFilter) async {
    final currentState = state;
    if (currentState is AdminOrdersLoaded) {
      await loadAdminOrders(
        dateFilter: dateFilter,
        statusFilter: currentState.statusFilter,
      );
    }
  }

  /// 🗂️ Switch status filter
  Future<void> switchStatusFilter(String statusFilter) async {
    final currentState = state;
    if (currentState is AdminOrdersLoaded) {
      await loadAdminOrders(
        dateFilter: currentState.dateFilter,
        statusFilter: statusFilter,
      );
    }
  }

  /// 🔄 Update order status with cashback (Admin) - With UI Lock
  Future<void> updateOrderStatusWithCashback({
    required String orderId,
    required String newStatus,
    String? note,
  }) async {
    final currentState = state;
    if (currentState is! AdminOrdersLoaded) {
      _logger.warning('⚠️ Cannot update: not in AdminOrdersLoaded state');
      return;
    }

    final currentFilter = currentState.statusFilter;

    try {
      _logger.info('🔄 Updating order status: $orderId -> $newStatus');
      _logger.info('  Current filter: $currentFilter');

      // 🔒 Lock UI for this order
      emit(currentState.copyWith(lockedOrderId: orderId));

      final result = await _repository.updateOrderStatusWithCashback(
        orderId: orderId,
        newStatus: newStatus,
        note: note,
      );

      if (result != null) {
        _logger.info('✅ Order status updated successfully');
        _logger.info('  New status: ${result['orderStatus']}');

        // 🔓 Unlock UI
        emit(currentState.copyWith(lockedOrderId: null));

        // 🔄 Reload with SWR - QUAN TRỌNG: Kiểm tra search mode để giữ trạng thái search
        if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
          _logger.info(
            '🔍 Reloading in SEARCH mode: keyword="$_lastSearchKeyword"',
          );
          await searchAdminOrders(
            keyword: _lastSearchKeyword,
            tab: currentFilter,
            dateFilter: currentState.dateFilter,
            page: currentState.currentPage,
            size: currentState.pageSize,
          );
        } else {
          _logger.info('📋 Reloading in NORMAL mode');
          await loadAdminOrders(
            dateFilter: currentState.dateFilter,
            statusFilter: currentFilter,
            page: currentState.currentPage,
            size: currentState.pageSize,
          );
        }
      }
    } catch (e, stackTrace) {
      _logger.error('❌ Error updating order status', e, stackTrace);

      // 🔓 Unlock UI on error
      if (state is AdminOrdersLoaded) {
        emit((state as AdminOrdersLoaded).copyWith(lockedOrderId: null));
      }
      rethrow;
    }
  }

  /// 💳 Update payment status (Admin) - With UI Lock
  Future<void> updateOrderPaymentStatus({
    required String orderId,
    required String newPaymentStatus,
    String? note,
  }) async {
    final currentState = state;
    if (currentState is! AdminOrdersLoaded) {
      _logger.warning('⚠️ Cannot update: not in AdminOrdersLoaded state');
      return;
    }

    final currentFilter = currentState.statusFilter;

    try {
      _logger.info('💳 Updating payment status: $orderId -> $newPaymentStatus');
      _logger.info('  Current filter: $currentFilter');

      // 🔒 Lock UI for this order
      emit(currentState.copyWith(lockedOrderId: orderId));

      final result = await _repository.updateOrderPaymentStatus(
        orderId: orderId,
        newPaymentStatus: newPaymentStatus,
        note: note,
      );

      if (result != null) {
        _logger.info('✅ Payment status updated successfully');
        _logger.info('  New payment status: ${result['paymentStatus']}');

        // 🔓 Unlock UI
        emit(currentState.copyWith(lockedOrderId: null));

        // 🔄 Reload with SWR - QUAN TRỌNG: Kiểm tra search mode để giữ trạng thái search
        if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
          _logger.info(
            '🔍 Reloading in SEARCH mode: keyword="$_lastSearchKeyword"',
          );
          await searchAdminOrders(
            keyword: _lastSearchKeyword,
            tab: currentFilter,
            dateFilter: currentState.dateFilter,
            page: currentState.currentPage,
            size: currentState.pageSize,
          );
        } else {
          _logger.info('📋 Reloading in NORMAL mode');
          await loadAdminOrders(
            dateFilter: currentState.dateFilter,
            statusFilter: currentFilter,
            page: currentState.currentPage,
            size: currentState.pageSize,
          );
        }
      }
    } catch (e, stackTrace) {
      _logger.error('❌ Error updating payment status', e, stackTrace);

      // 🔓 Unlock UI on error
      if (state is AdminOrdersLoaded) {
        emit((state as AdminOrdersLoaded).copyWith(lockedOrderId: null));
      }
      rethrow;
    }
  }

  /// 📱 Load customer orders with SWR pattern
  Future<void> loadMyOrders({
    String dateFilter = 'all',
    String statusFilter = 'all',
    int page = 0,
    int size = 20,
  }) async {
    try {
      _logger.info('📱 Loading my orders (SWR)...');
      _logger.info('  dateFilter: $dateFilter, statusFilter: $statusFilter');
      _logger.info('  page: $page, size: $size');

      // ✅ Emit loading first (will be replaced by cache if available)
      emit(const OrdersLoading());

      await _repository.getMyOrdersWithFilter(
        dateFilter: dateFilter,
        statusFilter: statusFilter,
        page: page,
        size: size,
        onDataReceived:
            (Map<String, dynamic> data, {required bool isFromCache}) {
              _logger.info('📥 Received data - isFromCache: $isFromCache');

              final content = data['content'] as List<dynamic>? ?? [];
              final totalElements = data['totalElements'] as int? ?? 0;
              final totalPages = data['totalPages'] as int? ?? 0;
              final pageNumber = data['pageNumber'] as int? ?? 0;
              final pageSize = data['pageSize'] as int? ?? 10;
              final isLast = data['last'] as bool? ?? true;
              final isFirst = data['first'] as bool? ?? true;

              _logger.info('✅ My orders loaded');
              _logger.info('  Source: ${isFromCache ? "CACHE" : "API"}');
              _logger.info('  Total: $totalElements orders');
              _logger.info('  Page: $pageNumber/$totalPages');
              _logger.info('  Content: ${content.length} orders');

              if (content.isEmpty && page == 0) {
                emit(const OrdersEmpty());
              } else {
                emit(
                  MyOrdersLoaded(
                    orders: content,
                    totalElements: totalElements,
                    totalPages: totalPages,
                    currentPage: pageNumber,
                    pageSize: pageSize,
                    isLastPage: isLast,
                    isFirstPage: isFirst,
                    dateFilter: dateFilter,
                    statusFilter: statusFilter,
                    isFromCache: isFromCache,
                  ),
                );
              }
            },
      );
    } catch (e, stackTrace) {
      _logger.error('❌ Error loading my orders', e, stackTrace);
      emit(OrdersError(e.toString()));
    }
  }

  /// 📄 Get order detail (for both admin and customer)
  Future<Map<String, dynamic>?> getOrderDetail(String orderId) async {
    try {
      _logger.info('📄 Getting order detail for ID: $orderId');

      final result = await _repository.getOrderDetail(orderId);

      _logger.success('✅ Order detail loaded');
      return result;
    } catch (e, stackTrace) {
      _logger.error('❌ Error getting order detail', e, stackTrace);
      return null;
    }
  }

  /// 🗑️ Cancel order (Customer) - Chỉ cho phép với đơn hàng DANG_CHO
  Future<bool> cancelOrder({
    required String orderId,
    required String reason,
  }) async {
    try {
      _logger.info('🗑️ Cancelling order: $orderId with reason: $reason');

      // Gọi repository để cancel order
      await _repository.cancelOrder(orderId, reason);

      _logger.success('✅ Order cancelled successfully: $orderId');

      // Refresh danh sách đơn hàng
      await refresh();

      return true;
    } catch (e, stackTrace) {
      _logger.error('❌ Error cancelling order', e, stackTrace);
      return false;
    }
  }

  /// ✅ Confirm order received (Customer) - Xác nhận đã nhận hàng
  /// Chỉ cho phép với đơn hàng DANG_GIAO
  Future<bool> confirmOrderReceived({required String orderId}) async {
    try {
      _logger.info('✅ Confirming order received: $orderId');

      // Gọi repository để xác nhận đã nhận hàng
      await _repository.confirmOrderReceived(orderId);

      _logger.success('✅ Order confirmed received: $orderId');

      // Refresh danh sách đơn hàng
      await refresh();

      return true;
    } catch (e, stackTrace) {
      _logger.error('❌ Error confirming order received', e, stackTrace);
      return false;
    }
  }

  /// Reset state
  void reset() {
    _currentPage = 1;
    _hasMore = true;
    _statusFilter = null;
    _daysFilter = null;
    emit(const OrdersInitial());
  }
}
