// lib/features/13_account/Profile/form_order/cubit/form_order_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/form_order_repository.dart';
import 'form_order_state.dart';

/// 🔄 Adapter Cubit
///
/// Cubit adapter để gọi OrderRepository với SWR pattern
/// Giữ nguyên interface cũ để không phá vỡ UI
class FormOrderCubit extends Cubit<FormOrderState> {
  final FormOrderRepository repository;
  static const int pageSize = 10;

  // 🔒 Track current filter state để validate responses (tránh race condition)
  String? _currentDateFilter;
  String? _currentStatusFilter;
  int? _currentPage;

  FormOrderCubit({required this.repository}) : super(FormOrderInitial()) {
    print('🎯 [FormOrderCubit] Initialized');
  }

  @override
  void emit(FormOrderState state) {
    print('🔔 [FormOrderCubit] State change: ${state.runtimeType}');
    if (state is FormOrderLoaded) {
      print('  → orders count: ${state.orders.length}');
      print('  → filter: ${state.dateFilter}/${state.statusFilter}');
    }
    super.emit(state);
  }

  /// 📊 Load customer orders with SWR pattern
  ///
  /// dateFilter: 'all', 'today', 'this_week', 'this_month'
  /// statusFilter: 'all', 'DANG_CHO', 'DA_XAC_NHAN', 'DANG_GIAO', 'DA_GIAO', 'DA_HUY'
  Future<void> loadOrders({
    required String dateFilter,
    required String statusFilter,
    int page = 0,
    int size = 10,
  }) async {
    try {
      // 🔒 Update tracking state
      _currentDateFilter = dateFilter;
      _currentStatusFilter = statusFilter;
      _currentPage = page;

      print('🔄 [FormOrderCubit] Loading orders...');
      print('  dateFilter: $dateFilter, statusFilter: $statusFilter');
      print('  page: $page, size: $size');

      // Show loading state
      emit(FormOrderLoading());

      // 🔄 Delegate to repository with SWR callback
      await repository.getOrders(
        dateFilter: dateFilter,
        statusFilter: statusFilter,
        page: page,
        size: size,
        onDataReceived: (pageData, {required isFromCache}) {
          // 🔒 Validate: Chỉ emit nếu filter chưa thay đổi (tránh race condition)
          if (!isClosed &&
              _currentDateFilter == dateFilter &&
              _currentStatusFilter == statusFilter &&
              _currentPage == page) {
            // 📦 Extract data from API response
            final content = pageData['content'] as List<dynamic>? ?? [];
            final totalElements = pageData['totalElements'] as int? ?? 0;
            final totalPages = pageData['totalPages'] as int? ?? 0;
            final currentPage = pageData['number'] as int? ?? 0;
            final isLastPage = pageData['last'] as bool? ?? true;
            final isFirstPage = pageData['first'] as bool? ?? true;

            print('📦 [FormOrderCubit] Received data:');
            print('  orders: ${content.length}, total: $totalElements');
            print(
              '  page: $currentPage/$totalPages, isFromCache: $isFromCache',
            );

            // ✅ Emit FormOrderLoaded state (adapter state)
            emit(
              FormOrderLoaded(
                orders: content,
                dateFilter: dateFilter,
                statusFilter: statusFilter,
                totalElements: totalElements,
                totalPages: totalPages,
                currentPage: currentPage,
                pageSize: size,
                isLastPage: isLastPage,
                isFirstPage: isFirstPage,
                isFromCache: isFromCache,
              ),
            );
          } else {
            print(
              '⚠️ [FormOrderCubit] Skipping emit - filter changed (dateFilter=$_currentDateFilter/$dateFilter, statusFilter=$_currentStatusFilter/$statusFilter, page=$_currentPage/$page)',
            );
          }
        },
      );
    } catch (e, stackTrace) {
      print('❌ [FormOrderCubit] Error: $e');
      print('📍 StackTrace: $stackTrace');
      emit(FormOrderError('Lỗi khi tải đơn hàng: ${e.toString()}'));
    }
  }

  /// 📄 Load next page (for infinite scroll)
  Future<void> loadMoreOrders() async {
    final currentState = state;
    if (currentState is! FormOrderLoaded || currentState.isLastPage) {
      print('⚠️ [FormOrderCubit] Cannot load more - isLastPage or wrong state');
      return;
    }

    final nextPage = currentState.currentPage + 1;

    // 🔒 Update tracking state for next page
    _currentPage = nextPage;

    print('🔄 [FormOrderCubit] Loading more orders - page $nextPage');

    // Emit loading more state
    emit(
      FormOrderLoadingMore(
        currentOrders: currentState.orders,
        dateFilter: currentState.dateFilter,
        statusFilter: currentState.statusFilter,
        totalElements: currentState.totalElements,
        currentPage: currentState.currentPage,
      ),
    );

    try {
      final statusFilter = currentState.statusFilter;
      final dateFilter = currentState.dateFilter;

      // 📝 Check if current tab is a review status
      if (statusFilter == 'CHUA_DANH_GIA' || statusFilter == 'DA_DANH_GIA') {
        // Load more review orders
        await repository.getMyOrdersByReviewStatus(
          reviewStatus: statusFilter,
          dateFilter: dateFilter,
          page: nextPage,
          size: pageSize,
          onDataReceived: (pageData, {required isFromCache}) {
            // 🔒 Validate: Chỉ emit nếu page chưa thay đổi (tránh race condition)
            if (!isClosed &&
                _currentDateFilter == dateFilter &&
                _currentStatusFilter == statusFilter &&
                _currentPage == nextPage) {
              try {
                final content = pageData['content'];
                final newOrders = content is List<dynamic>
                    ? content
                    : <dynamic>[];
                final totalElements = pageData['totalElements'] as int? ?? 0;
                final totalPages = pageData['totalPages'] as int? ?? 0;
                final isLastPage = pageData['last'] as bool? ?? true;
                final isFirstPage = pageData['first'] as bool? ?? true;

                print(
                  '📦 [FormOrderCubit] Loaded more review orders: ${newOrders.length}',
                );

                // ✅ Append new orders to existing list
                final updatedOrders = [...currentState.orders, ...newOrders];

                emit(
                  FormOrderLoaded(
                    orders: updatedOrders,
                    dateFilter: dateFilter,
                    statusFilter: statusFilter,
                    totalElements: totalElements,
                    totalPages: totalPages,
                    currentPage: nextPage,
                    pageSize: pageSize,
                    isLastPage: isLastPage,
                    isFirstPage: isFirstPage,
                    isFromCache: isFromCache,
                  ),
                );
              } catch (e) {
                print(
                  '❌ [FormOrderCubit] Error parsing more review orders: $e',
                );
                rethrow;
              }
            } else {
              print(
                '⚠️ [FormOrderCubit] Skipping loadMore emit - filter changed',
              );
            }
          },
        );
      } else {
        // Load more regular orders
        await repository.getOrders(
          dateFilter: dateFilter,
          statusFilter: statusFilter,
          page: nextPage,
          size: pageSize,
          onDataReceived: (pageData, {required isFromCache}) {
            // 🔒 Validate: Chỉ emit nếu page chưa thay đổi (tránh race condition)
            if (!isClosed &&
                _currentDateFilter == dateFilter &&
                _currentStatusFilter == statusFilter &&
                _currentPage == nextPage) {
              final newOrders = pageData['content'] as List<dynamic>? ?? [];
              final totalElements = pageData['totalElements'] as int? ?? 0;
              final totalPages = pageData['totalPages'] as int? ?? 0;
              final isLastPage = pageData['last'] as bool? ?? true;
              final isFirstPage = pageData['first'] as bool? ?? true;

              print(
                '📦 [FormOrderCubit] Loaded more orders: ${newOrders.length}',
              );

              // ✅ Append new orders to existing list
              final updatedOrders = [...currentState.orders, ...newOrders];

              emit(
                FormOrderLoaded(
                  orders: updatedOrders,
                  dateFilter: dateFilter,
                  statusFilter: statusFilter,
                  totalElements: totalElements,
                  totalPages: totalPages,
                  currentPage: nextPage,
                  pageSize: pageSize,
                  isLastPage: isLastPage,
                  isFirstPage: isFirstPage,
                  isFromCache: isFromCache,
                ),
              );
            } else {
              print(
                '⚠️ [FormOrderCubit] Skipping loadMore emit - filter changed',
              );
            }
          },
        );
      }
    } catch (e) {
      print('❌ [FormOrderCubit] Error loading more: $e');
      // Restore previous state on error
      emit(
        FormOrderLoaded(
          orders: currentState.orders,
          dateFilter: currentState.dateFilter,
          statusFilter: currentState.statusFilter,
          totalElements: currentState.totalElements,
          totalPages: currentState.totalPages,
          currentPage: currentState.currentPage,
          pageSize: currentState.pageSize,
          isLastPage: currentState.isLastPage,
          isFirstPage: currentState.isFirstPage,
          isFromCache: currentState.isFromCache,
        ),
      );
    }
  }

  /// 🗂️ Switch status filter
  Future<void> switchTab(String statusFilter) async {
    // 🔒 Bỏ check state để không chặn thao tác khi đang loading
    // Lấy dateFilter từ biến tracking thay vì từ state
    final dateFilter = _currentDateFilter ?? 'this_month'; // Default fallback

    print('🔄 [FormOrderCubit] Switching status filter to: $statusFilter');

    // 🔒 Cập nhật ngay lập tức để invalidate các request cũ đang chạy
    _currentStatusFilter = statusFilter;

    // 📝 Check if this is a review status tab
    if (statusFilter == 'CHUA_DANH_GIA' || statusFilter == 'DA_DANH_GIA') {
      // Load review orders using dedicated endpoint
      await loadOrdersByReviewStatus(
        reviewStatus: statusFilter,
        dateFilter: dateFilter,
        page: 0,
      );
    } else {
      // Load regular orders
      await loadOrders(
        dateFilter: dateFilter,
        statusFilter: statusFilter,
        page: 0,
      );
    }
  }

  /// 📅 Change date filter
  ///
  /// Convert old days format to new dateFilter format:
  /// - 0 → 'all'
  /// - 1 → 'today'
  /// - 7 → 'this_week'
  /// - 30 → 'this_month'
  Future<void> changeDaysFilter(String dateFilter) async {
    // 🔒 Bỏ check state để không chặn thao tác khi đang loading
    // Lấy statusFilter từ biến tracking thay vì từ state
    final statusFilter = _currentStatusFilter ?? 'all'; // Default fallback

    print('🔄 [FormOrderCubit] Changing date filter to: $dateFilter');

    // 🔒 Cập nhật ngay lập tức để invalidate các request cũ đang chạy
    _currentDateFilter = dateFilter;

    // 📝 Check if current tab is a review status
    if (statusFilter == 'CHUA_DANH_GIA' || statusFilter == 'DA_DANH_GIA') {
      // Load review orders with new date filter
      await loadOrdersByReviewStatus(
        reviewStatus: statusFilter,
        dateFilter: dateFilter,
        page: 0,
      );
    } else {
      // Load regular orders with new date filter
      await loadOrders(
        dateFilter: dateFilter,
        statusFilter: statusFilter,
        page: 0,
      );
    }
  }

  /// 📝 Load customer orders by review status (CHUA_DANH_GIA, DA_DANH_GIA)
  /// reviewStatus: 'CHUA_DANH_GIA' (delivered but not reviewed), 'DA_DANH_GIA' (has reviews)
  /// dateFilter: 'all', 'today', 'this_week', 'this_month'
  Future<void> loadOrdersByReviewStatus({
    required String reviewStatus,
    required String dateFilter,
    int page = 0,
    int size = 10,
  }) async {
    try {
      // 🔒 Update tracking state
      _currentDateFilter = dateFilter;
      _currentStatusFilter = reviewStatus; // Use reviewStatus as statusFilter
      _currentPage = page;

      print('🔄 [FormOrderCubit] Loading review orders...');
      print('  reviewStatus: $reviewStatus, dateFilter: $dateFilter');
      print('  page: $page, size: $size');

      // Show loading state
      emit(FormOrderLoading());

      // 🔄 Delegate to repository with SWR callback
      await repository.getMyOrdersByReviewStatus(
        reviewStatus: reviewStatus,
        dateFilter: dateFilter,
        page: page,
        size: size,
        onDataReceived: (pageData, {required isFromCache}) {
          // 🔒 Validate: Chỉ emit nếu filter chưa thay đổi (tránh race condition)
          if (!isClosed &&
              _currentDateFilter == dateFilter &&
              _currentStatusFilter == reviewStatus &&
              _currentPage == page) {
            try {
              print(
                '📦 [FormOrderCubit] Raw pageData type: ${pageData.runtimeType}',
              );
              print('📦 [FormOrderCubit] Raw pageData keys: ${pageData.keys}');

              // 📦 Extract data from API response with null safety
              final content = pageData['content'];
              print('📦 [FormOrderCubit] content type: ${content.runtimeType}');

              final contentList = content is List<dynamic>
                  ? content
                  : <dynamic>[];
              final totalElements = pageData['totalElements'] as int? ?? 0;
              final totalPages = pageData['totalPages'] as int? ?? 0;
              final currentPage = pageData['number'] as int? ?? 0;
              final isLastPage = pageData['last'] as bool? ?? true;
              final isFirstPage = pageData['first'] as bool? ?? true;

              print('📦 [FormOrderCubit] Received review orders:');
              print('  orders: ${contentList.length}, total: $totalElements');
              print(
                '  page: $currentPage/$totalPages, isFromCache: $isFromCache',
              );

              // ✅ Emit FormOrderLoaded state (using reviewStatus as statusFilter for compatibility)
              emit(
                FormOrderLoaded(
                  orders: contentList,
                  dateFilter: dateFilter,
                  statusFilter:
                      reviewStatus, // Use reviewStatus instead of statusFilter
                  totalElements: totalElements,
                  totalPages: totalPages,
                  currentPage: currentPage,
                  pageSize: size,
                  isLastPage: isLastPage,
                  isFirstPage: isFirstPage,
                  isFromCache: isFromCache,
                ),
              );
            } catch (e, stackTrace) {
              print('❌ [FormOrderCubit] Error parsing review orders data: $e');
              print('📍 StackTrace: $stackTrace');
              print('📍 PageData: $pageData');
              emit(
                FormOrderError(
                  'Lỗi khi parse dữ liệu đánh giá: ${e.toString()}',
                ),
              );
            }
          } else {
            print(
              '⚠️ [FormOrderCubit] Skipping emit - filter changed (dateFilter=$_currentDateFilter/$dateFilter, reviewStatus=$_currentStatusFilter/$reviewStatus, page=$_currentPage/$page)',
            );
          }
        },
      );
    } catch (e, stackTrace) {
      print('❌ [FormOrderCubit] Error loading review orders: $e');
      print('📍 StackTrace: $stackTrace');
      emit(FormOrderError('Lỗi khi tải đơn hàng đánh giá: ${e.toString()}'));
    }
  }

  /// 📄 Load order detail with cache (SWR from OrderRepository)
  Future<void> loadOrderDetail(String orderId) async {
    print('🔍 [FormOrderCubit] Loading order detail: $orderId');

    // 💾 Save current list state before navigating to detail
    final previousState = state is FormOrderLoaded
        ? state as FormOrderLoaded
        : null;

    // 🎯 Try to find order in current list state first (instant display!)
    Map<String, dynamic>? orderFromList;
    if (previousState != null && previousState.orders.isNotEmpty) {
      try {
        orderFromList = previousState.orders.firstWhere(
          (order) => order['id'] == orderId,
          orElse: () => <String, dynamic>{},
        );

        if (orderFromList != null && orderFromList.isNotEmpty) {
          print('✨ [FormOrderCubit] Found order in list - Instant display!');
          print('  Order: ${orderFromList['orderCode']}');
          // ✅ Emit immediately with data from list (like web!)
          emit(
            FormOrderDetailLoaded(
              order: orderFromList,
              previousListState: previousState,
            ),
          );
        } else {
          print('⚠️ [FormOrderCubit] Order not found in list');
          orderFromList = null;
        }
      } catch (e) {
        print('⚠️ [FormOrderCubit] Error finding order in list: $e');
        orderFromList = null;
      }
    }

    // 🔄 If no data from list, show loading skeleton
    if (orderFromList == null) {
      emit(FormOrderDetailLoading(previousListState: previousState));
    }

    // 🌐 Always fetch fresh data from API (background)
    try {
      final orderData = await repository.getOrderDetail(orderId);

      // 📝 Fetch statusHistory separately if not included
      if (orderData['statusHistory'] == null ||
          (orderData['statusHistory'] as List).isEmpty) {
        try {
          print('🔄 [FormOrderCubit] Fetching statusHistory separately...');
          final statusHistory = await repository.getOrderStatusHistory(orderId);
          orderData['statusHistory'] = statusHistory;
          print(
            '✅ [FormOrderCubit] StatusHistory fetched: ${statusHistory.length} items',
          );
        } catch (e) {
          print('⚠️ [FormOrderCubit] Failed to fetch statusHistory: $e');
          orderData['statusHistory'] = [];
        }
      }

      print(
        '✅ [FormOrderCubit] Order detail loaded: ${orderData['orderCode']}',
      );

      // Only emit if different from list data or we didn't have list data
      if (orderFromList == null || _hasOrderChanged(orderFromList, orderData)) {
        print('🔄 [FormOrderCubit] Data changed - Updating UI');
        emit(
          FormOrderDetailLoaded(
            order: orderData,
            previousListState: previousState,
          ),
        );
      } else {
        print('✨ [FormOrderCubit] Data unchanged - Using list cache');
      }
    } catch (e) {
      print('❌ [FormOrderCubit] Error loading detail: $e');
      // 🔄 Restore previous state on error (only if we don't have data displayed)
      if (orderFromList == null) {
        if (previousState != null) {
          emit(previousState);
        } else {
          emit(FormOrderError('Lỗi khi tải chi tiết: ${e.toString()}'));
        }
      }
      // If we have data from list, keep showing it despite API error
    }
  }

  /// 🔍 Check if order data has changed
  bool _hasOrderChanged(
    Map<String, dynamic> oldData,
    Map<String, dynamic> newData,
  ) {
    final fieldsToCheck = ['orderStatus', 'paymentStatus', 'totalPayment'];
    for (final field in fieldsToCheck) {
      if (oldData[field] != newData[field]) {
        return true;
      }
    }
    return false;
  }

  /// 🔙 Restore list state when navigating back from detail
  void restoreListState() {
    final currentState = state;
    if (currentState is FormOrderDetailLoaded &&
        currentState.previousListState != null) {
      print('🔙 [FormOrderCubit] Restoring previous list state');
      emit(currentState.previousListState!);
    } else if (currentState is FormOrderDetailLoading &&
        currentState.previousListState != null) {
      print('🔙 [FormOrderCubit] Restoring previous list state from loading');
      emit(currentState.previousListState!);
    } else {
      print('⚠️ [FormOrderCubit] No previous state to restore, reloading...');
      // Reload with default filters
      loadOrders(dateFilter: 'this_month', statusFilter: 'all', page: 0);
    }
  }
}
