import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';

import '../cache_policy.dart';
import '../models/cache_key.dart';
import 'base_cache_service.dart';

/// 📦 Category Cache Service
class CategoryCacheService extends BaseCacheService {
  CategoryCacheService() : super(policy: CachePolicy.categories);

  @override
  String generateKey(Map<String, dynamic> params) {
    final isActive = params['isActive'] as bool? ?? true;
    return CacheKey.categories(isActive: isActive);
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

  // ============================================
  //  NEW: Convenience methods for Repository
  // ============================================

  /// Lưu danh sách categories vào cache
  Future<void> cacheCategories(List<CategoryModel> categories) async {
    try {
      final key = CacheKey.categories();
      final jsonList = categories.map((c) => c.toJson()).toList();
      await cacheManager.set(key, jsonList, policy);
      print('[CategoryCache] Cached ${categories.length} categories');
    } catch (e) {
      print('[CategoryCache] Error caching categories: $e');
    }
  }

  /// Lấy danh sách categories từ cache
  Future<List<CategoryModel>?> getCachedCategories() async {
    try {
      final key = CacheKey.categories();
      final jsonList = cacheManager.get<List<dynamic>>(
        key,
        (data) => data as List<dynamic>,
      );

      if (jsonList == null || jsonList.isEmpty) {
        print('[CategoryCache] No cached categories found');
        return null;
      }

      final categories = jsonList
          .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
          .toList();

      print('[CategoryCache] Retrieved ${categories.length} cached categories');
      return categories;
    } catch (e) {
      print('[CategoryCache] Error retrieving cached categories: $e');
      return null;
    }
  }

  /// Xóa cache categories
  Future<void> clearCategoriesCache() async {
    try {
      final key = CacheKey.categories();
      await cacheManager.delete(key);
      print('[CategoryCache] Categories cache cleared');
    } catch (e) {
      print('[CategoryCache] Error clearing cache: $e');
    }
  }
}
