import '../cache_policy.dart';
import '../models/cache_key.dart';
import 'base_cache_service.dart';

/// 📂 Supplier Cache Service - SWR Pattern
class SupplierCacheService extends BaseCacheService {
  SupplierCacheService() : super(policy: CachePolicy.suppliers);

  @override
  String generateKey(Map<String, dynamic> params) {
    final isActive = params['isActive'] as bool? ?? true;
    return CacheKey.suppliers(isActive: isActive);
  }

  /// ✅ Generate cache key cho paginated data
  /// Format: suppliers_paginated_{filter}_{page}_{size}
  String getPaginatedCacheKey({
    required String filter, // 'all', 'active', 'inactive'
    required int page,
    required int size,
  }) {
    return 'suppliers_paginated_${filter}_${page}_$size';
  }

  /// ✅ Get paginated suppliers từ cache
  Future<T?> getPaginatedSuppliers<T>(
    String filter,
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
    return cacheManager.get<T>(key, fromJson);
  }

  /// ✅ Set paginated suppliers vào cache
  Future<void> setPaginatedSuppliers<T>(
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

  /// Get active suppliers
  String get activeSuppliersKey => CacheKey.suppliers(isActive: true);

  Future<T?> getActiveSuppliers<T>(T Function(dynamic) fromJson) async {
    return cacheManager.get<T>(activeSuppliersKey, fromJson);
  }

  Future<void> setActiveSuppliers<T>(T suppliers) async {
    await cacheManager.set(activeSuppliersKey, suppliers, policy);
  }

  /// Single supplier cache
  Future<T?> getSupplier<T>(
    String supplierId,
    T Function(dynamic) fromJson,
  ) async {
    final key = CacheKey.supplierById(supplierId);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setSupplier<T>(String supplierId, T supplier) async {
    final key = CacheKey.supplierById(supplierId);
    await cacheManager.set(key, supplier, policy);
  }

  Future<void> deleteSupplier(String supplierId) async {
    final key = CacheKey.supplierById(supplierId);
    await cacheManager.delete(key);
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('suppliers_');
    await clearByPattern('supplier_');
  }
}
