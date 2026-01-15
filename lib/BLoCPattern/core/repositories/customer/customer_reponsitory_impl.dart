import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/custommer_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/base_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/customer/customer_reponsitory.dart';
import 'package:green_connect/BLoCPattern/core/requests/customer/get_customers_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/customer/get_customers_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/customer/filter_customers_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/customer/filter_customers_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/update_user_status_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/update_user_status_response.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';

/// 👥 Customer Repository Implementation với SWR Pattern
///
/// Luồng SWR (Stale-While-Revalidate):
/// 1. Stale (Cũ): Ngay lập tức trả về dữ liệu từ cache (nếu có)
/// 2. While-Revalidate: Âm thầm gọi API server để lấy dữ liệu mới
/// 3. So sánh: Khi có dữ liệu server, so sánh với cache
/// 4. Cập nhật: Nếu khác, cập nhật cache và trả về dữ liệu mới
class CustomerRepositoryImpl extends BaseRepository
    implements CustomerRepository {
  final CustomerCacheService _cacheService;
  final LoggerService _logger = LoggerService();

  CustomerRepositoryImpl({
    ApiClient? apiClient,
    CustomerCacheService? cacheService,
  }) : _cacheService = cacheService ?? CustomerCacheService(),
       super(apiClient: apiClient);

  @override
  Future<void> clearCache() async {
    await clearCustomerCache();
  }

  @override
  Future<void> refresh() async {
    await clearCustomerCache();
  }

  @override
  Future<GetCustomersResponse> getCustomers(
    GetCustomersRequest request, {
    OnCustomersDataReceived? onDataReceived,
  }) async {
    final params = {'prefix': 'list', ...request.toJson()};

    _logger.info(
      '📋 [Repository] Getting customers - Page: ${request.pageNumber}',
      'CUSTOMER_REPO',
    );

    // 1️⃣ STALE: Kiểm tra cache trước
    if (_cacheService.hasValid(params)) {
      final cachedData = await _cacheService.get<Map<String, dynamic>>(
        params,
        (json) => json as Map<String, dynamic>,
      );

      if (cachedData != null) {
        _logger.info('💾 [Repository] Returning CACHED data', 'CUSTOMER_REPO');
        final cachedResponse = GetCustomersResponse.fromJson(cachedData);

        // Emit cached data ngay lập tức
        onDataReceived?.call(cachedResponse, isFromCache: true);

        // 2️⃣ REVALIDATE: Âm thầm fetch dữ liệu mới
        _revalidateCustomers(request, cachedData, params, onDataReceived);

        return cachedResponse;
      }
    }

    // 3️⃣ FETCH: Không có cache → Fetch từ server
    _logger.info(
      '📡 [Repository] No cache - Fetching from server',
      'CUSTOMER_REPO',
    );
    return _fetchCustomersFromServer(request, params);
  }

  @override
  Future<FilterCustomersResponse> filterCustomers(
    FilterCustomersRequest request, {
    OnFilterCustomersDataReceived? onDataReceived,
  }) async {
    final params = {'prefix': 'filter', ...request.toJson()};

    _logger.info(
      '🔍 [Repository] Filtering customers - Search: ${request.searchField}, Status: ${request.status}',
      'CUSTOMER_REPO',
    );

    // 1️⃣ STALE: Kiểm tra cache trước
    if (_cacheService.hasValid(params)) {
      final cachedData = await _cacheService.get<Map<String, dynamic>>(
        params,
        (json) => json as Map<String, dynamic>,
      );

      if (cachedData != null) {
        _logger.info(
          '💾 [Repository] Returning CACHED filter data',
          'CUSTOMER_REPO',
        );
        final cachedResponse = FilterCustomersResponse.fromJson(cachedData);

        // Emit cached data ngay lập tức
        onDataReceived?.call(cachedResponse, isFromCache: true);

        // 2️⃣ REVALIDATE: Âm thầm fetch dữ liệu mới
        _revalidateFilterCustomers(request, cachedData, params, onDataReceived);

        return cachedResponse;
      }
    }

    // 3️⃣ FETCH: Không có cache → Fetch từ server
    _logger.info(
      '📡 [Repository] No cache - Fetching filtered data from server',
      'CUSTOMER_REPO',
    );
    return _fetchFilterCustomersFromServer(request, params);
  }

  /// 🔄 REVALIDATE: Âm thầm fetch data mới và so sánh với cache
  Future<void> _revalidateCustomers(
    GetCustomersRequest request,
    Map<String, dynamic> cachedData,
    Map<String, dynamic> params,
    OnCustomersDataReceived? onDataReceived,
  ) async {
    try {
      final freshResponse = await _fetchCustomersFromServer(
        request,
        params,
        skipCache: true,
      );

      // So sánh data mới với cache
      if (_hasDataChanged(cachedData, freshResponse.toJson())) {
        _logger.info(
          '🔄 [Repository] Data changed - Updating cache and emitting fresh data',
          'CUSTOMER_REPO',
        );

        // ✅ CẬP NHẬT CACHE với dữ liệu mới
        await _cacheService.set(params, freshResponse.toJson());
        _logger.info(
          '💾 [Repository] Cache updated with fresh data',
          'CUSTOMER_REPO',
        );

        onDataReceived?.call(freshResponse, isFromCache: false);
      } else {
        _logger.info(
          '✅ [Repository] Data unchanged - Cache is fresh',
          'CUSTOMER_REPO',
        );
      }
    } catch (e) {
      _logger.error('❌ [Repository] Revalidation failed: $e', 'CUSTOMER_REPO');
    }
  }

  /// 🔄 REVALIDATE: Âm thầm fetch filter data mới và so sánh với cache
  Future<void> _revalidateFilterCustomers(
    FilterCustomersRequest request,
    Map<String, dynamic> cachedData,
    Map<String, dynamic> params,
    OnFilterCustomersDataReceived? onDataReceived,
  ) async {
    try {
      final freshResponse = await _fetchFilterCustomersFromServer(
        request,
        params,
        skipCache: true,
      );

      // So sánh data mới với cache
      if (_hasDataChanged(cachedData, freshResponse.toJson())) {
        _logger.info(
          '🔄 [Repository] Filter data changed - Updating cache and emitting fresh data',
          'CUSTOMER_REPO',
        );

        // ✅ CẬP NHẬT CACHE với dữ liệu mới
        await _cacheService.set(params, freshResponse.toJson());
        _logger.info(
          '💾 [Repository] Filter cache updated with fresh data',
          'CUSTOMER_REPO',
        );

        onDataReceived?.call(freshResponse, isFromCache: false);
      } else {
        _logger.info(
          '✅ [Repository] Filter data unchanged - Cache is fresh',
          'CUSTOMER_REPO',
        );
      }
    } catch (e) {
      _logger.error(
        '❌ [Repository] Filter revalidation failed: $e',
        'CUSTOMER_REPO',
      );
    }
  }

  /// 📡 Fetch customers từ server
  Future<GetCustomersResponse> _fetchCustomersFromServer(
    GetCustomersRequest request,
    Map<String, dynamic> params, {
    bool skipCache = false,
  }) async {
    try {
      final response = await apiClient.get(
        ApiEndpoints.getCustomers,
        queryParameters: request.toJson(),
      );

      final data = response.data['data'] as Map<String, dynamic>;
      final customersResponse = GetCustomersResponse.fromJson(data);

      // Lưu vào cache (nếu không skip)
      if (!skipCache) {
        await _cacheService.set(params, data);
        _logger.info('💾 [Repository] Cached customers data', 'CUSTOMER_REPO');
      }

      return customersResponse;
    } catch (e) {
      _logger.error(
        '❌ [Repository] Fetch customers error: $e',
        'CUSTOMER_REPO',
      );
      rethrow;
    }
  }

  /// 📡 Fetch filter customers từ server
  Future<FilterCustomersResponse> _fetchFilterCustomersFromServer(
    FilterCustomersRequest request,
    Map<String, dynamic> params, {
    bool skipCache = false,
  }) async {
    try {
      final response = await apiClient.get(
        ApiEndpoints.filterCustomers,
        queryParameters: request.toJson(),
      );

      final data = response.data['data'] as Map<String, dynamic>;
      final filterResponse = FilterCustomersResponse.fromJson(data);

      // Lưu vào cache (nếu không skip)
      if (!skipCache) {
        await _cacheService.set(params, data);
        _logger.info(
          '💾 [Repository] Cached filter customers data',
          'CUSTOMER_REPO',
        );
      }

      return filterResponse;
    } catch (e) {
      _logger.error(
        '❌ [Repository] Fetch filter customers error: $e',
        'CUSTOMER_REPO',
      );
      rethrow;
    }
  }

  /// 🔍 So sánh 2 map để kiểm tra xem dữ liệu có thay đổi không
  bool _hasDataChanged(
    Map<String, dynamic> cached,
    Map<String, dynamic> fresh,
  ) {
    try {
      // So sánh totalElements
      if (cached['totalElements'] != fresh['totalElements']) {
        return true;
      }

      // So sánh số lượng customers
      final cachedCustomers = cached['customers'] as List<dynamic>?;
      final freshCustomers = fresh['customers'] as List<dynamic>?;

      if ((cachedCustomers?.length ?? 0) != (freshCustomers?.length ?? 0)) {
        return true;
      }

      // So sánh từng customer (check ID, updatedAt, và defaultAddress)
      if (cachedCustomers != null && freshCustomers != null) {
        for (int i = 0; i < cachedCustomers.length; i++) {
          final cachedCustomer = cachedCustomers[i] as Map<String, dynamic>;
          final freshCustomer = freshCustomers[i] as Map<String, dynamic>;

          // Check ID
          if (cachedCustomer['id'] != freshCustomer['id']) {
            return true;
          }

          // Check updatedAt
          if (cachedCustomer['updatedAt'] != freshCustomer['updatedAt']) {
            return true;
          }

          // ✅ CHECK ĐỊA CHỈ MẶC ĐỊNH (defaultAddress)
          final cachedAddress =
              cachedCustomer['defaultAddress'] as Map<String, dynamic>?;
          final freshAddress =
              freshCustomer['defaultAddress'] as Map<String, dynamic>?;

          // Nếu một bên có địa chỉ, một bên không có → có thay đổi
          if ((cachedAddress == null) != (freshAddress == null)) {
            _logger.info(
              '🔄 [Repository] Address changed - One side has address, other side doesn\'t',
              'CUSTOMER_REPO',
            );
            return true;
          }

          // Nếu cả hai đều có địa chỉ → so sánh chi tiết
          if (cachedAddress != null && freshAddress != null) {
            if (_hasAddressChanged(cachedAddress, freshAddress)) {
              _logger.info(
                '🔄 [Repository] Address details changed for customer ID: ${cachedCustomer['id']}',
                'CUSTOMER_REPO',
              );
              return true;
            }
          }
        }
      }

      return false;
    } catch (e) {
      _logger.error('❌ [Repository] Error comparing data: $e', 'CUSTOMER_REPO');
      return true; // Nếu có lỗi, coi như data đã thay đổi
    }
  }

  /// 🏠 So sánh chi tiết địa chỉ
  bool _hasAddressChanged(
    Map<String, dynamic> cachedAddress,
    Map<String, dynamic> freshAddress,
  ) {
    try {
      // So sánh các trường quan trọng của địa chỉ
      final fieldsToCompare = [
        'id',
        'recipientName',
        'recipientPhone',
        'streetAddress',
        'ward',
        'district',
        'city',
        'districtNew',
        'cityNew',
        'isDefault',
      ];

      for (final field in fieldsToCompare) {
        if (cachedAddress[field] != freshAddress[field]) {
          _logger.info(
            '🔄 [Repository] Address field changed: $field',
            'CUSTOMER_REPO',
          );
          return true;
        }
      }

      return false;
    } catch (e) {
      _logger.error(
        '❌ [Repository] Error comparing address: $e',
        'CUSTOMER_REPO',
      );
      return true; // Nếu có lỗi, coi như có thay đổi
    }
  }

  @override
  Future<void> clearCustomerCache() async {
    await _cacheService.clearAll();
    _logger.info(
      '🗑️ [Repository] Cleared all customer cache',
      'CUSTOMER_REPO',
    );
  }

  @override
  Future<UpdateUserStatusResponse> updateUserStatus(
    String email,
    UpdateUserStatusRequest request,
  ) async {
    try {
      _logger.info(
        '🔧 [Repository] Updating user status - Email: $email, Status: ${request.status}',
        'CUSTOMER_REPO',
      );

      final response = await apiClient.put<Map<String, dynamic>>(
        ApiEndpoints.updateUserStatus(email),
        data: request.toJson(),
      );

      _logger.info(
        '✅ [Repository] Successfully updated user status for: $email',
        'CUSTOMER_REPO',
      );

      // Parse response data
      final responseData = response.data!['data'] as Map<String, dynamic>;
      return UpdateUserStatusResponse.fromJson(responseData);
    } catch (e) {
      _logger.error(
        '❌ [Repository] Error updating user status: $e',
        null,
        null,
        'CUSTOMER_REPO',
      );
      rethrow;
    }
  }
}
