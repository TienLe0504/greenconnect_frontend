import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/data/models/enums/product_sort_type.dart';
import 'package:green_connect/data/repositories/product_category_repository.dart';
import 'package:green_connect/data/repositories/impl/product_category_repository_impl.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_state.dart';

/// �️ Cached Data Structure cho mỗi filter
class _CachedProductData {
  final List<ProductResponse> products;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final DateTime cachedAt;
  final double scrollOffset; // ✅ Lưu vị trí scroll

  _CachedProductData({
    required this.products,
    required this.currentPage,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
    required this.cachedAt,
    this.scrollOffset = 0.0, // ✅ Default là 0
  });
}

/// 📦 Product Category Cubit - Quản lý sản phẩm theo danh mục với SWR Pattern
///
/// Chức năng:
/// - Load sản phẩm theo category với filter và sort
/// - Infinite scroll (load more)
/// - Toggle wishlist
/// - SWR: Cache-first, revalidate in background
/// - ✅ Cache riêng cho từng filter (category + sort + price...)
class ProductCategoryCubit extends Cubit<ProductCategoryState> {
  final ProductCategoryRepository _repository;

  // ✅ Tự động tính page size dựa trên screen width
  int _pageSize = 10; // ✅ THAY ĐỔI: Default 10 sản phẩm
  int _initialPageSize = 10; // ✅ THAY ĐỔI: Initial load 10 sản phẩm
  // ============================================
  // 🔒 REQUEST TOKEN - Ngăn Race Condition khi chuyển tab
  // ============================================
  int _activeRequestToken = 0; // Token hiện tại, tăng mỗi khi request mới
  String? _activeCategoryKey; // CategoryKey đang active (để check khi emit)
  // ✅ CACHE MAP: Lưu dữ liệu riêng cho TỪNG CATEGORY (key = categoryId hoặc 'all')
  // Mỗi category có cache riêng với tất cả products, page hiện tại, hasNextPage
  final Map<String, CategoryCacheData> _categoryCache = {};

  ProductCategoryCubit({ProductCategoryRepository? repository})
    : _repository = repository ?? ProductCategoryRepositoryImpl(),
      super(const ProductCategoryInitial());

  /// ============================================
  /// 📦 FETCH PRODUCTS (Load lần đầu hoặc filter mới)
  /// ============================================

  Future<void> fetchProducts({
    ProductFilterRequest? filter,
    bool isLoadMore = false,
    bool forceLoading =
        false, // ✅ NEW: Force skeleton + clear cache (dùng khi apply filter)
    bool isRefreshing = false, // ✅ NEW: Pull-to-refresh (giữ UI + skip cache)
  }) async {
    final currentState = state;

    // ✅ QUAN TRỌNG: Khi load more, PHẢI dùng filter từ currentState
    // Nếu không, sẽ tạo categoryKey SAI → cache lưu sai chỗ!
    ProductFilterRequest newFilter;
    if (isLoadMore && currentState is ProductCategoryLoaded) {
      // ✅ Load more: Dùng filter hiện tại từ state
      newFilter = currentState.currentFilter;
    } else {
      // ✅ Initial load: Dùng filter truyền vào hoặc rỗng
      newFilter = filter ?? const ProductFilterRequest();
    }

    final categoryKey = _generateCategoryKey(newFilter);

    // ✅ RACE CONDITION FIX: Tạo token mới cho request này
    final requestToken = ++_activeRequestToken;
    _activeCategoryKey = categoryKey;
    print(
      '📦 [ProductCategoryCubit] fetchProducts: categoryKey=$categoryKey, isLoadMore=$isLoadMore, filter.categoryId=${newFilter.categoryId}',
    );
    print('   🔒 RequestToken: $requestToken, ActiveKey: $categoryKey');

    // ============================================
    // 🔄 LOAD MORE (Append thêm page mới)
    // ============================================
    if (isLoadMore && currentState is ProductCategoryLoaded) {
      if (currentState.isLoadingMore) {
        print('⚠️ [ProductCategoryCubit] Already loading more, skip');
        return;
      }
      if (!currentState.hasNextPage) {
        print('⚠️ [ProductCategoryCubit] No more pages, skip');
        return;
      }

      print(
        '🔄 [ProductCategoryCubit] Start loading more: current page=${currentState.currentPage}, total=${currentState.products.length}',
      );
      emit(currentState.copyWith(isLoadingMore: true));

      // ✅ Tính page tiếp theo dựa trên số sản phẩm hiện có
      final nextPage = currentState.currentPage + 1;

      await _loadProducts(
        filter: newFilter,
        categoryKey: categoryKey,
        page: nextPage,
        size: _pageSize,
        isLoadMore: true,
        skipCache: false, // ✅ Normal load more - use cache
        requestToken: requestToken, // ✅ Pass token để check trước khi emit
      );
      return;
    }

    // ============================================
    // 🆕 INITIAL LOAD hoặc FILTER MỚI
    // ============================================

    // ✅ Nếu isRefreshing = true: KHÔNG emit Loading, KHÔNG xóa cache RAM, chỉ gọi API với skipCache
    if (isRefreshing) {
      final currentState = state;
      if (currentState is ProductCategoryLoaded) {
        print(
          '🔄 [ProductCategoryCubit] isRefreshing=true, keeping UI and fetching fresh data',
        );
        await _loadProducts(
          filter: newFilter,
          categoryKey: categoryKey,
          page: 0,
          size: _initialPageSize,
          isLoadMore: false,
          skipCache: true, // ✅ Skip cache để lấy data mới
          requestToken: requestToken, // ✅ Pass token để check trước khi emit
        );
      }
      return;
    }

    // ✅ Nếu forceLoading = true: Xóa cache trong RAM và hiện skeleton
    if (forceLoading) {
      print(
        '🔄 [ProductCategoryCubit] forceLoading=true, clearing cache and showing skeleton',
      );
      _categoryCache.remove(categoryKey);
      emit(const ProductCategoryLoading());

      await _loadProducts(
        filter: newFilter,
        categoryKey: categoryKey,
        page: 0,
        size: _initialPageSize,
        isLoadMore: false,
        skipCache: true, // ✅ Skip cache ở repository
        requestToken: requestToken, // ✅ Pass token để check trước khi emit
      );
      return;
    }

    // ✅ Check xem filter mới có giống filter hiện tại không
    if (currentState is ProductCategoryLoaded) {
      final currentCategoryKey = _generateCategoryKey(
        currentState.currentFilter,
      );
      if (currentCategoryKey == categoryKey) {
        print(
          '✅ [ProductCategoryCubit] Same filter, keep existing data, NO API call',
        );
        return; // ✅ KHÔNG gọi API, giữ nguyên data cũ
      }
    }

    // ✅ KIỂM TRA CACHE: Nếu có cache cho category này -> Hiện TẤT CẢ sản phẩm đã load
    if (_categoryCache.containsKey(categoryKey)) {
      final cachedData = _categoryCache[categoryKey]!;
      print(
        '💾 [ProductCategoryCubit] Cache HIT for $categoryKey, emit ALL cached products (${cachedData.products.length}/${cachedData.totalElements} products, page ${cachedData.currentPage}/${cachedData.totalPages - 1}, hasNext=${cachedData.hasNextPage})',
      );

      // ✅ Emit TẤT CẢ dữ liệu cache (bao gồm load more) NGAY LẬP TỨC
      emit(
        ProductCategoryLoaded(
          products: cachedData
              .products, // ✅ TẤT CẢ products đã load (initial + load more)
          currentFilter: newFilter,
          currentPage: cachedData.currentPage, // ✅ Page cuối cùng đã load
          pageSize: cachedData.pageSize,
          totalElements: cachedData.totalElements,
          totalPages: cachedData.totalPages,
          hasNextPage: cachedData.hasNextPage, // ✅ Còn page nữa không
          hasPreviousPage: cachedData.hasPreviousPage,
          isLoadingMore: false,
          isFromCache: true, // ✅ Đánh dấu data từ cache
        ),
      );
      return; // ✅ KHÔNG revalidate nữa - chỉ hiển thị cache
    }

    // ✅ KHÔNG CÓ CACHE -> Hiện Skeleton Loading
    print(
      '🆕 [ProductCategoryCubit] Cache MISS for $categoryKey, show skeleton loading',
    );
    emit(const ProductCategoryLoading());

    await _loadProducts(
      filter: newFilter,
      categoryKey: categoryKey,
      page: 0,
      size: _initialPageSize,
      isLoadMore: false,
      skipCache: false, // ✅ Normal load - use cache
      requestToken: requestToken, // ✅ Pass token để check trước khi emit
    );
  }

  /// ============================================
  /// 📥 LOAD PRODUCTS (Internal method)
  /// ============================================

  Future<void> _loadProducts({
    required ProductFilterRequest filter,
    required String categoryKey,
    required int page,
    required int size,
    required bool isLoadMore,
    bool isRetrying = false,
    bool skipCache = false, // ✅ NEW: Pass to repository
    required int requestToken, // ✅ Token để check race condition
  }) async {
    // ✅ RACE CONDITION CHECK: Nếu token không khớp, skip request này
    if (requestToken != _activeRequestToken) {
      print(
        '⚠️ [ProductCategoryCubit] SKIP _loadProducts: token $requestToken != active $_activeRequestToken (user đã chuyển tab)',
      );
      return;
    }

    try {
      print(
        '🌐 [ProductCategoryCubit] API call: page=$page, size=$size, isRetrying=$isRetrying, skipCache=$skipCache',
      );
      final pageResponse = await _repository.searchProducts(
        filter,
        page,
        size,
        skipCache: skipCache, // ✅ Pass skipCache to repository
      );

      print(
        '✅ [ProductCategoryCubit] Loaded: ${pageResponse.content.length} items (page $page/${pageResponse.totalPages - 1}, hasNext=${pageResponse.hasNext})',
      );

      final currentState = state;

      if (isLoadMore && currentState is ProductCategoryLoaded) {
        // ✅ Validate: Chỉ append nếu page mới > page hiện tại
        if (pageResponse.page <= currentState.currentPage) {
          print(
            '⚠️ [ProductCategoryCubit] Skip duplicate page: response.page=${pageResponse.page}, current.page=${currentState.currentPage}',
          );
          emit(currentState.copyWith(isLoadingMore: false));
          return;
        }

        // ✅ Deduplicate: Loại bỏ sản phẩm trùng lặp bằng ID
        final existingIds = currentState.products.map((p) => p.id).toSet();
        final newProducts = pageResponse.content
            .where((p) => !existingIds.contains(p.id))
            .toList();

        print(
          '🔍 [ProductCategoryCubit] Dedup check: response.page=${pageResponse.page}, current.page=${currentState.currentPage}, existing=${currentState.products.length}, new=${pageResponse.content.length}, unique=${newProducts.length}',
        );

        // ✅ GIẢI PHÁP: Nếu unique=0 VÀ còn trang tiếp theo → Tự động retry
        if (newProducts.isEmpty && pageResponse.hasNext && !isRetrying) {
          print(
            '🔄 [ProductCategoryCubit] unique=0 but hasNext=true → Auto retry next page',
          );
          final nextPage = pageResponse.page + 1;
          await _loadProducts(
            filter: filter,
            categoryKey: categoryKey,
            page: nextPage,
            size: size,
            isLoadMore: true,
            isRetrying:
                true, // ✅ Đánh dấu đây là retry để tránh vòng lặp vô hạn
            skipCache: skipCache, // ✅ Pass skipCache to retry
            requestToken: requestToken, // ✅ Pass token cho recursive call
          );
          return; // ✅ Không emit state, tiếp tục giữ loading
        }

        // ✅ Append chỉ các sản phẩm mới
        final allProducts = [...currentState.products, ...newProducts];

        print(
          '📊 [ProductCategoryCubit] After load more: total=${allProducts.length} products (expected=${pageResponse.totalElements})',
        );

        // ✅ RACE CONDITION CHECK TRƯỚC KHI EMIT
        if (requestToken != _activeRequestToken) {
          print(
            '⚠️ [ProductCategoryCubit] SKIP emit load more: token $requestToken outdated',
          );
          return;
        }

        final newState = ProductCategoryLoaded(
          products: allProducts,
          currentFilter: filter,
          currentPage: pageResponse.page,
          pageSize: pageResponse.size,
          totalElements: pageResponse.totalElements,
          totalPages: pageResponse.totalPages,
          hasNextPage: pageResponse.hasNext,
          hasPreviousPage: pageResponse.hasPrevious,
          isLoadingMore: false,
          isFromCache: false, // ✅ Data từ API (mới nhất)
        );

        emit(newState);

        // ✅ UPDATE CACHE: Lưu TẤT CẢ products đã load (bao gồm load more)
        _updateCategoryCache(categoryKey, newState);
      } else {
        // ============================================
        // 🆕 INITIAL LOAD: Load lần đầu hoặc filter mới
        // ============================================
        final newProducts = pageResponse.content;

        print(
          '🆕 [ProductCategoryCubit] Initial load success: ${newProducts.length} products',
        );

        // ✅ RACE CONDITION CHECK TRƯỚC KHI EMIT
        if (requestToken != _activeRequestToken) {
          print(
            '⚠️ [ProductCategoryCubit] SKIP emit initial: token $requestToken outdated',
          );
          return;
        }

        final newState = ProductCategoryLoaded(
          products: newProducts,
          currentFilter: filter,
          currentPage: pageResponse.page,
          pageSize: pageResponse.size,
          totalElements: pageResponse.totalElements,
          totalPages: pageResponse.totalPages,
          hasNextPage: pageResponse.hasNext,
          hasPreviousPage: pageResponse.hasPrevious,
          isLoadingMore: false,
          isFromCache: false,
        );

        emit(newState);

        // ✅ LƯU CACHE cho category này
        _updateCategoryCache(categoryKey, newState);
      }
    } catch (e) {
      print('❌ [ProductCategoryCubit] Load error: $e');

      final currentState = state;
      if (isLoadMore && currentState is ProductCategoryLoaded) {
        // ✅ Nếu load more lỗi, giữ nguyên data hiện tại
        emit(currentState.copyWith(isLoadingMore: false));
      } else {
        emit(ProductCategoryError('Không thể tải sản phẩm: $e'));
      }
    }
  }

  /// ============================================
  /// 📐 SET PAGE SIZE (Gọi từ UI khi biết screen width)
  /// ============================================

  void setPageSizeFromScreenWidth(double screenWidth) {
    final crossAxisCount = _calculateCrossAxisCount(screenWidth);
    _initialPageSize = crossAxisCount * 2; // 2 rows cho initial load
    _pageSize = crossAxisCount; // 1 row cho load more

    print(
      '📐 [ProductCategoryCubit] Page size: initial=$_initialPageSize, loadMore=$_pageSize (crossAxisCount=$crossAxisCount)',
    );
  }

  /// Tính số cột dựa trên screen width (giống logic CategoriesScreen)
  int _calculateCrossAxisCount(double screenWidth) {
    if (screenWidth >= 1535) return 5;
    if (screenWidth >= 1510) return 5;
    if (screenWidth >= 1310) return 4;
    if (screenWidth >= 1200) return 4;
    if (screenWidth >= 1100) return 4;
    if (screenWidth >= 1000) return 4;
    if (screenWidth >= 571) return 3;
    return 3;
  }

  // ============================================
  // 🚫 CANCEL PENDING REFRESH - Gọi khi chuyển tab
  // ============================================

  /// Cancel tất cả pending refresh/load requests khi user chuyển tab
  /// Tăng token để invalidate tất cả requests đang chờ
  void cancelPendingRefresh() {
    final oldToken = _activeRequestToken;
    _activeRequestToken++; // ✅ Tăng token để invalidate pending requests
    _activeCategoryKey = null; // ✅ Clear active key
    print(
      '🚫 [ProductCategoryCubit] cancelPendingRefresh: token $oldToken → $_activeRequestToken',
    );
  }

  /// ============================================
  /// 🔄 APPLY FILTER (Áp dụng filter mới)
  /// ============================================

  Future<void> applyFilter(
    ProductFilterRequest newFilter, {
    bool forceLoading = false, // ✅ Support forceLoading
  }) async {
    print(
      '🔄 [ProductCategoryCubit] applyFilter: $newFilter, forceLoading=$forceLoading',
    );
    await fetchProducts(
      filter: newFilter,
      isLoadMore: false,
      forceLoading: forceLoading,
    );
  }

  /// ============================================
  /// 🔀 CHANGE SORT (Thay đổi sắp xếp)
  /// ============================================

  Future<void> changeSortType(
    ProductSortType sortType, {
    bool forceLoading = false, // ✅ Support forceLoading
  }) async {
    final currentState = state;
    if (currentState is! ProductCategoryLoaded) return;

    print(
      '🔀 [ProductCategoryCubit] changeSortType: $sortType, forceLoading=$forceLoading',
    );

    // ✅ GỬi ENUM NAME cho backend (NEWEST, PRICE_ASC...)
    final newFilter = currentState.currentFilter.copyWith(
      sortBy: sortType.apiValue, // ✅ "NEWEST", "OLDEST", "PRICE_ASC"...
    );
    await fetchProducts(
      filter: newFilter,
      isLoadMore: false,
      forceLoading: forceLoading,
    );
  }

  /// ============================================
  /// 💖 WISHLIST MANAGEMENT
  /// ============================================

  Future<void> toggleWishlist(String productId) async {
    try {
      final isNowWishlisted = await _repository.toggleWishlist(productId);
      print(
        '💖 [ProductCategoryCubit] Toggle wishlist: $productId → $isNowWishlisted',
      );

      // ✅ Broadcast state update để UI tự động refresh
      _broadcastCurrentState();
    } catch (e) {
      print('❌ [ProductCategoryCubit] Toggle wishlist error: $e');
    }
  }

  /// Lấy danh sách wishlist IDs
  Set<String> getWishlistIds() {
    return _repository.getWishlistIds();
  }

  /// Broadcast current state để trigger UI rebuild
  void _broadcastCurrentState() {
    final currentState = state;
    if (currentState is ProductCategoryLoaded) {
      // Update wishlist status cho tất cả products
      final wishlistIds = _repository.getWishlistIds();
      final updatedProducts = currentState.products.map((product) {
        // ⚠️ ProductResponse không có copyWith, rebuild từ JSON
        final json = product.toJson();
        json['isFavorited'] = wishlistIds.contains(product.id);
        return ProductResponse.fromJson(json);
      }).toList();

      // Re-emit state với products đã update
      emit(currentState.copyWith(products: updatedProducts));

      print('📡 [ProductCategoryCubit] Broadcasted state update for wishlist');
    }
  }

  /// ============================================
  /// 🔍 HELPER: So sánh 2 filter (bỏ qua page & size)
  /// ============================================
  bool _isSameFilter(ProductFilterRequest f1, ProductFilterRequest f2) {
    return f1.categoryId == f2.categoryId &&
        f1.supplierId == f2.supplierId &&
        _listEquals(f1.supplierIds, f2.supplierIds) &&
        f1.search == f2.search &&
        f1.isActive == f2.isActive &&
        f1.isFeatured == f2.isFeatured &&
        f1.minPrice == f2.minPrice &&
        f1.maxPrice == f2.maxPrice &&
        f1.minRating == f2.minRating &&
        f1.sortBy == f2.sortBy &&
        f1.sortOrder == f2.sortOrder;
    // ❌ BỎ QUA: page, size (không phải là filter thực sự)
  }

  /// Helper: So sánh 2 list
  bool _listEquals(List<String>? a, List<String>? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Helper: So sánh 2 product lists (theo ID)
  bool _areProductListsEqual(List<ProductResponse> a, List<ProductResponse> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  /// ============================================
  /// 🔑 HELPER: Generate cache key theo CATEGORY + SORT + FILTERS
  /// ============================================
  String _generateCategoryKey(ProductFilterRequest filter) {
    // ✅ Cache key dựa vào categoryId, sort và các filter chính
    // Mỗi combination tạo một cache riêng, lưu TẤT CẢ products đã load
    final parts = [
      'cat:${filter.categoryId ?? 'all'}',
      'sort:${filter.sortBy ?? 'NEWEST'}',
      if (filter.supplierIds != null && filter.supplierIds!.isNotEmpty)
        'sups:${filter.supplierIds!.join(',')}',
      if (filter.minPrice != null) 'minPrice:${filter.minPrice}',
      if (filter.maxPrice != null) 'maxPrice:${filter.maxPrice}',
    ];
    return parts.join('|');
  }

  /// ============================================
  /// 💾 UPDATE CATEGORY CACHE: Lưu TẤT CẢ data đã load vào cache
  /// Bao gồm: TẤT CẢ products đã load (initial + load more), page cuối cùng, hasNextPage
  /// ============================================
  void _updateCategoryCache(String categoryKey, ProductCategoryLoaded state) {
    final oldCache = _categoryCache[categoryKey];
    print(
      '💾 [BEFORE UPDATE] categoryKey=$categoryKey, current cache=${oldCache?.products.length ?? 0} products (page ${oldCache?.currentPage ?? -1})',
    );

    _categoryCache[categoryKey] = CategoryCacheData(
      products:
          state.products, // ✅ TẤT CẢ products đã load (initial + load more)
      currentPage: state.currentPage, // ✅ Page cuối cùng đã load
      pageSize: state.pageSize,
      totalElements: state.totalElements,
      totalPages: state.totalPages,
      hasNextPage: state.hasNextPage, // ✅ Còn page nữa không
      hasPreviousPage: state.hasPreviousPage,
      cachedAt: DateTime.now(),
      filter: state.currentFilter,
    );

    print(
      '💾 [AFTER UPDATE] Cache SAVED for $categoryKey: ${state.products.length}/${state.totalElements} products, page ${state.currentPage}/${state.totalPages - 1}, hasNext=${state.hasNextPage}',
    );
  }

  /// ============================================
  /// ️ CLEAR CACHE
  /// ============================================

  Future<void> clearCache() async {
    print('[ProductCategoryCubit] clearCache');
    try {
      await _repository.clearCache();
      _categoryCache.clear(); // ✅ Xóa tất cả category cache
      print(
        '[ProductCategoryCubit] All category cache cleared (repo + local map)',
      );
    } catch (e) {
      print('[ProductCategoryCubit] clearCache error: $e');
    }
  }

  /// ============================================
  /// 🗑️ CLEAR SPECIFIC CATEGORY CACHE
  /// ============================================
  void clearCategoryCache(String? categoryId) {
    final categoryKey = _generateCategoryKey(
      ProductFilterRequest(categoryId: categoryId),
    );
    _categoryCache.remove(categoryKey);
    print('[ProductCategoryCubit] Cleared cache for category: $categoryKey');
  }
}
