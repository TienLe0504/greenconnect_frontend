import '../cache_policy.dart';
import '../models/cache_key.dart';
import 'base_cache_service.dart';

/// 🎁 Campaign Cache Service - SWR Pattern
class CampaignCacheService extends BaseCacheService {
  CampaignCacheService() : super(policy: CachePolicy.promotions);

  @override
  String generateKey(Map<String, dynamic> params) {
    final isActive = params['isActive'] as bool?;
    return CacheKey.promotions(isActive: isActive);
  }

  /// ✅ Generate cache key cho paginated data
  /// Format: campaigns_paginated_{filter}_{page}_{size}
  /// filter: 'all', 'active', 'hidden', 'ongoing', 'expired'
  String getPaginatedCacheKey({
    required String filter, // 'all', 'active', 'hidden', 'ongoing', 'expired'
    required int page,
    required int size,
  }) {
    return 'campaigns_paginated_${filter}_${page}_$size';
  }

  /// ✅ Get paginated campaigns từ cache
  Future<T?> getPaginatedCampaigns<T>(
    String filter,
    int page,
    int size,
    T Function(dynamic) fromJson,
  ) async {
    final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
    return cacheManager.get<T>(key, fromJson);
  }

  /// ✅ Set paginated campaigns vào cache
  Future<void> setPaginatedCampaigns<T>(
    String filter,
    int page,
    int size,
    T data,
  ) async {
    final key = getPaginatedCacheKey(filter: filter, page: page, size: size);
    await cacheManager.set<T>(key, data, policy);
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

  /// Get active campaigns
  String get activeCampaignsKey => CacheKey.promotions(isActive: true);

  Future<T?> getActiveCampaigns<T>(T Function(dynamic) fromJson) async {
    return cacheManager.get<T>(activeCampaignsKey, fromJson);
  }

  Future<void> setActiveCampaigns<T>(T campaigns) async {
    await cacheManager.set<T>(activeCampaignsKey, campaigns, policy);
  }

  /// Single campaign cache
  Future<T?> getCampaign<T>(
    String campaignId,
    T Function(dynamic) fromJson,
  ) async {
    final key = CacheKey.promotionById(campaignId);
    return cacheManager.get<T>(key, fromJson);
  }

  Future<void> setCampaign<T>(String campaignId, T campaign) async {
    final key = CacheKey.promotionById(campaignId);
    await cacheManager.set<T>(key, campaign, policy);
  }

  Future<void> deleteCampaign(String campaignId) async {
    final key = CacheKey.promotionById(campaignId);
    await cacheManager.delete(key);
  }

  @override
  Future<void> clearAll() async {
    await cacheManager.deleteByPattern('campaigns_');
    await cacheManager.deleteByPattern('${CacheKey.pattern('promotions')}');
  }
}
