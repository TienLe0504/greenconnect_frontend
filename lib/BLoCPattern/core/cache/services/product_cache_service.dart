import '../cache_policy.dart';
import '../models/cache_key.dart';
import 'base_cache_service.dart';

/// 📦 Product Cache Service - SWR Pattern
class ProductCacheService extends BaseCacheService {
  ProductCacheService() : super(policy: CachePolicy.products);

  @override
  String generateKey(Map<String, dynamic> params) {
    final isActive = params['isActive'] as bool?;
    final isFeatured = params['isFeatured'] as bool?;
    return CacheKey.products(isActive: isActive, featured: isFeatured);
  }

  /// ✅ Generate cache key cho paginated data
  /// Format: products_paginated_{filter}_{page}_{size}
  String getPaginatedCacheKey({
    required String filter, // 'all', 'active', 'inactive', 'featured'
    required int page,
    required int size,
  }) {
    return 'products_paginated_${filter}_${page}_$size';
  }

  /// ✅ Get paginated products từ cache
  Future<T?> getPaginatedProducts<T>(
    String filter,
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
    return cacheManager.get<T>(key, fromJson);
  }

  /// ✅ Set paginated products vào cache
  Future<void> setPaginatedProducts<T>(
    String filter,
    int page,
    int size,
    T data,
  ) async {
    final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
    await cacheManager.set(key, data, policy);
  }

  /// ✅ Delete paginated cache của 1 page cụ thể
  Future<void> deletePaginatedCache({
    required String filter,
    required int page,
    required int size,
  }) async {
    final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
    await cacheManager.delete(key);
  }

  /// Get active products
  String get activeProductsKey => CacheKey.products(isActive: true);

  Future<T?> getActiveProducts<T>(T Function(dynamic) fromJson) async {
    return cacheManager.get<T>(activeProductsKey, fromJson);
  }

  Future<void> setActiveProducts<T>(T products) async {
    await cacheManager.set(activeProductsKey, products, policy);
  }

  /// Get featured products
  String get featuredProductsKey => CacheKey.featuredProducts();

  Future<T?> getFeaturedProducts<T>(T Function(dynamic) fromJson) async {
    return cacheManager.get<T>(featuredProductsKey, fromJson);
  }

  Future<void> setFeaturedProducts<T>(T products) async {
    await cacheManager.set(featuredProductsKey, products, policy);
  }

  /// Single product cache
  Future<T?> getProduct<T>(
    String productId,
    T Function(dynamic) fromJson,
  ) async {
    final key = CacheKey.productById(productId);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setProduct<T>(String productId, T product) async {
    final key = CacheKey.productById(productId);
    await cacheManager.set(key, product, policy);
  }

  Future<void> deleteProduct(String productId) async {
    final key = CacheKey.productById(productId);
    await cacheManager.delete(key);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('products_');
    await clearByPattern('product_');
  }
}
