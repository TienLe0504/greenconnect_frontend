import '../cache_policy.dart';
import '../models/cache_key.dart';
import 'base_cache_service.dart';

/// 👤 User Cache Service
class UserCacheService extends BaseCacheService {
  UserCacheService() : super(policy: CachePolicy.userProfile);

  @override
  String generateKey(Map<String, dynamic> params) {
    final userId = params['userId'] as String;
    return CacheKey.userById(userId);
  }

  /// Cache current logged-in user
  String get currentUserKey => CacheKey.currentUser();

  Future<T?> getCurrentUser<T>(T Function(dynamic) fromJson) async {
    return cacheManager.get<T>(currentUserKey, fromJson);
  }

  Future<void> setCurrentUser<T>(T user) async {
    await cacheManager.set(currentUserKey, user, policy);
  }

  Future<void> clearCurrentUser() async {
    await cacheManager.delete(currentUserKey);
  }

  /// Cache user profile
  Future<T?> getUserProfile<T>(
    String userId,
    T Function(dynamic) fromJson,
  ) async {
    final params = {'userId': userId};
    return get<T>(params, fromJson);
  }

  Future<void> setUserProfile<T>(String userId, T user) async {
    await set({'userId': userId}, user);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('user_');
  }
}
