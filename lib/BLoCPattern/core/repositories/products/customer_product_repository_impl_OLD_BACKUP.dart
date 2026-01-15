// import 'dart:convert';

// import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
// import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
// import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
// import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';

// /// 🎯 Customer Product Repository Implementation - SWR Pattern
// ///
// /// PUBLIC endpoints - không cần authentication
// /// Page size cố định: 10 items
// ///
// /// 🚀 SWR Strategy:
// /// - Mỗi page được cache riêng: customer_products_latest_p0, p1, p2...
// /// - Nhưng emit sẽ là TỔNG tất cả products đã fetch từ tất cả pages
// /// - Khi fetch page mới → Check cache page đó → Append vào list tổng → Emit
// class CustomerProductRepositoryImpl implements CustomerProductRepository {
//   final ApiClient _apiClient;
//   final CacheManager _cacheManager;

//   // 💖 Wishlist Cache - Lưu trữ tất cả product IDs đã được yêu thích
//   static final Set<String> _wishlistCache = {};
//   static const String _wishlistCacheKey = 'customer_wishlist_ids';

//   CustomerProductRepositoryImpl({
//     ApiClient? apiClient,
//     CacheManager? cacheManager,
//   }) : _apiClient = apiClient ?? ApiClient(),
//        _cacheManager = cacheManager ?? CacheManager() {
//     _initWishlist(); // ✅ Gọi async init
//   }

//   // ============================================
//   // 💖 WISHLIST MANAGEMENT
//   // ============================================

//   /// Initialize wishlist - Load từ cache
//   Future<void> _initWishlist() async {
//     await _loadWishlistFromCache();
//   }

//   /// Load wishlist từ persistent cache
//   Future<void> _loadWishlistFromCache() async {
//     final cached = _cacheManager.get<List<dynamic>>(
//       _wishlistCacheKey,
//       (data) => data as List<dynamic>,
//     );
//     if (cached != null) {
//       _wishlistCache.clear();
//       _wishlistCache.addAll(cached.cast<String>());
//       print(
//         '[CustomerProductRepo] 💖 Loaded ${_wishlistCache.length} wishlist items from cache',
//       );
//     }
//   }

//   /// Save wishlist to persistent cache
//   Future<void> _saveWishlistToCache() async {
//     await _cacheManager.set(
//       _wishlistCacheKey,
//       _wishlistCache.toList(),
//       CachePolicy.cart, // 7 days persistence
//     );
//     print(
//       '[CustomerProductRepo] 💾 Saved ${_wishlistCache.length} wishlist items to cache',
//     );
//   }

//   /// Add product to wishlist
//   Future<void> addToWishlist(String productId) async {
//     _wishlistCache.add(productId);
//     await _saveWishlistToCache();
//     print('[CustomerProductRepo] ➕ Added $productId to wishlist');
//   }

//   /// Remove product from wishlist
//   Future<void> removeFromWishlist(String productId) async {
//     _wishlistCache.remove(productId);
//     await _saveWishlistToCache();
//     print('[CustomerProductRepo] ➖ Removed $productId from wishlist');
//   }

//   /// Toggle wishlist status
//   Future<bool> toggleWishlist(String productId) async {
//     final isWishlisted = _wishlistCache.contains(productId);
//     if (isWishlisted) {
//       await removeFromWishlist(productId);
//     } else {
//       await addToWishlist(productId);
//     }
//     return !isWishlisted; // Return new state
//   }

//   /// Check if product is wishlisted
//   bool isWishlisted(String productId) {
//     return _wishlistCache.contains(productId);
//   }

//   /// Get all wishlisted product IDs
//   Set<String> getWishlistIds() {
//     return Set.from(_wishlistCache);
//   }

//   /// Clear all wishlist
//   Future<void> clearWishlist() async {
//     _wishlistCache.clear();
//     await _saveWishlistToCache();
//     print('[CustomerProductRepo] 🗑️ Cleared all wishlist items');
//   }

//   /// Helper: Parse paginated response
//   PageProductResponse _parsePageProductResponse(
//     Map<String, dynamic> responseData,
//   ) {
//     // ✅ Extract 'data' field from API response wrapper
//     final data = responseData['data'] as Map<String, dynamic>;
//     return PageProductResponse.fromJson(data);
//   }

//   // ============================================
//   // 📦 LATEST PRODUCTS (Sản phẩm mới nhất)
//   // ============================================

//   @override
//   Future<PageProductResponse> getLatestProductsWithSWR({
//     required int page,
//     required int size,
//     required OnCustomerProductsDataReceived onDataReceived,
//   }) async {
//     print(
//       '[CustomerProductRepo] 📦 getLatestProductsWithSWR: page=$page, size=$size',
//     );

//     final cacheKey = 'customer_products_latest_p${page}_s$size';

//     // Step 1: Try to get THIS PAGE from cache (NO await - synchronous)
//     final cachedData = _cacheManager.get<Map<String, dynamic>>(
//       cacheKey,
//       (data) => data as Map<String, dynamic>,
//     );

//     if (cachedData != null) {
//       try {
//         final cachedPage = PageProductResponse.fromJson(cachedData);
//         print(
//           '[CustomerProductRepo] ✅ Cache hit (latest page $page): ${cachedPage.content.length} items',
//         );
//         // ✅ Emit cache immediately
//         onDataReceived(cachedPage, isFromCache: true);
//       } catch (e) {
//         print('[CustomerProductRepo] ⚠️ Cache corrupted (latest): $e');
//       }
//     } else {
//       print('[CustomerProductRepo] ❌ Cache miss (latest page $page)');
//     }

//     // Step 2: Fetch from API (PUBLIC - no auth)
//     try {
//       print('[CustomerProductRepo] 🌐 API call (latest - public)...');

//       final response = await _apiClient.get<Map<String, dynamic>>(
//         ApiEndpoints.productsCustomerLatestPage,
//         queryParameters: {'page': page, 'size': size},
//       );

//       if (!response.success || response.data == null) {
//         print(
//           '[CustomerProductRepo] ❌ API failed (latest): ${response.message}',
//         );
//         if (cachedData != null) return PageProductResponse.fromJson(cachedData);
//         throw Exception(response.message ?? 'Failed to load latest products');
//       }

//       // Parse response
//       final freshData = _parsePageProductResponse(response.data!);
//       print(
//         '[CustomerProductRepo] ✅ API success (latest): ${freshData.content.length} items',
//       );

//       // Step 3: Compare & update cache for THIS PAGE ONLY
//       if (cachedData == null ||
//           jsonEncode(freshData.toJson()) != jsonEncode(cachedData)) {
//         print(
//           '[CustomerProductRepo] 🔄 Data changed (latest page $page) → Update cache',
//         );
//         await _cacheManager.set(
//           cacheKey,
//           freshData.toJson(),
//           CachePolicy.products,
//         );

//         // ✅ Emit fresh data (SWR revalidation)
//         onDataReceived(freshData, isFromCache: false);
//       } else {
//         print(
//           '[CustomerProductRepo] ✅ Data unchanged (latest page $page) → No re-emit',
//         );
//       }

//       return freshData;
//     } catch (e) {
//       print('[CustomerProductRepo] ❌ API error (latest): $e');
//       if (cachedData != null) return PageProductResponse.fromJson(cachedData);
//       rethrow;
//     }
//   }

//   // ============================================
//   // 🔥 BEST SELLING PRODUCTS (Bán chạy)
//   // ============================================

//   @override
//   Future<PageProductResponse> getBestSellingProductsWithSWR({
//     required int page,
//     required int size,
//     required OnCustomerProductsDataReceived onDataReceived,
//   }) async {
//     print(
//       '[CustomerProductRepo] 🔥 getBestSellingProductsWithSWR: page=$page, size=$size',
//     );

//     final cacheKey = 'customer_products_best_selling_p${page}_s$size';
//     const productType = 'best-selling';

//     // Step 1: Cache (NO await)
//     final cachedPageData = _cacheManager.get<Map<String, dynamic>>(
//       cacheKey,
//       (data) => data as Map<String, dynamic>,
//     );

//     if (cachedPageData != null) {
//       try {
//         final cachedPageResponse = PageProductResponse.fromJson(cachedPageData);
//         print(
//           '[CustomerProductRepo] ✅ Cache hit (best-selling page $page): ${cachedPageResponse.content.length} items',
//         );

//         // ✅ Append cached page to total list
//         _totalProductsCache[productType]!.addAll(cachedPageResponse.content);

//         // ✅ Create total response with all accumulated products
//         final totalResponse = cachedPageResponse.copyWith(
//           content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//           page: page,
//           first: page == 0,
//           last: !cachedPageResponse.hasNext,
//         );

//         onDataReceived(totalResponse, isFromCache: true);
//       } catch (e) {
//         print('[CustomerProductRepo] ⚠️ Cache corrupted (best-selling): $e');
//       }
//     } else {
//       print('[CustomerProductRepo] ❌ Cache miss (best-selling page $page)');
//     }

//     // Step 2: API
//     try {
//       final response = await _apiClient.get<Map<String, dynamic>>(
//         ApiEndpoints.productsCustomerBestSellingPage,
//         queryParameters: {'page': page, 'size': size},
//       );

//       if (!response.success || response.data == null) {
//         if (cachedPageData != null) {
//           final cachedPageResponse = PageProductResponse.fromJson(cachedPageData);
//           return cachedPageResponse.copyWith(
//             content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//             page: page,
//             first: page == 0,
//             last: !cachedPageResponse.hasNext,
//           );
//         }
//         throw Exception(
//           response.message ?? 'Failed to load best-selling products',
//         );
//       }

//       final freshPageData = _parsePageProductResponse(response.data!);
//       print(
//         '[CustomerProductRepo] ✅ API success (best-selling): ${freshPageData.content.length} items',
//       );

//       // Step 3: Update cache
//       if (cachedPageData == null ||
//           jsonEncode(freshPageData.toJson()) != jsonEncode(cachedPageData)) {
//         await _cacheManager.set(
//           cacheKey,
//           freshPageData.toJson(),
//           CachePolicy.products,
//         );

//         // ✅ Also append to total list if not already there
//         if (cachedPageData == null) {
//           _totalProductsCache[productType]!.addAll(freshPageData.content);
//         }

//         // ✅ SAVE TOTAL CACHE to persistence
//         await _saveTotalCache(productType);

//         // ✅ Emit total response with all accumulated products
//         final totalResponse = freshPageData.copyWith(
//           content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//           page: page,
//           first: page == 0,
//           last: !freshPageData.hasNext,
//         );

//         onDataReceived(totalResponse, isFromCache: false);
//       }

//       return freshPageData.copyWith(
//         content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//         page: page,
//         first: page == 0,
//         last: !freshPageData.hasNext,
//       );
//     } catch (e) {
//       print('[CustomerProductRepo] ❌ API error (best-selling): $e');
//       if (cachedPageData != null) {
//         final cachedPageResponse = PageProductResponse.fromJson(cachedPageData);
//         return cachedPageResponse.copyWith(
//           content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//           page: page,
//           first: page == 0,
//           last: !cachedPageResponse.hasNext,
//         );
//       }
//       rethrow;
//     }
//   }

//   // ============================================
//   // ⚡ FLASH SALE PRODUCTS (Khuyến mãi)
//   // ============================================

//   @override
//   Future<PageProductResponse> getFlashSaleProductsWithSWR({
//     required int page,
//     required int size,
//     required OnCustomerProductsDataReceived onDataReceived,
//   }) async {
//     print(
//       '[CustomerProductRepo] ⚡ getFlashSaleProductsWithSWR: page=$page, size=$size',
//     );

//     final cacheKey = 'customer_products_flash_sale_p${page}_s$size';
//     const productType = 'flash-sale';

//     // Step 1: Cache (NO await)
//     final cachedPageData = _cacheManager.get<Map<String, dynamic>>(
//       cacheKey,
//       (data) => data as Map<String, dynamic>,
//     );

//     if (cachedPageData != null) {
//       try {
//         final cachedPageResponse = PageProductResponse.fromJson(cachedPageData);
//         print(
//           '[CustomerProductRepo] ✅ Cache hit (flash-sale page $page): ${cachedPageResponse.content.length} items',
//         );

//         // ✅ Append cached page to total list
//         _totalProductsCache[productType]!.addAll(cachedPageResponse.content);

//         // ✅ Create total response with all accumulated products
//         final totalResponse = cachedPageResponse.copyWith(
//           content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//           page: page,
//           first: page == 0,
//           last: !cachedPageResponse.hasNext,
//         );

//         onDataReceived(totalResponse, isFromCache: true);
//       } catch (e) {
//         print('[CustomerProductRepo] ⚠️ Cache corrupted (flash-sale): $e');
//       }
//     } else {
//       print('[CustomerProductRepo] ❌ Cache miss (flash-sale page $page)');
//     }

//     // Step 2: API
//     try {
//       final response = await _apiClient.get<Map<String, dynamic>>(
//         ApiEndpoints.productsCustomerFlashSalePage,
//         queryParameters: {'page': page, 'size': size},
//       );

//       if (!response.success || response.data == null) {
//         if (cachedPageData != null) {
//           final cachedPageResponse = PageProductResponse.fromJson(cachedPageData);
//           return cachedPageResponse.copyWith(
//             content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//             page: page,
//             first: page == 0,
//             last: !cachedPageResponse.hasNext,
//           );
//         }
//         throw Exception(
//           response.message ?? 'Failed to load flash-sale products',
//         );
//       }

//       final freshPageData = _parsePageProductResponse(response.data!);
//       print(
//         '[CustomerProductRepo] ✅ API success (flash-sale): ${freshPageData.content.length} items',
//       );

//       // Step 3: Update cache
//       if (cachedPageData == null ||
//           jsonEncode(freshPageData.toJson()) != jsonEncode(cachedPageData)) {
//         await _cacheManager.set(
//           cacheKey,
//           freshPageData.toJson(),
//           CachePolicy.products,
//         );

//         // ✅ Also append to total list if not already there
//         if (cachedPageData == null) {
//           _totalProductsCache[productType]!.addAll(freshPageData.content);
//         }

//         // ✅ SAVE TOTAL CACHE to persistence
//         await _saveTotalCache(productType);

//         // ✅ Emit total response with all accumulated products
//         final totalResponse = freshPageData.copyWith(
//           content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//           page: page,
//           first: page == 0,
//           last: !freshPageData.hasNext,
//         );

//         onDataReceived(totalResponse, isFromCache: false);
//       }

//       return freshPageData.copyWith(
//         content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//         page: page,
//         first: page == 0,
//         last: !freshPageData.hasNext,
//       );
//     } catch (e) {
//       print('[CustomerProductRepo] ❌ API error (flash-sale): $e');
//       if (cachedPageData != null) {
//         final cachedPageResponse = PageProductResponse.fromJson(cachedPageData);
//         return cachedPageResponse.copyWith(
//           content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//           page: page,
//           first: page == 0,
//           last: !cachedPageResponse.hasNext,
//         );
//       }
//       rethrow;
//     }
//   }

//   // ============================================
//   // ⭐ FEATURED PRODUCTS (Nổi bật)
//   // ============================================

//   @override
//   Future<PageProductResponse> getFeaturedProductsWithSWR({
//     required int page,
//     required int size,
//     required OnCustomerProductsDataReceived onDataReceived,
//   }) async {
//     print(
//       '[CustomerProductRepo] ⭐ getFeaturedProductsWithSWR: page=$page, size=$size',
//     );

//     final cacheKey = 'customer_products_featured_p${page}_s$size';
//     const productType = 'featured';

//     // Step 1: Cache (NO await)
//     final cachedPageData = _cacheManager.get<Map<String, dynamic>>(
//       cacheKey,
//       (data) => data as Map<String, dynamic>,
//     );

//     if (cachedPageData != null) {
//       try {
//         final cachedPageResponse = PageProductResponse.fromJson(cachedPageData);
//         print(
//           '[CustomerProductRepo] ✅ Cache hit (featured page $page): ${cachedPageResponse.content.length} items',
//         );

//         // ✅ Append cached page to total list
//         _totalProductsCache[productType]!.addAll(cachedPageResponse.content);

//         // ✅ Create total response with all accumulated products
//         final totalResponse = cachedPageResponse.copyWith(
//           content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//           page: page,
//           first: page == 0,
//           last: !cachedPageResponse.hasNext,
//         );

//         onDataReceived(totalResponse, isFromCache: true);
//       } catch (e) {
//         print('[CustomerProductRepo] ⚠️ Cache corrupted (featured): $e');
//       }
//     } else {
//       print('[CustomerProductRepo] ❌ Cache miss (featured page $page)');
//     }

//     // Step 2: API
//     try {
//       final response = await _apiClient.get<Map<String, dynamic>>(
//         ApiEndpoints.productsCustomerFeaturedPage,
//         queryParameters: {'page': page, 'size': size},
//       );

//       if (!response.success || response.data == null) {
//         if (cachedPageData != null) {
//           final cachedPageResponse = PageProductResponse.fromJson(cachedPageData);
//           return cachedPageResponse.copyWith(
//             content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//             page: page,
//             first: page == 0,
//             last: !cachedPageResponse.hasNext,
//           );
//         }
//         throw Exception(response.message ?? 'Failed to load featured products');
//       }

//       final freshPageData = _parsePageProductResponse(response.data!);
//       print(
//         '[CustomerProductRepo] ✅ API success (featured): ${freshPageData.content.length} items',
//       );

//       // Step 3: Update cache
//       if (cachedPageData == null ||
//           jsonEncode(freshPageData.toJson()) != jsonEncode(cachedPageData)) {
//         await _cacheManager.set(
//           cacheKey,
//           freshPageData.toJson(),
//           CachePolicy.products,
//         );

//         // ✅ Also append to total list if not already there
//         if (cachedPageData == null) {
//           _totalProductsCache[productType]!.addAll(freshPageData.content);
//         }

//         // ✅ SAVE TOTAL CACHE to persistence
//         await _saveTotalCache(productType);

//         // ✅ Emit total response with all accumulated products
//         final totalResponse = freshPageData.copyWith(
//           content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//           page: page,
//           first: page == 0,
//           last: !freshPageData.hasNext,
//         );

//         onDataReceived(totalResponse, isFromCache: false);
//       }

//       return freshPageData.copyWith(
//         content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//         page: page,
//         first: page == 0,
//         last: !freshPageData.hasNext,
//       );
//     } catch (e) {
//       print('[CustomerProductRepo] ❌ API error (featured): $e');
//       if (cachedPageData != null) {
//         final cachedPageResponse = PageProductResponse.fromJson(cachedPageData);
//         return cachedPageResponse.copyWith(
//           content: _totalProductsCache[productType]!.cast<ProductResponse>(),
//           page: page,
//           first: page == 0,
//           last: !cachedPageResponse.hasNext,
//         );
//       }
//       rethrow;
//     }
//   }

//   // ============================================
//   // 🗑️ CLEAR CACHE
//   // ============================================

//   @override
//   Future<void> clearCache() async {
//     print('[CustomerProductRepo] 🗑️ Clearing ALL cache (pages + totals)');

//     // Clear individual page caches
//     await _cacheManager.deleteByPattern('customer_products_');

//     // Clear total caches from memory
//     _totalProductsCache['latest']!.clear();
//     _totalProductsCache['best-selling']!.clear();
//     _totalProductsCache['flash-sale']!.clear();
//     _totalProductsCache['featured']!.clear();

//     // Clear total cache from persistence
//     await _cacheManager.delete(_totalCacheKeyLatest);
//     await _cacheManager.delete(_totalCacheKeyBestSelling);
//     await _cacheManager.delete(_totalCacheKeyFlashSale);
//     await _cacheManager.delete(_totalCacheKeyFeatured);

//     print('[CustomerProductRepo] ✅ All caches cleared');
//   }

//   @override
//   Future<void> clearCacheForType(String productType) async {
//     print('[CustomerProductRepo] 🗑️ Clearing cache for type: $productType');

//     // Clear individual page caches for this type
//     await _cacheManager.deleteByPattern('customer_products_$productType');

//     // Clear total cache from memory
//     _totalProductsCache[productType]?.clear();

//     // Clear total cache from persistence
//     final cacheKey = _getTotalCacheKey(productType);
//     await _cacheManager.delete(cacheKey);

//     print('[CustomerProductRepo] ✅ Cache cleared for $productType');
//   }
// }
