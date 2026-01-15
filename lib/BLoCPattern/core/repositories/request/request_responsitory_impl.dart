import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/request_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/request_responsitory.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/request/model/request_page_response.dart';

/// Order Request Repository Implementation - SWR Pattern
class OrderRequestRepositoryImpl implements OrderRequestRepository {
  final ApiClient _apiClient;
  final RequestCacheService _requestCache;
  final AuthCacheService _authCache;

  OrderRequestRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
    AuthCacheService? authCache,
  }) : _apiClient = apiClient ?? ApiClient(),
       _requestCache = RequestCacheService(cacheManager: cacheManager),
       _authCache = authCache ?? AuthCacheService();

  /// Get headers with auth token
  Future<Map<String, dynamic>> _getHeadersWithToken() async {
    try {
      final token = await _authCache.getAccessToken();
      print(
        '🔑 [OrderRequestRepo] Token from cache: ${token?.substring(0, 50)}...',
      );

      if (token?.isEmpty ?? true) {
        throw Exception('Không tìm thấy token. Vui lòng đăng nhập lại.');
      }

      final headers = {'Authorization': 'Bearer $token'};
      print('📤 [OrderRequestRepo] Request headers: $headers');
      return headers;
    } catch (e) {
      print('❌ [OrderRequestRepo] Error getting token: $e');
      rethrow; // ⚠️ Throw error thay vì return empty headers
    }
  }

  /// Parse single request response
  OrderRequestModel _parseRequestResponse(Map<String, dynamic> responseData) {
    if (responseData.containsKey('data') && responseData['data'] != null) {
      return OrderRequestModel.fromJson(
        responseData['data'] as Map<String, dynamic>,
      );
    }
    return OrderRequestModel.fromJson(responseData);
  }

  @override
  Future<OrderRequestModel> createOrderRequest(
    CreateRequestRequest request,
  ) async {
    try {
      print('🎯 [OrderRequestRepo] Creating order request...');
      print('   Request Type: ${request.requestType}');
      print('   Order Code: ${request.orderCode}');
      print('   Order ID: ${request.orderId}');

      final requestJson = request.toJson();
      print('📤 [OrderRequestRepo] Request Body:');
      print('   ${requestJson.toString()}');

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.orderRequests,
        data: requestJson,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message ?? 'Tạo yêu cầu thất bại');
      }

      final orderRequest = _parseRequestResponse(response.data!);
      print('✅ [OrderRequestRepo] Order request created: ${orderRequest.id}');

      // ✅ Cache JSON instead of object (Hive không có adapter cho OrderRequestModel)
      if (orderRequest.id != null) {
        await _requestCache.setRequestJson(
          orderRequest.id!,
          orderRequest.toJson(),
        );
      }

      return orderRequest;
    } catch (e) {
      print('❌ [OrderRequestRepo] Create failed: $e');
      rethrow;
    }
  }

  @override
  Future<OrderRequestModel> updateOrderRequest(
    String id,
    UpdateRequestRequest request,
  ) async {
    try {
      print('🔄 [OrderRequestRepo] Updating order request: $id');

      final headers = await _getHeadersWithToken();
      final endpoint = '${ApiEndpoints.orderRequests}/$id';
      final response = await _apiClient.put<Map<String, dynamic>>(
        endpoint,
        data: request.toJson(),
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message ?? 'Cập nhật yêu cầu thất bại');
      }

      final orderRequest = _parseRequestResponse(response.data!);
      print('✅ [OrderRequestRepo] Order request updated: ${orderRequest.id}');

      // ✅ Update detail cache only (giống supplier)
      await _requestCache.setRequestJson(id, orderRequest.toJson());

      return orderRequest;
    } catch (e) {
      print('❌ [OrderRequestRepo] Update failed: $e');
      rethrow;
    }
  }

  @override
  Future<OrderRequestModel> getOrderRequestById(
    String id, {
    OnRequestDataReceived? onDataReceived,
  }) async {
    try {
      print('📖 [OrderRequestRepo] Getting order request: $id');

      // Try cache first
      final cachedRequest = await _requestCache.getRequest<OrderRequestModel>(
        id,
        (json) => OrderRequestModel.fromJson(json as Map<String, dynamic>),
      );

      if (cachedRequest != null) {
        print('💾 [OrderRequestRepo] Found in cache');
        onDataReceived?.call(cachedRequest, true);
      }

      // Fetch from API
      final headers = await _getHeadersWithToken();
      final endpoint = '${ApiEndpoints.orderRequests}/$id';
      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        if (cachedRequest != null) {
          return cachedRequest;
        }
        throw Exception(response.message ?? 'Lấy thông tin yêu cầu thất bại');
      }

      final orderRequest = _parseRequestResponse(response.data!);
      print('✅ [OrderRequestRepo] Order request fetched: ${orderRequest.id}');

      // Update cache (JSON format)
      await _requestCache.setRequestJson(id, orderRequest.toJson());

      // Notify callback
      onDataReceived?.call(orderRequest, false);

      return orderRequest;
    } catch (e) {
      print('❌ [OrderRequestRepo] Get failed: $e');
      rethrow;
    }
  }

  /// Parse page response from API
  OrderRequestPageResponse _parsePageResponse(
    Map<String, dynamic> responseData,
  ) {
    if (responseData.containsKey('data') && responseData['data'] != null) {
      return OrderRequestPageResponse.fromJson(
        responseData['data'] as Map<String, dynamic>,
      );
    }
    return OrderRequestPageResponse.fromJson(responseData);
  }

  @override
  Future<OrderRequestPageResponse> getOrderRequestsByUser({
    required String userId,
    String? status,
    int page = 0,
    int size = 20,
    OnRequestPageDataReceived? onDataReceived,
  }) async {
    print(
      '📦 [OrderRequestRepo] getOrderRequestsByUser - userId: $userId, status: $status, page: $page, size: $size',
    );

    final cacheKey =
        'order_requests_u${userId}_s${status ?? 'all'}_p${page}_sz$size';

    // ✅ Parse cache một lần để dùng cho cả emit và compare
    OrderRequestPageResponse? cachedPageData;

    try {
      // Step 1: Read cache first (SWR pattern)
      final cachedData = _requestCache.cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [OrderRequestRepo] Cache HIT: $cacheKey');
        cachedPageData = OrderRequestPageResponse.fromJson(cachedData);
        onDataReceived?.call(cachedPageData, true);
      } else {
        print('❌ [OrderRequestRepo] Cache MISS: $cacheKey');
      }

      // Step 2: Fetch from API
      final endpoint = ApiEndpoints.orderRequestsByUser(userId);
      final queryParams = <String, dynamic>{
        'page': page.toString(),
        'size': size.toString(),
      };
      if (status != null) {
        queryParams['status'] = status;
      }

      final uri = Uri.parse(endpoint).replace(queryParameters: queryParams);
      print('🌐 [OrderRequestRepo] Fetching from API: $uri');

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        uri.toString(),
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message ?? 'Lấy danh sách yêu cầu thất bại');
      }

      final newPageData = _parsePageResponse(response.data!);

      // Step 3: Save cache
      await _requestCache.cacheManager.set(
        cacheKey,
        newPageData.toJson(),
        CachePolicy.orders, // 5 minutes TTL
      );

      // Step 4: Compare và emit nếu data thay đổi
      final hasDataChanged = _compareRequestsData(cachedPageData, newPageData);
      if (hasDataChanged) {
        print('🔄 [OrderRequestRepo] Data changed, emitting new data');
        onDataReceived?.call(newPageData, false);
      } else {
        print('✅ [OrderRequestRepo] Data unchanged, skip emit');
      }

      print(
        '✅ [OrderRequestRepo] Fetched ${newPageData.content.length} requests',
      );
      return newPageData;
    } catch (e) {
      print('❌ [OrderRequestRepo] getOrderRequestsByUser error: $e');

      // Fallback to cache if API fails
      final cachedData = _requestCache.cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cachedData != null) {
        print('⚠️ [OrderRequestRepo] Returning cached data due to error');
        return OrderRequestPageResponse.fromJson(cachedData);
      }
      rethrow;
    }
  }

  /// ✅ Compare 2 page data để xác định có thay đổi không
  /// So sánh: totalElements, số lượng items, và từng item (id, status, updatedAt)
  bool _compareRequestsData(
    OrderRequestPageResponse? cached,
    OrderRequestPageResponse newData,
  ) {
    // Không có cache → data mới
    if (cached == null) return true;

    // So sánh tổng số và số items
    if (cached.totalElements != newData.totalElements) return true;
    if (cached.content.length != newData.content.length) return true;

    // So sánh từng item: id, status, updatedAt
    for (int i = 0; i < cached.content.length; i++) {
      final cachedItem = cached.content[i];
      final newItem = newData.content[i];

      if (cachedItem.id != newItem.id) return true;
      if (cachedItem.status != newItem.status) return true;
      if (cachedItem.updatedAt != newItem.updatedAt) return true;
      if (cachedItem.reply != newItem.reply) return true;
    }

    return false; // Không có thay đổi
  }

  @override
  Future<OrderRequestPageResponse> getAllOrderRequests({
    String filter = 'all',
    int page = 0,
    int size = 20,
    OnRequestPageDataReceived? onDataReceived,
  }) async {
    print(
      '📦 [OrderRequestRepo] getAllOrderRequests - filter: $filter, page: $page, size: $size',
    );

    final cacheKey = 'order_requests_all_f${filter}_p${page}_sz$size';

    try {
      // Step 1: Read cache first (WSR pattern)
      final cachedData = _requestCache.cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [OrderRequestRepo] Cache HIT: $cacheKey');
        final cachedPageData = _parsePageResponse(cachedData);
        onDataReceived?.call(cachedPageData, true);
      } else {
        print('❌ [OrderRequestRepo] Cache MISS: $cacheKey');
      }

      // Step 2: Fetch from API
      final queryParams = <String, dynamic>{
        'filter': filter,
        'page': page.toString(),
        'size': size.toString(),
      };

      final uri = Uri.parse(
        ApiEndpoints.orderRequestsAll,
      ).replace(queryParameters: queryParams);
      print('🌐 [OrderRequestRepo] Fetching from API: $uri');

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        uri.toString(),
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception('Failed to fetch order requests: ${response.message}');
      }

      final newPageData = _parsePageResponse(response.data!);
      print(
        '✅ [OrderRequestRepo] API success - ${newPageData.content.length} items',
      );

      // Step 3: Update cache with new data
      await _requestCache.cacheManager.set(
        cacheKey,
        response.data!,
        CachePolicy.orders, // 5 minutes TTL
      );

      // Step 4: Notify callback with fresh data
      onDataReceived?.call(newPageData, false);

      return newPageData;
    } catch (e) {
      print('❌ [OrderRequestRepo] getAllOrderRequests error: $e');

      // Fallback to cache if API fails
      final fallbackCache = _requestCache.cacheManager
          .get<Map<String, dynamic>>(
            cacheKey,
            (data) => data as Map<String, dynamic>,
          );
      if (fallbackCache != null) {
        print('⚠️ [OrderRequestRepo] Returning cached data due to error');
        final cachedPageData = _parsePageResponse(fallbackCache);
        onDataReceived?.call(cachedPageData, true);
        return cachedPageData;
      }

      rethrow;
    }
  }

  @override
  Future<OrderRequestPageResponse> searchOrderRequests({
    required String keyword,
    String filter = 'all',
    int page = 0,
    int size = 20,
    OnRequestPageDataReceived? onDataReceived,
  }) async {
    print(
      '🔍 [OrderRequestRepo] searchOrderRequests - keyword: "$keyword", filter: $filter, page: $page, size: $size',
    );

    final cacheKey =
        'order_requests_search_k${keyword}_f${filter}_p${page}_sz$size';

    try {
      // Step 1: Read cache first (WSR pattern)
      final cachedData = _requestCache.cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [OrderRequestRepo] Cache HIT: $cacheKey');
        final cachedPageData = _parsePageResponse(cachedData);
        onDataReceived?.call(cachedPageData, true);
      } else {
        print('❌ [OrderRequestRepo] Cache MISS: $cacheKey');
      }

      // Step 2: Fetch from API
      final queryParams = <String, dynamic>{
        'keyword': keyword,
        'filter': filter,
        'page': page.toString(),
        'size': size.toString(),
      };

      final uri = Uri.parse(
        ApiEndpoints.orderRequestsSearch,
      ).replace(queryParameters: queryParams);
      print('🌐 [OrderRequestRepo] Fetching from API: $uri');

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        uri.toString(),
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception('Failed to search order requests: ${response.message}');
      }

      final newPageData = _parsePageResponse(response.data!);
      print(
        '✅ [OrderRequestRepo] Search success - ${newPageData.content.length} items found',
      );

      // Step 3: Update cache with new data
      await _requestCache.cacheManager.set(
        cacheKey,
        response.data!,
        CachePolicy.orders, // 5 minutes TTL
      );

      // Step 4: Notify callback with fresh data
      onDataReceived?.call(newPageData, false);

      return newPageData;
    } catch (e) {
      print('❌ [OrderRequestRepo] searchOrderRequests error: $e');

      // Fallback to cache if API fails
      final fallbackCache = _requestCache.cacheManager
          .get<Map<String, dynamic>>(
            cacheKey,
            (data) => data as Map<String, dynamic>,
          );
      if (fallbackCache != null) {
        print('⚠️ [OrderRequestRepo] Returning cached data due to error');
        final cachedPageData = _parsePageResponse(fallbackCache);
        onDataReceived?.call(cachedPageData, true);
        return cachedPageData;
      }

      rethrow;
    }
  }
}
