import 'dart:convert';

import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/filter_products_request.dart';

/// 🎯 Customer Product Repository Implementation - Pure SWR Pattern
///
/// PUBLIC endpoints - không cần authentication
/// Page size: 10 items
///
/// 🚀 SWR Strategy (GIỐNG SUPPLIER PATTERN):
/// - Mỗi page cache RIÊNG: customer_products_latest_p0, p1, p2...
/// - Repository CHỈ emit PageProductResponse của page đó
/// - KHÔNG accumulate - để Cubit xử lý append logic
/// - Flow: Cache check → Emit cache → API call → Compare → Emit fresh if changed
class CustomerProductRepositoryImpl implements CustomerProductRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;

  // 💖 Wishlist Cache - Lưu trữ tất cả product IDs đã được yêu thích
  static final Set<String> _wishlistCache = {};
  static const String _wishlistCacheKey = 'customer_wishlist_ids';

  CustomerProductRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
  }) : _apiClient = apiClient ?? ApiClient(),
       _cacheManager = cacheManager ?? CacheManager() {
    _initWishlist();
  }

  // ============================================
  // 💖 WISHLIST MANAGEMENT
  // ============================================

  /// Initialize wishlist - Load từ cache
  Future<void> _initWishlist() async {
    await _loadWishlistFromCache();
  }

  /// Load wishlist từ persistent cache
  Future<void> _loadWishlistFromCache() async {
    final cached = _cacheManager.get<List<dynamic>>(
      _wishlistCacheKey,
      (data) => data as List<dynamic>,
    );
    if (cached != null) {
      _wishlistCache.clear();
      _wishlistCache.addAll(cached.cast<String>());
      print(
        '[CustomerProductRepo] 💖 Loaded ${_wishlistCache.length} wishlist items from cache',
      );
    }
  }

  /// Save wishlist to persistent cache
  Future<void> _saveWishlistToCache() async {
    await _cacheManager.set(
      _wishlistCacheKey,
      _wishlistCache.toList(),
      CachePolicy.cart, // 7 days persistence
    );
    print(
      '[CustomerProductRepo] 💾 Saved ${_wishlistCache.length} wishlist items to cache',
    );
  }

  /// Add product to wishlist
  Future<void> addToWishlist(String productId) async {
    _wishlistCache.add(productId);
    await _saveWishlistToCache();
    print('[CustomerProductRepo] ➕ Added $productId to wishlist');
  }

  /// Remove product from wishlist
  Future<void> removeFromWishlist(String productId) async {
    _wishlistCache.remove(productId);
    await _saveWishlistToCache();
    print('[CustomerProductRepo] ➖ Removed $productId from wishlist');
  }

  /// Toggle wishlist status
  Future<bool> toggleWishlist(String productId) async {
    final isWishlisted = _wishlistCache.contains(productId);
    if (isWishlisted) {
      await removeFromWishlist(productId);
    } else {
      await addToWishlist(productId);
    }
    return !isWishlisted; // Return new state
  }

  /// Check if product is wishlisted
  bool isWishlisted(String productId) {
    return _wishlistCache.contains(productId);
  }

  /// Get all wishlisted product IDs
  Set<String> getWishlistIds() {
    return Set.from(_wishlistCache);
  }

  /// Clear all wishlist
  Future<void> clearWishlist() async {
    _wishlistCache.clear();
    await _saveWishlistToCache();
    print('[CustomerProductRepo] 🗑️ Cleared all wishlist items');
  }

  /// Helper: Parse paginated response
  PageProductResponse _parsePageProductResponse(
    Map<String, dynamic> responseData,
  ) {
    // ✅ Extract 'data' field from API response wrapper
    final data = responseData['data'] as Map<String, dynamic>;
    return PageProductResponse.fromJson(data);
  }

  // ============================================
  // 📦 LATEST PRODUCTS (Sản phẩm mới nhất)
  // ============================================

  @override
  Future<PageProductResponse> getLatestProductsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  }) async {
    print(
      '[CustomerProductRepo] 📦 getLatestProductsWithSWR: page=$page, size=$size',
    );

    final cacheKey = 'customer_products_latest_p${page}_s$size';

    // Step 1: Check cache (synchronous - NO await)
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedPage = PageProductResponse.fromJson(cachedData);
        print(
          '[CustomerProductRepo] ✅ Cache hit (latest page $page): ${cachedPage.content.length} items',
        );
        // ✅ Emit cache immediately
        onDataReceived(cachedPage, isFromCache: true);
      } catch (e) {
        print('[CustomerProductRepo] ⚠️ Cache corrupted (latest): $e');
      }
    } else {
      print('[CustomerProductRepo] ❌ Cache miss (latest page $page)');
    }

    // Step 2: API call (background revalidation)
    try {
      print('[CustomerProductRepo] 🌐 API call (latest)...');

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.productsCustomerLatestPage,
        queryParameters: {'page': page, 'size': size},
      );

      if (!response.success || response.data == null) {
        print(
          '[CustomerProductRepo] ❌ API failed (latest): ${response.message}',
        );
        if (cachedData != null) return PageProductResponse.fromJson(cachedData);
        throw Exception(response.message ?? 'Failed to load latest products');
      }

      final freshData = _parsePageProductResponse(response.data!);
      print(
        '[CustomerProductRepo] ✅ API success (latest): ${freshData.content.length} items',
      );

      // Step 3: Compare & update cache
      if (cachedData == null ||
          jsonEncode(freshData.toJson()) != jsonEncode(cachedData)) {
        print(
          '[CustomerProductRepo] 🔄 Data changed (latest page $page) → Update cache + emit',
        );
        await _cacheManager.set(
          cacheKey,
          freshData.toJson(),
          CachePolicy.products,
        );
        // ✅ Emit fresh data (SWR revalidation)
        onDataReceived(freshData, isFromCache: false);
      } else {
        print(
          '[CustomerProductRepo] ✅ Data unchanged (latest page $page) → Silent revalidation',
        );
      }

      return freshData;
    } catch (e) {
      print('[CustomerProductRepo] ❌ API error (latest): $e');
      if (cachedData != null) return PageProductResponse.fromJson(cachedData);
      rethrow;
    }
  }

  // ============================================
  // 🔥 BEST SELLING PRODUCTS (Bán chạy)
  // ============================================

  @override
  Future<PageProductResponse> getBestSellingProductsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  }) async {
    print(
      '[CustomerProductRepo] 🔥 getBestSellingProductsWithSWR: page=$page, size=$size',
    );

    final cacheKey = 'customer_products_best_selling_p${page}_s$size';

    // Step 1: Cache check
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedPage = PageProductResponse.fromJson(cachedData);
        print(
          '[CustomerProductRepo] ✅ Cache hit (best-selling page $page): ${cachedPage.content.length} items',
        );
        onDataReceived(cachedPage, isFromCache: true);
      } catch (e) {
        print('[CustomerProductRepo] ⚠️ Cache corrupted (best-selling): $e');
      }
    } else {
      print('[CustomerProductRepo] ❌ Cache miss (best-selling page $page)');
    }

    // Step 2: API
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.productsCustomerBestSellingPage,
        queryParameters: {'page': page, 'size': size},
      );

      if (!response.success || response.data == null) {
        if (cachedData != null) return PageProductResponse.fromJson(cachedData);
        throw Exception(
          response.message ?? 'Failed to load best-selling products',
        );
      }

      final freshData = _parsePageProductResponse(response.data!);
      print(
        '[CustomerProductRepo] ✅ API success (best-selling): ${freshData.content.length} items',
      );

      // Step 3: Update cache
      if (cachedData == null ||
          jsonEncode(freshData.toJson()) != jsonEncode(cachedData)) {
        await _cacheManager.set(
          cacheKey,
          freshData.toJson(),
          CachePolicy.products,
        );
        onDataReceived(freshData, isFromCache: false);
      }

      return freshData;
    } catch (e) {
      print('[CustomerProductRepo] ❌ API error (best-selling): $e');
      if (cachedData != null) return PageProductResponse.fromJson(cachedData);
      rethrow;
    }
  }

  // ============================================
  // ⚡ FLASH SALE PRODUCTS (Khuyến mãi)
  // ============================================

  @override
  Future<PageProductResponse> getFlashSaleProductsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  }) async {
    print(
      '[CustomerProductRepo] ⚡ getFlashSaleProductsWithSWR: page=$page, size=$size',
    );

    final cacheKey = 'customer_products_flash_sale_p${page}_s$size';

    // Step 1: Cache check
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedPage = PageProductResponse.fromJson(cachedData);
        print(
          '[CustomerProductRepo] ✅ Cache hit (flash-sale page $page): ${cachedPage.content.length} items',
        );
        onDataReceived(cachedPage, isFromCache: true);
      } catch (e) {
        print('[CustomerProductRepo] ⚠️ Cache corrupted (flash-sale): $e');
      }
    } else {
      print('[CustomerProductRepo] ❌ Cache miss (flash-sale page $page)');
    }

    // Step 2: API
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.productsCustomerFlashSalePage,
        queryParameters: {'page': page, 'size': size},
      );

      if (!response.success || response.data == null) {
        if (cachedData != null) return PageProductResponse.fromJson(cachedData);
        throw Exception(
          response.message ?? 'Failed to load flash-sale products',
        );
      }

      final freshData = _parsePageProductResponse(response.data!);
      print(
        '[CustomerProductRepo] ✅ API success (flash-sale): ${freshData.content.length} items',
      );

      // Step 3: Update cache
      if (cachedData == null ||
          jsonEncode(freshData.toJson()) != jsonEncode(cachedData)) {
        await _cacheManager.set(
          cacheKey,
          freshData.toJson(),
          CachePolicy.products,
        );
        onDataReceived(freshData, isFromCache: false);
      }

      return freshData;
    } catch (e) {
      print('[CustomerProductRepo] ❌ API error (flash-sale): $e');
      if (cachedData != null) return PageProductResponse.fromJson(cachedData);
      rethrow;
    }
  }

  // ============================================
  // ⭐ FEATURED PRODUCTS (Nổi bật)
  // ============================================

  @override
  Future<PageProductResponse> getFeaturedProductsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  }) async {
    print(
      '[CustomerProductRepo] ⭐ getFeaturedProductsWithSWR: page=$page, size=$size',
    );

    final cacheKey = 'customer_products_featured_p${page}_s$size';

    // Step 1: Cache check
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedPage = PageProductResponse.fromJson(cachedData);
        print(
          '[CustomerProductRepo] ✅ Cache hit (featured page $page): ${cachedPage.content.length} items',
        );
        onDataReceived(cachedPage, isFromCache: true);
      } catch (e) {
        print('[CustomerProductRepo] ⚠️ Cache corrupted (featured): $e');
      }
    } else {
      print('[CustomerProductRepo] ❌ Cache miss (featured page $page)');
    }

    // Step 2: API
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.productsCustomerFeaturedPage,
        queryParameters: {'page': page, 'size': size},
      );

      if (!response.success || response.data == null) {
        if (cachedData != null) return PageProductResponse.fromJson(cachedData);
        throw Exception(response.message ?? 'Failed to load featured products');
      }

      final freshData = _parsePageProductResponse(response.data!);
      print(
        '[CustomerProductRepo] ✅ API success (featured): ${freshData.content.length} items',
      );

      // Step 3: Update cache
      if (cachedData == null ||
          jsonEncode(freshData.toJson()) != jsonEncode(cachedData)) {
        await _cacheManager.set(
          cacheKey,
          freshData.toJson(),
          CachePolicy.products,
        );
        onDataReceived(freshData, isFromCache: false);
      }

      return freshData;
    } catch (e) {
      print('[CustomerProductRepo] ❌ API error (featured): $e');
      if (cachedData != null) return PageProductResponse.fromJson(cachedData);
      rethrow;
    }
  }

  // ============================================
  // 🌟 TOP RATED WITH REVIEWS PRODUCTS (Đánh giá cao)
  // ============================================

  @override
  Future<PageProductResponse> getTopRatedWithReviewsProductsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  }) async {
    print(
      '[CustomerProductRepo] 🌟 getTopRatedWithReviewsProductsWithSWR: page=$page, size=$size',
    );

    final cacheKey = 'customer_products_top_rated_reviews_p${page}_s$size';

    // Step 1: Cache check
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedPage = _parsePageProductResponse(cachedData);
        print(
          '[CustomerProductRepo] ✅ Cache hit (top-rated-reviews page $page)',
        );
        onDataReceived(cachedPage, isFromCache: true);
      } catch (e) {
        print('[CustomerProductRepo] ❌ Cache parse error: $e');
      }
    } else {
      print(
        '[CustomerProductRepo] ❌ Cache miss (top-rated-reviews page $page)',
      );
    }

    // Step 2: API
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.productsCustomerTopRatedWithReviewsPage,
        queryParameters: {'page': page, 'size': size},
      );

      if (!response.success || response.data == null) {
        throw Exception('Failed to load top rated products with reviews');
      }

      final freshData = _parsePageProductResponse(response.data!);
      print(
        '[CustomerProductRepo] 🌐 API success (top-rated-reviews): ${freshData.content.length} items',
      );

      // Step 3: Update cache
      if (cachedData == null ||
          json.encode(freshData.toJson()) != json.encode(cachedData)) {
        await _cacheManager.set(cacheKey, response.data, CachePolicy.products);
        print(
          '[CustomerProductRepo] 💾 Cache updated (top-rated-reviews page $page)',
        );
        onDataReceived(freshData, isFromCache: false);
      } else {
        print('[CustomerProductRepo] ⚡ Data unchanged - skip emit');
      }

      return freshData;
    } catch (e) {
      print('[CustomerProductRepo] ❌ API error (top-rated-reviews): $e');
      if (cachedData != null) return PageProductResponse.fromJson(cachedData);
      rethrow;
    }
  }

  // ============================================
  // 🔍 FILTER PRODUCTS (Lọc theo nhiều tiêu chí)
  // ============================================

  @override
  Future<PageProductResponse> filterProductsWithSWR({
    required FilterProductsRequest request,
    required OnCustomerProductsDataReceived onDataReceived,
    bool skipCache = false, // ✅ Skip cache khi apply filter
  }) async {
    print(
      '[CustomerProductRepo] 🔍 filterProductsWithSWR: page=${request.page}, size=${request.size}, skipCache=$skipCache',
    );
    print('   Filters: ${request.toString()}');

    // Generate unique cache key based on all filter params
    final cacheKey = _generateFilterCacheKey(request);

    // ✅ Khai báo cachedData ở scope ngoài để dùng trong try-catch sau
    Map<String, dynamic>? cachedData;

    // ✅ Nếu skipCache = true (apply filter), clear cache và không đọc cache
    if (skipCache) {
      print(
        '[CustomerProductRepo] 🗑️ Skip cache (apply filter) - clearing cache for: $cacheKey',
      );
      await _cacheManager.delete(cacheKey); // ✅ Dùng delete thay vì remove
      cachedData = null; // ✅ Đảm bảo không dùng cache
    } else {
      // Step 1: Check cache (synchronous - NO await) - CHỈ KHI KHÔNG SKIP CACHE
      cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        try {
          final cachedPage = PageProductResponse.fromJson(cachedData);
          print(
            '[CustomerProductRepo] ✅ Cache hit (filter page ${request.page}): ${cachedPage.content.length} items',
          );
          // ✅ Emit cache immediately
          onDataReceived(cachedPage, isFromCache: true);
        } catch (e) {
          print('[CustomerProductRepo] ⚠️ Cache corrupted (filter): $e');
          cachedData = null; // ✅ Reset nếu cache bị corrupt
        }
      } else {
        print(
          '[CustomerProductRepo] ❌ Cache miss (filter page ${request.page})',
        );
      }
    }

    // Step 2: API call (background revalidation) - ✅ ĐỔI SANG GET
    try {
      print('[CustomerProductRepo] 🌐 API GET (filter)...');

      // ✅ Build query parameters từ FilterProductsRequest
      final queryParams = <String, dynamic>{
        'page': request.page,
        'size': request.size,
      };

      // ✅ Thêm sort parameter (enum: NEWEST, PRICE_ASC, NAME_DESC...)
      if (request.sortBy != null && request.sortBy!.isNotEmpty) {
        queryParams['sortBy'] =
            request.sortBy; // Backend dùng 'sortBy', KHÔNG phải 'sort'
      }

      // ✅ Thêm các filter flags
      if (request.isNew == true) queryParams['isNew'] = true;
      if (request.isBestSeller == true) queryParams['isBestSeller'] = true;
      if (request.isOnSale == true) queryParams['isOnSale'] = true;
      if (request.isFeatured == true) queryParams['isFeatured'] = true;
      if (request.isHighRating == true) queryParams['isHighRating'] = true;

      // ✅ Thêm campaign slug
      if (request.campaignSlug != null && request.campaignSlug!.isNotEmpty) {
        queryParams['campaignSlug'] = request.campaignSlug;
      }

      // ✅ Thêm price range
      if (request.priceRange != null && request.priceRange!.isNotEmpty) {
        queryParams['priceRange'] = request.priceRange;
      }

      // ✅ Thêm category IDs
      if (request.categoryIds != null && request.categoryIds!.isNotEmpty) {
        queryParams['categoryIds'] = request.categoryIds!.join(',');
      }

      // ✅ Thêm supplier IDs
      if (request.supplierIds != null && request.supplierIds!.isNotEmpty) {
        queryParams['supplierIds'] = request.supplierIds!.join(',');
      }

      // ✅ GỌI GET ENDPOINT
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.productsCustomerFilter,
        queryParameters: queryParams,
      );

      if (!response.success || response.data == null) {
        print(
          '[CustomerProductRepo] ❌ API failed (filter): ${response.message}',
        );
        if (cachedData != null) return PageProductResponse.fromJson(cachedData);
        throw Exception(response.message ?? 'Failed to filter products');
      }

      final freshData = _parsePageProductResponse(response.data!);
      print(
        '[CustomerProductRepo] ✅ API success (filter): ${freshData.content.length} items',
      );

      // Step 3: Compare & update cache
      if (cachedData == null ||
          jsonEncode(freshData.toJson()) != jsonEncode(cachedData)) {
        print(
          '[CustomerProductRepo] 🔄 Data changed (filter page ${request.page}) → Update cache + emit',
        );
        await _cacheManager.set(
          cacheKey,
          freshData.toJson(),
          CachePolicy.products,
        );
        // ✅ Emit fresh data (SWR revalidation)
        onDataReceived(freshData, isFromCache: false);
      } else {
        print(
          '[CustomerProductRepo] ✅ Data unchanged (filter page ${request.page}) → Silent revalidation',
        );
      }

      return freshData;
    } catch (e) {
      print('[CustomerProductRepo] ❌ API error (filter): $e');
      if (cachedData != null) return PageProductResponse.fromJson(cachedData);
      rethrow;
    }
  }

  /// Helper: Generate cache key từ filter request
  String _generateFilterCacheKey(FilterProductsRequest request) {
    // Build deterministic key từ tất cả filter params
    final parts = <String>['customer_products_filter'];

    if (request.categoryIds != null && request.categoryIds!.isNotEmpty) {
      parts.add('cat_${request.categoryIds!.join(',')}');
    }
    if (request.supplierIds != null && request.supplierIds!.isNotEmpty) {
      parts.add('sup_${request.supplierIds!.join(',')}');
    }
    if (request.priceRange != null) {
      parts.add('price_${request.priceRange}');
    }
    if (request.isNew == true) parts.add('new');
    if (request.isBestSeller == true) parts.add('bestseller');
    if (request.isOnSale == true) parts.add('sale');
    if (request.isFeatured == true) parts.add('featured');
    if (request.isHighRating == true) parts.add('highrating');
    if (request.campaignSlug != null) {
      parts.add('campaign_${request.campaignSlug}');
    }

    parts.add('p${request.page}_s${request.size}');

    return parts.join('_');
  }

  // ============================================
  // 🎯 PERSONAL RECOMMENDATIONS (Gợi ý cá nhân hóa từ Recombee)
  // ============================================

  @override
  Future<PageProductResponse> getPersonalRecommendationsWithSWR({
    required int page,
    required int size,
    required OnCustomerProductsDataReceived onDataReceived,
  }) async {
    print(
      '[CustomerProductRepo] 🎯 getPersonalRecommendationsWithSWR: page=$page, size=$size',
    );

    final cacheKey =
        'customer_products_personal_recommendations_p${page}_s$size';

    // Step 1: Cache check
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedPage = PageProductResponse.fromJson(cachedData);
        print(
          '[CustomerProductRepo] ✅ Cache hit (personal-recommendations page $page): ${cachedPage.content.length} items',
        );
        onDataReceived(cachedPage, isFromCache: true);
      } catch (e) {
        print(
          '[CustomerProductRepo] ⚠️ Cache corrupted (personal-recommendations): $e',
        );
      }
    } else {
      print(
        '[CustomerProductRepo] ❌ Cache miss (personal-recommendations page $page)',
      );
    }

    // Step 2: API call
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.productsPersonalRecommendations,
        queryParameters: {'page': page, 'size': size},
      );

      if (!response.success || response.data == null) {
        if (cachedData != null) return PageProductResponse.fromJson(cachedData);
        throw Exception(
          response.message ?? 'Failed to load personal recommendations',
        );
      }

      final freshData = _parsePageProductResponse(response.data!);
      print(
        '[CustomerProductRepo] ✅ API success (personal-recommendations): ${freshData.content.length} items, page=${freshData.page}, hasNext=${freshData.hasNext}, totalPages=${freshData.totalPages}',
      );

      // Step 3: Update cache
      if (cachedData == null ||
          jsonEncode(freshData.toJson()) != jsonEncode(cachedData)) {
        await _cacheManager.set(
          cacheKey,
          freshData.toJson(),
          CachePolicy.products,
        );
        onDataReceived(freshData, isFromCache: false);
      }

      return freshData;
    } catch (e) {
      print('[CustomerProductRepo] ❌ API error (personal-recommendations): $e');
      if (cachedData != null) return PageProductResponse.fromJson(cachedData);
      rethrow;
    }
  }

  // ============================================
  // 🗑️ CLEAR CACHE (CHỈ dùng khi F5 hard refresh)
  // ============================================

  @override
  Future<void> clearCache() async {
    print('[CustomerProductRepo] 🗑️ Clearing ALL product cache');
    await _cacheManager.deleteByPattern('customer_products_');
    print('[CustomerProductRepo] ✅ All product caches cleared');
  }

  @override
  Future<void> clearCacheForType(String productType) async {
    print('[CustomerProductRepo] 🗑️ Clearing cache for type: $productType');
    await _cacheManager.deleteByPattern('customer_products_$productType');
    print('[CustomerProductRepo] ✅ Cache cleared for $productType');
  }
}
