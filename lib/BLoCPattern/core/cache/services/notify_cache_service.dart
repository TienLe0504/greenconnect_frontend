import '../cache_policy.dart';
import 'base_cache_service.dart';
import '../cache_manager.dart';

/// Notification Cache Service - SWR Pattern
class NotificationCacheService extends BaseCacheService {
  NotificationCacheService({CacheManager? cacheManager})
    : super(
        policy: CachePolicy.orders, // 5 minutes TTL (same as orders)
        cacheManager: cacheManager,
      );

  @override
  String generateKey(Map<String, dynamic> params) {
    final notificationId = params['notificationId'] as String;
    return 'notification_$notificationId';
  }

  /// Get single notification
  Future<T?> getNotification<T>(
    String notificationId,
    T Function(dynamic) fromJson,
  ) async {
    final key = 'notification_$notificationId';
    return cacheManager.get<T>(key, fromJson);
  }

  /// Set single notification (JSON format)
  Future<void> setNotificationJson(
    String notificationId,
    Map<String, dynamic> notificationJson,
  ) async {
    final key = 'notification_$notificationId';
    await cacheManager.set(key, notificationJson, policy);
  }

  /// Delete single notification
  Future<void> deleteNotification(String notificationId) async {
    final key = 'notification_$notificationId';
    await cacheManager.delete(key);
  }

  /// Generate cache key for manager notifications page
  String generateManagerPageKey({
    required String filter,
    required int page,
    required int size,
  }) {
    return 'notifications_manager_f${filter}_p${page}_sz$size';
  }

  /// Get manager notifications page from cache
  Future<T?> getManagerNotificationsPage<T>(
    String filter,
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = generateManagerPageKey(filter: filter, page: page, size: size);
    return cacheManager.get<T>(key, fromJson);
  }

  /// Set manager notifications page to cache
  Future<void> setManagerNotificationsPage(
    String filter,
    int page,
    int size,
    Map<String, dynamic> pageJson,
  ) async {
    final key = generateManagerPageKey(filter: filter, page: page, size: size);
    await cacheManager.set(key, pageJson, policy);
  }

  /// Clear all notifications cache by filter
  Future<void> clearManagerNotificationsCache(String filter) async {
    await clearByPattern('notifications_manager_f$filter');
  }

  /// Clear all manager notifications cache
  Future<void> clearAllManagerNotificationsCache() async {
    await clearByPattern('notifications_manager_');
  }

  // ==================== 📱 Customer Notifications Cache ====================

  /// Generate cache key for customer notifications page
  String generateCustomerPageKey({required int page, required int size}) {
    return 'notifications_customer_p${page}_sz$size';
  }

  /// Get customer notifications page from cache
  Future<T?> getCustomerNotificationsPage<T>(
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = generateCustomerPageKey(page: page, size: size);
    return cacheManager.get<T>(key, fromJson);
  }

  /// Set customer notifications page to cache
  Future<void> setCustomerNotificationsPage(
    int page,
    int size,
    Map<String, dynamic> pageJson,
  ) async {
    final key = generateCustomerPageKey(page: page, size: size);
    await cacheManager.set(key, pageJson, policy);
  }

  /// Clear all customer notifications cache
  Future<void> clearAllCustomerNotificationsCache() async {
    await clearByPattern('notifications_customer_');
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern(
      'notify_',
    ); // ✅ Clear recent notifications (notify_customer_recent, notify_manager_recent)
    await clearByPattern('notification_'); // Clear single notifications
    await clearByPattern('notifications_'); // Clear paginated notifications
  }
}
