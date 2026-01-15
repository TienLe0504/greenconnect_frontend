import '../cache_policy.dart';
import '../models/cache_key.dart';
import 'base_cache_service.dart';

/// 📝 Order Cache Service - SWR Pattern
class OrderCacheService extends BaseCacheService {
  OrderCacheService() : super(policy: CachePolicy.orders);

  @override
  String generateKey(Map<String, dynamic> params) {
    final userId = params['userId'] as String;
    final status = params['status'] as String? ?? 'all';
    final page = params['page'] as int? ?? 1;
    return CacheKey.orders(userId: userId, status: status, page: page);
  }

  /// ✅ Generate cache key cho admin paginated orders
  /// Format: orders_admin_{dateFilter}_{statusFilter}_{page}_{size}
  String getAdminPaginatedCacheKey({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
  }) {
    return CacheKey.ordersAdminPaginated(
      dateFilter: dateFilter,
      statusFilter: statusFilter,
      page: page,
      size: size,
    );
  }

  /// ✅ Get admin paginated orders từ cache
  Future<T?> getAdminPaginatedOrders<T>(
    String dateFilter,
    String statusFilter,
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = getAdminPaginatedCacheKey(
      dateFilter: dateFilter,
      statusFilter: statusFilter,
      page: page,
      size: size,
    );
    return cacheManager.get<T>(key, fromJson);
  }

  /// ✅ Set admin paginated orders vào cache
  Future<void> setAdminPaginatedOrders<T>(
    String dateFilter,
    String statusFilter,
    int page,
    int size,
    T data,
  ) async {
    final key = getAdminPaginatedCacheKey(
      dateFilter: dateFilter,
      statusFilter: statusFilter,
      page: page,
      size: size,
    );
    await cacheManager.set(key, data, policy);
  }

  /// ✅ Delete admin paginated cache của 1 page cụ thể
  Future<void> deleteAdminPaginatedCache({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
  }) async {
    final key = getAdminPaginatedCacheKey(
      dateFilter: dateFilter,
      statusFilter: statusFilter,
      page: page,
      size: size,
    );
    await cacheManager.delete(key);
  }

  /// Single order cache
  Future<T?> getOrder<T>(String orderId, T Function(dynamic) fromJson) async {
    final key = CacheKey.orderById(orderId);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setOrder<T>(String orderId, T order) async {
    final key = CacheKey.orderById(orderId);
    await cacheManager.set(key, order, policy);
  }

  Future<void> deleteOrder(String orderId) async {
    final key = CacheKey.orderById(orderId);
    await cacheManager.delete(key);
  }

  /// Clear user orders cache
  Future<void> clearUserOrders(String userId) async {
    await clearByPattern('orders_user_${userId}_');
  }

  /// ✅ Generate cache key cho admin search orders
  /// Format: orders_search_{keyword}_{tab}_{dateFilter}_{page}_{size}
  String getAdminSearchCacheKey({
    required String keyword,
    required String tab,
    required String dateFilter,
    required int page,
    required int size,
  }) {
    return CacheKey.ordersAdminSearch(
      keyword: keyword,
      tab: tab,
      dateFilter: dateFilter,
      page: page,
      size: size,
    );
  }

  /// ✅ Get search orders từ cache
  Future<T?> getAdminSearchOrders<T>(
    String keyword,
    String tab,
    String dateFilter,
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = getAdminSearchCacheKey(
      keyword: keyword,
      tab: tab,
      dateFilter: dateFilter,
      page: page,
      size: size,
    );
    return cacheManager.get<T>(key, fromJson);
  }

  /// ✅ Set search orders vào cache
  Future<void> setAdminSearchOrders<T>(
    String keyword,
    String tab,
    String dateFilter,
    int page,
    int size,
    T data,
  ) async {
    final key = getAdminSearchCacheKey(
      keyword: keyword,
      tab: tab,
      dateFilter: dateFilter,
      page: page,
      size: size,
    );
    await cacheManager.set(key, data, policy);
  }

  /// ✅ Clear search cache
  Future<void> clearSearchOrders() async {
    await clearByPattern(CacheKey.ordersSearchPattern());
  }

  /// Clear admin orders cache
  Future<void> clearAdminOrders() async {
    await clearByPattern(CacheKey.ordersAdminPattern());
  }

  /// ✅ Generate cache key cho customer paginated orders
  /// Format: orders_my_{dateFilter}_{statusFilter}_{page}_{size}
  String getMyPaginatedCacheKey({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
  }) {
    return CacheKey.ordersMyPaginated(
      dateFilter: dateFilter,
      statusFilter: statusFilter,
      page: page,
      size: size,
    );
  }

  /// ✅ Get customer paginated orders từ cache
  Future<T?> getMyPaginatedOrders<T>(
    String dateFilter,
    String statusFilter,
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = getMyPaginatedCacheKey(
      dateFilter: dateFilter,
      statusFilter: statusFilter,
      page: page,
      size: size,
    );
    return cacheManager.get<T>(key, fromJson);
  }

  /// ✅ Set customer paginated orders vào cache
  Future<void> setMyPaginatedOrders<T>(
    String dateFilter,
    String statusFilter,
    int page,
    int size,
    T data,
  ) async {
    final key = getMyPaginatedCacheKey(
      dateFilter: dateFilter,
      statusFilter: statusFilter,
      page: page,
      size: size,
    );
    await cacheManager.set(key, data, policy);
  }

  /// ✅ Delete customer paginated cache của 1 page cụ thể
  Future<void> deleteMyPaginatedCache({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
  }) async {
    final key = getMyPaginatedCacheKey(
      dateFilter: dateFilter,
      statusFilter: statusFilter,
      page: page,
      size: size,
    );
    await cacheManager.delete(key);
  }

  /// Clear customer orders cache
  Future<void> clearMyOrders() async {
    await clearByPattern(CacheKey.ordersMyPattern());
  }

  // ==================== 📦 Customer Review Orders ====================

  /// 🔑 Generate cache key for review orders
  String getMyReviewOrdersCacheKey({
    required String reviewStatus,
    required String dateFilter,
    required int page,
    required int size,
  }) {
    return CacheKey.ordersMyReview(
      reviewStatus: reviewStatus,
      dateFilter: dateFilter,
      page: page,
      size: size,
    );
  }

  /// ✅ Get customer review orders from cache
  Future<T?> getMyReviewOrders<T>(
    String reviewStatus,
    String dateFilter,
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = getMyReviewOrdersCacheKey(
      reviewStatus: reviewStatus,
      dateFilter: dateFilter,
      page: page,
      size: size,
    );
    return cacheManager.get<T>(key, fromJson);
  }

  /// ✅ Save customer review orders to cache
  Future<void> saveMyReviewOrders<T>(
    String reviewStatus,
    String dateFilter,
    int page,
    int size,
    T data,
  ) async {
    final key = getMyReviewOrdersCacheKey(
      reviewStatus: reviewStatus,
      dateFilter: dateFilter,
      page: page,
      size: size,
    );
    await cacheManager.set(key, data, policy);
  }

  /// ✅ Delete customer review orders cache for specific page
  Future<void> deleteMyReviewOrdersCache({
    required String reviewStatus,
    required String dateFilter,
    required int page,
    required int size,
  }) async {
    final key = getMyReviewOrdersCacheKey(
      reviewStatus: reviewStatus,
      dateFilter: dateFilter,
      page: page,
      size: size,
    );
    await cacheManager.delete(key);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern(CacheKey.ordersPattern());
  }
}
