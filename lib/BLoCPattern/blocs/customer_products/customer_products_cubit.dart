import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/filter_products_request.dart';
import 'customer_products_state.dart';

/// 📦 Customer Products Cubit - Quản lý sản phẩm cho customer với SWR Pattern
///
/// Xử lý 4 loại sản phẩm PUBLIC (không cần auth):
/// - Latest (Mới nhất)
/// - Best Selling (Bán chạy)
/// - Flash Sale (Khuyến mãi)
/// - Featured (Nổi bật)
///
/// Strategy: SWR (Stale-While-Revalidate) - GIỐNG SUPPLIER PATTERN
/// 1. Repository emit cache data ngay lập tức (isFromCache=true)
/// 2. Cubit nhận và emit CustomerProductsLoaded
/// 3. Repository gọi API trong background
/// 4. So sánh data mới với cache
/// 5. Nếu khác → repository emit data mới (isFromCache=false)
/// 6. Cubit nhận và emit lại CustomerProductsLoaded với fresh data
///
/// ✅ Page Tracking: Giống SuppliersCubit, lưu _currentPage per type
/// ✅ Accumulation: Cubit xử lý append logic (page 0 = replace, page 1+ = append)
class CustomerProductsCubit extends Cubit<CustomerProductsState> {
  final CustomerProductRepository _repository;

  // ============================================
  // 🔒 REQUEST TOKEN - Ngăn Race Condition khi chuyển tab
  // ============================================
  int _activeRequestToken = 0; // Token hiện tại, tăng mỗi khi request mới
  String? _activeProductType; // ProductType đang active (để check khi emit)

  // ============================================
  // Page Tracking per product type
  // ============================================
  final Map<String, int> _currentPages = {
    'latest': 0,
    'best-selling': 0,
    'flash-sale': 0,
    'featured': 0,
    'top-rated-reviews': 0,
    'filter': 0, // ✅ Thêm filter type
    'personal-recommendations': 0, // ✅ Thêm personal recommendations
  };

  // ============================================
  // Accumulated products per type (for lazy loading)
  // ============================================
  final Map<String, List<dynamic>> _accumulatedProducts = {
    'latest': [],
    'best-selling': [],
    'flash-sale': [],
    'featured': [],
    'top-rated-reviews': [],
    'filter': [], // ✅ Thêm filter type
    'personal-recommendations': [], // ✅ Thêm personal recommendations
  };

  // ============================================
  // ✅ Page Size Configuration (giống ProductCategoryCubit)
  // ============================================
  int _pageSize = 8; // Load more với 8 sản phẩm
  int _initialPageSize = 8; // Initial load 8 sản phẩm

  // ============================================
  // ✅ Has Next Page per product type (fix infinite scroll)
  // ============================================
  final Map<String, bool> _hasNextPage = {
    'latest': true,
    'best-selling': true,
    'flash-sale': true,
    'featured': true,
    'top-rated-reviews': true,
    'filter': true,
    'personal-recommendations': true,
  };

  CustomerProductsCubit({required CustomerProductRepository repository})
    : _repository = repository,
      super(CustomerProductsInitial());

  // ============================================
  // 📦 LOAD LATEST PRODUCTS (Sản phẩm mới nhất)
  // ============================================

  Future<void> loadLatestProducts({
    required int page,
    required int size,
  }) async {
    print(
      '📦 [CustomerProductsCubit] loadLatestProducts: page=$page, size=$size',
    );

    const productType = 'latest';

    // ✅ SWR Pattern: Chỉ emit Loading khi page=0 VÀ chưa có accumulated products
    // Nếu đã có data trong memory/cache, giữ nguyên UI hiện tại, để repository emit cache
    if (page == 0 && (_accumulatedProducts[productType]?.isEmpty ?? true)) {
      emit(CustomerProductsLoading());
    }

    try {
      await _repository.getLatestProductsWithSWR(
        page: page,
        size: size,
        onDataReceived: (pageResponse, {required bool isFromCache}) {
          print(
            '📦 [CustomerProductsCubit] Latest page $page received: ${pageResponse.content.length} items (cache=$isFromCache)',
          );

          // ✅ Page 0 = REPLACE, Page 1+ = APPEND với deduplication
          if (page == 0) {
            // Reset accumulated list
            _accumulatedProducts[productType] = List.from(pageResponse.content);
          } else {
            // ✅ Deduplicate: Loại bỏ sản phẩm trùng lặp bằng ID
            final existingIds = _accumulatedProducts[productType]!
                .map((p) => p.id)
                .toSet();
            final newProducts = pageResponse.content
                .where((p) => !existingIds.contains(p.id))
                .toList();
            // Append chỉ các sản phẩm mới
            _accumulatedProducts[productType]!.addAll(newProducts);
          }

          // Update current page
          _currentPages[productType] = page;
          // ✅ Update hasNextPage per type (fix infinite scroll)
          _hasNextPage[productType] = pageResponse.hasNext;

          // ✅ Emit with ACCUMULATED products
          emit(
            CustomerProductsLoaded(
              products: _accumulatedProducts[productType]!.cast(),
              currentPage: page,
              totalPages: pageResponse.totalPages,
              totalElements: pageResponse.totalElements,
              pageSize: pageResponse.size,
              hasNextPage: pageResponse.hasNext,
              hasPreviousPage: !pageResponse.first,
              isFromCache: isFromCache,
              isLoadingMore: false,
              productType: productType,
            ),
          );
        },
      );
    } catch (e) {
      print('❌ [CustomerProductsCubit] loadLatestProducts error: $e');
      emit(CustomerProductsError(e.toString()));
    }
  }

  // ============================================
  // 🔥 LOAD BEST SELLING PRODUCTS (Bán chạy)
  // ============================================

  Future<void> loadBestSellingProducts({
    required int page,
    required int size,
  }) async {
    print(
      '🔥 [CustomerProductsCubit] loadBestSellingProducts: page=$page, size=$size',
    );

    const productType = 'best-selling';

    // ✅ SWR Pattern: Chỉ emit Loading khi page=0 VÀ chưa có accumulated products
    // Nếu đã có data trong memory/cache, giữ nguyên UI hiện tại, để repository emit cache
    if (page == 0 && (_accumulatedProducts[productType]?.isEmpty ?? true)) {
      emit(CustomerProductsLoading());
    }

    try {
      await _repository.getBestSellingProductsWithSWR(
        page: page,
        size: size,
        onDataReceived: (pageResponse, {required bool isFromCache}) {
          print(
            '🔥 [CustomerProductsCubit] Best-selling page $page received: ${pageResponse.content.length} items (cache=$isFromCache)',
          );

          // ✅ Page 0 = REPLACE, Page 1+ = APPEND với deduplication
          if (page == 0) {
            _accumulatedProducts[productType] = List.from(pageResponse.content);
          } else {
            // ✅ Deduplicate: Loại bỏ sản phẩm trùng lặp bằng ID
            final existingIds = _accumulatedProducts[productType]!
                .map((p) => p.id)
                .toSet();
            final newProducts = pageResponse.content
                .where((p) => !existingIds.contains(p.id))
                .toList();
            _accumulatedProducts[productType]!.addAll(newProducts);
          }

          _currentPages[productType] = page;
          // ✅ Update hasNextPage per type (fix infinite scroll)
          _hasNextPage[productType] = pageResponse.hasNext;

          emit(
            CustomerProductsLoaded(
              products: _accumulatedProducts[productType]!.cast(),
              currentPage: page,
              totalPages: pageResponse.totalPages,
              totalElements: pageResponse.totalElements,
              pageSize: pageResponse.size,
              hasNextPage: pageResponse.hasNext,
              hasPreviousPage: !pageResponse.first,
              isFromCache: isFromCache,
              isLoadingMore: false,
              productType: productType,
            ),
          );
        },
      );
    } catch (e) {
      print('❌ [CustomerProductsCubit] loadBestSellingProducts error: $e');
      emit(CustomerProductsError(e.toString()));
    }
  }

  // ============================================
  // 🎯 LOAD PERSONAL RECOMMENDATIONS (Gợi ý cá nhân hóa)
  // ============================================

  Future<void> loadPersonalRecommendations({
    required int page,
    required int size,
  }) async {
    print(
      '🎯 [CustomerProductsCubit] loadPersonalRecommendations: page=$page, size=$size',
    );

    const productType = 'personal-recommendations';

    // ✅ SWR Pattern: Chỉ emit Loading khi page=0 VÀ chưa có accumulated products
    // Nếu đã có data trong memory/cache, giữ nguyên UI hiện tại, để repository emit cache
    if (page == 0 && (_accumulatedProducts[productType]?.isEmpty ?? true)) {
      emit(CustomerProductsLoading());
    }

    try {
      await _repository.getPersonalRecommendationsWithSWR(
        page: page,
        size: size,
        onDataReceived: (pageResponse, {required bool isFromCache}) {
          print(
            '🎯 [CustomerProductsCubit] Personal-recommendations page $page received: ${pageResponse.content.length} items (cache=$isFromCache)',
          );

          // ✅ Page 0 = REPLACE, Page 1+ = APPEND với deduplication
          if (page == 0) {
            _accumulatedProducts[productType] = List.from(pageResponse.content);
          } else {
            // ✅ Deduplicate: Loại bỏ sản phẩm trùng lặp bằng ID
            final existingIds = _accumulatedProducts[productType]!
                .map((p) => p.id)
                .toSet();
            final newProducts = pageResponse.content
                .where((p) => !existingIds.contains(p.id))
                .toList();
            _accumulatedProducts[productType]!.addAll(newProducts);
          }

          _currentPages[productType] = page;
          // ✅ Update hasNextPage per type (fix infinite scroll)
          _hasNextPage[productType] = pageResponse.hasNext;

          emit(
            CustomerProductsLoaded(
              products: _accumulatedProducts[productType]!.cast(),
              currentPage: page,
              totalPages: pageResponse.totalPages,
              totalElements: pageResponse.totalElements,
              pageSize: pageResponse.size,
              hasNextPage: pageResponse.hasNext,
              hasPreviousPage: !pageResponse.first,
              isFromCache: isFromCache,
              isLoadingMore: false,
              productType: productType,
            ),
          );
        },
      );
    } catch (e) {
      print('❌ [CustomerProductsCubit] loadPersonalRecommendations error: $e');
      emit(CustomerProductsError(e.toString()));
    }
  }

  // ============================================
  // ⚡ LOAD FLASH SALE PRODUCTS (Khuyến mãi)
  // ============================================

  Future<void> loadFlashSaleProducts({
    required int page,
    required int size,
  }) async {
    print(
      '⚡ [CustomerProductsCubit] loadFlashSaleProducts: page=$page, size=$size',
    );

    const productType = 'flash-sale';

    // ✅ SWR Pattern: Chỉ emit Loading khi page=0 VÀ chưa có accumulated products
    // Nếu đã có data trong memory/cache, giữ nguyên UI hiện tại, để repository emit cache
    if (page == 0 && (_accumulatedProducts[productType]?.isEmpty ?? true)) {
      emit(CustomerProductsLoading());
    }

    try {
      await _repository.getFlashSaleProductsWithSWR(
        page: page,
        size: size,
        onDataReceived: (pageResponse, {required bool isFromCache}) {
          print(
            '⚡ [CustomerProductsCubit] Flash-sale page $page received: ${pageResponse.content.length} items (cache=$isFromCache)',
          );

          // ✅ Page 0 = REPLACE, Page 1+ = APPEND với deduplication
          if (page == 0) {
            _accumulatedProducts[productType] = List.from(pageResponse.content);
          } else {
            // ✅ Deduplicate: Loại bỏ sản phẩm trùng lặp bằng ID
            final existingIds = _accumulatedProducts[productType]!
                .map((p) => p.id)
                .toSet();
            final newProducts = pageResponse.content
                .where((p) => !existingIds.contains(p.id))
                .toList();
            _accumulatedProducts[productType]!.addAll(newProducts);
          }

          _currentPages[productType] = page;
          // ✅ Update hasNextPage per type (fix infinite scroll)
          _hasNextPage[productType] = pageResponse.hasNext;

          emit(
            CustomerProductsLoaded(
              products: _accumulatedProducts[productType]!.cast(),
              currentPage: page,
              totalPages: pageResponse.totalPages,
              totalElements: pageResponse.totalElements,
              pageSize: pageResponse.size,
              hasNextPage: pageResponse.hasNext,
              hasPreviousPage: !pageResponse.first,
              isFromCache: isFromCache,
              isLoadingMore: false,
              productType: productType,
            ),
          );
        },
      );
    } catch (e) {
      print('❌ [CustomerProductsCubit] loadFlashSaleProducts error: $e');
      emit(CustomerProductsError(e.toString()));
    }
  }

  // ============================================
  // ⭐ LOAD FEATURED PRODUCTS (Nổi bật)
  // ============================================

  Future<void> loadFeaturedProducts({
    required int page,
    required int size,
  }) async {
    print(
      '⭐ [CustomerProductsCubit] loadFeaturedProducts: page=$page, size=$size',
    );

    const productType = 'featured';

    // ✅ SWR Pattern: Chỉ emit Loading khi page=0 VÀ chưa có accumulated products
    if (page == 0 && (_accumulatedProducts[productType]?.isEmpty ?? true)) {
      emit(CustomerProductsLoading());
    }

    try {
      await _repository.getFeaturedProductsWithSWR(
        page: page,
        size: size,
        onDataReceived: (pageResponse, {required bool isFromCache}) {
          print(
            '🌟 [CustomerProductsCubit] Top-rated-reviews page $page received: ${pageResponse.content.length} items (cache=$isFromCache)',
          );

          // ✅ Page 0 = REPLACE, Page 1+ = APPEND với deduplication
          if (page == 0) {
            _accumulatedProducts[productType] = List.from(pageResponse.content);
          } else {
            // ✅ Deduplicate: Loại bỏ sản phẩm trùng lặp bằng ID
            final existingIds = _accumulatedProducts[productType]!
                .map((p) => p.id)
                .toSet();
            final newProducts = pageResponse.content
                .where((p) => !existingIds.contains(p.id))
                .toList();
            _accumulatedProducts[productType]!.addAll(newProducts);
          }

          _currentPages[productType] = page;
          // ✅ Update hasNextPage per type (fix infinite scroll)
          _hasNextPage[productType] = pageResponse.hasNext;

          emit(
            CustomerProductsLoaded(
              products: _accumulatedProducts[productType]!.cast(),
              currentPage: page,
              totalPages: pageResponse.totalPages,
              totalElements: pageResponse.totalElements,
              pageSize: pageResponse.size,
              hasNextPage: pageResponse.hasNext,
              hasPreviousPage: !pageResponse.first,
              isFromCache: isFromCache,
              isLoadingMore: false,
              productType: productType,
            ),
          );
        },
      );
    } catch (e) {
      print('❌ [CustomerProductsCubit] loadFeaturedProducts error: $e');
      emit(CustomerProductsError(e.toString()));
    }
  }

  // ============================================
  // 🌟 LOAD TOP RATED WITH REVIEWS PRODUCTS (Đánh giá cao)
  // ============================================

  Future<void> loadTopRatedWithReviewsProducts({
    required int page,
    required int size,
  }) async {
    print(
      '🌟 [CustomerProductsCubit] loadTopRatedWithReviewsProducts: page=$page, size=$size',
    );

    const productType = 'top-rated-reviews';

    // ✅ SWR Pattern: Chỉ emit Loading khi page=0 VÀ chưa có accumulated products
    if (page == 0 && (_accumulatedProducts[productType]?.isEmpty ?? true)) {
      emit(CustomerProductsLoading());
    }

    try {
      await _repository.getTopRatedWithReviewsProductsWithSWR(
        page: page,
        size: size,
        onDataReceived: (pageResponse, {required bool isFromCache}) {
          print(
            '🌟 [CustomerProductsCubit] Received top-rated-reviews data: ${pageResponse.content.length} items (cache=$isFromCache)',
          );

          // ✅ Page 0 = REPLACE, Page 1+ = APPEND với deduplication
          if (page == 0) {
            _accumulatedProducts[productType] = List.from(pageResponse.content);
          } else {
            // ✅ Deduplicate: Loại bỏ sản phẩm trùng lặp bằng ID
            final existingIds = _accumulatedProducts[productType]!
                .map((p) => p.id)
                .toSet();
            final newProducts = pageResponse.content
                .where((p) => !existingIds.contains(p.id))
                .toList();
            _accumulatedProducts[productType]!.addAll(newProducts);
          }

          _currentPages[productType] = page;
          // ✅ Update hasNextPage per type (fix infinite scroll)
          _hasNextPage[productType] = pageResponse.hasNext;

          emit(
            CustomerProductsLoaded(
              products: List.from(_accumulatedProducts[productType]!),
              currentPage: page,
              hasNextPage: pageResponse.hasNext,
              hasPreviousPage: !pageResponse.first,
              pageSize: pageResponse.size,
              totalElements: pageResponse.totalElements,
              totalPages: pageResponse.totalPages,
              isFromCache: isFromCache,
              isLoadingMore: false,
              productType: productType,
            ),
          );
        },
      );
    } catch (e) {
      print(
        '❌ [CustomerProductsCubit] loadTopRatedWithReviewsProducts error: $e',
      );
      emit(CustomerProductsError(e.toString()));
    }
  }

  // ============================================
  // 🔄 GET CURRENT PAGE FOR TYPE
  // ============================================

  int getCurrentPage(String productType) {
    return _currentPages[productType] ?? 0;
  }

  // ============================================
  // 📦 GET PRODUCTS BY TYPE (for sync to local state)
  // ============================================

  /// Lấy danh sách products đã accumulated cho một type
  List<dynamic> getProductsByType(String productType) {
    return _accumulatedProducts[productType] ?? [];
  }

  // ============================================
  // 📄 CHECK IF HAS MORE DATA FOR TYPE
  // ============================================

  /// Kiểm tra xem type này còn data để load không
  bool hasMoreData(String productType) {
    // ✅ Đọc từ _hasNextPage map (per type) thay vì state
    return _hasNextPage[productType] ?? false;
  }

  // ============================================
  // 🔍 FILTER PRODUCTS (Lọc theo nhiều tiêu chí)
  // ============================================

  Future<void> filterProducts({
    required FilterProductsRequest request,
    bool isLoadMore = false,
    bool forceLoading =
        false, // ✅ Thêm parameter để force emit Loading khi apply filter
    bool isRefreshing = false, // ✅ NEW: Pull-to-refresh (giữ UI + skip cache)
  }) async {
    print(
      '🔍 [CustomerProductsCubit] filterProducts: page=${request.page}, size=${request.size}, isLoadMore=$isLoadMore, forceLoading=$forceLoading',
    );
    print('   Filters: ${request.toString()}');

    // ✅ Generate unique productType based on filter criteria
    final productType = _generateProductType(request);
    print('   ProductType: $productType');

    // ✅ RACE CONDITION FIX: Tạo token mới cho request này
    // Khi chuyển tab, token sẽ bị invalidate và request cũ sẽ không emit
    final requestToken = ++_activeRequestToken;
    _activeProductType = productType;
    print('   🔒 RequestToken: $requestToken, ActiveType: $productType');

    final currentState = state;

    // ✅ Nếu đang load more, set flag isLoadingMore
    if (isLoadMore && currentState is CustomerProductsLoaded) {
      if (currentState.isLoadingMore) {
        print('⚠️ [CustomerProductsCubit] Already loading more, skip');
        return;
      }
      if (!currentState.hasNextPage) {
        print('⚠️ [CustomerProductsCubit] No more pages, skip');
        return;
      }

      print(
        '🔄 [CustomerProductsCubit] Start loading more: current page=${currentState.currentPage}, total=${currentState.products.length}',
      );
      emit(currentState.copyWith(isLoadingMore: true));

      await _filterProductsInternal(
        request: request,
        productType: productType,
        isLoadMore: true,
        requestToken: requestToken, // ✅ Pass token để check trước khi emit
      );
    } else {
      // ✅ Nếu isRefreshing = true: KHÔNG emit Loading, KHÔNG clear products, chỉ gọi API với skipCache
      if (isRefreshing) {
        print(
          '🔄 [CustomerProductsCubit] Pull-to-refresh: keeping UI, fetching fresh data',
        );
        await _filterProductsInternal(
          request: request,
          productType: productType,
          isLoadMore: false,
          skipCache: true, // ✅ Skip cache để lấy data mới
          requestToken: requestToken, // ✅ Pass token để check trước khi emit
        );
        return;
      }

      // ✅ Emit Loading trong các trường hợp:
      // 1. Force loading khi apply filter từ UI
      // 2. Page = 0 VÀ chưa có accumulated products
      if (forceLoading ||
          (request.page == 0 &&
              (_accumulatedProducts[productType]?.isEmpty ?? true))) {
        print('🔄 [CustomerProductsCubit] Emit Loading skeleton');
        emit(CustomerProductsLoading());
        // ✅ Clear accumulated products for this type when starting fresh
        _accumulatedProducts[productType] = [];
      }

      await _filterProductsInternal(
        request: request,
        productType: productType,
        isLoadMore: false,
        skipCache: forceLoading, // ✅ Skip cache khi apply filter
        requestToken: requestToken, // ✅ Pass token để check trước khi emit
      );
    }
  }

  /// Internal method để xử lý filter logic với deduplication
  Future<void> _filterProductsInternal({
    required FilterProductsRequest request,
    required String productType,
    required bool isLoadMore,
    bool isRetrying = false,
    bool skipCache = false, // ✅ Thêm parameter skipCache
    required int requestToken, // ✅ Token để check race condition
  }) async {
    // ✅ RACE CONDITION CHECK: Nếu token không khớp, skip request này
    if (requestToken != _activeRequestToken) {
      print(
        '⚠️ [CustomerProductsCubit] SKIP _filterProductsInternal: token $requestToken != active $_activeRequestToken (user đã chuyển tab)',
      );
      return;
    }
    try {
      await _repository.filterProductsWithSWR(
        request: request,
        skipCache: skipCache, // ✅ Pass skipCache to repository
        onDataReceived: (pageResponse, {required bool isFromCache}) {
          // ✅ RACE CONDITION CHECK: Kiểm tra token TRƯỚC KHI emit
          if (requestToken != _activeRequestToken) {
            print(
              '⚠️ [CustomerProductsCubit] SKIP emit: token $requestToken != active $_activeRequestToken (user đã chuyển tab)',
            );
            return; // ✅ SKIP emit - request này đã outdated
          }

          print(
            '🔍 [CustomerProductsCubit] Filter page ${request.page} received: ${pageResponse.content.length} items (cache=$isFromCache)',
          );

          final currentState = state;

          if (isLoadMore && currentState is CustomerProductsLoaded) {
            // ✅ Validate: Chỉ append nếu page mới > page hiện tại
            if (pageResponse.page <= currentState.currentPage) {
              print(
                '⚠️ [CustomerProductsCubit] Skip duplicate page: response.page=${pageResponse.page}, current.page=${currentState.currentPage}',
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
              '🔍 [CustomerProductsCubit] Dedup check: response.page=${pageResponse.page}, current.page=${currentState.currentPage}, existing=${currentState.products.length}, new=${pageResponse.content.length}, unique=${newProducts.length}',
            );

            // ✅ GIẢI PHÁP: Nếu unique=0 VÀ còn trang tiếp theo → Tự động retry
            if (newProducts.isEmpty && pageResponse.hasNext && !isRetrying) {
              print(
                '🔄 [CustomerProductsCubit] unique=0 but hasNext=true → Auto retry next page',
              );
              final nextPage = pageResponse.page + 1;
              final nextRequest = FilterProductsRequest(
                isNew: request.isNew,
                isBestSeller: request.isBestSeller,
                isOnSale: request.isOnSale,
                isFeatured: request.isFeatured,
                isHighRating: request.isHighRating,
                campaignSlug: request.campaignSlug,
                priceRange: request.priceRange,
                supplierIds: request.supplierIds,
                sortBy: request.sortBy,
                page: nextPage,
                size: request.size,
              );
              _filterProductsInternal(
                request: nextRequest,
                productType: productType,
                isLoadMore: true,
                isRetrying: true,
                requestToken: requestToken, // ✅ Pass token cho recursive call
              );
              return;
            }

            // ✅ Append chỉ các sản phẩm mới
            final allProducts = [...currentState.products, ...newProducts];

            print(
              '📊 [CustomerProductsCubit] After load more: total=${allProducts.length} products (expected=${pageResponse.totalElements})',
            );

            // ✅ RACE CONDITION CHECK TRƯỚC KHI EMIT
            if (requestToken != _activeRequestToken) {
              print(
                '⚠️ [CustomerProductsCubit] SKIP emit load more: token outdated',
              );
              return;
            }

            emit(
              CustomerProductsLoaded(
                products: allProducts,
                currentPage: pageResponse.page,
                totalPages: pageResponse.totalPages,
                totalElements: pageResponse.totalElements,
                pageSize: pageResponse.size,
                hasNextPage: pageResponse.hasNext,
                hasPreviousPage: !pageResponse.first,
                isFromCache: false,
                isLoadingMore: false,
                productType: productType,
              ),
            );
          } else {
            // ✅ Load lần đầu hoặc filter mới
            print(
              '📊 [CustomerProductsCubit] Initial load: ${pageResponse.content.length} products',
            );

            // Reset accumulated list
            _accumulatedProducts[productType] = List.from(pageResponse.content);

            // Update current page
            _currentPages[productType] = request.page;
            // ✅ Update hasNextPage per type (fix infinite scroll)
            _hasNextPage[productType] = pageResponse.hasNext;

            // ✅ RACE CONDITION CHECK TRƯỚC KHI EMIT
            if (requestToken != _activeRequestToken) {
              print(
                '⚠️ [CustomerProductsCubit] SKIP emit initial: token outdated',
              );
              return;
            }

            // ✅ Emit with ACCUMULATED products
            emit(
              CustomerProductsLoaded(
                products: _accumulatedProducts[productType]!.cast(),
                currentPage: request.page,
                totalPages: pageResponse.totalPages,
                totalElements: pageResponse.totalElements,
                pageSize: pageResponse.size,
                hasNextPage: pageResponse.hasNext,
                hasPreviousPage: !pageResponse.first,
                isFromCache: isFromCache,
                isLoadingMore: false,
                productType: productType,
              ),
            );
          }
        },
      );
    } catch (e) {
      print('❌ [CustomerProductsCubit] filterProducts error: $e');

      final currentState = state;
      if (isLoadMore && currentState is CustomerProductsLoaded) {
        // ✅ Nếu load more lỗi, giữ nguyên data hiện tại
        emit(currentState.copyWith(isLoadingMore: false));
      } else {
        emit(CustomerProductsError(e.toString()));
      }
    }
  }

  /// Generate unique productType based on filter request
  String _generateProductType(FilterProductsRequest request) {
    // Determine primary filter type
    if (request.isNew == true) return 'filter-new';
    if (request.isBestSeller == true) return 'filter-bestseller';
    if (request.isOnSale == true) return 'filter-sale';
    if (request.isFeatured == true) return 'filter-featured';
    if (request.isHighRating == true) return 'filter-highrating';
    if (request.campaignSlug != null && request.campaignSlug!.isNotEmpty) {
      return 'filter-campaign-${request.campaignSlug}';
    }
    // Fallback for generic filters
    return 'filter-generic';
  }

  // ============================================
  // � CANCEL PENDING REFRESH - Gọi khi chuyển tab
  // ============================================

  /// Cancel tất cả pending refresh/load requests khi user chuyển tab
  /// Tăng token để invalidate tất cả requests đang chờ
  void cancelPendingRefresh() {
    final oldToken = _activeRequestToken;
    _activeRequestToken++; // ✅ Tăng token để invalidate pending requests
    _activeProductType = null; // ✅ Clear active type
    print(
      '🚫 [CustomerProductsCubit] cancelPendingRefresh: token $oldToken → $_activeRequestToken',
    );
  }

  // ============================================
  // �🗑️ CLEAR CACHE (CHỈ dùng khi F5 hard refresh)
  // ============================================

  Future<void> clearCache() async {
    print('[CustomerProductsCubit] 🗑️ clearCache - KHÔNG nên dùng với SWR!');
    try {
      await _repository.clearCache();
      // Clear accumulated products in memory
      _accumulatedProducts.forEach((key, value) => value.clear());
      _currentPages.updateAll((key, value) => 0);
      print('[CustomerProductsCubit] All customer product cache cleared');
    } catch (e) {
      print('[CustomerProductsCubit] clearCache error: $e');
    }
  }

  Future<void> clearCacheForType(String productType) async {
    print('[CustomerProductsCubit] clearCacheForType: $productType');
    try {
      await _repository.clearCacheForType(productType);
      _accumulatedProducts[productType]?.clear();
      _currentPages[productType] = 0;
      _hasNextPage[productType] = true; // ✅ Reset hasNext flag

      // ✅ Emit Loading state để che data cũ bằng skeleton
      emit(CustomerProductsLoading());

      print('[CustomerProductsCubit] Cache cleared for type: $productType');
    } catch (e) {
      print('[CustomerProductsCubit] clearCacheForType error: $e');
    }
  }

  // ============================================
  // 📐 SET PAGE SIZE (Gọi từ UI khi biết screen width)
  // ============================================

  void setPageSizeFromScreenWidth(double screenWidth) {
    final crossAxisCount = _calculateCrossAxisCount(screenWidth);
    _initialPageSize = crossAxisCount * 2; // 2 rows cho initial load
    _pageSize = crossAxisCount; // 1 row cho load more

    print(
      '📐 [CustomerProductsCubit] Page size: initial=$_initialPageSize, loadMore=$_pageSize (crossAxisCount=$crossAxisCount)',
    );
  }

  /// Tính số cột dựa trên screen width (giống logic categories screen)
  int _calculateCrossAxisCount(double screenWidth) {
    // Mobile: 2 cột
    if (screenWidth < 571) return 2;
    // Tablet/Desktop
    if (screenWidth >= 1535) return 5;
    if (screenWidth >= 1510) return 5;
    if (screenWidth >= 1310) return 4;
    if (screenWidth >= 1200) return 4;
    if (screenWidth >= 1100) return 4;
    if (screenWidth >= 1000) return 4;
    if (screenWidth >= 571) return 3;
    return 2;
  }

  // ============================================
  // 💖 WISHLIST MANAGEMENT WITH BROADCAST
  // ============================================

  /// Toggle wishlist và broadcast state update đến UI
  Future<void> toggleWishlist(String productId) async {
    try {
      final isNowWishlisted = await _repository.toggleWishlist(productId);
      print(
        '[CustomerProductsCubit] 💖 Toggled wishlist: $productId = $isNowWishlisted',
      );

      // Broadcast state update để UI tự động refresh
      _broadcastCurrentState();
    } catch (e) {
      print('[CustomerProductsCubit] ❌ Toggle wishlist error: $e');
    }
  }

  /// Add product to wishlist
  Future<void> addToWishlist(String productId) async {
    try {
      await _repository.addToWishlist(productId);
      print('[CustomerProductsCubit] ➕ Added to wishlist: $productId');
      _broadcastCurrentState();
    } catch (e) {
      print('[CustomerProductsCubit] ❌ Add to wishlist error: $e');
    }
  }

  /// Remove product from wishlist
  Future<void> removeFromWishlist(String productId) async {
    try {
      await _repository.removeFromWishlist(productId);
      print('[CustomerProductsCubit] ➖ Removed from wishlist: $productId');
      _broadcastCurrentState();
    } catch (e) {
      print('[CustomerProductsCubit] ❌ Remove from wishlist error: $e');
    }
  }

  /// Check if product is wishlisted
  bool isWishlisted(String productId) {
    return _repository.isWishlisted(productId);
  }

  /// Get all wishlisted product IDs
  Set<String> getWishlistIds() {
    return _repository.getWishlistIds();
  }

  /// Clear all wishlist
  Future<void> clearWishlist() async {
    try {
      await _repository.clearWishlist();
      print('[CustomerProductsCubit] 🗑️ Cleared all wishlist');
      _broadcastCurrentState();
    } catch (e) {
      print('[CustomerProductsCubit] ❌ Clear wishlist error: $e');
    }
  }

  /// Broadcast current state để trigger UI rebuild
  void _broadcastCurrentState() {
    final currentState = state;
    if (currentState is CustomerProductsLoaded) {
      // Re-emit cùng state để trigger rebuild (wishlist icons update)
      emit(
        CustomerProductsLoaded(
          products: currentState.products,
          currentPage: currentState.currentPage,
          totalPages: currentState.totalPages,
          totalElements: currentState.totalElements,
          pageSize: currentState.pageSize,
          hasNextPage: currentState.hasNextPage,
          hasPreviousPage: currentState.hasPreviousPage,
          isFromCache: currentState.isFromCache,
          productType: currentState.productType,
        ),
      );
    }
  }
}
