import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/suppliers_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/request_response/request_supplier.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/request_response/page_supplier.dart';

/// Suppliers Cubit - Quản lý state nhà cung cấp với SWR Pattern
///
/// Xử lý:
/// - Load suppliers từ API + Cache (SWR strategy)
/// - CRUD operations (Create, Update, Delete)
/// - Toggle active/inactive status
/// - Save/restore current page state
/// - Search functionality
class SuppliersCubit extends Cubit<SuppliersState> {
  final SuppliersRepository _repository;

  // ============================================
  // Page Tracking - để restore trang khi quay lại từ add/edit
  // ============================================
  int _currentPage = 0;
  String _currentFilter = 'all'; // 'all', 'active', 'inactive'
  bool _hasNavigatedAway = false; // Track nếu user đã navigate away (add/edit)

  // ============================================
  // Search Mode Tracking
  // ============================================
  bool _isSearchMode = false; // true khi đang search
  String _lastSearchKeyword = ''; // Lưu keyword cuối cùng

  // ============================================
  // Getters
  // ============================================
  int get currentPage => _currentPage;
  String get currentFilter => _currentFilter;
  bool get hasNavigatedAway => _hasNavigatedAway;
  bool get isSearchMode => _isSearchMode;
  String get lastSearchKeyword => _lastSearchKeyword;

  SuppliersCubit({required SuppliersRepository repository})
    : _repository = repository,
      super(SuppliersInitial());

  // ============================================
  // 🔄 PAGE STATE MANAGEMENT
  // ============================================

  /// Lưu current page & filter (khi navigate away)
  void savePageState({required int page, required String filter}) {
    _currentPage = page;
    _currentFilter = filter;
    _hasNavigatedAway = true;
    print(' [SuppliersCubit] Saved page state: page=$page, filter=$filter');
  }

  /// Clear page state (khi navigate to other menu)
  void clearPageState() {
    _currentPage = 0;
    _currentFilter = 'all';
    _hasNavigatedAway = false;
    _isSearchMode = false;
    _lastSearchKeyword = '';
    print(' [SuppliersCubit] Cleared page state');
  }

  /// Reset navigation flag (sau khi restore xong)
  void resetNavigationFlag() {
    _hasNavigatedAway = false;
    print('[SuppliersCubit] Reset navigation flag');
  }

  /// Enter search mode
  void enterSearchMode(String keyword) {
    _isSearchMode = true;
    _lastSearchKeyword = keyword;
    _currentPage = 0; // Reset về trang 1 khi search
    print(' [SuppliersCubit] Entered search mode: "$keyword"');
  }

  /// Exit search mode
  void exitSearchMode() {
    _isSearchMode = false;
    _lastSearchKeyword = '';
    _currentPage = 0;
    print(' [SuppliersCubit] Exited search mode');
  }

  // ============================================
  // 📦 LOAD SUPPLIERS WITH SWR PATTERN
  // ============================================

  /// Load suppliers với SWR strategy (cache-first + background revalidation)
  ///
  /// Filter: 'all', 'active', 'inactive'
  /// Strategy:
  /// 1. Emit cache data ngay lập tức (PaginatedSuppliersLoaded với isFromCache=true)
  /// 2. Gọi API trong background
  /// 3. So sánh data mới với cache
  /// 4. Nếu khác → emit data mới (PaginatedSuppliersLoaded với isFromCache=false)
  Future<void> loadSuppliersWithSWR({
    required String filter,
    required int page,
    required int size,
  }) async {
    print(
      '[SuppliersCubit] loadSuppliersWithSWR: filter=$filter, page=$page, size=$size',
    );

    _currentPage = page;
    _currentFilter = filter;
    _isSearchMode = false;
    _lastSearchKeyword = '';

    // Emit loading state
    emit(PaginatedSuppliersLoading());

    try {
      // Gọi repository với callback để nhận data từ cache VÀ API
      await _repository.getSuppliersWithCacheFirst(
        filter: filter,
        page: page,
        size: size,
        onDataReceived:
            (PageSupplierResponse pageData, {required bool isFromCache}) {
              print(
                ' [SuppliersCubit] Received data - isFromCache: $isFromCache, items: ${pageData.content.length}',
              );

              // Emit state với data mới (cache hoặc API)
              emit(
                PaginatedSuppliersLoaded(
                  suppliers: pageData.content,
                  currentPage: pageData.page,
                  totalPages: pageData.totalPages,
                  totalElements: pageData.totalElements,
                  pageSize: pageData.size,
                  hasNextPage: pageData.hasNextPage,
                  hasPreviousPage: pageData.hasPreviousPage,
                  isFromCache: isFromCache,
                ),
              );
            },
      );
    } catch (e) {
      print(' [SuppliersCubit] loadSuppliersWithSWR error: $e');
      emit(PaginatedSuppliersError(e.toString()));
    }
  }

  // ============================================
  // 🔍 SEARCH SUPPLIERS
  // ============================================

  /// Tìm kiếm suppliers với SWR strategy
  Future<void> searchSuppliers({
    required String keyword,
    required String filter,
    required int page,
    required int size,
  }) async {
    print(
      ' [SuppliersCubit] searchSuppliers: keyword="$keyword", filter=$filter',
    );

    _isSearchMode = true;
    _lastSearchKeyword = keyword;
    _currentPage = page;
    _currentFilter = filter;

    emit(PaginatedSuppliersLoading());

    try {
      await _repository.searchSuppliersWithCacheFirst(
        keyword: keyword,
        filter: filter,
        page: page,
        size: size,
        onDataReceived:
            (PageSupplierResponse pageData, {required bool isFromCache}) {
              print(
                ' [SuppliersCubit] Search received - isFromCache: $isFromCache, items: ${pageData.content.length}',
              );

              emit(
                PaginatedSuppliersLoaded(
                  suppliers: pageData.content,
                  currentPage: pageData.page,
                  totalPages: pageData.totalPages,
                  totalElements: pageData.totalElements,
                  pageSize: pageData.size,
                  hasNextPage: pageData.hasNextPage,
                  hasPreviousPage: pageData.hasPreviousPage,
                  isFromCache: isFromCache,
                ),
              );
            },
      );
    } catch (e) {
      print(' [SuppliersCubit] searchSuppliers error: $e');
      emit(PaginatedSuppliersError(e.toString()));
    }
  }

  // ============================================
  // ➕ CREATE SUPPLIER
  // ============================================

  Future<void> createSupplier(CreateSupplierRequest request) async {
    print('➕ [SuppliersCubit] createSupplier: ${request.name}');

    emit(SupplierCreating());

    try {
      final supplier = await _repository.createSupplier(request);
      print('✅ [SuppliersCubit] Supplier created: ${supplier.id}');

      // ✅ Emit success để trigger SWR reload trong list screen (giống category)
      emit(const SupplierOperationSuccess());

      print('[SuppliersCubit] Emitted SupplierOperationSuccess');
    } catch (e) {
      print('❌ [SuppliersCubit] createSupplier error: $e');
      emit(SupplierOperationError('Lỗi khi tạo nhà cung cấp: $e'));
    }
  }

  // ============================================
  // ✏️ UPDATE SUPPLIER
  // ============================================

  Future<void> updateSupplier(String id, UpdateSupplierRequest request) async {
    print('✏️ [SuppliersCubit] updateSupplier: $id');

    emit(SupplierUpdating());

    try {
      final supplier = await _repository.updateSupplier(id, request);
      print('✅ [SuppliersCubit] Supplier updated: ${supplier.id}');

      // ✅ Emit success để trigger SWR reload trong list screen (giống category)
      emit(const SupplierOperationSuccess());

      print('[SuppliersCubit] Emitted SupplierOperationSuccess');
    } catch (e) {
      print('❌ [SuppliersCubit] updateSupplier error: $e');
      emit(SupplierOperationError('Lỗi khi cập nhật nhà cung cấp: $e'));
    }
  }

  // ============================================
  // 🗑️ DELETE SUPPLIER
  // ============================================

  Future<void> deleteSupplier(String id) async {
    print('🗑️ [SuppliersCubit] deleteSupplier: $id');

    emit(SupplierDeleting());

    try {
      await _repository.deleteSupplier(id);
      print('✅ [SuppliersCubit] Supplier deleted: $id');

      // ✅ Emit success để trigger SWR reload trong list screen
      emit(const SupplierOperationSuccess());

      print('[SuppliersCubit] Emitted SupplierOperationSuccess');
    } catch (e) {
      print('❌ [SuppliersCubit] deleteSupplier error: $e');
      emit(SupplierOperationError('Lỗi khi xóa nhà cung cấp: $e'));
    }
  }

  // ============================================
  // 🔄 TOGGLE SUPPLIER STATUS (Optimistic Update)
  // ============================================

  Future<void> toggleSupplierStatus(String supplierId, bool newStatus) async {
    print(' [SuppliersCubit] toggleSupplierStatus: $supplierId -> $newStatus');

    final currentState = state;
    if (currentState is! PaginatedSuppliersLoaded) {
      print(
        ' [SuppliersCubit] Cannot toggle: not in PaginatedSuppliersLoaded state',
      );
      return;
    }

    // ===== STEP 1: OPTIMISTIC UPDATE =====
    // Lock UI của supplier đang toggle
    emit(currentState.copyWith(lockedSupplierId: supplierId));

    // Tìm supplier trong list hiện tại
    final supplierIndex = currentState.suppliers.indexWhere(
      (s) => s.id == supplierId,
    );
    if (supplierIndex == -1) {
      print(' [SuppliersCubit] Supplier not found in current list');
      emit(currentState.copyWith(lockedSupplierId: null));
      return;
    }

    final oldStatus = currentState.suppliers[supplierIndex].isActive;
    final oldFilter = _currentFilter;

    print(
      '   oldStatus: $oldStatus, newStatus: $newStatus, filter: $oldFilter',
    );

    // ===== STEP 2: CALL API =====
    try {
      await _repository.toggleSupplierStatus(supplierId, newStatus);
      print(' [SuppliersCubit] Toggle API success');

      // ===== STEP 3: UPDATE CACHE =====
      if (oldFilter == 'all') {
        // Tab "all": Update status trong cache
        await _repository.updateSupplierInCache(
          filter: 'all',
          supplierId: supplierId,
          newIsActive: newStatus,
        );
        print(' [SuppliersCubit] Updated status in cache (tab all)');
      } else {
        // Tab "active"/"inactive": Remove khỏi cache của tab hiện tại
        await _repository.removeItemFromCache(
          filter: oldFilter,
          supplierId: supplierId,
        );
        print('✅ [SuppliersCubit] Removed from cache (tab $oldFilter)');
      }

      // ✅ QUAN TRỌNG: Update detail cache để edit screen hiện đúng data
      await _repository.updateSupplierDetailCache(supplierId, newStatus);
      print(' [SuppliersCubit] Updated detail cache for supplier $supplierId');

      // ===== STEP 4: RELOAD WITH SWR =====
      // ✅ Check search mode trước khi reload (giống products)
      if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
        print(
          '🔍 [SuppliersCubit] Reload search results: "$_lastSearchKeyword"',
        );
        await searchSuppliers(
          keyword: _lastSearchKeyword,
          filter: oldFilter,
          page: _currentPage,
          size: 20, // itemsPerPage constant từ list screen
        );
      } else {
        print('📋 [SuppliersCubit] Reload normal list');
        await loadSuppliersWithSWR(
          filter: oldFilter,
          page: _currentPage,
          size: 20, // itemsPerPage constant từ list screen
        );
      }
    } catch (e) {
      print(' [SuppliersCubit] toggleSupplierStatus error: $e');

      // Rollback: Emit lại state cũ (không lock, không thay đổi)
      emit(currentState.copyWith(lockedSupplierId: null));
      emit(SupplierOperationError('Lỗi khi cập nhật trạng thái: $e'));
    }
  }

  // ============================================
  // 🗑️ CLEAR CACHE
  // ============================================

  Future<void> clearCache() async {
    print('🗑️ [SuppliersCubit] clearCache');
    try {
      await _repository.clearCache();
      print('✅ [SuppliersCubit] All supplier cache cleared');
    } catch (e) {
      print('❌ [SuppliersCubit] clearCache error: $e');
    }
  }

  Future<void> clearCacheForFilter(String filter) async {
    print('🗑️ [SuppliersCubit] clearCacheForFilter: $filter');
    try {
      await _repository.clearCacheForFilter(filter);
      print('✅ [SuppliersCubit] Cache cleared for filter: $filter');
    } catch (e) {
      print('❌ [SuppliersCubit] clearCacheForFilter error: $e');
    }
  }

  // ============================================
  // 🔄 GET SUPPLIER BY ID (for edit screen)
  // ============================================

  Future<SupplierModel> getSupplierById(String id) async {
    print('📦 [SuppliersCubit] getSupplierById: $id');
    try {
      return await _repository.getSupplierById(id);
    } catch (e) {
      print('❌ [SuppliersCubit] getSupplierById error: $e');
      rethrow;
    }
  }

  /// ✅ Clear supplier detail cache (dùng trước khi vào edit screen)
  Future<void> clearSupplierDetailCache(String id) async {
    print('🗑️ [SuppliersCubit] clearSupplierDetailCache: $id');
    try {
      await _repository.clearSupplierDetailCache(id);
    } catch (e) {
      print('❌ [SuppliersCubit] clearSupplierDetailCache error: $e');
    }
  }

  // ============================================
  // 📋 GET ACTIVE SUPPLIERS FOR DROPDOWN
  // ============================================

  /// Load active suppliers cho dropdown (size=50)
  Future<List<SupplierModel>> getActiveSuppliersForDropdown() async {
    print('📋 [SuppliersCubit] getActiveSuppliersForDropdown');

    try {
      return await _repository.getActiveSuppliersForDropdown(
        onDataReceived: (suppliers, {required isFromCache}) {
          // Có thể emit state nếu cần, nhưng dropdown thường không cần
          print(
            '📋 [SuppliersCubit] Loaded ${suppliers.length} suppliers (fromCache: $isFromCache)',
          );
        },
      );
    } catch (e) {
      print('❌ [SuppliersCubit] getActiveSuppliersForDropdown error: $e');
      rethrow;
    }
  }

  /// ✅ NEW: Load all suppliers from PUBLIC API (no token required)
  /// Sử dụng cho dropdown filter (không cần authorization)
  Future<List<SupplierModel>> getAllSuppliersPublic() async {
    print('🔓 [SuppliersCubit] getAllSuppliersPublic (PUBLIC endpoint)');

    try {
      return await _repository.getAllSuppliersPublic(
        onDataReceived: (suppliers, {required isFromCache}) {
          // print(
          //   '🔓 [SuppliersCubit] Loaded ${suppliers.length} suppliers from PUBLIC API (fromCache: $isFromCache)',
          // );
        },
      );
    } catch (e) {
      print('❌ [SuppliersCubit] getAllSuppliersPublic error: $e');
      rethrow;
    }
  }
}

// Extension cho copyWith PaginatedSuppliersLoaded
extension PaginatedSuppliersLoadedX on PaginatedSuppliersLoaded {
  PaginatedSuppliersLoaded copyWith({
    List<SupplierModel>? suppliers,
    int? currentPage,
    int? totalPages,
    int? totalElements,
    int? pageSize,
    bool? hasNextPage,
    bool? hasPreviousPage,
    bool? isFromCache,
    String? lockedSupplierId,
  }) {
    return PaginatedSuppliersLoaded(
      suppliers: suppliers ?? this.suppliers,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalElements: totalElements ?? this.totalElements,
      pageSize: pageSize ?? this.pageSize,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
      isFromCache: isFromCache ?? this.isFromCache,
      lockedSupplierId: lockedSupplierId,
    );
  }
}
