import 'model/notify_response.dart';
import 'model/notify_response_page.dart';

/// Callback khi nhận được data từ cache/API
typedef OnNotificationDataReceived =
    void Function(NotificationResponse data, bool isFromCache);

/// Callback khi nhận được page data từ cache/API
typedef OnNotificationPageDataReceived =
    void Function(NotificationResponsePage data, bool isFromCache);

/// Notification Repository Interface
abstract class NotificationRepository {
  /// Get manager notifications with filter and pagination (Admin/Customer Support)
  /// - filter: Filter type (all, today, this_week, this_month, 6_month, 1_year)
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<NotificationResponsePage> getManagerNotifications({
    String filter = 'all',
    int page = 0,
    int size = 20,
    OnNotificationPageDataReceived? onDataReceived,
  });

  /// Get customer notifications with pagination
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<NotificationResponsePage> getCustomerNotifications({
    int page = 0,
    int size = 20,
    OnNotificationPageDataReceived? onDataReceived,
  });

  /// Mark multiple notifications as read
  /// - notificationIds: List of notification IDs to mark as read
  /// Returns: Number of notifications marked as read
  Future<int> markMultipleAsRead(List<String> notificationIds);

  /// Mark single notification as read
  /// - id: Notification ID
  Future<void> markAsRead(String id);

  /// Mark all notifications as read
  Future<void> markAllAsRead();

  /// Search manager notifications by keyword
  /// - keyword: Search keyword (search in title and message)
  /// - filter: Filter type (all, today, this_week, this_month, 6_month, 1_year)
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<NotificationResponsePage> searchManagerNotifications({
    required String keyword,
    String filter = 'all',
    int page = 0,
    int size = 20,
    OnNotificationPageDataReceived? onDataReceived,
  });

  /// Get recent manager notifications for popup
  /// Returns: 6 most recent notifications (unread first, then read)
  /// Uses SWR pattern with callback
  Future<List<NotificationResponse>> getRecentManagerNotifications({
    void Function(List<NotificationResponse> data, bool isFromCache)?
    onDataReceived,
  });

  /// Get recent customer notifications for popup
  /// Returns: 6 most recent notifications for customer
  /// Uses SWR pattern with callback
  Future<List<NotificationResponse>> getRecentCustomerNotifications({
    void Function(List<NotificationResponse> data, bool isFromCache)?
    onDataReceived,
  });

  /// Get cached recent customer notifications (no API call)
  /// Returns: Cached list or null if not cached
  List<NotificationResponse>? getCachedRecentCustomerNotifications();

  /// Get cached recent manager notifications (no API call)
  /// Returns: Cached list or null if not cached
  List<NotificationResponse>? getCachedRecentManagerNotifications();

  /// Clear all notification cache (for logout)
  Future<void> clearAllNotificationCache();
}
