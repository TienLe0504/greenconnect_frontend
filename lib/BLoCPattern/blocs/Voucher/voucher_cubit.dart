import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/Voucher/voucher_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/voucher_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_update.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_page.dart';

/// Vouchers Cubit - Quản lý state voucher với SWR Pattern
///
/// Xử lý:
/// - Load vouchers từ API + Cache (SWR strategy)
/// - CRUD operations (Create, Update, Delete)
/// - Toggle active/inactive status
/// - Save/restore current page state
/// - Search functionality
class VouchersCubit extends Cubit<VouchersState> {
  final VoucherRepository _repository;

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

  VouchersCubit({required VoucherRepository repository})
    : _repository = repository,
      super(VouchersInitial());

  // ============================================
  // 🎫 VOUCHER SELECTION MANAGEMENT (Multi-select)
  // ============================================

  /// Toggle voucher selection với validation type conflict
  ///
  /// Rules:
  /// - Không được chọn 2 voucher cùng loại (PERCENTAGE hoặc FIXED_AMOUNT)
  /// - Nếu chọn voucher mới cùng loại → remove voucher cũ cùng loại
  /// - Cho phép toggle (deselect) voucher đã chọn
  void toggleVoucherSelection(String voucherId, String voucherType) {
    final currentState = state;
    if (currentState is! PaginatedVouchersWithUsageLoaded) {
      print(
        '❌ [VouchersCubit] Cannot toggle: state is not PaginatedVouchersWithUsageLoaded',
      );
      return;
    }

    final currentApplied = Set<String>.from(currentState.appliedVoucherIds);
    final allVouchers = currentState.vouchers;

    // Check if voucher is already applied
    if (currentApplied.contains(voucherId)) {
      // Deselect
      currentApplied.remove(voucherId);
      print('✅ [VouchersCubit] Deselected voucher: $voucherId');
    } else {
      // Check for type conflict
      final conflictingVouchers = allVouchers
          .where(
            (v) =>
                currentApplied.contains(v.id) && v.voucherType == voucherType,
          )
          .toList();

      if (conflictingVouchers.isNotEmpty) {
        // Remove all conflicting vouchers of same type
        for (final conflictVoucher in conflictingVouchers) {
          currentApplied.remove(conflictVoucher.id);
          print(
            '🔄 [VouchersCubit] Removed conflicting voucher: ${conflictVoucher.id} (type: $voucherType)',
          );
        }
      }

      // Add new voucher
      currentApplied.add(voucherId);
      print(
        '✅ [VouchersCubit] Selected voucher: $voucherId (type: $voucherType)',
      );
    }

    // Emit new state with updated selection
    emit(currentState.copyWith(appliedVoucherIds: currentApplied));
  }

  /// Clear all voucher selections
  void clearVoucherSelections() {
    final currentState = state;
    if (currentState is PaginatedVouchersWithUsageLoaded) {
      emit(currentState.copyWith(appliedVoucherIds: {}));
      print('🗑️ [VouchersCubit] Cleared all voucher selections');
    }
  }

  // ============================================
  // 🔄 PAGE STATE MANAGEMENT
  // ============================================

  /// Lưu current page & filter (khi navigate away)
  void savePageState({required int page, required String filter}) {
    _currentPage = page;
    _currentFilter = filter;
    _hasNavigatedAway = true;
    print('💾 [VouchersCubit] Saved page state: page=$page, filter=$filter');
  }

  /// Clear page state (khi navigate to other menu)
  void clearPageState() {
    _currentPage = 0;
    _currentFilter = 'all';
    _hasNavigatedAway = false;
    _isSearchMode = false;
    _lastSearchKeyword = '';
    print('🗑️ [VouchersCubit] Cleared page state');
  }

  /// Reset navigation flag (sau khi restore xong)
  void resetNavigationFlag() {
    _hasNavigatedAway = false;
  }

  /// Enter search mode
  void enterSearchMode(String keyword) {
    _isSearchMode = true;
    _lastSearchKeyword = keyword;
  }

  /// Exit search mode
  void exitSearchMode() {
    _isSearchMode = false;
    _lastSearchKeyword = '';
  }

  // ============================================
  // 📦 LOAD VOUCHERS WITH SWR PATTERN
  // ============================================

  /// Load vouchers với SWR strategy (cache-first + background revalidation)
  ///
  /// Filter: 'all', 'active', 'inactive'
  /// Strategy:
  /// 1. Emit cache data ngay lập tức (PaginatedVouchersLoaded với isFromCache=true)
  /// 2. Gọi API trong background
  /// 3. So sánh data mới với cache
  /// 4. Nếu khác → emit data mới (PaginatedVouchersLoaded với isFromCache=false)
  Future<void> loadVouchersWithSWR({
    required String filter,
    required int page,
    int size = 20,
  }) async {
    _currentFilter = filter;
    _currentPage = page; // ✅ Page đã là 0-indexed từ UI
    _isSearchMode = false;
    _lastSearchKeyword = '';

    print('📦 [VouchersCubit] loadVouchersWithSWR filter=$filter, page=$page');

    // Emit loading state (giống supplier - cache hit nhanh sẽ giảm nhấp nháy)
    emit(PaginatedVouchersLoading());

    try {
      await _repository.getVouchersWithCacheFirst(
        filter: filter,
        page: _currentPage, // ✅ Use 0-indexed page directly
        size: size,
        onDataReceived: (PageVoucherResponse data, {required bool isFromCache}) {
          print(
            '📥 [VouchersCubit] Received data - isFromCache: $isFromCache, items: ${data.content.length}',
          );

          // Emit data (từ cache hoặc API)
          emit(
            PaginatedVouchersLoaded(
              vouchers: data.content.map((vr) => vr.toModel()).toList(),
              currentPage: data.page + 1, // Convert to 1-indexed
              totalPages: data.totalPages,
              totalElements: data.totalElements,
              pageSize: data.size,
              hasNextPage: data.hasNextPage,
              hasPreviousPage: data.hasPreviousPage,
              isFromCache: isFromCache,
            ),
          );
        },
      );
    } catch (e) {
      print('❌ [VouchersCubit] Error loading vouchers: $e');
      emit(PaginatedVouchersError(e.toString()));
    }
  }

  // ============================================
  // 🔍 SEARCH VOUCHERS
  // ============================================

  /// Tìm kiếm vouchers với SWR strategy
  Future<void> searchVouchers({
    required String keyword,
    required String filter,
    required int page,
    int size = 20,
  }) async {
    _isSearchMode = true;
    _lastSearchKeyword = keyword;
    _currentFilter = filter;
    _currentPage = page; // ✅ Page đã là 0-indexed từ UI

    print(
      '🔍 [VouchersCubit] searchVouchers keyword=$keyword, filter=$filter, page=$page',
    );

    // Emit loading state (giống supplier)
    emit(PaginatedVouchersLoading());

    try {
      await _repository.searchVouchersWithCacheFirst(
        keyword: keyword,
        filter: filter,
        page: _currentPage, // ✅ Use 0-indexed page directly
        size: size,
        onDataReceived:
            (PageVoucherResponse data, {required bool isFromCache}) {
              emit(
                PaginatedVouchersLoaded(
                  vouchers: data.content.map((vr) => vr.toModel()).toList(),
                  currentPage: data.page + 1,
                  totalPages: data.totalPages,
                  totalElements: data.totalElements,
                  pageSize: data.size,
                  hasNextPage: data.hasNextPage,
                  hasPreviousPage: data.hasPreviousPage,
                  isFromCache: false, // Search never from cache
                ),
              );
            },
      );
    } catch (e) {
      print('❌ [VouchersCubit] Error searching vouchers: $e');
      emit(PaginatedVouchersError(e.toString()));
    }
  }

  // ============================================
  // 🎟️ LOAD VOUCHERS WITH USER USAGE (SWR)
  // ============================================

  /// Load vouchers với user usage status (SWR strategy)
  ///
  /// Hiển thị các voucher còn khả dụng cho user cụ thể
  /// Strategy:
  /// 1. Emit cache data ngay lập tức (PaginatedVouchersWithUsageLoaded với isFromCache=true)
  /// 2. Gọi API trong background
  /// 3. So sánh data mới với cache
  /// 4. Nếu khác → emit data mới (PaginatedVouchersWithUsageLoaded với isFromCache=false)
  Future<void> loadVouchersWithUserUsage({
    required String userId,
    required int page,
    int size = 20,
  }) async {
    _currentPage = page; // ✅ Page đã là 0-indexed từ UI
    _isSearchMode = false;
    _lastSearchKeyword = '';

    print(
      '🎟️ [VouchersCubit] loadVouchersWithUserUsage userId=$userId, page=$page',
    );

    // Emit loading state
    emit(PaginatedVouchersWithUsageLoading());

    try {
      await _repository.getVouchersWithUserUsageWithCacheFirst(
        userId: userId,
        page: _currentPage, // ✅ Use 0-indexed page directly
        size: size,
        onDataReceived:
            (PageVoucherWithUsageResponse data, {required bool isFromCache}) {
              print(
                '📥 [VouchersCubit] Received vouchers with usage - isFromCache: $isFromCache, items: ${data.content.length}',
              );

              // Emit data (từ cache hoặc API)
              emit(
                PaginatedVouchersWithUsageLoaded(
                  vouchers: data.content,
                  currentPage: data.page + 1, // Convert to 1-indexed
                  totalPages: data.totalPages,
                  totalElements: data.totalElements,
                  pageSize: data.size,
                  hasNextPage: data.hasNextPage,
                  hasPreviousPage: data.hasPreviousPage,
                  isFromCache: isFromCache,
                ),
              );
            },
      );
    } catch (e) {
      print('❌ [VouchersCubit] Error loading vouchers with usage: $e');
      emit(PaginatedVouchersWithUsageError(e.toString()));
    }
  }

  // ============================================
  // ➕ CREATE VOUCHER
  // ============================================

  Future<void> createVoucher(VoucherCreateRequest request) async {
    print('➕ [VouchersCubit] createVoucher: ${request.voucherCode}');

    try {
      await _repository.createVoucher(request);
      print('✅ [VouchersCubit] Voucher created successfully');

      // Emit success để list screen reload
      emit(const VoucherOperationSuccess());
    } catch (e) {
      print('❌ [VouchersCubit] Error creating voucher: $e');
      emit(VoucherOperationError(e.toString()));
    }
  }

  // ============================================
  // ✏️ UPDATE VOUCHER
  // ============================================

  Future<void> updateVoucher(
    String voucherId,
    VoucherUpdateRequest request,
  ) async {
    print('✏️ [VouchersCubit] updateVoucher: $voucherId');

    try {
      await _repository.updateVoucher(voucherId, request);
      print('✅ [VouchersCubit] Voucher updated successfully');

      // Emit success để list screen reload
      emit(const VoucherOperationSuccess());
    } catch (e) {
      print('❌ [VouchersCubit] Error updating voucher: $e');
      emit(VoucherOperationError(e.toString()));
    }
  }

  // ============================================
  // 🗑️ DELETE VOUCHER
  // ============================================

  Future<void> deleteVoucher(String voucherId) async {
    print('🗑️ [VouchersCubit] deleteVoucher: $voucherId');

    try {
      await _repository.deleteVoucher(voucherId);
      print('✅ [VouchersCubit] Voucher deleted successfully');

      // Emit success để list screen reload
      emit(const VoucherOperationSuccess());
    } catch (e) {
      print('❌ [VouchersCubit] Error deleting voucher: $e');
      emit(VoucherOperationError(e.toString()));
    }
  }

  // ============================================
  // 🔄 TOGGLE VOUCHER STATUS (Optimistic Update)
  // ============================================

  Future<void> toggleVoucherStatus(String voucherId, bool newStatus) async {
    print('🔄 [VouchersCubit] toggleVoucherStatus: $voucherId -> $newStatus');

    final currentState = state;
    if (currentState is! PaginatedVouchersLoaded) {
      print(
        '⚠️ [VouchersCubit] Cannot toggle: not in PaginatedVouchersLoaded state',
      );
      return;
    }

    // ===== STEP 1: OPTIMISTIC UPDATE =====
    // Lock UI của voucher đang toggle
    emit(currentState.copyWith(lockedVoucherId: voucherId));

    // Tìm voucher trong list hiện tại
    final voucherIndex = currentState.vouchers.indexWhere(
      (v) => v.id == voucherId,
    );
    if (voucherIndex == -1) {
      print('⚠️ [VouchersCubit] Voucher not found in current list');
      emit(currentState.copyWith(lockedVoucherId: null));
      return;
    }

    final oldStatus = currentState.vouchers[voucherIndex].isActive;
    final oldFilter = _currentFilter;

    print(
      '   oldStatus: $oldStatus, newStatus: $newStatus, filter: $oldFilter',
    );

    // ===== STEP 2: CALL API =====
    try {
      await _repository.toggleVoucherStatus(voucherId, newStatus);
      print('✅ [VouchersCubit] Toggle API success');

      // ===== STEP 3: UPDATE CACHE =====
      if (oldFilter == 'all') {
        // Tab "all": Update status trong cache
        await _repository.updateVoucherInCache(
          filter: 'all',
          voucherId: voucherId,
          newIsActive: newStatus,
        );
        print('✅ [VouchersCubit] Updated status in cache (tab all)');
      } else {
        // Tab "active"/"inactive": Remove khỏi cache của tab hiện tại
        await _repository.removeItemFromCache(
          filter: oldFilter,
          voucherId: voucherId,
        );
        print('✅ [VouchersCubit] Removed from cache (tab $oldFilter)');
      }

      // ===== STEP 4: RELOAD WITH SWR =====
      // ✅ KHÔNG emit VoucherOperationSuccess vì toggle không navigate
      // ✅ QUAN TRỌNG: Kiểm tra search mode để giữ trạng thái search
      if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
        print(
          '🔍 [VouchersCubit] Reloading in SEARCH mode: keyword="$_lastSearchKeyword"',
        );
        await searchVouchers(
          keyword: _lastSearchKeyword,
          filter: oldFilter,
          page: _currentPage,
          size: currentState.pageSize,
        );
      } else {
        print('📋 [VouchersCubit] Reloading in NORMAL mode');
        await loadVouchersWithSWR(
          filter: oldFilter,
          page: _currentPage,
          size: currentState.pageSize,
        );
      }
    } catch (e) {
      print('❌ [VouchersCubit] toggleVoucherStatus error: $e');

      // Rollback: Emit lại state cũ (không lock, không thay đổi)
      emit(currentState.copyWith(lockedVoucherId: null));
      emit(VoucherOperationError('Lỗi khi cập nhật trạng thái: $e'));
    }
  }

  // ============================================
  // 🗑️ CLEAR CACHE
  // ============================================

  Future<void> clearCache() async {
    print('🗑️ [VouchersCubit] Clearing all voucher cache');
    try {
      await _repository.clearCache();
    } catch (e) {
      print('❌ [VouchersCubit] Error clearing cache: $e');
    }
  }

  Future<void> clearCacheForFilter(String filter) async {
    print('🗑️ [VouchersCubit] Clearing cache for filter: $filter');
    try {
      await _repository.clearCacheForFilter(filter);
    } catch (e) {
      print('❌ [VouchersCubit] Error clearing cache for filter: $e');
    }
  }

  // ============================================
  // 🔄 GET VOUCHER BY ID (for edit screen)
  // ============================================

  Future<VoucherModel> getVoucherById(String voucherId) async {
    print('📦 [VouchersCubit] getVoucherById: $voucherId');
    try {
      return await _repository.getVoucherById(voucherId);
    } catch (e) {
      print('❌ [VouchersCubit] Error getting voucher: $e');
      rethrow;
    }
  }
}

// Extension cho copyWith PaginatedVouchersLoaded
extension PaginatedVouchersLoadedX on PaginatedVouchersLoaded {
  PaginatedVouchersLoaded copyWith({
    List<VoucherModel>? vouchers,
    int? currentPage,
    int? totalPages,
    int? totalElements,
    int? pageSize,
    bool? hasNextPage,
    bool? hasPreviousPage,
    bool? isFromCache,
    String? lockedVoucherId,
  }) {
    return PaginatedVouchersLoaded(
      vouchers: vouchers ?? this.vouchers,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalElements: totalElements ?? this.totalElements,
      pageSize: pageSize ?? this.pageSize,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
      isFromCache: isFromCache ?? this.isFromCache,
      lockedVoucherId: lockedVoucherId,
    );
  }
}
