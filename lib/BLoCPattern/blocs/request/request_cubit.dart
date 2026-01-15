import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/request/request_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/request_responsitory.dart';

/// Order Request Cubit - Quản lý state yêu cầu đơn hàng với WSR Pattern
///
/// Xử lý:
/// - Create order request (tạo yêu cầu mới)
/// - Update order request (cập nhật yêu cầu)
/// - Get order request detail (lấy chi tiết yêu cầu)
/// - Load paginated requests with cache-first strategy
class OrderRequestCubit extends Cubit<OrderRequestState> {
  final OrderRequestRepository _repository;

  // ✅ State tracking (giống supplier - prevent cross-tab pollution)
  String _currentFilter = 'all';
  int _currentPage = 0;
  bool _isSearchMode = false;
  String _lastSearchKeyword = '';

  // ============================================
  // Getters - để UI có thể đọc trạng thái search
  // ============================================
  int get currentPage => _currentPage;
  String get currentFilter => _currentFilter;
  bool get isSearchMode => _isSearchMode;
  String get lastSearchKeyword => _lastSearchKeyword;

  OrderRequestCubit({required OrderRequestRepository repository})
    : _repository = repository,
      super(OrderRequestInitial());

  // ============================================
  // 🔍 SEARCH MODE MANAGEMENT
  // ============================================

  /// Enter search mode - gọi khi user bắt đầu search
  void enterSearchMode(String keyword) {
    _isSearchMode = true;
    _lastSearchKeyword = keyword;
    _currentPage = 0; // Reset về trang đầu khi search
    print('[RequestCubit] Entered search mode: "$keyword"');
  }

  /// Exit search mode - gọi khi user clear search
  void exitSearchMode() {
    _isSearchMode = false;
    _lastSearchKeyword = '';
    _currentPage = 0;
    print('[RequestCubit] Exited search mode');
  }

  /// Create new order request
  Future<void> createOrderRequest(CreateRequestRequest request) async {
    try {
      emit(OrderRequestCreating());

      final orderRequest = await _repository.createOrderRequest(request);

      emit(OrderRequestCreated(orderRequest));

      // Emit success để trigger reload
      await Future.delayed(const Duration(milliseconds: 100));
      emit(const OrderRequestOperationSuccess());
    } catch (e) {
      emit(OrderRequestError(e.toString()));
    }
  }

  /// Update existing order request
  Future<void> updateOrderRequest(
    String id,
    UpdateRequestRequest request,
  ) async {
    try {
      // ✅ 1. Lấy data hiện tại để giữ UI không bị trắng
      OrderRequestModel? currentData;
      if (state is OrderRequestLoaded) {
        currentData = (state as OrderRequestLoaded).request;
      } else if (state is OrderRequestUpdated) {
        currentData = (state as OrderRequestUpdated).request;
      }

      // ✅ 2. Emit Updating kèm data cũ
      if (currentData != null) {
        emit(OrderRequestUpdating(currentData));
      } else {
        emit(OrderRequestLoading()); // Fallback
      }

      // 3. Gọi API
      final orderRequest = await _repository.updateOrderRequest(id, request);

      // 4. Emit Updated với data mới
      emit(OrderRequestUpdated(orderRequest));

      // 5. Emit success signal
      await Future.delayed(const Duration(milliseconds: 100));
      emit(const OrderRequestOperationSuccess());

      // ✅ 6. Quay về Loaded để UI ổn định
      emit(OrderRequestLoaded(request: orderRequest, isFromCache: false));
    } catch (e) {
      emit(OrderRequestError(e.toString()));
    }
  }

  /// Get order request by ID with SWR pattern
  Future<void> getOrderRequestById(String id) async {
    try {
      emit(OrderRequestLoading());

      await _repository.getOrderRequestById(
        id,
        onDataReceived: (request, isFromCache) {
          if (!isClosed) {
            emit(
              OrderRequestLoaded(request: request, isFromCache: isFromCache),
            );
          }
        },
      );
    } catch (e) {
      emit(OrderRequestError(e.toString()));
    }
  }

  /// Reset state
  void reset() {
    emit(OrderRequestInitial());
  }

  /// Load paginated order requests by user ID with SWR pattern
  /// - userId: User ID to filter requests
  /// - status: Request status filter (null = all statuses)
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<void> loadOrderRequestsByUser({
    required String userId,
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    try {
      // ✅ WSR Pattern: KHÔNG emit loading trước
      // Repository sẽ tự emit cache qua callback onDataReceived (nếu có)
      // Sau đó mới fetch API và emit lại nếu data khác

      await _repository.getOrderRequestsByUser(
        userId: userId,
        status: status,
        page: page,
        size: size,
        onDataReceived: (pageData, isFromCache) {
          if (!isClosed) {
            emit(
              OrderRequestsPageLoaded(
                pageData: pageData,
                isFromCache: isFromCache,
              ),
            );
          }
        },
      );
    } catch (e) {
      emit(OrderRequestError(e.toString()));
    }
  }

  /// Load all order requests with filter (Admin/Customer Support)
  /// - filter: Filter type (all, DANG_XU_LY, HOAN_THANH)
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<void> loadAllOrderRequests({
    String filter = 'all',
    int page = 0,
    int size = 20,
  }) async {
    try {
      // ✅ Update state tracking
      _currentFilter = filter;
      _currentPage = page;
      _isSearchMode = false;
      _lastSearchKeyword = '';

      print('[RequestCubit] loadAllOrderRequests: filter=$filter, page=$page');

      // ✅ Emit Loading (giống supplier - để show skeleton nếu cache rỗng)
      emit(OrderRequestsPageLoading());

      await _repository.getAllOrderRequests(
        filter: filter,
        page: page,
        size: size,
        onDataReceived: (pageData, isFromCache) {
          // ✅ Validate before emit (prevent cross-tab pollution)
          if (!isClosed &&
              _currentFilter == filter &&
              _currentPage == page &&
              !_isSearchMode) {
            print(
              '✅ Emitting data - isFromCache: $isFromCache, filter=$filter, page=$page',
            );
            emit(
              OrderRequestsPageLoaded(
                pageData: pageData,
                isFromCache: isFromCache,
              ),
            );
          } else {
            print(
              '⚠️ Skipping emit - state changed (filter=$_currentFilter, page=$_currentPage, search=$_isSearchMode)',
            );
          }
        },
      );
    } catch (e) {
      emit(OrderRequestError(e.toString()));
    }
  }

  /// Search order requests by keyword (Admin/Customer Support)
  /// - keyword: Search keyword
  /// - filter: Filter type (all, DANG_XU_LY, HOAN_THANH)
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<void> searchOrderRequests({
    required String keyword,
    String filter = 'all',
    int page = 0,
    int size = 20,
  }) async {
    try {
      // ✅ Update state tracking
      _currentFilter = filter;
      _currentPage = page;
      _isSearchMode = true;
      _lastSearchKeyword = keyword;

      print(
        '[RequestCubit] searchOrderRequests: keyword="$keyword", filter=$filter, page=$page',
      );

      // ✅ Emit Loading (giống supplier)
      emit(OrderRequestsPageLoading());

      await _repository.searchOrderRequests(
        keyword: keyword,
        filter: filter,
        page: page,
        size: size,
        onDataReceived: (pageData, isFromCache) {
          // ✅ Validate before emit
          if (!isClosed &&
              _currentFilter == filter &&
              _currentPage == page &&
              _isSearchMode &&
              _lastSearchKeyword == keyword) {
            print('✅ Emitting search data - isFromCache: $isFromCache');
            emit(
              OrderRequestsPageLoaded(
                pageData: pageData,
                isFromCache: isFromCache,
              ),
            );
          } else {
            print('⚠️ Skipping emit - search state changed');
          }
        },
      );
    } catch (e) {
      emit(OrderRequestError(e.toString()));
    }
  }
}
