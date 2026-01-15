// 👑 VIP Customers Repository - API calls with SWR Pattern

import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_response.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/vip_customer_models.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/vip_customers_cache_service.dart';
import 'dart:convert';

/// Callback để nhận data từ cache HOẶC API (giống Products pattern)
typedef OnVipCustomersDataReceived = void Function(
  VipCustomerPageResponse data, {
  required bool isFromCache,
});

abstract class VipCustomersRepository {
  /// Lấy danh sách VIP customers với phân trang (basic method)
  Future<ApiResponse<VipCustomerPageResponse>> getVipCustomers({
    required DateRangePreset preset,
    String? startDate,
    String? endDate,
    required int page,
    required int size,
  });

  /// 🔄 SWR Pattern: Load VIP customers with cache-first strategy
  ///
  /// Flow (giống Products):
  /// 1. Check cache → callback(cachedData, isFromCache: true) ngay
  /// 2. Gọi API background
  /// 3. So sánh → update cache → callback(apiData, isFromCache: false)
  Future<VipCustomerPageResponse> getVipCustomersWithCacheFirst({
    required DateRangePreset preset,
    String? startDate,
    String? endDate,
    required int page,
    required int size,
    required OnVipCustomersDataReceived onDataReceived,
  });
}

class VipCustomersRepositoryImpl implements VipCustomersRepository {
  final ApiClient _apiClient = ApiClient();
  final VipCustomersCacheService _cacheService = VipCustomersCacheService();

  @override
  Future<VipCustomerPageResponse> getVipCustomersWithCacheFirst({
    required DateRangePreset preset,
    String? startDate,
    String? endDate,
    required int page,
    required int size,
    required OnVipCustomersDataReceived onDataReceived,
  }) async {
    print('[VipCustomersRepo] getVipCustomersWithCacheFirst: preset=$preset, page=$page');

    // ===== STEP 1: Check cache =====
    final cachedData = await _cacheService.getVipCustomers(
      preset: preset,
      startDate: startDate,
      endDate: endDate,
      page: page,
      size: size,
    );

    if (cachedData != null) {
      print('[VipCustomersRepo] ✅ Cache hit! Emitting cached data...');
      // Emit cached data ngay lập tức
      onDataReceived(cachedData, isFromCache: true);
    }

    // ===== STEP 2: Fetch from API =====
    print('[VipCustomersRepo] 🌐 Fetching from API...');
    final response = await getVipCustomers(
      preset: preset,
      startDate: startDate,
      endDate: endDate,
      page: page,
      size: size,
    );

    if (response.success && response.data != null) {
      final freshData = response.data!;

      // ===== STEP 3: Compare & emit if different =====
      if (cachedData == null ||
          jsonEncode(cachedData.toJson()) != jsonEncode(freshData.toJson())) {
        print('[VipCustomersRepo] ✅ Fresh data different, updating cache...');

        // Update cache
        await _cacheService.setVipCustomers(
          preset: preset,
          startDate: startDate,
          endDate: endDate,
          page: page,
          size: size,
          data: freshData,
        );

        // Emit fresh data
        onDataReceived(freshData, isFromCache: false);
      } else {
        print('[VipCustomersRepo] ℹ️ Data unchanged, no update needed');
      }

      return freshData;
    }

    // If API fails and we have cache, return cached data
    if (cachedData != null) {
      print('[VipCustomersRepo] ⚠️ API failed, returning cached data');
      return cachedData;
    }

    throw Exception(response.message ?? 'Failed to load VIP customers');
  }

  @override
  Future<ApiResponse<VipCustomerPageResponse>> getVipCustomers({
    required DateRangePreset preset,
    String? startDate,
    String? endDate,
    required int page,
    required int size,
  }) async {
    try {
      // Build query parameters
      final Map<String, dynamic> queryParams = {
        'preset': preset.value,
        'page': page,
        'size': size,
      };

      // Add custom date range if preset is CUSTOM
      if (preset == DateRangePreset.custom) {
        if (startDate == null || endDate == null) {
          return ApiResponse.error(
            message: 'startDate and endDate are required when preset is CUSTOM',
          );
        }
        queryParams['startDate'] = startDate;
        queryParams['endDate'] = endDate;
      }

      // Call API
      final response = await _apiClient.get<VipCustomerPageResponse>(
        '/api/reports/analytical/vip-customers',
        queryParameters: queryParams,
        fromJson: (data) =>
            VipCustomerPageResponse.fromJson(data as Map<String, dynamic>),
      );

      return response;
    } catch (e) {
      return ApiResponse.error(
        message: 'Failed to load VIP customers: ${e.toString()}',
      );
    }
  }
}
