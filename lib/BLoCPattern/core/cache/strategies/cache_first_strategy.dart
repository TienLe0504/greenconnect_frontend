import '../cache_manager.dart';
import '../cache_policy.dart';

/// 🎯 Cache First Strategy
///
/// Chiến lược: Load cache trước → API sau
/// - Nếu có cache: Emit cache ngay lập tức + fetch API background
/// - Nếu không có cache: Fetch API → save cache
///
/// Use case: Products, Categories (dữ liệu ít thay đổi)
class CacheFirstStrategy {
  final CacheManager _cacheManager;

  CacheFirstStrategy({CacheManager? cacheManager})
    : _cacheManager = cacheManager ?? CacheManager();

  /// Execute strategy
  ///
  /// [cacheKey] - Key để lưu/lấy cache
  /// [policy] - Cache policy (expiry duration)
  /// [fetchFromApi] - Function để fetch data từ API
  /// [fromJson] - Function để parse JSON thành model
  /// [onCacheLoaded] - Callback khi cache được load (optional)
  ///
  /// Returns: Data từ API (cuối cùng)
  Future<T> execute<T>({
    required String cacheKey,
    required CachePolicy policy,
    required Future<T> Function() fetchFromApi,
    required T Function(dynamic) fromJson,
    Function(T)? onCacheLoaded,
  }) async {
    // 📦 Step 1: Try to get from cache
    final cachedData = _cacheManager.get<T>(cacheKey, fromJson);

    if (cachedData != null) {
      print('✅ Cache hit for key: $cacheKey');

      // Emit cached data immediately
      if (onCacheLoaded != null) {
        onCacheLoaded(cachedData);
      }

      // 🔄 Step 2: Fetch from API in background
      _fetchAndUpdateCache<T>(
        cacheKey: cacheKey,
        policy: policy,
        fetchFromApi: fetchFromApi,
      );

      return cachedData;
    }

    // ❌ No cache, fetch from API
    print('❌ Cache miss for key: $cacheKey');
    return await _fetchAndUpdateCache<T>(
      cacheKey: cacheKey,
      policy: policy,
      fetchFromApi: fetchFromApi,
    );
  }

  /// Fetch from API and update cache
  Future<T> _fetchAndUpdateCache<T>({
    required String cacheKey,
    required CachePolicy policy,
    required Future<T> Function() fetchFromApi,
  }) async {
    try {
      print('🌐 Fetching from API for key: $cacheKey');

      final data = await fetchFromApi();

      // 💾 Save to cache
      await _cacheManager.set(cacheKey, data, policy);
      print('💾 Cached data for key: $cacheKey');

      return data;
    } catch (e) {
      print('❌ Error fetching from API: $e');
      rethrow;
    }
  }
}
