import 'dart:convert';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/data/repositories/product_category_repository.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';

/// Implementation của ProductCategoryRepository với SWR pattern
class ProductCategoryRepositoryImpl implements ProductCategoryRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;

  // Wishlist state (in-memory)
  final Set<String> _wishlistIds = {};
  static const String _wishlistCacheKey = 'product_category_wishlist';

  ProductCategoryRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
  }) : _apiClient = apiClient ?? ApiClient(),
       _cacheManager = cacheManager ?? CacheManager() {
    _loadWishlistFromStorage();
  }

  /// ============================================
  /// 📦 SEARCH PRODUCTS WITH SWR PATTERN
  /// ============================================

  @override
  Future<PageProductResponse> searchProducts(
    ProductFilterRequest filter,
    int page,
    int size, {
    bool skipCache = false,
  }) async {
    print(
      '📦 [ProductCategoryRepo] searchProducts: filter=$filter, page=$page, size=$size, skipCache=$skipCache',
    );

    // 1. Tạo cache key duy nhất
    final cacheKey = _generateCacheKey(filter, page, size);
    print('🔑 [ProductCategoryRepo] Cache key: $cacheKey');

    // ✅ Nếu skipCache = true: Xóa cache và không đọc cache
    if (skipCache) {
      try {
        await _cacheManager.delete(cacheKey);
        print(
          '🗑️ [ProductCategoryRepo] Cache deleted for $cacheKey (skipCache=true)',
        );
      } catch (e) {
        print('⚠️ [ProductCategoryRepo] Failed to delete cache: $e');
      }
    }

    // 2. STALE: Đọc từ cache và return ngay lập tức (chỉ khi skipCache=false)
    PageProductResponse? cachedData;
    if (!skipCache) {
      try {
        final cachedMap = _cacheManager.get<Map<String, dynamic>>(
          cacheKey,
          (data) => data as Map<String, dynamic>,
        );

        if (cachedMap != null) {
          cachedData = PageProductResponse.fromJson(cachedMap);

          // ✅ Update wishlist status cho cached data
          cachedData = _updateWishlistStatus(cachedData);

          print(
            '✅ [ProductCategoryRepo] Cache HIT: ${cachedData.content.length} items',
          );
        } else {
          print('❌ [ProductCategoryRepo] Cache MISS');
        }
      } catch (e) {
        print('⚠️ [ProductCategoryRepo] Cache read error: $e');
      }
    } else {
      print('🚫 [ProductCategoryRepo] Skipping cache read (skipCache=true)');
    }

    // 3. REVALIDATE: Gọi API trong background
    try {
      // ✅ Tạo query params từ filter NHƯNG override page và size
      final queryParams = filter.toQueryParameters();
      queryParams['page'] = page; // ✅ Override page
      queryParams['size'] = size; // ✅ Override size

      print(
        '🌐 [ProductCategoryRepo] API call with params: page=$page, size=$size',
      );

      final response = await _apiClient.get(
        '/products', // Endpoint: GET /products
        queryParameters: queryParams,
      );

      print(
        '🔍 [ProductCategoryRepo] API Response Status: ${response.statusCode}',
      );
      print(
        '🔍 [ProductCategoryRepo] API Response Data Type: ${response.data.runtimeType}',
      );
      print('🔍 [ProductCategoryRepo] API Response Data: ${response.data}');

      if (response.data != null) {
        // ✅ Parse response data
        var responseData = response.data;

        // ✅ Kiểm tra xem response có phải là Map không
        if (responseData is! Map<String, dynamic>) {
          throw Exception(
            'Invalid response format: expected Map, got ${responseData.runtimeType}',
          );
        }

        // ✅ Kiểm tra xem có wrap trong ApiResponse không (có field "data")
        if (responseData.containsKey('data') && responseData['data'] is Map) {
          print('🔍 [ProductCategoryRepo] Unwrapping ApiResponse.data');
          responseData = responseData['data'] as Map<String, dynamic>;
        }

        PageProductResponse freshData;
        try {
          freshData = PageProductResponse.fromJson(responseData);
        } catch (e, stackTrace) {
          print('❌ [ProductCategoryRepo] Error parsing response: $e');
          print('📄 Response data: $responseData');
          print('📚 Stack trace: $stackTrace');
          throw Exception('Failed to parse product response: $e');
        }

        print(
          '🔄 [ProductCategoryRepo] API response: ${freshData.content.length} items',
        );

        // ✅ Update wishlist status cho fresh data
        freshData = _updateWishlistStatus(freshData);

        // 4. So sánh với cache
        final freshMap = freshData.toJson();

        if (cachedData != null) {
          final cachedMap = cachedData.toJson();
          final cachedJson = jsonEncode(cachedMap);
          final freshJson = jsonEncode(freshMap);

          if (cachedJson != freshJson) {
            print('🔄 [ProductCategoryRepo] Data changed, updating cache');
            await _cacheManager.set(
              cacheKey,
              freshMap,
              CachePolicy.products, // 15 minutes
            );
            return freshData; // Return fresh data
          } else {
            print('✅ [ProductCategoryRepo] Data unchanged');
            return cachedData; // Return cached data (tránh re-render)
          }
        } else {
          // Không có cache, lưu và return fresh data
          print('💾 [ProductCategoryRepo] Saving to cache');
          await _cacheManager.set(
            cacheKey,
            freshMap,
            CachePolicy.products, // 15 minutes
          );
          return freshData;
        }
      } else {
        throw Exception('API returned null data');
      }
    } catch (e) {
      print('❌ [ProductCategoryRepo] API error: $e');

      // Nếu có cache, return cache dù API lỗi
      if (cachedData != null) {
        print(
          '⚠️ [ProductCategoryRepo] Returning cached data due to API error',
        );
        return cachedData;
      }

      // Không có cache, throw error
      throw Exception('Failed to load products: $e');
    }
  }

  /// Tạo cache key duy nhất cho filter và page
  String _generateCacheKey(ProductFilterRequest filter, int page, int size) {
    final filterHash = filter.hashCode;
    return 'product_category_${filterHash}_page_${page}_size_$size';
  }

  /// Update wishlist status cho tất cả products trong page
  PageProductResponse _updateWishlistStatus(PageProductResponse pageData) {
    // ⚠️ ProductResponse không có copyWith, phải rebuild từ JSON
    final updatedContent = pageData.content.map((product) {
      final json = product.toJson();
      json['isFavorited'] = _wishlistIds.contains(product.id);
      return ProductResponse.fromJson(json);
    }).toList();

    return pageData.copyWith(content: updatedContent);
  }

  /// ============================================
  /// 💖 WISHLIST MANAGEMENT
  /// ============================================

  @override
  Future<bool> toggleWishlist(String productId) async {
    print('💖 [ProductCategoryRepo] toggleWishlist: $productId');

    try {
      if (_wishlistIds.contains(productId)) {
        await removeFromWishlist(productId);
        return false;
      } else {
        await addToWishlist(productId);
        return true;
      }
    } catch (e) {
      print('❌ [ProductCategoryRepo] toggleWishlist error: $e');
      rethrow;
    }
  }

  @override
  Future<void> addToWishlist(String productId) async {
    print('➕ [ProductCategoryRepo] addToWishlist: $productId');

    try {
      // Gọi API để thêm vào wishlist
      final response = await _apiClient.post(
        '/api/v1/customer/wishlist/add',
        data: {'productId': productId},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _wishlistIds.add(productId);
        await _saveWishlistToStorage();
        print('✅ [ProductCategoryRepo] Added to wishlist successfully');
      } else {
        throw Exception('Failed to add to wishlist: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [ProductCategoryRepo] addToWishlist error: $e');
      rethrow;
    }
  }

  @override
  Future<void> removeFromWishlist(String productId) async {
    print('➖ [ProductCategoryRepo] removeFromWishlist: $productId');

    try {
      // Gọi API để xóa khỏi wishlist
      final response = await _apiClient.post(
        '/api/v1/customer/wishlist/remove',
        data: {'productId': productId},
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        _wishlistIds.remove(productId);
        await _saveWishlistToStorage();
        print('✅ [ProductCategoryRepo] Removed from wishlist successfully');
      } else {
        throw Exception(
          'Failed to remove from wishlist: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ [ProductCategoryRepo] removeFromWishlist error: $e');
      rethrow;
    }
  }

  @override
  bool isWishlisted(String productId) {
    return _wishlistIds.contains(productId);
  }

  @override
  Set<String> getWishlistIds() {
    return Set.from(_wishlistIds);
  }

  /// Load wishlist từ cache
  Future<void> _loadWishlistFromStorage() async {
    try {
      final cached = _cacheManager.get<List<dynamic>>(
        _wishlistCacheKey,
        (data) => data as List<dynamic>,
      );

      if (cached != null) {
        _wishlistIds.addAll(cached.cast<String>());
        print(
          '✅ [ProductCategoryRepo] Loaded ${_wishlistIds.length} wishlist items',
        );
      }
    } catch (e) {
      print('⚠️ [ProductCategoryRepo] Load wishlist error: $e');
    }
  }

  /// Lưu wishlist vào cache
  Future<void> _saveWishlistToStorage() async {
    try {
      await _cacheManager.set(
        _wishlistCacheKey,
        _wishlistIds.toList(),
        CachePolicy.cart, // 7 days
      );
      print(
        '💾 [ProductCategoryRepo] Saved ${_wishlistIds.length} wishlist items',
      );
    } catch (e) {
      print('⚠️ [ProductCategoryRepo] Save wishlist error: $e');
    }
  }

  /// ============================================
  /// 🗑️ CACHE MANAGEMENT
  /// ============================================

  @override
  Future<void> clearCache() async {
    print('🗑️ [ProductCategoryRepo] clearCache');
    try {
      // CacheManager không có clear all method, nên bỏ qua
      print('✅ [ProductCategoryRepo] Cache clear requested');
    } catch (e) {
      print('❌ [ProductCategoryRepo] clearCache error: $e');
    }
  }

  @override
  Future<void> clearCacheForFilter(ProductFilterRequest filter) async {
    print('🗑️ [ProductCategoryRepo] clearCacheForFilter: $filter');
    try {
      // Clear cache cho tất cả các page của filter này
      // Simplified: delete first few pages
      for (int page = 0; page < 10; page++) {
        for (int size in [10, 20, 30]) {
          final key = _generateCacheKey(filter, page, size);
          await _cacheManager.delete(key);
        }
      }
      print('✅ [ProductCategoryRepo] Cache cleared for filter');
    } catch (e) {
      print('❌ [ProductCategoryRepo] clearCacheForFilter error: $e');
    }
  }
}
