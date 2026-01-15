import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/product_detail_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_detail_response.dart';

/// 🎯 Product Detail Repository Implementation - Pure SWR Pattern
///
/// PUBLIC endpoint - không cần authentication
/// Cache strategy: Mỗi productId cache RIÊNG
/// Flow: Cache check → Emit cache → API call → Compare → Emit fresh if changed
class ProductDetailRepositoryImpl implements ProductDetailRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;

  // 💖 Wishlist Cache - Shared với CustomerProductRepository
  static final Set<String> _wishlistCache = {};
  static const String _wishlistCacheKey = 'customer_wishlist_ids';

  ProductDetailRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
  }) : _apiClient = apiClient ?? ApiClient(),
       _cacheManager = cacheManager ?? CacheManager() {
    _initWishlist();
  }

  // ============================================
  // 💖 WISHLIST MANAGEMENT
  // ============================================

  Future<void> _initWishlist() async {
    await _loadWishlistFromCache();
  }

  Future<void> _loadWishlistFromCache() async {
    final cached = _cacheManager.get<List<dynamic>>(
      _wishlistCacheKey,
      (data) => data as List<dynamic>,
    );
    if (cached != null) {
      _wishlistCache.clear();
      _wishlistCache.addAll(cached.cast<String>());
      print(
        '[ProductDetailRepo] 💖 Loaded ${_wishlistCache.length} wishlist items from cache',
      );
    }
  }

  Future<void> _saveWishlistToCache() async {
    await _cacheManager.set(
      _wishlistCacheKey,
      _wishlistCache.toList(),
      CachePolicy.cart, // 7 days persistence
    );
    print(
      '[ProductDetailRepo] 💾 Saved ${_wishlistCache.length} wishlist items to cache',
    );
  }

  @override
  Future<void> addToWishlist(String productId) async {
    _wishlistCache.add(productId);
    await _saveWishlistToCache();
    print('[ProductDetailRepo] ➕ Added $productId to wishlist');
  }

  @override
  Future<void> removeFromWishlist(String productId) async {
    _wishlistCache.remove(productId);
    await _saveWishlistToCache();
    print('[ProductDetailRepo] ➖ Removed $productId from wishlist');
  }

  @override
  Future<bool> toggleWishlist(String productId) async {
    final isWishlisted = _wishlistCache.contains(productId);
    if (isWishlisted) {
      await removeFromWishlist(productId);
    } else {
      await addToWishlist(productId);
    }
    return !isWishlisted; // Return new state
  }

  @override
  bool isWishlisted(String productId) {
    return _wishlistCache.contains(productId);
  }

  @override
  Set<String> getWishlistIds() {
    return Set.from(_wishlistCache);
  }

  @override
  Future<void> clearWishlist() async {
    _wishlistCache.clear();
    await _saveWishlistToCache();
    print('[ProductDetailRepo] 🗑️ Cleared all wishlist items');
  }

  // ============================================
  // 📦 PRODUCT DETAIL WITH SWR
  // ============================================

  @override
  Future<ProductDetailResponse> getProductDetailWithSWR({
    required String productId,
    required OnProductDetailDataReceived onDataReceived,
  }) async {
    print(
      '[ProductDetailRepo] 📦 getProductDetailWithSWR: productId=$productId',
    );

    final cacheKey = 'product_detail_$productId';

    // ✅ Step 1: STALE - Check cache và emit ngay lập tức (synchronous - NO await)
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedProduct = ProductDetailResponse.fromJson(cachedData);
        print(
          '[ProductDetailRepo] ✅ STALE: Cache hit! Emitting cached data immediately',
        );
        // ✅ Emit cache ngay lập tức - UI sẽ hiển thị luôn, không skeleton
        onDataReceived(cachedProduct, isFromCache: true);
      } catch (e, stackTrace) {
        print('[ProductDetailRepo] ❌ Cache parse error: $e');
        print('[ProductDetailRepo] ❌ Stack trace: $stackTrace');
        print('[ProductDetailRepo] ❌ Cached data: $cachedData');
      }
    } else {
      print('[ProductDetailRepo] ❌ Cache miss - Will show loading skeleton');
    }

    // Step 2: API call (background revalidation)
    try {
      print('[ProductDetailRepo] 🌐 API call for product detail...');

      final endpoint = ApiEndpoints.productDetail.replaceAll(
        '{productId}',
        productId,
      );
      print('[ProductDetailRepo] 📡 Endpoint: $endpoint');

      final response = await _apiClient.get<Map<String, dynamic>>(endpoint);

      if (!response.success || response.data == null) {
        print('[ProductDetailRepo] ❌ API failed: ${response.message}');
        if (cachedData != null)
          return ProductDetailResponse.fromJson(cachedData);
        throw Exception(response.message ?? 'Failed to load product detail');
      }

      print('[ProductDetailRepo] 📥 Response received successfully');

      // ✅ Extract 'data' field from API response wrapper (GIỐNG customer_product_repository_impl)
      final responseData = response.data!;
      print(
        '[ProductDetailRepo] 📋 Response structure: ${responseData.keys.toList()}',
      );

      // ✅ Get nested 'data' field
      final productData = responseData['data'] as Map<String, dynamic>;
      print(
        '[ProductDetailRepo] 📦 Product data fields: ${productData.keys.toList()}',
      );

      final freshData = ProductDetailResponse.fromJson(productData);
      print('[ProductDetailRepo] ✅ ProductDetailResponse parsed successfully');

      // ✅ Step 3: REVALIDATE - So sánh với cache
      bool shouldUpdate = cachedData == null;
      if (!shouldUpdate) {
        // So sánh JSON để phát hiện thay đổi
        final cachedJson = cachedData.toString();
        final freshJson = productData.toString();
        shouldUpdate = cachedJson != freshJson;
      }

      // ✅ Step 4: Update cache và emit nếu có thay đổi
      if (shouldUpdate) {
        print(
          '[ProductDetailRepo] 🔄 REVALIDATE: Data changed - Updating cache & emitting fresh data',
        );
        await _cacheManager.set(
          cacheKey,
          productData, // ✅ Lưu product data (không lưu wrapper)
          CachePolicy.products, // 15 minutes TTL
        );
        // ✅ Emit fresh data - UI sẽ cập nhật mượt mà
        onDataReceived(freshData, isFromCache: false);
      } else {
        print('[ProductDetailRepo] ✨ REVALIDATE: Data unchanged - Skip emit');
      }

      return freshData;
    } catch (e, stackTrace) {
      print('[ProductDetailRepo] ❌ API error: $e');
      print('[ProductDetailRepo] ❌ Stack trace: $stackTrace');
      rethrow;
    }
  }

  // ============================================
  // 🗑️ CLEAR CACHE
  // ============================================

  @override
  Future<void> clearProductCache(String productId) async {
    final cacheKey = 'product_detail_$productId';
    print('[ProductDetailRepo] 🗑️ Clearing cache for product: $productId');
    await _cacheManager.delete(cacheKey);
    print('[ProductDetailRepo] ✅ Cache cleared for product $productId');
  }

  @override
  Future<void> clearAllCache() async {
    print('[ProductDetailRepo] 🗑️ Clearing ALL product detail cache');
    await _cacheManager.deleteByPattern('product_detail_');
    print('[ProductDetailRepo] ✅ All product detail caches cleared');
  }
}
