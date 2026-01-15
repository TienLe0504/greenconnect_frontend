import '../cache_manager.dart';

/// 📦 Cache Only Strategy
///
/// Chiến lược: Chỉ dùng cache (offline mode)
/// - Không fetch API
/// - Chỉ return data từ cache
/// - Throw error nếu không có cache
///
/// Use case: Offline mode, saved data
class CacheOnlyStrategy {
  final CacheManager _cacheManager;

  CacheOnlyStrategy({CacheManager? cacheManager})
    : _cacheManager = cacheManager ?? CacheManager();

  /// Execute strategy
  ///
  /// [cacheKey] - Key để lấy cache
  /// [fromJson] - Function để parse JSON thành model
  ///
  /// Returns: Data từ cache
  /// Throws: Exception nếu không có cache
  Future<T> execute<T>({
    required String cacheKey,
    required T Function(dynamic) fromJson,
  }) async {
    print('📦 Loading from cache only for key: $cacheKey');

    final cachedData = _cacheManager.get<T>(cacheKey, fromJson);

    if (cachedData != null) {
      print('✅ Cache hit');
      return cachedData;
    }

    // No cache available
    print('❌ No cache available');
    throw Exception('No cached data available for key: $cacheKey');
  }

  /// Check if cache exists
  bool hasCache(String cacheKey) {
    return _cacheManager.hasValid(cacheKey);
  }
}
