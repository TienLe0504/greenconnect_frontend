import '../cache_manager.dart';
import '../cache_policy.dart';

/// 📦 Base Cache Service
///
/// Abstract class cho tất cả cache services
/// Provides common methods: get, set, delete, hasValid, clearAll
abstract class BaseCacheService<T> {
  final CacheManager _cacheManager;
  final CachePolicy _policy;

  BaseCacheService({CacheManager? cacheManager, required CachePolicy policy})
    : _cacheManager = cacheManager ?? CacheManager(),
      _policy = policy;

  /// Get cache manager instance
  CacheManager get cacheManager => _cacheManager;

  /// Get cache policy
  CachePolicy get policy => _policy;

  /// Generate cache key - mỗi service override theo format riêng
  ///
  /// Ví dụ:
  /// ```dart
  /// @override
  /// String generateKey(Map<String, dynamic> params) {
  ///   final page = params['page'] ?? 1;
  ///   final limit = params['limit'] ?? 20;
  ///   return 'products_page_${page}_limit_$limit';
  /// }
  /// ```
  String generateKey(Map<String, dynamic> params);

  /// Get cached data
  Future<R?> get<R>(
    Map<String, dynamic> params,
    R Function(dynamic) fromJson,
  ) async {
    final key = generateKey(params);
    return _cacheManager.get<R>(key, fromJson);
  }

  /// Set cached data
  Future<void> set<R>(Map<String, dynamic> params, R data) async {
    final key = generateKey(params);
    await _cacheManager.set(key, data, _policy);
  }

  /// Delete cached data
  Future<void> delete(Map<String, dynamic> params) async {
    final key = generateKey(params);
    await _cacheManager.delete(key);
  }

  /// Check if cache exists and valid
  bool hasValid(Map<String, dynamic> params) {
    final key = generateKey(params);
    return _cacheManager.hasValid(key);
  }

  /// Check if cache is stale
  bool isStale(Map<String, dynamic> params) {
    final key = generateKey(params);
    return _cacheManager.isStale(key);
  }

  /// Get cache info
  Map<String, dynamic> getCacheInfo(Map<String, dynamic> params) {
    final key = generateKey(params);
    return _cacheManager.getCacheInfo(key);
  }

  /// Clear all caches of this service
  /// Mỗi service implement cách clear riêng
  Future<void> clearAll();

  /// Clear cache by pattern
  Future<void> clearByPattern(String pattern) async {
    await _cacheManager.deleteByPattern(pattern);
  }
}
