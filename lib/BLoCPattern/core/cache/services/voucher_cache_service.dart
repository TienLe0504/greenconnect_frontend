// import '../cache_policy.dart';
// import '../models/cache_key.dart';
// import 'base_cache_service.dart';

// ///  Voucher Cache Service - SWR Pattern
// class VoucherCacheService extends BaseCacheService {
//   VoucherCacheService() : super(policy: CachePolicy.suppliers);

//   @override
//   String generateKey(Map<String, dynamic> params) {
//     final isActive = params['isActive'] as bool? ?? true;
//     return 'vouchers_\';
//   }

//   ///  Generate cache key cho paginated data
//   /// Format: vouchers_paginated_{filter}_{page}_{size}
//   String getPaginatedCacheKey({
//     required String filter, // 'all', 'active', 'inactive'
//     required int page,
//     required int size,
//   }) {
//     return 'vouchers_paginated_\_\_\';
//   }

//   ///  Get paginated vouchers từ cache
//   Future<T?> getPaginatedVouchers<T>(
//     String filter,
//     int page,
//     int size,
//     T Function(dynamic) fromJson,
//   ) async {
//     final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
//     return await get<T>(key, fromJson);
//   }

//   ///  Set paginated vouchers vào cache
//   Future<void> setPaginatedVouchers<T>(
//     String filter,
//     int page,
//     int size,
//     T data,
//   ) async {
//     final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
//     await set<T>(key, data);
//   }

//   ///  Delete paginated cache của 1 page cụ thể
//   Future<void> deletePaginatedCache({
//     required String filter,
//     required int page,
//     required int size,
//   }) async {
//     final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
//     await cacheManager.delete(key);
//   }

//   /// Single voucher cache
//   Future<T?> getVoucher<T>(
//     String voucherId,
//     T Function(dynamic) fromJson,
//   ) async {
//     return await get<T>('voucher_\', fromJson);
//   }

//   Future<void> setVoucher<T>(String voucherId, T voucher) async {
//     await set<T>('voucher_\', voucher);
//   }

//   Future<void> deleteVoucher(String voucherId) async {
//     await cacheManager.delete('voucher_\');
//   }

//   @override
//   Future<void> clearAll() async {
//     await cacheManager.deleteAllStartingWith('vouchers_');
//     await cacheManager.deleteAllStartingWith('voucher_');
//   }
// }
