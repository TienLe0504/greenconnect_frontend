import '../cache_policy.dart';

import '../models/cache_key.dart';
import 'base_cache_service.dart';

/// 📂 Voucher Cache Service - SWR Pattern
class VoucherCacheService extends BaseCacheService {
  VoucherCacheService() : super(policy: CachePolicy.vouchers);

  @override
  String generateKey(Map<String, dynamic> params) {
    final isActive = params['isActive'] as bool? ?? true;
    return CacheKey.vouchers(isActive: isActive);
  }

  /// ✅ Generate cache key cho paginated data
  /// Format: vouchers_paginated_{filter}_{page}_{size}
  String getPaginatedCacheKey({
    required String filter, // 'all', 'active', 'inactive'
    required int page,
    required int size,
  }) {
    return 'vouchers_paginated_${filter}_${page}_$size';
  }

  /// ✅ Get paginated vouchers từ cache
  Future<T?> getPaginatedVouchers<T>(
    String filter,
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
    return cacheManager.get<T>(key, fromJson);
  }

  /// ✅ Set paginated vouchers vào cache
  Future<void> setPaginatedVouchers<T>(
    String filter,
    int page,
    int size,
    T data,
  ) async {
    final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
    await cacheManager.set(key, data, policy);
  }

  /// ✅ Delete paginated cache của 1 page cụ thể
  Future<void> deletePaginatedCache({
    required String filter,
    required int page,
    required int size,
  }) async {
    final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
    await cacheManager.delete(key);
  }

  /// Get active vouchers
  String get activeVouchersKey => CacheKey.vouchers(isActive: true);

  Future<T?> getActiveVouchers<T>(T Function(dynamic) fromJson) async {
    return cacheManager.get<T>(activeVouchersKey, fromJson);
  }

  Future<void> setActiveVouchers<T>(T vouchers) async {
    await cacheManager.set(activeVouchersKey, vouchers, policy);
  }

  /// Single voucher cache
  Future<T?> getVoucher<T>(
    String voucherId,
    T Function(dynamic) fromJson,
  ) async {
    final key = CacheKey.voucherById(voucherId);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setVoucher<T>(String voucherId, T voucher) async {
    final key = CacheKey.voucherById(voucherId);
    await cacheManager.set(key, voucher, policy);
  }

  Future<void> deleteVoucher(String voucherId) async {
    final key = CacheKey.voucherById(voucherId);
    await cacheManager.delete(key);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('vouchers_');
    await clearByPattern('voucher_');
  }
}
