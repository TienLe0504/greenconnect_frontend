// lib/features/14_Campaigns&DetailProduct/cubit/campaign_product_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/filter_products_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'campaign_product_state.dart';

/// 📦 Campaign Product Cubit - Quản lý sản phẩm campaigns với SWR Pattern
///
/// Chức năng:
/// - Load sản phẩm theo campaigns/filters
/// - Infinite scroll (load more)
/// - SWR: Cache-first, revalidate in background
/// - ✅ Cache riêng cho từng filter (isNew, isBestSeller, slug, etc.)
class CampaignProductCubit extends Cubit<CampaignProductState> {
  final CustomerProductRepository _repository;

  // ✅ Tự động tính page size dựa trên screen width
  int _pageSize = 10; // ✅ Default 10 sản phẩm
  int _initialPageSize = 10; // ✅ Initial load 10 sản phẩm

  // ✅ CACHE MAP: Lưu dữ liệu riêng cho TỪNG FILTER
  final Map<String, CampaignCacheData> _campaignCache = {};

  // ✅ ACTIVE KEY LOCKING: Chống Race Condition
  // Key của request đang được xử lý - nếu API trả về mà key khác thì bỏ qua
  String? _currentActiveKey;

  CampaignProductCubit({required CustomerProductRepository repository})
    : _repository = repository,
      super(CampaignProductInitial());

  /// ============================================
  /// 📦 FETCH PRODUCTS - Logic chặt chẽ theo URL
  /// URL → Filter → Key → Check Cache → (Có? Emit Cache : Emit Loading + API)
  /// ============================================

  Future<void> fetchProducts({
    required FilterProductsRequest filter, // ⚠️ BẮT BUỘC TRUYỀN FILTER (TỪ URL)
    bool isLoadMore = false,
  }) async {
    final currentState = state;

    // 1️⃣ TẠO KEY CACHE NGAY LẬP TỨC TỪ FILTER ĐẦU VÀO
    // Đây là key duy nhất định danh cho trang này (dựa trên URL)
    final String thisKey = _generateCampaignKey(filter);

    print(
      '📦 [CampaignProductCubit] fetchProducts: thisKey=$thisKey, isLoadMore=$isLoadMore',
    );

    // ============================================
    // 2️⃣ NẾU LÀ LOAD MORE
    // ============================================
    if (isLoadMore && currentState is CampaignProductLoaded) {
      if (currentState.isLoadingMore) {
        print('⚠️ [CampaignProductCubit] Already loading more, skip');
        return;
      }
      if (!currentState.hasNextPage) {
        print('⚠️ [CampaignProductCubit] No more pages, skip');
        return;
      }

      // ✅ Kiểm tra key có khớp với state hiện tại không
      final currentKey = _generateCampaignKey(currentState.currentFilter);
      if (currentKey != thisKey) {
        print(
          '⚠️ [CampaignProductCubit] Load more key mismatch! current=$currentKey, request=$thisKey',
        );
        return; // Không load more nếu key khác (đã chuyển sang danh mục khác)
      }

      print(
        '🔄 [CampaignProductCubit] Start loading more: current page=${currentState.currentPage}, total=${currentState.products.length}',
      );
      emit(currentState.copyWith(isLoadingMore: true));

      // ✅ Tính page tiếp theo
      final nextPage = currentState.currentPage + 1;

      await _loadProducts(
        filter: filter,
        campaignKey: thisKey,
        page: nextPage,
        size: _pageSize,
        isLoadMore: true,
      );
      return;
    }

    // ============================================
    // 3️⃣ NẾU LÀ LOAD MỚI (Initial Load / Chuyển Tab / Chuyển URL)
    // ============================================

    // ✅ CẬP NHẬT ACTIVE KEY NGAY LẬP TỨC (Chống Race Condition)
    // Bất kỳ API nào trả về với key khác sẽ bị bỏ qua
    _currentActiveKey = thisKey;
    print('🔒 [CampaignProductCubit] Active key locked: $thisKey');

    // ✅ BƯỚC QUAN TRỌNG: KIỂM TRA CACHE BẰNG KEY VỪA TẠO
    if (_campaignCache.containsKey(thisKey)) {
      final cachedData = _campaignCache[thisKey]!;
      print(
        '💾 [CampaignProductCubit] Cache HIT for $thisKey -> Emit Cache Data (${cachedData.products.length} products)',
      );

      // Có cache -> Emit luôn, không hiện Skeleton, không gọi API
      emit(
        CampaignProductLoaded(
          products: cachedData.products,
          currentFilter: filter, // ✅ Update filter mới nhất từ URL
          currentPage: cachedData.currentPage,
          pageSize: cachedData.pageSize,
          totalElements: cachedData.totalElements,
          totalPages: cachedData.totalPages,
          hasNextPage: cachedData.hasNextPage,
          hasPreviousPage: cachedData.hasPreviousPage,
          isLoadingMore: false,
          isFromCache: true,
        ),
      );
      return;
    }

    // ❌ KHÔNG CÓ CACHE -> EMIT LOADING (SKELETON) NGAY LẬP TỨC
    // Để xóa UI cũ, tránh hiện lộn xộn danh mục cũ
    print(
      '🆕 [CampaignProductCubit] Cache MISS for $thisKey -> Emit Loading (Skeleton)',
    );
    emit(CampaignProductLoading());

    // Gọi API trang 0
    await _loadProducts(
      filter: filter,
      campaignKey: thisKey,
      page: 0,
      size: _initialPageSize,
      isLoadMore: false,
    );
  }

  /// ============================================
  /// 📥 LOAD PRODUCTS (Internal method)
  /// ============================================

  Future<void> _loadProducts({
    required FilterProductsRequest filter,
    required String campaignKey,
    required int page,
    required int size,
    required bool isLoadMore,
    bool isRetrying = false,
  }) async {
    try {
      print(
        '🌐 [CampaignProductCubit] API call: key=$campaignKey, page=$page, size=$size, isRetrying=$isRetrying',
      );

      // ✅ Call API - repository dùng SWR nhưng cubit tự quản lý cache logic
      late PageProductResponse pageResponse;
      await _repository.filterProductsWithSWR(
        request: filter.copyWith(page: page, size: size),
        onDataReceived: (response, {required bool isFromCache}) {
          pageResponse = response;
        },
      );

      // ✅ RACE CONDITION CHECK: Kiểm tra key có còn active không
      // Nếu user đã chuyển sang tab khác trong lúc API đang chạy -> BỎ QUA kết quả này
      if (_currentActiveKey != campaignKey && !isLoadMore) {
        print(
          '⚠️ [CampaignProductCubit] RACE CONDITION DETECTED! '
          'Response key=$campaignKey but active key=$_currentActiveKey. '
          'Discarding stale response.',
        );
        return; // ✅ VỨT BỎ dữ liệu cũ, không emit
      }

      print(
        '✅ [CampaignProductCubit] Loaded: ${pageResponse.content.length} items (page $page/${pageResponse.totalPages - 1}, hasNext=${pageResponse.hasNext})',
      );

      final currentState = state;

      if (isLoadMore && currentState is CampaignProductLoaded) {
        // ✅ Validate: Chỉ append nếu page mới > page hiện tại
        if (pageResponse.page <= currentState.currentPage) {
          print(
            '⚠️ [CampaignProductCubit] Skip duplicate page: response.page=${pageResponse.page}, current.page=${currentState.currentPage}',
          );
          emit(currentState.copyWith(isLoadingMore: false));
          return;
        }

        // ✅ Deduplicate: Loại bỏ sản phẩm trùng lặp bằng ID
        final existingIds = currentState.products.map((p) => p.id).toSet();
        final newProducts = (pageResponse.content as List)
            .where((p) => !existingIds.contains(p.id))
            .cast<ProductResponse>()
            .toList();

        print(
          '🔍 [CampaignProductCubit] Dedup check: response.page=${pageResponse.page}, current.page=${currentState.currentPage}, existing=${currentState.products.length}, new=${pageResponse.content.length}, unique=${newProducts.length}',
        );

        // ✅ Nếu unique=0 VÀ còn trang tiếp theo → Tự động retry
        if (newProducts.isEmpty && pageResponse.hasNext && !isRetrying) {
          print(
            '🔄 [CampaignProductCubit] unique=0 but hasNext=true → Auto retry next page',
          );
          final nextPage = pageResponse.page + 1;
          await _loadProducts(
            filter: filter,
            campaignKey: campaignKey,
            page: nextPage,
            size: size,
            isLoadMore: true,
            isRetrying: true,
          );
          return;
        }

        // ✅ Append chỉ các sản phẩm mới
        final allProducts = [...currentState.products, ...newProducts];

        print(
          '📊 [CampaignProductCubit] After load more: total=${allProducts.length} products (expected=${pageResponse.totalElements})',
        );

        // ✅ RACE CONDITION CHECK cho Load More: Kiểm tra key còn khớp không
        final currentKey = _generateCampaignKey(currentState.currentFilter);
        if (currentKey != campaignKey) {
          print(
            '⚠️ [CampaignProductCubit] Load more race condition! '
            'Response for $campaignKey but current state is $currentKey. Discarding.',
          );
          return;
        }

        final newState = CampaignProductLoaded(
          products: allProducts,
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

        // ✅ UPDATE CACHE: Lưu TẤT CẢ products đã load
        _updateCampaignCache(campaignKey, newState);
      } else {
        // ============================================
        // 🆕 INITIAL LOAD: Load lần đầu hoặc filter mới
        // ============================================

        // ✅ RACE CONDITION CHECK: Kiểm tra lần nữa trước khi emit
        if (_currentActiveKey != campaignKey) {
          print(
            '⚠️ [CampaignProductCubit] Initial load race condition! '
            'Response for $campaignKey but active key=$_currentActiveKey. Discarding.',
          );
          return;
        }

        final newProducts = (pageResponse.content as List)
            .cast<ProductResponse>();

        print(
          '🆕 [CampaignProductCubit] Initial load success: ${newProducts.length} products for key=$campaignKey',
        );

        final newState = CampaignProductLoaded(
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

        // ✅ UPDATE CACHE
        _updateCampaignCache(campaignKey, newState);
      }
    } catch (e) {
      print('❌ [CampaignProductCubit] _loadProducts error: $e');
      final currentState = state;
      if (currentState is CampaignProductLoaded) {
        emit(currentState.copyWith(isLoadingMore: false));
      } else {
        emit(CampaignProductError(e.toString()));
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
      '📐 [CampaignProductCubit] Screen width=$screenWidth → crossAxis=$crossAxisCount, initial=$_initialPageSize, loadMore=$_pageSize',
    );
  }

  /// Tính số cột dựa trên screen width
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

  /// ============================================
  /// � APPLY FILTER (Áp dụng filter mới)
  /// ============================================

  Future<void> applyFilter(FilterProductsRequest newFilter) async {
    print('🔄 [CampaignProductCubit] applyFilter: $newFilter');
    await fetchProducts(filter: newFilter, isLoadMore: false);
  }

  /// ============================================
  /// 🔀 CHANGE SORT (Thay đổi sắp xếp)
  /// ============================================

  Future<void> changeSortType(
    String sortType,
    FilterProductsRequest baseFilter,
  ) async {
    print('🔀 [CampaignProductCubit] changeSortType: $sortType');

    // ✅ Tạo filter mới với sort type mới - dựa trên baseFilter từ UI
    final newFilter = baseFilter.copyWith(sortBy: sortType);
    await fetchProducts(filter: newFilter, isLoadMore: false);
  }

  /// ============================================
  /// �💖 WISHLIST MANAGEMENT
  /// ============================================

  Future<void> toggleWishlist(String productId) async {
    final currentState = state;
    if (currentState is! CampaignProductLoaded) return;

    // ✅ Update local state immediately
    final updatedProducts = currentState.products.map((p) {
      if (p.id == productId) {
        return p; // Toggle logic handled by repository
      }
      return p;
    }).toList();

    emit(currentState.copyWith(products: updatedProducts));
  }

  /// Lấy danh sách wishlist IDs
  Set<String> getWishlistIds() {
    return {}; // ✅ Return empty set, actual wishlist managed by FavoritesCubit
  }

  /// ============================================
  /// 🔑 KEY GENERATION - PHẢI CHUẨN XÁC THEO URL
  /// ============================================
  String _generateCampaignKey(FilterProductsRequest filter) {
    // Đây là nơi định danh URL -> Key
    final parts = <String>[];

    // 1. Loại Campaign (Lấy từ URL params) - CHỈ CHỌN 1 LOẠI
    if (filter.isNew == true) {
      parts.add('isNew');
    } else if (filter.isBestSeller == true) {
      parts.add('isBestSeller');
    } else if (filter.isOnSale == true) {
      parts.add('isOnSale');
    } else if (filter.isFeatured == true) {
      parts.add('isFeatured');
    } else if (filter.isHighRating == true) {
      parts.add('isHighRating');
    } else if (filter.campaignSlug != null && filter.campaignSlug!.isNotEmpty) {
      parts.add('slug:${filter.campaignSlug}');
    } else {
      parts.add('normal');
    }

    // 2. Sort (Lấy từ Sort UI/URL)
    parts.add('sort:${filter.sortBy ?? 'NEWEST'}');

    // 3. Các bộ lọc khác (Price, Category, Supplier)
    if (filter.priceRange != null) parts.add('price:${filter.priceRange}');

    // Sort list id để đảm bảo [1,2] giống [2,1]
    if (filter.categoryIds != null && filter.categoryIds!.isNotEmpty) {
      final list = List<String>.from(filter.categoryIds!)..sort();
      parts.add('cats:${list.join('_')}');
    }
    if (filter.supplierIds != null && filter.supplierIds!.isNotEmpty) {
      final list = List<String>.from(filter.supplierIds!)..sort();
      parts.add('sups:${list.join('_')}');
    }

    // Ví dụ Key: "isNew|sort:NEWEST" hoặc "slug:flash-sale|sort:PRICE_ASC"
    return parts.join('|');
  }

  /// ============================================
  /// 💾 UPDATE CAMPAIGN CACHE: Lưu TẤT CẢ data đã load vào cache
  /// Bao gồm: TẤT CẢ products đã load (initial + load more), page cuối cùng, hasNextPage
  /// ============================================
  void _updateCampaignCache(String campaignKey, CampaignProductLoaded state) {
    final oldCache = _campaignCache[campaignKey];
    print(
      '💾 [BEFORE UPDATE] campaignKey=$campaignKey, current cache=${oldCache?.products.length ?? 0} products (page ${oldCache?.currentPage ?? -1})',
    );

    _campaignCache[campaignKey] = CampaignCacheData(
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
      '💾 [AFTER UPDATE] Cache SAVED for $campaignKey: ${state.products.length}/${state.totalElements} products, page ${state.currentPage}/${state.totalPages - 1}, hasNext=${state.hasNextPage}',
    );
  }

  /// ============================================
  /// 🗑️ CLEAR CACHE
  /// ============================================

  Future<void> clearCache() async {
    print('🗑️ [CampaignProductCubit] Clearing all cache');
    _campaignCache.clear(); // ✅ Xóa tất cả campaign cache
    emit(CampaignProductInitial());
    print('🗑️ [CampaignProductCubit] All campaign cache cleared (local map)');
  }

  /// ============================================
  /// 🗑️ CLEAR SPECIFIC CAMPAIGN CACHE
  /// ============================================
  void clearCampaignCache(FilterProductsRequest? filter) {
    if (filter != null) {
      final campaignKey = _generateCampaignKey(filter);
      _campaignCache.remove(campaignKey);
      print('🗑️ [CampaignProductCubit] Cleared cache for: $campaignKey');
    }
  }
}
