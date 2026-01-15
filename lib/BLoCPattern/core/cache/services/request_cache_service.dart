import '../cache_policy.dart';
import 'base_cache_service.dart';
import '../cache_manager.dart';

/// Request Cache Service - SWR Pattern
class RequestCacheService extends BaseCacheService {
  RequestCacheService({CacheManager? cacheManager})
    : super(
        policy: CachePolicy.orders, // Dùng orders policy (5 phút)
        cacheManager: cacheManager,
      );

  @override
  String generateKey(Map<String, dynamic> params) {
    final requestId = params['requestId'] as String;
    return 'order_request_$requestId';
  }

  /// Get single request
  Future<T?> getRequest<T>(
    String requestId,
    T Function(dynamic) fromJson,
  ) async {
    final key = 'order_request_$requestId';
    return cacheManager.get<T>(key, fromJson);
  }

  /// Set single request (JSON format)
  Future<void> setRequestJson(
    String requestId,
    Map<String, dynamic> requestJson,
  ) async {
    final key = 'order_request_$requestId';
    await cacheManager.set(key, requestJson, policy);
  }

  /// Set single request (deprecated - use setRequestJson instead)
  @Deprecated('Use setRequestJson to cache JSON instead of object')
  Future<void> setRequest<T>(String requestId, T request) async {
    final key = 'order_request_$requestId';
    await cacheManager.set(key, request, policy);
  }

  /// Delete single request
  Future<void> deleteRequest(String requestId) async {
    final key = 'order_request_$requestId';
    await cacheManager.delete(key);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('order_request_');
  }
}
