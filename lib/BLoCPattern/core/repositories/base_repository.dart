import '../api/api_client.dart';
import '../cache/cache_manager.dart';

/// 🏗️ Base Repository
///
/// Abstract base class cho tất cả repositories
/// Cung cấp common dependencies và methods
abstract class BaseRepository {
  final ApiClient apiClient;
  final CacheManager cacheManager;

  BaseRepository({ApiClient? apiClient, CacheManager? cacheManager})
    : apiClient = apiClient ?? ApiClient(),
      cacheManager = cacheManager ?? CacheManager();

  /// Override để implement refresh logic
  Future<void> refresh();

  /// Override để implement clear cache logic
  Future<void> clearCache();
}
