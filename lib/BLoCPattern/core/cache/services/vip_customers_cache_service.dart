// 👑 VIP Customers Cache Service - SWR Pattern
// Cache key format: vip_customers_{preset}_{startDate}_{endDate}_{page}_{size}

import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/base_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/vip_customer_models.dart';

class VipCustomersCacheService extends BaseCacheService {
  VipCustomersCacheService()
    : super(
        policy: CachePolicy.products,
      ); // Use products policy (365 days with SWR)

  @override
  String generateKey(Map<String, dynamic> params) {
    final preset = params['preset'] as String? ?? 'THIRTY_DAYS';
    final startDate = params['startDate'] as String? ?? '';
    final endDate = params['endDate'] as String? ?? '';
    final page = params['page'] as int? ?? 0;
    final size = params['size'] as int? ?? 10;

    return _generateCacheKey(
      preset: preset,
      startDate: startDate,
      endDate: endDate,
      page: page,
      size: size,
    );
  }

  /// Generate cache key cho VIP customers
  /// Format: vip_customers_{preset}_{startDate}_{endDate}_{page}_{size}
  String _generateCacheKey({
    required String preset,
    required String startDate,
    required String endDate,
    required int page,
    required int size,
  }) {
    if (preset == 'CUSTOM') {
      return 'vip_customers_custom_${startDate}_${endDate}_${page}_$size';
    }
    return 'vip_customers_${preset}_${page}_$size';
  }

  /// Get VIP customers từ cache
  Future<VipCustomerPageResponse?> getVipCustomers({
    required DateRangePreset preset,
    String? startDate,
    String? endDate,
    required int page,
    required int size,
  }) async {
    final key = _generateCacheKey(
      preset: preset.value,
      startDate: startDate ?? '',
      endDate: endDate ?? '',
      page: page,
      size: size,
    );

    return cacheManager.get<VipCustomerPageResponse>(
      key,
      (json) => VipCustomerPageResponse.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Set VIP customers vào cache
  Future<void> setVipCustomers({
    required DateRangePreset preset,
    String? startDate,
    String? endDate,
    required int page,
    required int size,
    required VipCustomerPageResponse data,
  }) async {
    final key = _generateCacheKey(
      preset: preset.value,
      startDate: startDate ?? '',
      endDate: endDate ?? '',
      page: page,
      size: size,
    );

    // ✅ Lưu JSON (Map), không phải object
    await cacheManager.set(key, data.toJson(), policy);
  }

  /// Delete cache cho 1 page cụ thể
  Future<void> deletePage({
    required DateRangePreset preset,
    String? startDate,
    String? endDate,
    required int page,
    required int size,
  }) async {
    final key = _generateCacheKey(
      preset: preset.value,
      startDate: startDate ?? '',
      endDate: endDate ?? '',
      page: page,
      size: size,
    );

    await cacheManager.delete(key);
  }

  /// Clear tất cả cache của VIP customers
  @override
  Future<void> clearAll() async {
    await clearByPattern('vip_customers_');
  }

  /// Clear cache theo preset
  Future<void> clearByPreset(DateRangePreset preset) async {
    await clearByPattern('vip_customers_${preset.value}_');
  }

  /// Clear cache cho custom date range
  Future<void> clearCustomDateRange({
    required String startDate,
    required String endDate,
  }) async {
    await clearByPattern('vip_customers_custom_${startDate}_${endDate}_');
  }
}
