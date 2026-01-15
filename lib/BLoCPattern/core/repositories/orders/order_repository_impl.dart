import '../../api/api_client.dart';
import '../../api/api_endpoints.dart';
import '../../cache/cache_manager.dart';
import '../../cache/services/order_cache_service.dart';
import '../base_repository.dart';
import 'order_repository.dart';

/// 📝 Order Repository Implementation
///F
/// Cache-first strategy: Cache → API background → Update cache if changed
class OrderRepositoryImpl extends BaseRepository implements OrderRepository {
  final OrderCacheService _cacheService;

  OrderRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
    OrderCacheService? cacheService,
  }) : _cacheService = cacheService ?? OrderCacheService(),
       super(apiClient: apiClient, cacheManager: cacheManager);

  @override
  Future<List<dynamic>> getOrders({
    String? status,
    int? daysFilter,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      // 1️⃣ Try cache first
      final params = {
        'userId': 'current', // TODO: Get from auth
        'status': status ?? 'all',
        'page': page,
      };

      final cachedOrders = await _cacheService.get(
        params,
        (data) => (data as List).map((item) => item).toList(),
      );

      if (cachedOrders != null) {
        print('✅ Orders from cache');

        // 2️⃣ Fetch API in background
        _fetchAndUpdateOrders(params, status, daysFilter, page, limit);

        return cachedOrders;
      }

      // 3️⃣ No cache, fetch from API
      return await _fetchAndUpdateOrders(
        params,
        status,
        daysFilter,
        page,
        limit,
      );
    } catch (e) {
      print('❌ Error getting orders: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> _fetchAndUpdateOrders(
    Map<String, dynamic> cacheParams,
    String? status,
    int? daysFilter,
    int page,
    int limit,
  ) async {
    try {
      print('🌐 Fetching orders from API...');

      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.myOrders,
        queryParameters: {
          if (status != null && status != 'all') 'status': status,
          if (daysFilter != null) 'days': daysFilter,
          'page': page,
          'limit': limit,
        },
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final orders = response.data!['orders'] as List;

        // Update cache
        await _cacheService.set(cacheParams, orders);
        print('💾 Cached ${orders.length} orders');

        return orders;
      }

      throw Exception('Failed to fetch orders');
    } catch (e) {
      print('⚠️ Background fetch failed: $e');
      rethrow;
    }
  }

  @override
  Future<dynamic> getOrderById(String orderId) async {
    try {
      // Try cache first
      final cachedOrder = await _cacheService.getOrder(orderId, (json) => json);
      if (cachedOrder != null) {
        print('✅ Order from cache');
        return cachedOrder;
      }

      // Fetch from API
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.orderById.replaceAll('{id}', orderId),
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final order = response.data!['order'];
        await _cacheService.setOrder(orderId, order);
        return order;
      }

      throw Exception('Order not found');
    } catch (e) {
      print('❌ Error getting order: $e');
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> getOrderDetails(String orderId) async {
    try {
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.orderDetails.replaceAll('{id}', orderId),
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        return response.data!;
      }

      throw Exception('Order details not found');
    } catch (e) {
      print('❌ Error getting order details: $e');
      rethrow;
    }
  }

  @override
  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      // Server dùng @RequestParam nên gửi reason qua query params
      final queryParams = <String, dynamic>{};
      if (reason.isNotEmpty) {
        queryParams['reason'] = reason;
      }

      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.cancelOrder.replaceAll('{id}', orderId),
        queryParameters: queryParams,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        // Clear cache for this order
        await _cacheService.deleteOrder(orderId);
        print('✅ Order cancelled');
      }
    } catch (e) {
      print('❌ Error cancelling order: $e');
      rethrow;
    }
  }

  /// ✅ Confirm order received - User xác nhận đã nhận hàng
  @override
  Future<Map<String, dynamic>> confirmOrderReceived(String orderId) async {
    try {
      print('✅ [OrderRepo] Confirming order received: $orderId');

      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.confirmOrderReceived.replaceAll('{id}', orderId),
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        // Clear cache for this order and list
        await _cacheService.deleteOrder(orderId);
        await _cacheService.clearMyOrders();
        print('✅ Order confirmed received & cache cleared');
        return response.data!['data'] as Map<String, dynamic>;
      }

      throw Exception(response.message ?? 'Failed to confirm order received');
    } catch (e) {
      print('❌ Error confirming order received: $e');
      rethrow;
    }
  }

  @override
  Future<List<dynamic>> getOrderStatusHistory(String orderId) async {
    try {
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.orderStatusHistory.replaceAll('{id}', orderId),
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        return response.data!['history'] as List;
      }

      return [];
    } catch (e) {
      print('❌ Error getting order history: $e');
      rethrow;
    }
  }

  @override
  Future<dynamic> createOrder(Map<String, dynamic> orderData) async {
    try {
      print('\n📦 [OrderRepo] Creating cash order...');
      print('  Endpoint: ${ApiEndpoints.createCashOrder}');
      print('  Request data keys: ${orderData.keys.join(", ")}');

      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.createCashOrder,
        data: orderData,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print('  Response success: ${response.success}');
      print('  Response data: ${response.data}');
      print('  Response message: ${response.message}');
      print('  Response statusCode: ${response.statusCode}');

      if (response.success && response.data != null) {
        // ✅ Backend trả về nested structure: {code, message, data: {actual order data}}
        final orderData = response.data!['data'] as Map<String, dynamic>?;

        if (orderData != null) {
          print('✅ Order created successfully!');
          print('  Order ID: ${orderData['id']}');
          print('  Order Code: ${orderData['orderCode']}');
          // Clear orders cache to refresh list
          await _cacheService.clearAll();
          return orderData; // ✅ Return nested data
        }
      }

      // More specific error message
      final errorMsg = response.message ?? 'Unknown error';
      print('❌ Order creation failed: $errorMsg');
      throw Exception('Failed to create order: $errorMsg');
    } catch (e, stackTrace) {
      print('❌ Error creating order: $e');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  @override
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      final response = await apiClient.put<Map<String, dynamic>>(
        ApiEndpoints.updateOrderStatus.replaceAll('{id}', orderId),
        data: {'status': status},
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success) {
        // Clear cache
        await _cacheService.deleteOrder(orderId);
        print('✅ Order status updated');
      }
    } catch (e) {
      print('❌ Error updating order status: $e');
      rethrow;
    }
  }

  @override
  Future<void> refreshOrders() async {
    await _cacheService.clearAll();
  }

  /// 💳 Create VNPay order (online payment)
  Future<Map<String, dynamic>?> createVnpayOrder(
    Map<String, dynamic> orderData,
  ) async {
    try {
      print('\n💳 [OrderRepo] Creating VNPay order...');
      print('  Endpoint: ${ApiEndpoints.createVnpayOrder}');

      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.createVnpayOrder,
        data: orderData,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print('  Response success: ${response.success}');
      print('  Response data: ${response.data}');

      if (response.success && response.data != null) {
        // Backend returns: {orderId, orderCode, paymentUrl, totalAmount}
        final responseData = response.data!['data'] as Map<String, dynamic>?;

        if (responseData != null) {
          print('✅ VNPay order created successfully!');
          print('  Order ID: ${responseData['orderId']}');
          print('  Order Code: ${responseData['orderCode']}');
          print('  Payment URL: ${responseData['paymentUrl']}');
          return responseData;
        }
      }

      final errorMsg = response.message ?? 'Unknown error';
      print('❌ VNPay order creation failed: $errorMsg');
      throw Exception('Failed to create VNPay order: $errorMsg');
    } catch (e, stackTrace) {
      print('❌ Error creating VNPay order: $e');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 🔍 Check order payment status (for polling)
  Future<Map<String, dynamic>?> checkOrderPaymentStatus(String orderId) async {
    try {
      print('\n🔍 [OrderRepo] Checking payment status: $orderId');

      final endpoint = ApiEndpoints.orderPaymentStatus(orderId);
      print('  Endpoint: $endpoint');

      final response = await apiClient.get<Map<String, dynamic>>(
        endpoint,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print('  Response success: ${response.success}');

      if (response.success && response.data != null) {
        final orderData = response.data!['data'] as Map<String, dynamic>?;

        if (orderData != null) {
          print('✅ Payment status retrieved');
          print('  Payment Status: ${orderData['paymentStatus']}');
          print('  Order Status: ${orderData['orderStatus']}');
          return orderData;
        }
      }

      throw Exception('Failed to check payment status');
    } catch (e, stackTrace) {
      print('❌ Error checking payment status: $e');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 🔍 Check order payment status by orderCode (for VNPay vnp_TxnRef)
  Future<Map<String, dynamic>?> checkOrderPaymentStatusByCode(
    String orderCode,
  ) async {
    try {
      print('\n🔍 [OrderRepo] Checking payment status by code: $orderCode');

      final endpoint = ApiEndpoints.orderPaymentStatusByCode(orderCode);
      print('  Endpoint: $endpoint');

      final response = await apiClient.get<Map<String, dynamic>>(
        endpoint,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print('  Response success: ${response.success}');

      if (response.success && response.data != null) {
        final orderData = response.data!['data'] as Map<String, dynamic>?;

        if (orderData != null) {
          print('✅ Payment status by code retrieved');
          print('  Payment Status: ${orderData['paymentStatus']}');
          print('  Order Status: ${orderData['orderStatus']}');
          return orderData;
        }
      }

      throw Exception('Failed to check payment status by code');
    } catch (e, stackTrace) {
      print('❌ Error checking payment status by code: $e');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 📊 Get admin orders with pagination and filters (SWR Pattern)
  @override
  Future<void> getAdminOrders({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
    required OnAdminOrdersDataReceived onDataReceived,
  }) async {
    try {
      print('\n📊 [OrderRepo-SWR] Getting admin orders...');
      print('  dateFilter: $dateFilter, statusFilter: $statusFilter');
      print('  page: $page, size: $size');

      // 1️⃣ Try cache first
      final cachedData = await _cacheService.getAdminPaginatedOrders(
        dateFilter,
        statusFilter,
        page,
        size,
        (json) => json as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [OrderRepo-SWR] Cache HIT - Emitting cached data');
        print('  Cached orders: ${cachedData['content']?.length ?? 0}');

        // 2️⃣ Emit cache immediately
        onDataReceived(cachedData, isFromCache: true);

        // 3️⃣ Background revalidation
        _fetchAndUpdateAdminOrders(
          dateFilter,
          statusFilter,
          page,
          size,
          cachedData,
          onDataReceived,
        );
      } else {
        // 4️⃣ No cache - fetch from API
        print('⚠️ [OrderRepo-SWR] Cache MISS - Fetching from API');
        await _fetchAndUpdateAdminOrders(
          dateFilter,
          statusFilter,
          page,
          size,
          null,
          onDataReceived,
        );
      }
    } catch (e, stackTrace) {
      print('❌ Error getting admin orders: $e');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 🔄 Fetch and update admin orders (background revalidation)
  Future<void> _fetchAndUpdateAdminOrders(
    String dateFilter,
    String statusFilter,
    int page,
    int size,
    Map<String, dynamic>? cachedData,
    OnAdminOrdersDataReceived onDataReceived,
  ) async {
    try {
      print('🌐 [OrderRepo-SWR] Fetching admin orders from API...');

      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.adminAllOrders,
        queryParameters: {
          'dateFilter': dateFilter,
          'statusFilter': statusFilter,
          'page': page,
          'size': size,
        },
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final pageData = response.data!['data'] as Map<String, dynamic>;
        print('✅ [OrderRepo-SWR] API response received');
        print('  Total elements: ${pageData['totalElements']}');
        print('  Total pages: ${pageData['totalPages']}');
        print('  Current page: ${pageData['pageNumber']}');
        print('  Content size: ${(pageData['content'] as List).length}');

        // Compare with cache
        if (cachedData != null) {
          final isChanged = _compareAdminOrdersData(cachedData, pageData);
          if (isChanged) {
            print(
              '🔄 [OrderRepo-SWR] Data changed - Updating cache & emitting',
            );
            await _cacheService.setAdminPaginatedOrders(
              dateFilter,
              statusFilter,
              page,
              size,
              pageData,
            );
            // Emit fresh data
            onDataReceived(pageData, isFromCache: false);
          } else {
            print('✅ [OrderRepo-SWR] No changes detected');
          }
        } else {
          // First time fetch - save to cache and emit
          print('💾 [OrderRepo-SWR] Saving to cache & emitting');
          await _cacheService.setAdminPaginatedOrders(
            dateFilter,
            statusFilter,
            page,
            size,
            pageData,
          );
          onDataReceived(pageData, isFromCache: false);
        }
      } else {
        throw Exception('Failed to fetch admin orders');
      }
    } catch (e) {
      print('⚠️ [OrderRepo-SWR] Background fetch failed: $e');
      // Don't rethrow if we have cache - silent failure for background refresh
      if (cachedData == null) {
        rethrow;
      }
    }
  }

  /// 🔍 Search admin orders with SWR pattern
  @override
  Future<void> searchAdminOrders({
    required String keyword,
    required String tab,
    required String dateFilter,
    required int page,
    required int size,
    required OnAdminOrdersDataReceived onDataReceived,
  }) async {
    try {
      print('\n🔍 [OrderRepo-SWR] Searching admin orders...');
      print('  keyword: "$keyword", tab: $tab, dateFilter: $dateFilter');
      print('  page: $page, size: $size');

      // 1️⃣ Try cache first
      final cachedData = await _cacheService.getAdminSearchOrders(
        keyword,
        tab,
        dateFilter,
        page,
        size,
        (json) => json as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [OrderRepo-SWR] Search Cache HIT - Emitting cached data');
        print('  Cached orders: ${cachedData['content']?.length ?? 0}');

        // 2️⃣ Emit cache immediately
        onDataReceived(cachedData, isFromCache: true);

        // 3️⃣ Background revalidation
        _fetchAndUpdateSearchOrders(
          keyword,
          tab,
          dateFilter,
          page,
          size,
          cachedData,
          onDataReceived,
        );
      } else {
        // 4️⃣ No cache - fetch from API
        print('⚠️ [OrderRepo-SWR] Search Cache MISS - Fetching from API');
        await _fetchAndUpdateSearchOrders(
          keyword,
          tab,
          dateFilter,
          page,
          size,
          null,
          onDataReceived,
        );
      }
    } catch (e, stackTrace) {
      print('❌ Error searching admin orders: $e');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 🔄 Fetch and update search orders (background revalidation)
  Future<void> _fetchAndUpdateSearchOrders(
    String keyword,
    String tab,
    String dateFilter,
    int page,
    int size,
    Map<String, dynamic>? cachedData,
    OnAdminOrdersDataReceived onDataReceived,
  ) async {
    try {
      print('🌐 [OrderRepo-SWR] Fetching search results from API...');

      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.adminSearchOrders,
        queryParameters: {
          'keyword': keyword,
          'tab': tab,
          'dateFilter': dateFilter,
          'page': page,
          'size': size,
        },
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final pageData = response.data!['data'] as Map<String, dynamic>;
        print('✅ [OrderRepo-SWR] Search API response received');
        print('  Total elements: ${pageData['totalElements']}');
        print('  Total pages: ${pageData['totalPages']}');
        print('  Current page: ${pageData['pageNumber']}');
        print('  Content size: ${(pageData['content'] as List).length}');

        // Compare with cache
        if (cachedData != null) {
          final isChanged = _compareAdminOrdersData(cachedData, pageData);
          if (isChanged) {
            print(
              '🔄 [OrderRepo-SWR] Search data changed - Updating cache & emitting',
            );
            await _cacheService.setAdminSearchOrders(
              keyword,
              tab,
              dateFilter,
              page,
              size,
              pageData,
            );
            // Emit fresh data
            onDataReceived(pageData, isFromCache: false);
          } else {
            print('✅ [OrderRepo-SWR] Search data unchanged');
          }
        } else {
          // First time fetch - save to cache and emit
          print('💾 [OrderRepo-SWR] Saving search to cache & emitting');
          await _cacheService.setAdminSearchOrders(
            keyword,
            tab,
            dateFilter,
            page,
            size,
            pageData,
          );
          onDataReceived(pageData, isFromCache: false);
        }
      } else {
        throw Exception('Failed to search admin orders');
      }
    } catch (e) {
      print('⚠️ [OrderRepo-SWR] Search background fetch failed: $e');
      // Don't rethrow if we have cache - silent failure for background refresh
      if (cachedData == null) {
        rethrow;
      }
    }
  }

  /// 🔍 Compare admin orders data
  /// Returns true if data has changed (need to update UI)
  bool _compareAdminOrdersData(
    Map<String, dynamic> cached,
    Map<String, dynamic> fresh,
  ) {
    // Compare total elements
    if (cached['totalElements'] != fresh['totalElements']) {
      print('🔍 [Compare] totalElements changed');
      return true;
    }

    // Compare content length
    final cachedContent = cached['content'] as List<dynamic>?;
    final freshContent = fresh['content'] as List<dynamic>?;

    if ((cachedContent?.length ?? 0) != (freshContent?.length ?? 0)) {
      print('🔍 [Compare] content length changed');
      return true;
    }

    // 🔄 Compare ALL items - not just first one
    if (cachedContent != null && freshContent != null) {
      for (int i = 0; i < cachedContent.length; i++) {
        final cachedItem = cachedContent[i] as Map<String, dynamic>;
        final freshItem = freshContent[i] as Map<String, dynamic>;

        // Compare key fields that affect UI
        if (cachedItem['id'] != freshItem['id'] ||
            cachedItem['orderStatus'] != freshItem['orderStatus'] ||
            cachedItem['paymentStatus'] != freshItem['paymentStatus']) {
          print('🔍 [Compare] Item $i changed: ${cachedItem['id']}');
          print(
            '   orderStatus: ${cachedItem['orderStatus']} → ${freshItem['orderStatus']}',
          );
          return true;
        }
      }
    }

    return false;
  }

  /// 📱 Get customer orders with date and status filters (SWR)
  @override
  Future<void> getMyOrdersWithFilter({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
    required OnMyOrdersDataReceived onDataReceived,
  }) async {
    try {
      print('\n📱 [OrderRepo-SWR] Getting my orders...');
      print('  dateFilter: $dateFilter, statusFilter: $statusFilter');
      print('  page: $page, size: $size');

      // 1️⃣ Try cache first
      final cachedData = await _cacheService.getMyPaginatedOrders(
        dateFilter,
        statusFilter,
        page,
        size,
        (json) => json as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [OrderRepo-SWR] Cache HIT - Emitting cached data');
        print('  Cached orders: ${cachedData['content']?.length ?? 0}');

        // 2️⃣ Emit cache immediately
        onDataReceived(cachedData, isFromCache: true);

        // 3️⃣ Background revalidation
        _fetchAndUpdateMyOrders(
          dateFilter,
          statusFilter,
          page,
          size,
          cachedData,
          onDataReceived,
        );
      } else {
        // 4️⃣ No cache - fetch from API
        print('⚠️ [OrderRepo-SWR] Cache MISS - Fetching from API');
        await _fetchAndUpdateMyOrders(
          dateFilter,
          statusFilter,
          page,
          size,
          null,
          onDataReceived,
        );
      }
    } catch (e, stackTrace) {
      print('❌ Error getting my orders: $e');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 🔄 Fetch and update customer orders (background revalidation)
  Future<void> _fetchAndUpdateMyOrders(
    String dateFilter,
    String statusFilter,
    int page,
    int size,
    Map<String, dynamic>? cachedData,
    OnMyOrdersDataReceived onDataReceived,
  ) async {
    try {
      print('🌐 [OrderRepo-SWR] Fetching my orders from API...');

      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.myOrdersFilter,
        queryParameters: {
          'dateFilter': dateFilter,
          'statusFilter': statusFilter,
          'page': page,
          'size': size,
        },
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final pageData = response.data!['data'] as Map<String, dynamic>;
        print('✅ [OrderRepo-SWR] API response received');
        print('  Total elements: ${pageData['totalElements']}');
        print('  Total pages: ${pageData['totalPages']}');
        print('  Current page: ${pageData['pageNumber']}');
        print('  Content size: ${(pageData['content'] as List).length}');

        // Compare with cache
        if (cachedData != null) {
          final isChanged = _compareAdminOrdersData(
            cachedData,
            pageData,
          ); // Reuse comparison logic
          if (isChanged) {
            print(
              '🔄 [OrderRepo-SWR] Data changed - Updating cache & emitting',
            );
            await _cacheService.setMyPaginatedOrders(
              dateFilter,
              statusFilter,
              page,
              size,
              pageData,
            );
            // Emit fresh data
            onDataReceived(pageData, isFromCache: false);
          } else {
            print('✅ [OrderRepo-SWR] No changes detected');
          }
        } else {
          // First time fetch - save to cache and emit
          print('💾 [OrderRepo-SWR] Saving to cache & emitting');
          await _cacheService.setMyPaginatedOrders(
            dateFilter,
            statusFilter,
            page,
            size,
            pageData,
          );
          onDataReceived(pageData, isFromCache: false);
        }
      } else {
        // Handle specific error codes
        if (response.statusCode == 403) {
          print(
            '⚠️ [OrderRepo-SWR] 403 Forbidden - Access denied for this filter',
          );
          // Return empty result instead of throwing
          if (cachedData == null) {
            final emptyData = {
              'content': <dynamic>[],
              'totalElements': 0,
              'totalPages': 0,
              'number': 0,
              'size': size,
              'last': true,
              'first': true,
            };
            onDataReceived(emptyData, isFromCache: false);
          }
          return; // Don't throw for 403
        }
        throw Exception(response.message ?? 'Failed to fetch my orders');
      }
    } catch (e) {
      print('⚠️ [OrderRepo-SWR] Background fetch failed: $e');
      // Don't rethrow if we have cache - silent failure for background refresh
      if (cachedData == null) {
        rethrow;
      }
    }
  }

  /// ⭐ Get customer orders by review status (SWR)
  @override
  Future<void> getMyOrdersByReviewStatus({
    required String reviewStatus,
    required String dateFilter,
    required int page,
    required int size,
    required OnMyOrdersReviewDataReceived onDataReceived,
  }) async {
    try {
      print('\n⭐ [OrderRepo-SWR] Getting my orders by review status...');
      print('  reviewStatus: $reviewStatus, dateFilter: $dateFilter');
      print('  page: $page, size: $size');

      // 1️⃣ Try cache first
      final cachedData = await _cacheService.getMyReviewOrders(
        reviewStatus,
        dateFilter,
        page,
        size,
        (json) => json as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [OrderRepo-SWR] Cache HIT for review orders');
        print('  Cached data: ${cachedData['totalElements']} orders');

        // Return cache immediately
        onDataReceived(cachedData, isFromCache: true);

        // Background revalidation
        _fetchAndUpdateMyReviewOrders(
          reviewStatus,
          dateFilter,
          page,
          size,
          cachedData,
          onDataReceived,
        );
      } else {
        print('⚠️ [OrderRepo-SWR] Cache MISS for review orders');
        // No cache, fetch from API
        await _fetchAndUpdateMyReviewOrders(
          reviewStatus,
          dateFilter,
          page,
          size,
          null,
          onDataReceived,
        );
      }
    } catch (e, stackTrace) {
      print('❌ Error getting my review orders: $e');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 🔄 Fetch and update customer review orders (background revalidation)
  Future<void> _fetchAndUpdateMyReviewOrders(
    String reviewStatus,
    String dateFilter,
    int page,
    int size,
    Map<String, dynamic>? cachedData,
    OnMyOrdersReviewDataReceived onDataReceived,
  ) async {
    try {
      print('🌐 [OrderRepo-SWR] Fetching my review orders from API...');

      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.myOrdersReview,
        queryParameters: {
          'reviewStatus': reviewStatus,
          'dateFilter': dateFilter,
          'page': page.toString(),
          'size': size.toString(),
        },
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        print('✅ [OrderRepo-SWR] Raw API response: ${response.data}');

        // Handle nested 'data' structure
        final responseData = response.data!;
        final apiData = responseData['data'] is Map<String, dynamic>
            ? responseData['data'] as Map<String, dynamic>
            : responseData;

        print(
          '✅ [OrderRepo-SWR] API data received: ${apiData['totalElements']} orders',
        );

        // Normalize API response
        final normalizedData = {
          'content': apiData['content'] ?? [],
          'totalElements': apiData['totalElements'] ?? 0,
          'totalPages': apiData['totalPages'] ?? 0,
          'number': apiData['number'] ?? 0,
          'size': apiData['size'] ?? size,
          'last': apiData['last'] ?? true,
          'first': apiData['first'] ?? true,
        };

        // Compare with cache
        if (cachedData == null ||
            _compareAdminOrdersData(cachedData, normalizedData)) {
          print('🔄 [OrderRepo-SWR] Data changed, updating cache...');

          // Update cache
          await _cacheService.saveMyReviewOrders(
            reviewStatus,
            dateFilter,
            page,
            size,
            normalizedData,
          );

          // Notify with fresh data
          onDataReceived(normalizedData, isFromCache: false);
        } else {
          print('✅ [OrderRepo-SWR] Data unchanged, cache is fresh');
        }
      } else {
        throw Exception('Failed to fetch review orders');
      }
    } catch (e) {
      print('⚠️ [OrderRepo-SWR] Background fetch failed: $e');
      // Don't rethrow if we have cache - silent failure for background refresh
      if (cachedData == null) {
        rethrow;
      }
    }
  }

  /// 📄 Get order detail for both admin and customer
  @override
  Future<Map<String, dynamic>> getOrderDetail(String orderId) async {
    try {
      print('\n📄 [OrderRepo] Getting order detail for ID: $orderId');

      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.orderDetail(orderId),
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final orderDetail = response.data!['data'] as Map<String, dynamic>;
        print('✅ [OrderRepo] Order detail received');
        return orderDetail;
      } else {
        throw Exception('Failed to fetch order detail');
      }
    } catch (e) {
      print('❌ Error getting order detail: $e');
      rethrow;
    }
  }

  /// 🔄 Update order status with cashback (Admin)
  @override
  Future<Map<String, dynamic>> updateOrderStatusWithCashback({
    required String orderId,
    required String newStatus,
    String? note,
  }) async {
    try {
      print('\n🔄 [OrderRepo] Updating order status with cashback...');
      print('  OrderId: $orderId');
      print('  NewStatus: $newStatus');
      print('  Note: ${note ?? "N/A"}');

      final endpoint = ApiEndpoints.updateOrderStatusWithCashback(orderId);
      print('  Endpoint: $endpoint');

      final response = await apiClient.put<Map<String, dynamic>>(
        endpoint,
        data: {
          'newStatus': newStatus,
          if (note != null && note.isNotEmpty) 'note': note,
        },
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print('  Response success: ${response.success}');

      if (response.success && response.data != null) {
        final orderData = response.data!['data'] as Map<String, dynamic>?;

        if (orderData != null) {
          print('✅ Order status updated successfully');
          print('  New OrderStatus: ${orderData['orderStatus']}');

          // ✅ Update item in cache instead of clearing all
          await _updateOrderInCache(orderId, orderData);

          return orderData;
        }
      }

      throw Exception('Trạng thái đơn hàng cập nhật không hợp lệ');
    } catch (e, stackTrace) {
      print('❌ Error updating order status: $e');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  /// 💳 Update payment status (Admin)
  @override
  Future<Map<String, dynamic>> updateOrderPaymentStatus({
    required String orderId,
    required String newPaymentStatus,
    String? note,
  }) async {
    try {
      print('\n💳 [OrderRepo] Updating payment status...');
      print('  OrderId: $orderId');
      print('  NewPaymentStatus: $newPaymentStatus');
      print('  Note: ${note ?? "N/A"}');

      final endpoint = ApiEndpoints.updateOrderPaymentStatus(orderId);
      print('  Endpoint: $endpoint');

      final response = await apiClient.put<Map<String, dynamic>>(
        endpoint,
        data: {
          'newPaymentStatus': newPaymentStatus,
          if (note != null && note.isNotEmpty) 'note': note,
        },
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print('  Response success: ${response.success}');

      if (response.success && response.data != null) {
        final orderData = response.data!['data'] as Map<String, dynamic>?;

        if (orderData != null) {
          print('✅ Payment status updated successfully');
          print('  New PaymentStatus: ${orderData['paymentStatus']}');

          // ✅ Update item in cache instead of clearing all
          await _updateOrderInCache(orderId, orderData);

          return orderData;
        }
      }

      throw Exception('Trạng thái thanh toán cập nhật không hợp lệ');
    } catch (e, stackTrace) {
      print('❌ Error updating payment status: $e');
      print('   StackTrace: $stackTrace');
      rethrow;
    }
  }

  @override
  Future<void> clearAllCache() async {
    await _cacheService.clearAll();
  }

  // Implement abstract methods from BaseRepository
  @override
  Future<void> clearCache() async {
    await clearAllCache();
  }

  @override
  Future<void> refresh() async {
    await refreshOrders();
  }

  /// 🔄 Refresh order data after review (fetch latest and update all caches)
  Future<void> refreshOrderDataAfterReview(String orderId) async {
    try {
      print('🔄 [OrderRepo] Refreshing order after review: $orderId');

      // Fetch latest order data from API
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.orderDetail(orderId),
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final orderData = response.data!['data'] as Map<String, dynamic>;
        print('✅ [OrderRepo] Fetched latest order data');

        // Update in all cached pages
        await _updateOrderInCache(orderId, orderData);

        print('✅ [OrderRepo] Order refresh completed');
      }
    } catch (e) {
      print('❌ [OrderRepo] Error refreshing order: $e');
      // Don't throw - this is background operation
    }
  }

  // ============================================
  // 🔧 HELPER METHODS - Cache Management
  // ============================================

  /// Update order in all cached pages (similar to supplier pattern)
  Future<void> _updateOrderInCache(
    String orderId,
    Map<String, dynamic> updatedOrder,
  ) async {
    try {
      print('🔄 [OrderRepo] Updating order in cache: $orderId');

      // Get all cached keys from cache manager
      final allKeys = _cacheService.cacheManager.getAllCachedKeys();
      final orderCacheKeys = allKeys.where(
        (key) =>
            key.startsWith('orders_admin_') ||
            key.startsWith('orders_search_') ||
            key.startsWith('orders_my_'), // ✅ BỔ SUNG: Cache customer orders
      );

      print(
        '🔄 [OrderRepo] Found ${orderCacheKeys.length} cached pages to update',
      );

      for (final cacheKey in orderCacheKeys) {
        try {
          // Get cached page data using cacheManager.get
          final cachedPageData = _cacheService.cacheManager
              .get<Map<String, dynamic>>(
                cacheKey,
                (data) => data as Map<String, dynamic>,
              );

          if (cachedPageData != null) {
            final content = cachedPageData['content'] as List<dynamic>?;

            if (content != null) {
              // Find order index
              int orderIndex = -1;
              for (int i = 0; i < content.length; i++) {
                final order = content[i] as Map<String, dynamic>;
                if (order['id'] == orderId) {
                  orderIndex = i;
                  break;
                }
              }

              if (orderIndex != -1) {
                // ✅ ALWAYS update order data in place (don't remove from cache)
                // The cache will be refreshed by background revalidation
                content[orderIndex] = updatedOrder;
                print('✅ [OrderRepo] Updated order in cache: $cacheKey');

                // Save updated page back to cache
                await _cacheService.cacheManager.set(
                  cacheKey,
                  cachedPageData,
                  _cacheService.policy,
                );
              }
            }
          }
        } catch (e) {
          print('⚠️ [OrderRepo] Error updating cache key $cacheKey: $e');
          // Continue with other cache keys
        }
      }

      print('✅ [OrderRepo] Cache update completed');
    } catch (e) {
      print('❌ [OrderRepo] Error in _updateOrderInCache: $e');
      // Don't throw - cache update failure shouldn't break the flow
    }
  }

  /// Remove order from all cached pages (similar to supplier pattern)
  /// 📌 Reserved for future use (e.g., when implementing delete order feature)
  // ignore: unused_element
  Future<void> _removeOrderFromCache(String orderId) async {
    try {
      print('🗑️ [OrderRepo] Removing order from cache: $orderId');

      final allKeys = _cacheService.cacheManager.getAllCachedKeys();
      final orderCacheKeys = allKeys.where(
        (key) =>
            key.startsWith('orders_admin_') ||
            key.startsWith('orders_search_') ||
            key.startsWith('orders_my_'), // ✅ BỔ SUNG: Cache customer orders
      );

      print(
        '🗑️ [OrderRepo] Found ${orderCacheKeys.length} cached pages to check',
      );

      for (final cacheKey in orderCacheKeys) {
        try {
          final cachedPageData = _cacheService.cacheManager
              .get<Map<String, dynamic>>(
                cacheKey,
                (data) => data as Map<String, dynamic>,
              );

          if (cachedPageData != null) {
            final content = cachedPageData['content'] as List<dynamic>?;

            if (content != null) {
              final originalLength = content.length;
              content.removeWhere(
                (order) => (order as Map<String, dynamic>)['id'] == orderId,
              );

              if (content.length < originalLength) {
                // Update totalElements
                final currentTotal =
                    cachedPageData['totalElements'] as int? ?? 0;
                cachedPageData['totalElements'] = currentTotal - 1;

                // Save updated page
                await _cacheService.cacheManager.set(
                  cacheKey,
                  cachedPageData,
                  _cacheService.policy,
                );
                print('✅ [OrderRepo] Removed order from cache: $cacheKey');
              }
            }
          }
        } catch (e) {
          print('⚠️ [OrderRepo] Error removing from cache key $cacheKey: $e');
        }
      }

      print('✅ [OrderRepo] Cache removal completed');
    } catch (e) {
      print('❌ [OrderRepo] Error in _removeOrderFromCache: $e');
    }
  }
}
