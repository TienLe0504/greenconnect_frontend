import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/product_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/update_product.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'products_state.dart';

/// 📦 Products Cubit - Quản lý state sản phẩm với SWR Pattern
///
/// Xử lý:
/// - Load products từ API + Cache (SWR strategy)
/// - CRUD operations (Create, Update, Delete)
/// - Toggle active/inactive status
/// - Toggle featured status
/// - Save/restore current page state
/// - Search functionality
/// - 4 tabs: all, active, inactive, featured
class ProductsCubit extends Cubit<ProductsState> {
  final ProductRepository _repository;

  // ============================================
  // Page Tracking - để restore trang khi quay lại từ add/edit
  // ============================================
  int _currentPage = 0;
  String _currentFilter = 'all'; // 'all', 'active', 'inactive', 'featured'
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

  ProductsCubit({required ProductRepository repository})
    : _repository = repository,
      super(ProductsInitial());

  // ============================================
  // 🔄 PAGE STATE MANAGEMENT
  // ============================================

  /// Lưu current page & filter (khi navigate away)
  /// ✅ Giữ nguyên trạng thái search nếu đang search
  void savePageState({
    required int page,
    required String filter,
    bool? isSearchMode,
    String? searchKeyword,
  }) {
    _currentPage = page - 1; // UI 1-indexed -> API 0-indexed
    _currentFilter = filter;
    _hasNavigatedAway = true;

    // ✅ Lưu trạng thái search nếu được truyền vào
    if (isSearchMode != null) {
      _isSearchMode = isSearchMode;
    }
    if (searchKeyword != null) {
      _lastSearchKeyword = searchKeyword;
    }

    print(
      '[ProductsCubit] Saved page state: page=$page, filter=$filter, isSearchMode=$_isSearchMode, keyword="$_lastSearchKeyword"',
    );
  }

  /// Clear page state (khi navigate to other menu)
  void clearPageState() {
    _currentPage = 0;
    _currentFilter = 'all';
    _hasNavigatedAway = false;
    _isSearchMode = false;
    _lastSearchKeyword = '';
    print('[ProductsCubit] Cleared page state');
  }

  /// Reset navigation flag (sau khi restore xong)
  void resetNavigationFlag() {
    _hasNavigatedAway = false;
    print('[ProductsCubit] Reset navigation flag');
  }

  /// Enter search mode
  void enterSearchMode(String keyword) {
    _isSearchMode = true;
    _lastSearchKeyword = keyword;
    _currentPage = 0; // Reset về trang 1 khi search
    print('[ProductsCubit] Entered search mode: "$keyword"');
  }

  /// Exit search mode
  void exitSearchMode() {
    _isSearchMode = false;
    _lastSearchKeyword = '';
    _currentPage = 0;
    print('[ProductsCubit] Exited search mode');
  }

  /// Reset state về ProductsInitial (dùng khi đóng import dialog)
  void resetToInitial() {
    emit(ProductsInitial());
    print('[ProductsCubit] Reset to initial state');
  }

  // ============================================
  // 📦 LOAD PRODUCTS WITH SWR PATTERN
  // ============================================

  /// Load products với SWR strategy (cache-first + background revalidation)
  ///
  /// Filter: 'all', 'active', 'inactive', 'featured'
  /// Strategy:
  /// 1. Emit cache data ngay lập tức (PaginatedProductsLoaded với isFromCache=true)
  /// 2. Gọi API trong background
  /// 3. So sánh data mới với cache
  /// 4. Nếu khác → emit data mới (PaginatedProductsLoaded với isFromCache=false)
  Future<void> loadProductsWithSWR({
    required String filter,
    required int page,
    required int size,
  }) async {
    print(
      '📦 [ProductsCubit] loadProductsWithSWR: filter=$filter, page=$page, size=$size',
    );

    _currentPage = page;
    _currentFilter = filter;
    _isSearchMode = false;
    _lastSearchKeyword = '';

    // Emit loading state
    emit(PaginatedProductsLoading());

    try {
      // Gọi repository với callback để nhận data từ cache VÀ API
      await _repository.getProductsWithCacheFirst(
        filter: filter,
        page: page,
        size: size,
        onDataReceived:
            (PageProductResponse pageData, {required bool isFromCache}) {
              print(
                '📡 [ProductsCubit] Received data - isFromCache: $isFromCache, items: ${pageData.content.length}',
              );

              // Emit state với data mới (cache hoặc API)
              emit(
                PaginatedProductsLoaded(
                  products: pageData.content,
                  currentPage: pageData.page,
                  totalPages: pageData.totalPages,
                  totalElements: pageData.totalElements,
                  pageSize: pageData.size,
                  hasNextPage: pageData.hasNext,
                  hasPreviousPage: pageData.hasPrevious,
                  isFromCache: isFromCache,
                ),
              );
            },
      );
    } catch (e) {
      print('[ProductsCubit] loadProductsWithSWR error: $e');
      emit(PaginatedProductsError(e.toString()));
    }
  }

  // ============================================
  // 🔍 SEARCH PRODUCTS
  // ============================================

  /// Tìm kiếm products với SWR strategy
  Future<void> searchProducts({
    required String keyword,
    required String filter,
    required int page,
    required int size,
  }) async {
    print('[ProductsCubit] searchProducts: keyword="$keyword", filter=$filter');

    _isSearchMode = true;
    _lastSearchKeyword = keyword;
    _currentPage = page;
    _currentFilter = filter;

    emit(PaginatedProductsLoading());

    try {
      await _repository.searchProductsWithCacheFirst(
        keyword: keyword,
        filter: filter,
        page: page,
        size: size,
        onDataReceived:
            (PageProductResponse pageData, {required bool isFromCache}) {
              print(
                '[ProductsCubit] Search received - isFromCache: $isFromCache, items: ${pageData.content.length}',
              );

              emit(
                PaginatedProductsLoaded(
                  products: pageData.content,
                  currentPage: pageData.page,
                  totalPages: pageData.totalPages,
                  totalElements: pageData.totalElements,
                  pageSize: pageData.size,
                  hasNextPage: pageData.hasNext,
                  hasPreviousPage: pageData.hasPrevious,
                  isFromCache: isFromCache,
                ),
              );
            },
      );
    } catch (e) {
      print('[ProductsCubit] searchProducts error: $e');
      emit(PaginatedProductsError(e.toString()));
    }
  }

  // ============================================
  // ➕ CREATE PRODUCT
  // ============================================

  Future<void> createProduct(CreateProductRequest request) async {
    print('[ProductsCubit] createProduct: ${request.name}');

    emit(ProductCreating());

    try {
      final product = await _repository.createProduct(request);
      print('[ProductsCubit] Product created: ${product.id}');

      // ✅ Emit success để trigger SWR reload trong list screen
      emit(const ProductOperationSuccess());

      print('[ProductsCubit] Emitted ProductOperationSuccess');
    } catch (e) {
      print('[ProductsCubit] createProduct error: $e');
      emit(ProductOperationError(e.toString()));
    }
  }

  // ============================================
  // ✏️ UPDATE PRODUCT
  // ============================================

  Future<void> updateProduct(String id, UpdateProductRequest request) async {
    print('[ProductsCubit] updateProduct: $id');

    emit(ProductUpdating());

    try {
      final product = await _repository.updateProduct(id, request);
      print('[ProductsCubit] Product updated: ${product.id}');

      // ✅ Emit success để trigger SWR reload trong list screen
      emit(const ProductOperationSuccess());

      print('[ProductsCubit] Emitted ProductOperationSuccess');
    } catch (e) {
      print('[ProductsCubit] updateProduct error: $e');
      emit(ProductOperationError('Lỗi khi cập nhật sản phẩm: $e'));
    }
  }

  // ============================================
  // 🗑️ DELETE PRODUCT
  // ============================================

  Future<void> deleteProduct(String id) async {
    print('[ProductsCubit] deleteProduct: $id');

    emit(ProductDeleting());

    try {
      await _repository.deleteProduct(id);
      print('[ProductsCubit] Product deleted: $id');

      // ✅ Emit success để trigger SWR reload trong list screen
      emit(const ProductOperationSuccess());

      print('[ProductsCubit] Emitted ProductOperationSuccess');
    } catch (e) {
      print('[ProductsCubit] deleteProduct error: $e');
      emit(ProductOperationError('Lỗi khi xóa sản phẩm: $e'));
    }
  }

  // ============================================
  // 🔄 TOGGLE PRODUCT STATUS (Optimistic Update)
  // ============================================

  Future<void> toggleProductStatus(String productId, bool newStatus) async {
    print('[ProductsCubit] toggleProductStatus: $productId -> $newStatus');

    final currentState = state;
    if (currentState is! PaginatedProductsLoaded) {
      print(
        '[ProductsCubit] Cannot toggle: not in PaginatedProductsLoaded state',
      );
      return;
    }

    // ===== STEP 1: OPTIMISTIC UPDATE =====
    // Lock UI của product đang toggle
    emit(currentState.copyWith(lockedProductId: productId));

    // Tìm product trong list hiện tại
    final productIndex = currentState.products.indexWhere(
      (p) => p.id == productId,
    );
    if (productIndex == -1) {
      print('⚠️ [ProductsCubit] Product not found in current list');
      emit(currentState.copyWith(lockedProductId: null));
      return;
    }

    final oldStatus = currentState.products[productIndex].isActive;
    final oldFilter = _currentFilter;

    print(
      '   oldStatus: $oldStatus, newStatus: $newStatus, filter: $oldFilter',
    );

    // ===== STEP 2: CALL API =====
    try {
      await _repository.toggleProductStatus(productId, newStatus);
      print('[ProductsCubit] Toggle API success');

      // ===== STEP 3: UPDATE CACHE =====
      if (oldFilter == 'all' || oldFilter == 'featured') {
        // Tab "all" hoặc "featured": Update status trong cache
        await _repository.updateProductInCache(
          filter: oldFilter,
          productId: productId,
          newIsActive: newStatus,
        );
        print('[ProductsCubit] Updated status in cache (tab $oldFilter)');
      } else {
        // Tab "active"/"inactive": Remove khỏi cache của tab hiện tại
        await _repository.removeItemFromCache(
          filter: oldFilter,
          productId: productId,
        );
        print('[ProductsCubit] Removed from cache (tab $oldFilter)');
      }

      // ===== STEP 4: RELOAD WITH SWR =====
      // ✅ KHÔNG emit ProductOperationSuccess vì toggle không navigate
      // ✅ Kiểm tra nếu đang search mode thì gọi searchProducts, không thì gọi loadProductsWithSWR
      if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
        print(
          '[ProductsCubit] Reloading with SEARCH mode: keyword="$_lastSearchKeyword"',
        );
        await searchProducts(
          keyword: _lastSearchKeyword,
          filter: oldFilter,
          page: _currentPage,
          size: currentState.pageSize,
        );
      } else {
        await loadProductsWithSWR(
          filter: oldFilter,
          page: _currentPage,
          size: currentState.pageSize,
        );
      }
    } catch (e) {
      print('[ProductsCubit] toggleProductStatus error: $e');

      // Rollback: Emit lại state cũ (không lock, không thay đổi)
      emit(currentState.copyWith(lockedProductId: null));
      emit(ProductOperationError('Lỗi khi cập nhật trạng thái: $e'));
    }
  }

  // ============================================
  // ⭐ TOGGLE FEATURED STATUS (Optimistic Update)
  // ============================================

  Future<void> toggleFeaturedStatus(String productId, bool newFeatured) async {
    print('[ProductsCubit] toggleFeaturedStatus: $productId -> $newFeatured');

    final currentState = state;
    if (currentState is! PaginatedProductsLoaded) {
      print(
        '⚠️ [ProductsCubit] Cannot toggle: not in PaginatedProductsLoaded state',
      );
      return;
    }

    // ===== STEP 1: OPTIMISTIC UPDATE =====
    // Lock UI của product đang toggle
    emit(currentState.copyWith(lockedProductId: productId));

    // Tìm product trong list hiện tại
    final productIndex = currentState.products.indexWhere(
      (p) => p.id == productId,
    );
    if (productIndex == -1) {
      print('[ProductsCubit] Product not found in current list');
      emit(currentState.copyWith(lockedProductId: null));
      return;
    }

    final oldFeatured = currentState.products[productIndex].isFeatured;
    final oldFilter = _currentFilter;

    print(
      '   oldFeatured: $oldFeatured, newFeatured: $newFeatured, filter: $oldFilter',
    );

    // ===== STEP 2: CALL API =====
    try {
      await _repository.toggleFeaturedStatus(productId, newFeatured);
      print('[ProductsCubit] Toggle featured API success');

      // ===== STEP 3: UPDATE CACHE =====
      if (oldFilter == 'all' ||
          oldFilter == 'active' ||
          oldFilter == 'inactive') {
        // Tab "all"/"active"/"inactive": Update isFeatured trong cache
        await _repository.updateProductInCache(
          filter: oldFilter,
          productId: productId,
          newIsFeatured: newFeatured,
        );
        print('[ProductsCubit] Updated featured in cache (tab $oldFilter)');
      } else {
        // Tab "featured": Remove khỏi cache nếu unfeatured
        await _repository.removeItemFromCache(
          filter: oldFilter,
          productId: productId,
        );
        print('[ProductsCubit] Removed from cache (tab featured)');
      }

      // ===== STEP 4: RELOAD WITH SWR =====
      // ✅ Kiểm tra nếu đang search mode thì gọi searchProducts, không thì gọi loadProductsWithSWR
      if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
        print(
          '[ProductsCubit] Reloading with SEARCH mode: keyword="$_lastSearchKeyword"',
        );
        await searchProducts(
          keyword: _lastSearchKeyword,
          filter: oldFilter,
          page: _currentPage,
          size: currentState.pageSize,
        );
      } else {
        await loadProductsWithSWR(
          filter: oldFilter,
          page: _currentPage,
          size: currentState.pageSize,
        );
      }
    } catch (e) {
      print('[ProductsCubit] toggleFeaturedStatus error: $e');

      // Rollback: Emit lại state cũ
      emit(currentState.copyWith(lockedProductId: null));
      emit(ProductOperationError('Lỗi khi cập nhật nổi bật: $e'));
    }
  }

  // ============================================
  // 🗑️ CLEAR CACHE
  // ============================================

  Future<void> clearCache() async {
    print('[ProductsCubit] clearCache');
    try {
      await _repository.clearCache();
      print('[ProductsCubit] All product cache cleared');
    } catch (e) {
      print('[ProductsCubit] clearCache error: $e');
    }
  }

  Future<void> clearCacheForFilter(String filter) async {
    print('[ProductsCubit] clearCacheForFilter: $filter');
    try {
      await _repository.clearCacheForFilter(filter);
      print('[ProductsCubit] Cache cleared for filter: $filter');
    } catch (e) {
      print('[ProductsCubit] clearCacheForFilter error: $e');
    }
  }

  // ============================================
  // 🔄 GET PRODUCT BY ID (for edit screen)
  // ============================================

  Future<ProductResponse> getProductById(String id) async {
    print('[ProductsCubit] getProductById: $id');
    try {
      return await _repository.getProductById(id);
    } catch (e) {
      print('[ProductsCubit] getProductById error: $e');
      rethrow;
    }
  }

  // ============================================
  // 📤 IMPORT PRODUCTS FROM EXCEL
  // ============================================

  /// Import sản phẩm từ file Excel
  ///
  /// [filePath] - Đường dẫn file Excel (for desktop/mobile)
  /// [webFile] - File object (for web)
  /// Returns: true nếu thành công hoàn toàn, false nếu có lỗi
  Future<bool> importProductsFromExcel({
    String? filePath,
    dynamic webFile, // html.File for web
  }) async {
    print('[ProductsCubit] importProductsFromExcel started');

    emit(ProductsImporting());

    try {
      // Gọi repository để import
      final result = await _repository.importProductsFromExcel(
        filePath: filePath,
        webFile: webFile,
      );

      print(
        '[ProductsCubit] Import result: success=${result.successCount}, failed=${result.failedCount}',
      );

      // Emit state với kết quả
      emit(
        ProductsImported(
          totalProcessed: result.totalProcessed,
          successCount: result.successCount,
          failedCount: result.failedCount,
          details: result.details
              .map(
                (d) => ProductImportDetail(
                  refId: d.refId,
                  productName: d.productName,
                  status: d.status,
                  message: d.message,
                  errors: d.errors,
                ),
              )
              .toList(),
        ),
      );

      // Nếu import thành công (có ít nhất 1 sản phẩm thành công)
      // → Clear cache để reload lại danh sách
      if (result.successCount > 0) {
        await clearCache();
        print('[ProductsCubit] Cleared cache after successful import');
      }

      // Return true nếu không có lỗi
      return result.failedCount == 0;
    } catch (e) {
      print('[ProductsCubit] importProductsFromExcel error: $e');

      // ✅ Parse error message từ exception
      String errorMessage;
      final errorString = e.toString();

      if (errorString.contains('BAD_REQUEST:')) {
        errorMessage = errorString.replaceFirst('Exception: BAD_REQUEST: ', '');
      } else if (errorString.contains('SERVER_ERROR:')) {
        errorMessage =
            'Lỗi server: Không thể xử lý file. Vui lòng thử lại sau.';
      } else if (errorString.contains('UNAUTHORIZED:')) {
        errorMessage = 'Bạn không có quyền thực hiện thao tác này.';
      } else if (errorString.contains('TIMEOUT:')) {
        errorMessage = 'Kết nối bị timeout. Vui lòng thử lại.';
      } else if (errorString.contains('CONNECTION_ERROR:')) {
        errorMessage = 'Không thể kết nối đến server. Vui lòng kiểm tra mạng.';
      } else {
        errorMessage =
            'Có lỗi xảy ra khi import: ${e.toString().replaceFirst('Exception: ', '').replaceFirst('UNKNOWN_ERROR: ', '')}';
      }

      emit(ProductsImportError(errorMessage));
      return false;
    }
  }

  // ============================================
  // 💰 BATCH UPDATE PRICES
  // ============================================

  /// Cập nhật giá hàng loạt cho nhiều variant
  ///
  /// [updates] - List các object chứa productId, variantId, price (optional), discountPercentage (optional)
  /// Returns: true nếu thành công, false nếu có lỗi
  Future<bool> batchUpdatePrices({
    required List<BatchPriceUpdateItem> updates,
  }) async {
    print('[ProductsCubit] batchUpdatePrices: ${updates.length} items');

    emit(BatchPriceUpdating());

    try {
      final result = await _repository.batchUpdatePrices(updates: updates);

      print(
        '[ProductsCubit] Batch update success: ${result.successCount}/${result.totalUpdated}',
      );

      emit(
        BatchPriceUpdated(
          totalUpdated: result.totalUpdated,
          successCount: result.successCount,
          failedCount: result.failedCount,
          message: result.message,
        ),
      );

      return result.failedCount == 0;
    } catch (e) {
      print('[ProductsCubit] batchUpdatePrices error: $e');
      emit(
        BatchPriceUpdateError(
          'Lỗi khi cập nhật giá: ${e.toString().replaceFirst('Exception: ', '')}',
        ),
      );
      return false;
    }
  }
}

// Extension cho copyWith PaginatedProductsLoaded
extension PaginatedProductsLoadedX on PaginatedProductsLoaded {
  PaginatedProductsLoaded copyWith({
    List<ProductResponse>? products,
    int? currentPage,
    int? totalPages,
    int? totalElements,
    int? pageSize,
    bool? hasNextPage,
    bool? hasPreviousPage,
    bool? isFromCache,
    String? lockedProductId,
  }) {
    return PaginatedProductsLoaded(
      products: products ?? this.products,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalElements: totalElements ?? this.totalElements,
      pageSize: pageSize ?? this.pageSize,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
      isFromCache: isFromCache ?? this.isFromCache,
      lockedProductId: lockedProductId,
    );
  }
}
