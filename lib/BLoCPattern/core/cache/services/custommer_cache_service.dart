import 'package:green_connect/BLoCPattern/core/cache/services/base_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';

/// 💾 Customer Cache Service - Quản lý cache cho customer data
class CustomerCacheService extends BaseCacheService<Map<String, dynamic>> {
  CustomerCacheService() : super(policy: CachePolicy.userProfile);

  @override
  String generateKey(Map<String, dynamic> params) {
    final prefix = params['prefix'] as String? ?? 'list';
    final pageNumber = params['pageNumber'] ?? 0;
    final pageSize = params['pageSize'] ?? 10;
    final searchField = params['searchField'] ?? '';
    final status = params['status'] ?? '';
    final sortBy = params['sortBy'] ?? 'createdAt';
    final sortDirection = params['sortDirection'] ?? 'DESC';

    return 'customer_${prefix}_p${pageNumber}_s${pageSize}_'
        'q${searchField}_st${status}_'
        'sort${sortBy}_${sortDirection}';
  }

  @override
  Future<void> clearAll() async {
    await clearByPattern('customer_*');
  }
}
