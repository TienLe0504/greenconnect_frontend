import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';
import 'support_request_state.dart';

/// Support Request Cubit - Lắng nghe OrderRequestCubit và quản lý state cho UI
class SupportRequestCubit extends Cubit<SupportRequestState> {
  final OrderRequestCubit _orderRequestCubit;
  String _currentUserId = '';
  String? _currentStatus; // 'DANG_XU_LY' or 'HOAN_THANH' or null (all)
  int _currentPage = 0;
  final int _pageSize = 20;
  List<OrderRequestModel> _allRequests = [];
  StreamSubscription<OrderRequestState>? _orderRequestSubscription;

  // ✅ Thêm tracking để validate data đúng tab
  int _loadRequestId = 0; // ID của request hiện tại

  SupportRequestCubit({required OrderRequestCubit orderRequestCubit})
    : _orderRequestCubit = orderRequestCubit,
      super(SupportRequestInitial()) {
    // Lắng nghe OrderRequestCubit để auto-update
    _orderRequestSubscription = _orderRequestCubit.stream.listen((orderState) {
      // Auto-add request mới vào cache + UI
      if (orderState is OrderRequestCreated) {
        _addNewRequestToCache(orderState.request);
      }

      // Nhận page data từ OrderRequestCubit (WSR pattern)
      if (orderState is OrderRequestsPageLoaded) {
        _handlePageDataReceived(orderState);
      }
    });
  }

  /// Load requests cho tab hiện tại (WSR pattern)
  Future<void> loadRequestsForTab({
    required String userId,
    required String? status, // 'DANG_XU_LY' | 'HOAN_THANH' | null
  }) async {
    try {
      _currentUserId = userId;
      _currentStatus = status;
      _currentPage = 0;
      _allRequests = [];
      _loadRequestId++; // ✅ Tăng ID để invalidate các request cũ

      final currentRequestId = _loadRequestId;

      // ✅ WSR Pattern: Emit Initial để clear state cũ
      // Nếu có cache → listener sẽ emit Loaded ngay (không qua skeleton)
      // Nếu chưa có cache → UI show skeleton → listener emit Loaded sau khi API về
      emit(SupportRequestInitial());

      // Gọi OrderRequestCubit để load page data
      // Repository sẽ tự emit cache qua callback → OrderRequestCubit emit → listener nhận
      await _orderRequestCubit.loadOrderRequestsByUser(
        userId: userId,
        status: status,
        page: _currentPage,
        size: _pageSize,
      );

      // ✅ Kiểm tra nếu tab đã thay đổi → không xử lý data cũ
      if (currentRequestId != _loadRequestId) {
        print('⚠️ [SupportRequestCubit] Tab changed, ignoring old request');
        return;
      }

      // ✅ Listener sẽ tự động nhận OrderRequestsPageLoaded và emit SupportRequestLoaded
    } catch (e) {
      emit(SupportRequestError(e.toString()));
    }
  }

  /// Handle page data received từ OrderRequestCubit (được gọi từ listener)
  void _handlePageDataReceived(OrderRequestsPageLoaded orderState) {
    // ✅ Validate: Kiểm tra data có khớp với tab hiện tại không
    // Nếu data có content, kiểm tra status của item đầu tiên
    if (orderState.pageData.content.isNotEmpty) {
      final firstItemStatus = orderState.pageData.content.first.status;

      // Nếu đang ở tab cụ thể (không phải "all") và status không khớp → bỏ qua
      if (_currentStatus != null && firstItemStatus != _currentStatus) {
        print(
          '⚠️ [SupportRequestCubit] Data status ($firstItemStatus) does not match current tab ($_currentStatus), ignoring',
        );
        return;
      }
    }

    final currentState = state;

    // Nếu đang LoadingMore → append data
    if (currentState is SupportRequestLoadingMore) {
      _allRequests.addAll(orderState.pageData.content);
      emit(
        SupportRequestLoaded(
          requests: _allRequests,
          currentPage: _currentPage,
          hasMoreData: orderState.pageData.hasMore,
          isFromCache: orderState.isFromCache,
        ),
      );
    }
    // Nếu Initial hoặc state khác → load mới (page 0)
    else {
      _allRequests = List.from(orderState.pageData.content); // ✅ Copy list
      emit(
        SupportRequestLoaded(
          requests: _allRequests,
          currentPage: _currentPage,
          hasMoreData: orderState.pageData.hasMore,
          isFromCache: orderState.isFromCache,
        ),
      );
    }
  }

  /// Load more requests (infinite scroll)
  Future<void> loadMoreRequests() async {
    final currentState = state;
    if (currentState is! SupportRequestLoaded || !currentState.hasMoreData) {
      return;
    }

    try {
      _currentPage++;
      emit(SupportRequestLoadingMore(_allRequests));

      // Gọi OrderRequestCubit → listener sẽ nhận và append data
      await _orderRequestCubit.loadOrderRequestsByUser(
        userId: _currentUserId,
        status: _currentStatus,
        page: _currentPage,
        size: _pageSize,
      );

      // ✅ Listener sẽ tự động nhận OrderRequestsPageLoaded và append data
    } catch (e) {
      _currentPage--; // Rollback page
      emit(SupportRequestError(e.toString()));
    }
  }

  /// Auto-add request mới vào đầu danh sách (khi vừa tạo)
  void _addNewRequestToCache(OrderRequestModel newRequest) {
    final currentState = state;
    if (currentState is SupportRequestLoaded) {
      // Kiểm tra xem request mới có thuộc tab hiện tại không
      final matchesCurrentTab =
          _currentStatus == null || newRequest.status == _currentStatus;

      if (matchesCurrentTab) {
        // Thêm vào đầu danh sách
        _allRequests.insert(0, newRequest);
        emit(
          SupportRequestLoaded(
            requests: List.from(_allRequests),
            currentPage: _currentPage,
            hasMoreData: currentState.hasMoreData,
            isFromCache: false,
          ),
        );
      }
    }
  }

  /// Refresh current tab (WSR pattern)
  Future<void> refreshCurrentTab() async {
    if (_currentUserId.isEmpty) return;

    await loadRequestsForTab(userId: _currentUserId, status: _currentStatus);
  }

  @override
  Future<void> close() {
    _orderRequestSubscription?.cancel();
    return super.close();
  }
}
