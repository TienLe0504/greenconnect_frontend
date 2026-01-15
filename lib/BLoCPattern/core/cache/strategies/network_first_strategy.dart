import '../cache_manager.dart';
import '../cache_policy.dart';

/// 🌐 Network First Strategy
///
/// Chiến lược: Load API trước → Cache sau (fallback)
/// - Fetch API trước
/// - Nếu thành công: Save cache + return data
/// - Nếu thất bại: Return cache (nếu có)
///
/// Use case: Orders, Notifications (dữ liệu realtime)
class NetworkFirstStrategy {
  final CacheManager _cacheManager;

  NetworkFirstStrategy({CacheManager? cacheManager})
    : _cacheManager = cacheManager ?? CacheManager();

  /// Execute strategy
  ///
  /// [cacheKey] - Key để lưu/lấy cache
  /// [policy] - Cache policy (expiry duration)
  /// [fetchFromApi] - Function để fetch data từ API
  /// [fromJson] - Function để parse JSON thành model
  ///
  /// Returns: Data từ API hoặc cache (fallback)
  Future<T> execute<T>({
    required String cacheKey,
    required CachePolicy policy,
    required Future<T> Function() fetchFromApi,
    required T Function(dynamic) fromJson,
  }) async {
    try {
      // 🌐 Step 1: Fetch from API first
      print('🌐 Fetching from API (Network First) for key: $cacheKey');

      final data = await fetchFromApi();

      // 💾 Step 2: Save to cache
      await _cacheManager.set(cacheKey, data, policy);
      print('💾 Cached data for key: $cacheKey');

      return data;
    } catch (e) {
      // ❌ API failed, try cache
      print('❌ API failed, trying cache: $e');

      final cachedData = _cacheManager.get<T>(cacheKey, fromJson);

      if (cachedData != null) {
        print('✅ Using cached data as fallback');
        return cachedData;
      }

      // No cache available, rethrow error
      print('❌ No cache available');
      rethrow;
    }
  }
}
