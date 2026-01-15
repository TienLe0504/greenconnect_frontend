import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/data/repositories/elasticsearch/elasticsearch_repository.dart';
import 'package:green_connect/data/repositories/elasticsearch/request_response/es_product_filter_request.dart';

/// 🔍 Elasticsearch Repository Implementation với SWR Pattern
class ElasticsearchRepositoryImpl implements ElasticsearchRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;

  ElasticsearchRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
  }) : _apiClient = apiClient ?? ApiClient(),
       _cacheManager = cacheManager ?? CacheManager();

  /// ============================================
  /// 🔍 TÌM KIẾM CƠ BẢN
  /// ============================================

  @override
  Future<PageEsProductResponse> searchProducts({
    String? keyword,
    required int page,
    required int size,
  }) async {
    print(
      '🔍 [ElasticsearchRepo] searchProducts: keyword="$keyword", page=$page, size=$size',
    );

    // 1. Tạo cache key
    final cacheKey = _generateBasicCacheKey(keyword, page, size);
    print('🔑 [ElasticsearchRepo] Cache key: $cacheKey');

    // 2. STALE: Đọc từ cache
    PageEsProductResponse? cachedData;
    try {
      final cachedMap = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedMap != null) {
        cachedData = PageEsProductResponse.fromJson(cachedMap);
        print(
          '✅ [ElasticsearchRepo] Cache HIT: ${cachedData.content.length} items',
        );
      } else {
        print('❌ [ElasticsearchRepo] Cache MISS');
      }
    } catch (e) {
      print('⚠️ [ElasticsearchRepo] Cache read error: $e');
    }

    // 3. REVALIDATE: Gọi API trong background
    try {
      final queryParams = <String, dynamic>{'page': page, 'size': size};

      if (keyword != null && keyword.isNotEmpty) {
        queryParams['keyword'] = keyword;
      }

      print('🌐 [ElasticsearchRepo] API call: /search/products');

      final response = await _apiClient.get(
        '/search/products',
        queryParameters: queryParams,
      );

      print(
        '🔍 [ElasticsearchRepo] API Response Status: ${response.statusCode}',
      );

      if (response.data != null) {
        var responseData = response.data;

        if (responseData is! Map<String, dynamic>) {
          throw Exception(
            'Invalid response format: expected Map, got ${responseData.runtimeType}',
          );
        }

        final freshData = PageEsProductResponse.fromJson(responseData);
        print(
          '✅ [ElasticsearchRepo] API SUCCESS: ${freshData.content.length} items',
        );

        // 4. Cập nhật cache
        await _cacheManager.set(cacheKey, responseData, CachePolicy.products);
        print('💾 [ElasticsearchRepo] Cache updated');

        return freshData;
      } else {
        throw Exception('Response data is null');
      }
    } catch (e) {
      print('❌ [ElasticsearchRepo] API error: $e');

      // 5. Nếu có cache, trả về cache
      if (cachedData != null) {
        print('🔄 [ElasticsearchRepo] Returning stale cache');
        return cachedData;
      }

      // 6. Không có cache, throw error
      rethrow;
    }
  }

  /// ============================================
  /// 🔍 TÌM KIẾM NÂNG CAO
  /// ============================================

  @override
  Future<PageEsProductResponse> advancedSearch({
    required EsProductFilterRequest filter,
    required int page,
    required int size,
  }) async {
    print(
      '🔍 [ElasticsearchRepo] advancedSearch: filter=$filter, page=$page, size=$size',
    );

    // 1. Tạo cache key
    final cacheKey = _generateAdvancedCacheKey(filter, page, size);
    print('🔑 [ElasticsearchRepo] Cache key: $cacheKey');

    // 2. STALE: Đọc từ cache
    PageEsProductResponse? cachedData;
    try {
      final cachedMap = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedMap != null) {
        cachedData = PageEsProductResponse.fromJson(cachedMap);
        print(
          '✅ [ElasticsearchRepo] Cache HIT: ${cachedData.content.length} items',
        );
      } else {
        print('❌ [ElasticsearchRepo] Cache MISS');
      }
    } catch (e) {
      print('⚠️ [ElasticsearchRepo] Cache read error: $e');
    }

    // 3. REVALIDATE: Gọi API trong background
    try {
      final queryParams = filter.toQueryParameters();
      queryParams['page'] = page;
      queryParams['size'] = size;

      print('🌐 [ElasticsearchRepo] API call: /search/products/advanced');
      print('📋 [ElasticsearchRepo] Query params: $queryParams');

      final response = await _apiClient.get(
        '/search/products/advanced',
        queryParameters: queryParams,
      );

      print(
        '🔍 [ElasticsearchRepo] API Response Status: ${response.statusCode}',
      );

      if (response.data != null) {
        var responseData = response.data;

        if (responseData is! Map<String, dynamic>) {
          throw Exception(
            'Invalid response format: expected Map, got ${responseData.runtimeType}',
          );
        }

        final freshData = PageEsProductResponse.fromJson(responseData);
        print(
          '✅ [ElasticsearchRepo] API SUCCESS: ${freshData.content.length} items',
        );

        // 4. Cập nhật cache
        await _cacheManager.set(cacheKey, responseData, CachePolicy.products);
        print('💾 [ElasticsearchRepo] Cache updated');

        return freshData;
      } else {
        throw Exception('Response data is null');
      }
    } catch (e) {
      print('❌ [ElasticsearchRepo] API error: $e');

      // 5. Nếu có cache, trả về cache
      if (cachedData != null) {
        print('🔄 [ElasticsearchRepo] Returning stale cache');
        return cachedData;
      }

      // 6. Không có cache, throw error
      rethrow;
    }
  }

  /// ============================================
  /// 🔑 CACHE KEY GENERATORS
  /// ============================================

  /// ✅ Hash cache key nếu quá dài (Hive limit: 255 chars)
  String _hashCacheKey(String key) {
    if (key.length <= 200) return key; // Safe limit dưới 255

    // Hash phần dài, giữ prefix để dễ debug
    final prefix = key.substring(0, 30);
    final hash = md5.convert(utf8.encode(key)).toString();
    return '${prefix}_hash_$hash';
  }

  String _generateBasicCacheKey(String? keyword, int page, int size) {
    final keywordPart = keyword ?? 'all';
    final key = 'es_search_basic_${keywordPart}_p${page}_s$size';
    return _hashCacheKey(key);
  }

  String _generateAdvancedCacheKey(
    EsProductFilterRequest filter,
    int page,
    int size,
  ) {
    final parts = <String>[
      'es_search_advanced',
      'k_${filter.keyword ?? "all"}',
      'c_${filter.categoryIds?.join("-") ?? "all"}',
      's_${filter.supplierIds?.join("-") ?? "all"}',
      'pr_${filter.priceRange?.name ?? "all"}',
      'st_${filter.inStock ?? "all"}',
      'sort_${filter.sortBy?.name ?? "all"}',
      'p$page',
      's$size',
    ];
    final key = parts.join('_');
    return _hashCacheKey(key); // ✅ Hash nếu quá dài
  }
}
