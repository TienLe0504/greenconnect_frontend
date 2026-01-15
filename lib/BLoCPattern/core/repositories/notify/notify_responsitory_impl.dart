import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/notify_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/notify_responsitory.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response_page.dart';
import 'dart:convert';

/// Notification Repository Implementation - SWR Pattern
class NotificationRepositoryImpl implements NotificationRepository {
  final ApiClient _apiClient;
  final NotificationCacheService _notificationCache;
  final AuthCacheService _authCache;

  NotificationRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
    AuthCacheService? authCache,
  }) : _apiClient = apiClient ?? ApiClient(),
       _notificationCache = NotificationCacheService(
         cacheManager: cacheManager,
       ),
       _authCache = authCache ?? AuthCacheService();

  /// Get headers with auth token
  Future<Map<String, dynamic>> _getHeadersWithToken() async {
    try {
      final token = await _authCache.getAccessToken();
      print(
        ' [NotificationRepo] Token from cache: ${token?.substring(0, 50)}...',
      );

      if (token?.isEmpty ?? true) {
        throw Exception('Không tìm thấy token. Vui lòng đăng nhập lại.');
      }

      final headers = {'Authorization': 'Bearer $token'};
      print(' [NotificationRepo] Request headers: $headers');
      return headers;
    } catch (e) {
      print(' [NotificationRepo] Error getting token: $e');
      rethrow;
    }
  }

  /// Parse page response from API
  NotificationResponsePage _parsePageResponse(
    Map<String, dynamic> responseData,
  ) {
    try {
      print(
        '🔍 [NotificationRepo] Parsing response data keys: ${responseData.keys}',
      );

      if (responseData.containsKey('data') && responseData['data'] != null) {
        print('🔍 [NotificationRepo] Found nested data key, extracting...');
        final parsed = NotificationResponsePage.fromJson(
          responseData['data'] as Map<String, dynamic>,
        );
        print(
          '✅ [NotificationRepo] Parsed successfully: ${parsed.content?.length ?? 0} items, page ${parsed.pageNumber}, isLast: ${parsed.isLast}',
        );
        return parsed;
      }

      print('🔍 [NotificationRepo] Parsing directly from root');
      final parsed = NotificationResponsePage.fromJson(responseData);
      print(
        '✅ [NotificationRepo] Parsed successfully: ${parsed.content?.length ?? 0} items, page ${parsed.pageNumber}, isLast: ${parsed.isLast}',
      );
      return parsed;
    } catch (e, stackTrace) {
      print('❌ [NotificationRepo] Parse error: $e');
      print('❌ [NotificationRepo] Response data: $responseData');
      print('❌ [NotificationRepo] Stack trace: $stackTrace');
      rethrow;
    }
  }

  @override
  Future<NotificationResponsePage> getManagerNotifications({
    String filter = 'all',
    int page = 0,
    int size = 20,
    OnNotificationPageDataReceived? onDataReceived,
  }) async {
    print(
      ' [NotificationRepo] getManagerNotifications - filter: $filter, page: $page, size: $size',
    );

    final cacheKey = _notificationCache.generateManagerPageKey(
      filter: filter,
      page: page,
      size: size,
    );

    try {
      // Step 1: Read cache first (SWR pattern)
      final cachedData = _notificationCache.cacheManager
          .get<Map<String, dynamic>>(
            cacheKey,
            (data) => data as Map<String, dynamic>,
          );

      if (cachedData != null) {
        print(' [NotificationRepo] Cache HIT: $cacheKey');
        final cachedPageData = _parsePageResponse(cachedData);
        onDataReceived?.call(cachedPageData, true);
      } else {
        print(' [NotificationRepo] Cache MISS: $cacheKey');
      }

      // Step 2: Fetch from API
      final queryParams = <String, dynamic>{
        'filter': filter,
        'page': page.toString(),
        'size': size.toString(),
      };

      final uri = Uri.parse(
        ApiEndpoints.notificationsManager,
      ).replace(queryParameters: queryParams);
      print(' [NotificationRepo] Fetching from API: $uri');

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        uri.toString(),
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception('Failed to fetch notifications: ${response.message}');
      }

      final newPageData = _parsePageResponse(response.data!);
      print(
        ' [NotificationRepo] API success - ${newPageData.content?.length ?? 0} items',
      );

      // Step 3: Update cache with new data
      await _notificationCache.cacheManager.set(
        cacheKey,
        response.data!,
        CachePolicy.orders,
      );

      // Step 4: Notify callback with fresh data
      onDataReceived?.call(newPageData, false);

      return newPageData;
    } catch (e) {
      print(' [NotificationRepo] getManagerNotifications error: $e');

      // Fallback to cache if API fails
      final fallbackCache = _notificationCache.cacheManager
          .get<Map<String, dynamic>>(
            cacheKey,
            (data) => data as Map<String, dynamic>,
          );
      if (fallbackCache != null) {
        print(' [NotificationRepo] Returning cached data due to error');
        final cachedPageData = _parsePageResponse(fallbackCache);
        onDataReceived?.call(cachedPageData, true);
        return cachedPageData;
      }

      rethrow;
    }
  }

  @override
  Future<NotificationResponsePage> getCustomerNotifications({
    int page = 0,
    int size = 20,
    OnNotificationPageDataReceived? onDataReceived,
  }) async {
    print(
      '🔔 [NotificationRepo] getCustomerNotifications - page: $page, size: $size',
    );

    // ✅ Use new cache service method for paginated customer notifications
    final cacheKey = _notificationCache.generateCustomerPageKey(
      page: page,
      size: size,
    );

    try {
      // Step 1: Read cache first (SWR pattern)
      final cachedPageData = await _notificationCache
          .getCustomerNotificationsPage<NotificationResponsePage>(
            page,
            size,
            (data) => _parsePageResponse(data as Map<String, dynamic>),
          );

      if (cachedPageData != null) {
        print('🔔 [NotificationRepo] Customer Cache HIT: $cacheKey');
        onDataReceived?.call(cachedPageData, true);
      } else {
        print('🔔 [NotificationRepo] Customer Cache MISS: $cacheKey');
      }

      // Step 2: Fetch from API
      final queryParams = <String, dynamic>{
        'page': page.toString(),
        'size': size.toString(),
      };

      final uri = Uri.parse(
        ApiEndpoints.notificationsCustomer,
      ).replace(queryParameters: queryParams);
      print(
        '🔔 [NotificationRepo] Fetching customer notifications from API: $uri',
      );

      final headers = await _getHeadersWithToken();
      final response = await _apiClient
          .get<Map<String, dynamic>>(
            uri.toString(),
            headers: headers,
            fromJson: (data) => data as Map<String, dynamic>,
          )
          .timeout(
            const Duration(
              seconds: 45,
            ), // ✅ Tăng timeout lên 45s cho notification
            onTimeout: () {
              throw Exception(
                'Request timeout: Server took too long to respond. Please try again with smaller page size.',
              );
            },
          );

      if (!response.success || response.data == null) {
        final errorMsg = response.message ?? 'Unknown error';
        throw Exception('Failed to fetch customer notifications: $errorMsg');
      }

      final newPageData = _parsePageResponse(response.data!);
      print(
        '🔔 [NotificationRepo] Customer API success - ${newPageData.content?.length ?? 0} items',
      );

      // Step 3: Update cache with new data using cache service
      await _notificationCache.setCustomerNotificationsPage(
        page,
        size,
        response.data!,
      );

      // Step 4: Notify callback with fresh data
      onDataReceived?.call(newPageData, false);

      return newPageData;
    } catch (e) {
      print('❌ [NotificationRepo] getCustomerNotifications error: $e');

      // Fallback to cache if API fails
      final fallbackCache = await _notificationCache
          .getCustomerNotificationsPage<NotificationResponsePage>(
            page,
            size,
            (data) => _parsePageResponse(data as Map<String, dynamic>),
          );
      if (fallbackCache != null) {
        print(
          '🔔 [NotificationRepo] Returning cached customer data due to error',
        );
        onDataReceived?.call(fallbackCache, true);
        return fallbackCache;
      }

      rethrow;
    }
  }

  @override
  Future<int> markMultipleAsRead(List<String> notificationIds) async {
    try {
      print(
        ' [NotificationRepo] Marking ${notificationIds.length} notifications as read',
      );

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.put<int>(
        ApiEndpoints.notificationsReadMultiple,
        data: notificationIds,
        headers: headers,
        fromJson: (data) => data as int,
      );

      if (!response.success) {
        throw Exception(response.message ?? 'Đánh dấu đã đọc thất bại');
      }

      final count = response.data ?? 0;
      print(' [NotificationRepo] Marked $count notifications as read');

      await _notificationCache.clearAllManagerNotificationsCache();

      return count;
    } catch (e) {
      print(' [NotificationRepo] markMultipleAsRead error: $e');
      rethrow;
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    try {
      print('🔔 [NotificationRepo] Marking notification as read: $id');

      final headers = await _getHeadersWithToken();
      final endpoint = ApiEndpoints.replaceParams(ApiEndpoints.markAsRead, {
        'id': id,
      });

      final response = await _apiClient.put<void>(
        endpoint,
        headers: headers,
        fromJson: (_) {},
      );

      if (!response.success) {
        throw Exception(response.message ?? 'Đánh dấu đã đọc thất bại');
      }

      print(' [NotificationRepo] Marked notification as read');

      await _notificationCache.clearAllManagerNotificationsCache();
    } catch (e) {
      print(' [NotificationRepo] markAsRead error: $e');
      rethrow;
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      print(' [NotificationRepo] Marking all notifications as read');

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.put<void>(
        ApiEndpoints.markAllAsRead,
        headers: headers,
        fromJson: (_) {},
      );

      if (!response.success) {
        throw Exception(response.message ?? 'Đánh dấu tất cả đã đọc thất bại');
      }

      print(' [NotificationRepo] Marked all notifications as read');

      await _notificationCache.clearAllManagerNotificationsCache();
    } catch (e) {
      print('[NotificationRepo] markAllAsRead error: $e');
      rethrow;
    }
  }

  @override
  Future<NotificationResponsePage> searchManagerNotifications({
    required String keyword,
    String filter = 'all',
    int page = 0,
    int size = 20,
    OnNotificationPageDataReceived? onDataReceived,
  }) async {
    print(
      '[NotificationRepo] searchManagerNotifications - keyword: $keyword, filter: $filter, page: $page',
    );

    // Generate cache key for search
    final cacheKey = 'notify_search_${keyword}_${filter}_${page}_$size';

    try {
      // Step 1: Read cache first (SWR pattern)
      final cachedData = _notificationCache.cacheManager
          .get<Map<String, dynamic>>(
            cacheKey,
            (data) => data as Map<String, dynamic>,
          );

      if (cachedData != null) {
        print('[NotificationRepo] Search Cache HIT: $cacheKey');
        final cachedPageData = _parsePageResponse(cachedData);
        onDataReceived?.call(cachedPageData, true);
      } else {
        print('[NotificationRepo] Search Cache MISS: $cacheKey');
      }

      // Step 2: Fetch from API
      final queryParams = <String, dynamic>{
        'keyword': keyword,
        'filter': filter,
        'page': page.toString(),
        'size': size.toString(),
      };

      final uri = Uri.parse(
        ApiEndpoints.notificationsManagerSearch,
      ).replace(queryParameters: queryParams);
      print('[NotificationRepo] Searching from API: $uri');

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        uri.toString(),
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception('Failed to search notifications: ${response.message}');
      }

      final newPageData = _parsePageResponse(response.data!);
      print(
        '[NotificationRepo] Search API success - ${newPageData.content?.length ?? 0} items',
      );

      // Step 3: Update cache with new data
      await _notificationCache.cacheManager.set(
        cacheKey,
        response.data!,
        CachePolicy.orders,
      );

      // Step 4: Notify callback with fresh data
      onDataReceived?.call(newPageData, false);

      return newPageData;
    } catch (e) {
      print('[NotificationRepo] searchManagerNotifications error: $e');

      // Fallback to cache if API fails
      final fallbackCache = _notificationCache.cacheManager
          .get<Map<String, dynamic>>(
            cacheKey,
            (data) => data as Map<String, dynamic>,
          );
      if (fallbackCache != null) {
        print('[NotificationRepo] Returning cached search data due to error');
        final cachedPageData = _parsePageResponse(fallbackCache);
        onDataReceived?.call(cachedPageData, true);
        return cachedPageData;
      }

      rethrow;
    }
  }

  @override
  Future<List<NotificationResponse>> getRecentManagerNotifications({
    void Function(List<NotificationResponse> data, bool isFromCache)?
    onDataReceived,
  }) async {
    print('[NotificationRepo] getRecentManagerNotifications');

    final cacheKey = 'notify_manager_recent';

    try {
      // Step 1: Read cache first (SWR pattern)
      final cachedData = _notificationCache.cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print('[NotificationRepo] Recent Cache HIT: $cacheKey');
        final cachedList = cachedData
            .map(
              (item) =>
                  NotificationResponse.fromJson(item as Map<String, dynamic>),
            )
            .toList();
        onDataReceived?.call(cachedList, true);
      } else {
        print('[NotificationRepo] Recent Cache MISS: $cacheKey');
      }

      // Step 2: Fetch from API
      print(
        '[NotificationRepo] Fetching recent from API: ${ApiEndpoints.notificationsManagerRecent}',
      );

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<List<dynamic>>(
        ApiEndpoints.notificationsManagerRecent,
        headers: headers,
        fromJson: (data) => data as List<dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception(
          'Failed to fetch recent notifications: ${response.message}',
        );
      }

      final newList = response.data!
          .map(
            (item) =>
                NotificationResponse.fromJson(item as Map<String, dynamic>),
          )
          .toList();
      print('[NotificationRepo] Recent API success - ${newList.length} items');

      // Step 3: Update cache with new data
      await _notificationCache.cacheManager.set(
        cacheKey,
        response.data!,
        CachePolicy.orders,
      );

      // Step 4: Notify callback with fresh data
      onDataReceived?.call(newList, false);

      return newList;
    } catch (e) {
      print('[NotificationRepo] getRecentManagerNotifications error: $e');

      // Fallback to cache if API fails
      final fallbackCache = _notificationCache.cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );
      if (fallbackCache != null) {
        print('[NotificationRepo] Returning cached recent data due to error');
        final cachedList = fallbackCache
            .map(
              (item) =>
                  NotificationResponse.fromJson(item as Map<String, dynamic>),
            )
            .toList();
        onDataReceived?.call(cachedList, true);
        return cachedList;
      }

      rethrow;
    }
  }

  @override
  Future<List<NotificationResponse>> getRecentCustomerNotifications({
    void Function(List<NotificationResponse> data, bool isFromCache)?
    onDataReceived,
  }) async {
    print('[NotificationRepo] getRecentCustomerNotifications');

    final cacheKey = 'notify_customer_recent';

    try {
      // Step 1: Read cache first (SWR pattern)
      final cachedData = _notificationCache.cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print('[NotificationRepo] Customer Recent Cache HIT: $cacheKey');
        final cachedList = cachedData
            .map(
              (item) =>
                  NotificationResponse.fromJson(item as Map<String, dynamic>),
            )
            .toList();
        onDataReceived?.call(cachedList, true);
      } else {
        print('[NotificationRepo] Customer Recent Cache MISS: $cacheKey');
      }

      // Step 2: Fetch from API
      print(
        '[NotificationRepo] Fetching customer recent from API: ${ApiEndpoints.notificationsCustomerRecent}',
      );

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<List<dynamic>>(
        ApiEndpoints.notificationsCustomerRecent,
        headers: headers,
        fromJson: (data) => data as List<dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception(
          'Failed to fetch recent customer notifications: ${response.message}',
        );
      }

      final newList = response.data!
          .map(
            (item) =>
                NotificationResponse.fromJson(item as Map<String, dynamic>),
          )
          .toList();
      print(
        '[NotificationRepo] Customer Recent API success - ${newList.length} items',
      );

      // Step 3: Update cache with new data
      await _notificationCache.cacheManager.set(
        cacheKey,
        response.data!,
        CachePolicy.orders,
      );

      // Step 4: Notify callback with fresh data
      onDataReceived?.call(newList, false);

      return newList;
    } catch (e) {
      print('[NotificationRepo] getRecentCustomerNotifications error: $e');

      // Fallback to cache if API fails
      final fallbackCache = _notificationCache.cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );
      if (fallbackCache != null) {
        print(
          '[NotificationRepo] Returning cached customer recent data due to error',
        );
        final cachedList = fallbackCache
            .map(
              (item) =>
                  NotificationResponse.fromJson(item as Map<String, dynamic>),
            )
            .toList();
        onDataReceived?.call(cachedList, true);
        return cachedList;
      }

      rethrow;
    }
  }

  /// Get cached recent customer notifications (no API call)
  /// Returns: Cached list or null if not cached
  @override
  List<NotificationResponse>? getCachedRecentCustomerNotifications() {
    final cacheKey = 'notify_customer_recent';
    try {
      final cachedData = _notificationCache.cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print('[NotificationRepo] getCachedRecentCustomerNotifications: HIT');
        return cachedData
            .map(
              (item) =>
                  NotificationResponse.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }
      print('[NotificationRepo] getCachedRecentCustomerNotifications: MISS');
      return null;
    } catch (e) {
      print(
        '[NotificationRepo] getCachedRecentCustomerNotifications error: $e',
      );
      return null;
    }
  }

  /// Get cached recent manager notifications (no API call)
  /// Returns: Cached list or null if not cached
  @override
  List<NotificationResponse>? getCachedRecentManagerNotifications() {
    final cacheKey = 'notify_manager_recent';
    try {
      final cachedData = _notificationCache.cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print('[NotificationRepo] getCachedRecentManagerNotifications: HIT');
        return cachedData
            .map(
              (item) =>
                  NotificationResponse.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }
      print('[NotificationRepo] getCachedRecentManagerNotifications: MISS');
      return null;
    } catch (e) {
      print('[NotificationRepo] getCachedRecentManagerNotifications error: $e');
      return null;
    }
  }

  @override
  Future<void> clearAllNotificationCache() async {
    print('🗑️ [NotificationRepo] Clearing all notification cache');
    await _notificationCache.clearAll();
    print('✅ [NotificationRepo] All notification cache cleared');
  }
}
