import '../cache_policy.dart';
import '../models/cache_key.dart';
import 'base_cache_service.dart';

/// 📂 Category Cache Service - SWR Pattern
class CategoryCacheService extends BaseCacheService {
  CategoryCacheService() : super(policy: CachePolicy.categories);

  @override
  String generateKey(Map<String, dynamic> params) {
    final isActive = params['isActive'] as bool? ?? true;
    return CacheKey.categories(isActive: isActive);
  }

  /// ✅ Generate cache key cho paginated data
  /// Format: categories_paginated_{filter}_{page}_{size}
  String getPaginatedCacheKey({
    required String filter, // 'all', 'active', 'inactive'
    required int page,
    required int size,
  }) {
    return 'categories_paginated_${filter}_${page}_$size';
  }

  /// ✅ Get paginated categories từ cache
  Future<T?> getPaginatedCategories<T>(
    String filter,
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
    return cacheManager.get<T>(key, fromJson);
  }

  /// ✅ Set paginated categories vào cache
  Future<void> setPaginatedCategories<T>(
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

  /// Get active categories
  String get activeCategoriesKey => CacheKey.categories(isActive: true);

  Future<T?> getActiveCategories<T>(T Function(dynamic) fromJson) async {
    return cacheManager.get<T>(activeCategoriesKey, fromJson);
  }

  Future<void> setActiveCategories<T>(T categories) async {
    await cacheManager.set(activeCategoriesKey, categories, policy);
  }

  /// Single category cache
  Future<T?> getCategory<T>(
    String categoryId,
    T Function(dynamic) fromJson,
  ) async {
    final key = CacheKey.categoryById(categoryId);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setCategory<T>(String categoryId, T category) async {
    final key = CacheKey.categoryById(categoryId);
    await cacheManager.set(key, category, policy);
  }

  Future<void> deleteCategory(String categoryId) async {
    final key = CacheKey.categoryById(categoryId);
    await cacheManager.delete(key);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('categories_');
    await clearByPattern('category_');
  }
}
