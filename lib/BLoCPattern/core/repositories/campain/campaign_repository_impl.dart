import 'dart:async';
import 'dart:convert';

import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/models/cache_key.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/campaign_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/model/campain_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_update.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/page_campain_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/page_product_in_campaign_response.dart';

/// Campaigns Repository Implementation - SWR Pattern
class CampaignsRepositoryImpl implements CampaignsRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;
  final AuthCacheService _authCache;

  CampaignsRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
    AuthCacheService? authCache,
  }) : _apiClient = apiClient ?? ApiClient(),
       _cacheManager = cacheManager ?? CacheManager(),
       _authCache = authCache ?? AuthCacheService();

  Future<Map<String, dynamic>> _getHeadersWithToken() async {
    final token = await _authCache.getAccessToken();
    if (token == null || token.isEmpty) {
      throw Exception(' Access token not found. Please login again.');
    }

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  /// Helper: Parse campaigns response từ API
  List<PromotionCampaign> _parseCampaignsResponse(
    Map<String, dynamic> responseData,
  ) {
    if (responseData['code'] == 1000 && responseData['data'] != null) {
      final List<dynamic> dataList = responseData['data'] as List<dynamic>;
      return dataList
          .map(
            (item) => PromotionCampaign.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }
    throw Exception(
      'Invalid response: ${responseData['message'] ?? "Unknown error"}',
    );
  }

  /// Helper: Parse single campaign response
  PromotionCampaign _parseCampaignResponse(Map<String, dynamic> responseData) {
    if (responseData['code'] == 1000 && responseData['data'] != null) {
      return PromotionCampaign.fromJson(
        responseData['data'] as Map<String, dynamic>,
      );
    }
    throw Exception(
      'Invalid response: ${responseData['message'] ?? "Unknown error"}',
    );
  }

  /// Helper: Parse paginated response
  PagePromotionCampaignResponse _parsePageCampaignResponse(
    Map<String, dynamic> responseData,
  ) {
    if (responseData['code'] == 1000 && responseData['data'] != null) {
      return PagePromotionCampaignResponse.fromJson(
        responseData['data'] as Map<String, dynamic>,
      );
    }
    throw Exception(
      'Invalid response: ${responseData['message'] ?? "Unknown error"}',
    );
  }

  @override
  Future<List<PromotionCampaign>> getAllCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.campaignsAll();

    try {
      // 1️ SWR Strategy: Return cache FIRST (stale data)
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print(' Cache HIT: $cacheKey');
        final campaigns = cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();

        // Emit cached data immediately
        onDataReceived?.call(campaigns, isFromCache: true);

        // Continue to fetch fresh data in background
      } else {
        print(' Cache MISS: $cacheKey');
      }

      // 2️⃣ Fetch fresh data from API (revalidation)
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsAdminAllLatest,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final freshCampaigns = _parseCampaignsResponse(response.data!);

        // Save to cache for next time
        await _cacheManager.set(
          cacheKey,
          freshCampaigns.map((c) => c.toJson()).toList(),
          CachePolicy.promotions,
        );

        // Emit fresh data
        onDataReceived?.call(freshCampaigns, isFromCache: false);

        return freshCampaigns;
      }

      // If API failed but we have cache, return cache
      if (cachedData != null) {
        return cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }

      throw Exception(response.message ?? 'Failed to load campaigns');
    } catch (e) {
      print(' Error loading all campaigns: $e');

      // Fallback to cache if available
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );
      if (cachedData != null) {
        return cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }

      rethrow;
    }
  }

  @override
  Future<List<PromotionCampaign>> getActiveCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.campaignsAdmin(isActive: true);

    try {
      // 1️ Cache first
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print('Cache HIT: $cacheKey');
        final campaigns = cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();
        onDataReceived?.call(campaigns, isFromCache: true);
      }

      // 2️⃣ Fetch fresh data
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsActiveLatest,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final freshCampaigns = _parseCampaignsResponse(response.data!);

        await _cacheManager.set(
          cacheKey,
          freshCampaigns.map((c) => c.toJson()).toList(),
          CachePolicy.promotions,
        );

        onDataReceived?.call(freshCampaigns, isFromCache: false);
        return freshCampaigns;
      }

      if (cachedData != null) {
        return cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }

      throw Exception(response.message ?? 'Failed to load active campaigns');
    } catch (e) {
      print(' Error loading active campaigns: $e');
      rethrow;
    }
  }

  @override
  Future<List<PromotionCampaign>> getInactiveCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.campaignsAdmin(isActive: false);

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print(' Cache HIT: $cacheKey');
        final campaigns = cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();
        onDataReceived?.call(campaigns, isFromCache: true);
      }

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsAdminInactiveLatest,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final freshCampaigns = _parseCampaignsResponse(response.data!);

        await _cacheManager.set(
          cacheKey,
          freshCampaigns.map((c) => c.toJson()).toList(),
          CachePolicy.promotions,
        );

        onDataReceived?.call(freshCampaigns, isFromCache: false);
        return freshCampaigns;
      }

      if (cachedData != null) {
        return cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }

      throw Exception(response.message ?? 'Failed to load inactive campaigns');
    } catch (e) {
      print('❌ Error loading inactive campaigns: $e');
      rethrow;
    }
  }

  @override
  Future<List<PromotionCampaign>> getValidCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.campaignsAdmin(isValid: true);

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print(' Cache HIT: $cacheKey');
        final campaigns = cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();
        onDataReceived?.call(campaigns, isFromCache: true);
      }

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsAdminValidLatest,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final freshCampaigns = _parseCampaignsResponse(response.data!);

        await _cacheManager.set(
          cacheKey,
          freshCampaigns.map((c) => c.toJson()).toList(),
          CachePolicy.promotions,
        );

        onDataReceived?.call(freshCampaigns, isFromCache: false);
        return freshCampaigns;
      }

      if (cachedData != null) {
        return cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }

      throw Exception(response.message ?? 'Failed to load valid campaigns');
    } catch (e) {
      print(' Error loading valid campaigns: $e');
      rethrow;
    }
  }

  @override
  Future<List<PromotionCampaign>> getExpiredCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.campaignsAdmin(isExpired: true);

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print(' Cache HIT: $cacheKey');
        final campaigns = cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();
        onDataReceived?.call(campaigns, isFromCache: true);
      }

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsAdminExpiredLatest,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final freshCampaigns = _parseCampaignsResponse(response.data!);

        await _cacheManager.set(
          cacheKey,
          freshCampaigns.map((c) => c.toJson()).toList(),
          CachePolicy.promotions,
        );

        onDataReceived?.call(freshCampaigns, isFromCache: false);
        return freshCampaigns;
      }

      if (cachedData != null) {
        return cachedData
            .map(
              (item) =>
                  PromotionCampaign.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }

      throw Exception(response.message ?? 'Failed to load expired campaigns');
    } catch (e) {
      print(' Error loading expired campaigns: $e');
      rethrow;
    }
  }

  @override
  Future<PagePromotionCampaignResponse> getAllCampaignsPaginated({
    int page = 0,
    int size = 20,
    OnPaginatedCampaignsDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.campaignsAdminPaginated(page: page, size: size);

    try {
      // Cache first
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print(' Cache HIT: $cacheKey');
        final pageData = PagePromotionCampaignResponse.fromJson(cachedData);
        onDataReceived?.call(pageData, isFromCache: true);
      }

      // Fetch fresh data
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsAdminAllLatestPage,
        queryParameters: {'page': page, 'size': size},
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final freshPageData = _parsePageCampaignResponse(response.data!);

        await _cacheManager.set(
          cacheKey,
          freshPageData.toJson(),
          CachePolicy.promotions,
        );

        onDataReceived?.call(freshPageData, isFromCache: false);
        return freshPageData;
      }

      if (cachedData != null) {
        return PagePromotionCampaignResponse.fromJson(cachedData);
      }

      throw Exception(response.message ?? 'Failed to load campaigns page');
    } catch (e) {
      print(' Error loading campaigns page: $e');
      rethrow;
    }
  }

  @override
  Future<PagePromotionCampaignResponse> getActiveCampaignsPaginated({
    int page = 0,
    int size = 20,
    OnPaginatedCampaignsDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.campaignsAdminPaginated(
      page: page,
      size: size,
      isActive: true,
    );

    try {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print(' Cache HIT: $cacheKey');
        final pageData = PagePromotionCampaignResponse.fromJson(cachedData);
        onDataReceived?.call(pageData, isFromCache: true);
      }

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsActiveLatestPage,
        queryParameters: {'page': page, 'size': size},
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final freshPageData = _parsePageCampaignResponse(response.data!);

        await _cacheManager.set(
          cacheKey,
          freshPageData.toJson(),
          CachePolicy.promotions,
        );

        onDataReceived?.call(freshPageData, isFromCache: false);
        return freshPageData;
      }

      if (cachedData != null) {
        return PagePromotionCampaignResponse.fromJson(cachedData);
      }

      throw Exception(
        response.message ?? 'Failed to load active campaigns page',
      );
    } catch (e) {
      print(' Error loading active campaigns page: $e');
      rethrow;
    }
  }

  @override
  Future<PagePromotionCampaignResponse> getInactiveCampaignsPaginated({
    int page = 0,
    int size = 20,
    OnPaginatedCampaignsDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.campaignsAdminPaginated(
      page: page,
      size: size,
      isActive: false,
    );

    try {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print(' Cache HIT: $cacheKey');
        final pageData = PagePromotionCampaignResponse.fromJson(cachedData);
        onDataReceived?.call(pageData, isFromCache: true);
      }

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsAdminInactiveLatestPage,
        queryParameters: {'page': page, 'size': size},
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final freshPageData = _parsePageCampaignResponse(response.data!);

        await _cacheManager.set(
          cacheKey,
          freshPageData.toJson(),
          CachePolicy.promotions,
        );

        onDataReceived?.call(freshPageData, isFromCache: false);
        return freshPageData;
      }

      if (cachedData != null) {
        return PagePromotionCampaignResponse.fromJson(cachedData);
      }

      throw Exception(
        response.message ?? 'Failed to load inactive campaigns page',
      );
    } catch (e) {
      print(' Error loading inactive campaigns page: $e');
      rethrow;
    }
  }

  @override
  Future<PagePromotionCampaignResponse> getValidCampaignsPaginated({
    int page = 0,
    int size = 20,
    OnPaginatedCampaignsDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.campaignsAdminPaginated(
      page: page,
      size: size,
      isValid: true,
    );

    try {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print(' Cache HIT: $cacheKey');
        final pageData = PagePromotionCampaignResponse.fromJson(cachedData);
        onDataReceived?.call(pageData, isFromCache: true);
      }

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsAdminValidLatestPage,
        queryParameters: {'page': page, 'size': size},
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final freshPageData = _parsePageCampaignResponse(response.data!);

        await _cacheManager.set(
          cacheKey,
          freshPageData.toJson(),
          CachePolicy.promotions,
        );

        onDataReceived?.call(freshPageData, isFromCache: false);
        return freshPageData;
      }

      if (cachedData != null) {
        return PagePromotionCampaignResponse.fromJson(cachedData);
      }

      throw Exception(
        response.message ?? 'Failed to load valid campaigns page',
      );
    } catch (e) {
      print(' Error loading valid campaigns page: $e');
      rethrow;
    }
  }

  @override
  Future<PagePromotionCampaignResponse> getExpiredCampaignsPaginated({
    int page = 0,
    int size = 20,
    OnPaginatedCampaignsDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.campaignsAdminPaginated(
      page: page,
      size: size,
      isExpired: true,
    );

    try {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print(' Cache HIT: $cacheKey');
        final pageData = PagePromotionCampaignResponse.fromJson(cachedData);
        onDataReceived?.call(pageData, isFromCache: true);
      }

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsAdminExpiredLatestPage,
        queryParameters: {'page': page, 'size': size},
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final freshPageData = _parsePageCampaignResponse(response.data!);

        await _cacheManager.set(
          cacheKey,
          freshPageData.toJson(),
          CachePolicy.promotions,
        );

        onDataReceived?.call(freshPageData, isFromCache: false);
        return freshPageData;
      }

      if (cachedData != null) {
        return PagePromotionCampaignResponse.fromJson(cachedData);
      }

      throw Exception(
        response.message ?? 'Failed to load expired campaigns page',
      );
    } catch (e) {
      print(' Error loading expired campaigns page: $e');
      rethrow;
    }
  }

  // ============================================
  // 🎨 BANNER CAMPAIGNS - For Home Screen Carousel
  // ============================================

  /// Load active + valid campaigns for banner carousel
  /// Fixed size = 8, always page = 0 (lazy loading handled by widget)
  @override
  Future<List<PromotionCampaign>> getBannerCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  }) async {
    const cacheKey = 'campaigns_banner_active_valid';
    const size = 8; // Fixed size for banner
    const page = 0; // Always first page

    try {
      // 1️⃣ SWR Strategy: Return cache FIRST (stale data)
      final cachedData = await _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print('🎨 Cache HIT: $cacheKey');
        final campaigns = cachedData.map((json) {
          // ✅ Convert LinkedMap → Map<String, dynamic>
          final jsonMap = Map<String, dynamic>.from(json as Map);
          return PromotionCampaign.fromJson(jsonMap);
        }).toList();

        // Return cache immediately
        onDataReceived?.call(campaigns, isFromCache: true);

        // Continue to fetch fresh data in background
      } else {
        print('🎨 Cache MISS: $cacheKey');
      }

      // 2️⃣ Fetch fresh data from API (revalidation)
      // ✅ Banner campaigns endpoint is PUBLIC - no token required
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsCustomerValidLatestPage,
        queryParameters: {'page': page, 'size': size},
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final pageData = _parsePageCampaignResponse(response.data!);

        // ✅ Convert PromotionCampaignResponse → PromotionCampaign
        final freshCampaigns = pageData.content
            .map(
              (response) => PromotionCampaign(
                id: response.id,
                campaignName: response.campaignName,
                description: response.description,
                slug: response.slug,
                startDate: response.startDate,
                endDate: response.endDate,
                isActive: response.isActive,
                coverBannerUrl: response.coverBannerUrl,
                urlViewAll: response.urlViewAll,
                campaignType: response.campaignType != null
                    ? CampaignType.values.firstWhere(
                        (e) => e.value == response.campaignType,
                        orElse: () => CampaignType.FLASH_SALE,
                      )
                    : null,
                displayOrder: response.displayOrder,
                discountPercentage: response.discountPercentage,
                promotionProducts: [], // Banner không cần products
                createdAt: null,
                updatedAt: null,
              ),
            )
            .toList();

        // Cache fresh data
        await _cacheManager.set(
          cacheKey,
          freshCampaigns.map((c) => c.toJson()).toList(),
          CachePolicy.promotions,
        );

        print('🎨 API SUCCESS: ${freshCampaigns.length} banner campaigns');

        // Notify UI with fresh data
        onDataReceived?.call(freshCampaigns, isFromCache: false);
        return freshCampaigns;
      }

      // If API failed but we have cache, return cache
      if (cachedData != null) {
        return cachedData.map((json) {
          // ✅ Convert LinkedMap → Map<String, dynamic>
          final jsonMap = Map<String, dynamic>.from(json as Map);
          return PromotionCampaign.fromJson(jsonMap);
        }).toList();
      }

      throw Exception(response.message ?? 'Failed to load banner campaigns');
    } catch (e) {
      print('🎨❌ Error loading banner campaigns: $e');

      // Fallback to cache if available
      final cachedData = await _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );
      if (cachedData != null) {
        return cachedData.map((json) {
          // ✅ Convert LinkedMap → Map<String, dynamic>
          final jsonMap = Map<String, dynamic>.from(json as Map);
          return PromotionCampaign.fromJson(jsonMap);
        }).toList();
      }

      rethrow;
    }
  }

  // ============================================
  // 📦 BULK PURCHASE CAMPAIGN - For AffordableShoppingBanner
  // ============================================

  /// Load campaign ưu đãi mua nhiều (Bulk Purchase)
  /// Endpoint: GET /promotion-campaigns/customer/bulk-purchase/latest
  @override
  Future<PromotionCampaign?> getBulkPurchaseCampaign({
    OnSingleCampaignDataReceived? onDataReceived,
  }) async {
    const cacheKey = 'campaign_bulk_purchase_latest';

    try {
      // 1️⃣ SWR Strategy: Return cache FIRST (stale data)
      final cachedData = await _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('📦 Cache HIT: $cacheKey');
        final campaign = PromotionCampaign.fromJson(cachedData);
        onDataReceived?.call(campaign, isFromCache: true);
      } else {
        print('📦 Cache MISS: $cacheKey');
      }

      // 2️⃣ Fetch fresh data from API (revalidation)
      // ✅ Bulk purchase endpoint is PUBLIC - no token required
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsCustomerBulkPurchaseLatest,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final responseData = response.data!;

        // Parse response: { code: 1000, data: {...} }
        if (responseData['code'] == 1000 && responseData['data'] != null) {
          final campaignJson = responseData['data'] as Map<String, dynamic>;

          final freshCampaign = PromotionCampaign(
            id: campaignJson['id'] as String,
            campaignName: campaignJson['campaignName'] as String,
            description: campaignJson['description'] as String?,
            slug: campaignJson['slug'] as String,
            startDate: DateTime.parse(campaignJson['startDate'] as String),
            endDate: DateTime.parse(campaignJson['endDate'] as String),
            isActive: campaignJson['isActive'] as bool? ?? true,
            coverBannerUrl: campaignJson['coverBannerUrl'] as String?,
            urlViewAll: campaignJson['urlViewAll'] as String?,
            campaignType: campaignJson['campaignType'] != null
                ? CampaignType.values.firstWhere(
                    (e) => e.value == campaignJson['campaignType'],
                    orElse: () => CampaignType.BULK_PURCHASE,
                  )
                : CampaignType.BULK_PURCHASE,
            displayOrder: campaignJson['displayOrder'] as int? ?? 0,
            discountPercentage: (campaignJson['discountPercentage'] as num?)
                ?.toDouble(),
            promotionProducts: [],
            createdAt: campaignJson['createdAt'] != null
                ? DateTime.parse(campaignJson['createdAt'] as String)
                : null,
            updatedAt: campaignJson['updatedAt'] != null
                ? DateTime.parse(campaignJson['updatedAt'] as String)
                : null,
          );

          // Cache fresh data
          await _cacheManager.set(
            cacheKey,
            freshCampaign.toJson(),
            CachePolicy.promotions,
          );

          print(
            '📦 API SUCCESS: Bulk purchase campaign loaded - ${freshCampaign.campaignName}',
          );

          // Emit fresh data
          onDataReceived?.call(freshCampaign, isFromCache: false);
          return freshCampaign;
        }
      }

      // If API failed but we have cache, return cache
      if (cachedData != null) {
        return PromotionCampaign.fromJson(cachedData);
      }

      return null; // No campaign found
    } catch (e) {
      print('📦❌ Error loading bulk purchase campaign: $e');

      // Fallback to cache if available
      final cachedData = await _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cachedData != null) {
        return PromotionCampaign.fromJson(cachedData);
      }

      return null; // Return null instead of throwing
    }
  }

  @override
  Future<PromotionCampaign> getCampaignById(String id) async {
    final cacheKey = CacheKey.promotionById(id);

    try {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print(' Cache HIT: $cacheKey');
        return PromotionCampaign.fromJson(cachedData);
      }

      final headers = await _getHeadersWithToken();
      final endpoint = ApiEndpoints.promotionCampaignsById.replaceAll(
        '{id}',
        id,
      );

      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final campaign = _parseCampaignResponse(response.data!);

        await _cacheManager.set(
          cacheKey,
          campaign.toJson(),
          CachePolicy.promotions,
        );

        return campaign;
      }

      throw Exception(response.message ?? 'Failed to load campaign');
    } catch (e) {
      print(' Error loading campaign by ID: $e');
      rethrow;
    }
  }

  @override
  Future<PagePromotionCampaignResponse> searchCampaigns({
    required String keyword,
    int page = 0,
    int size = 20,
  }) async {
    try {
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsSearch,
        queryParameters: {'keyword': keyword, 'page': page, 'size': size},
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      return _parsePageCampaignResponse(response.data!);
    } catch (e) {
      print(' [CampaignsRepo] searchCampaigns error: $e');
      rethrow;
    }
  }

  // ============================================
  // 📦 PAGINATED WITH SWR PATTERN (NEW)
  // ============================================

  @override
  Future<PagePromotionCampaignResponse> getCampaignsWithCacheFirst({
    required String filter,
    required int page,
    required int size,
    required OnPaginatedCampaignsDataReceived onDataReceived,
  }) async {
    print(
      ' [CampaignsRepo] getCampaignsWithCacheFirst - filter: $filter, page: $page, size: $size',
    );
    final cacheKey = 'campaigns_${filter}_p${page}_s$size';

    try {
      // Step 1: Read cache
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print(' [CampaignsRepo] Cache HIT: $cacheKey');
        final cachedPageData = PagePromotionCampaignResponse.fromJson(
          cachedData,
        );
        onDataReceived(cachedPageData, isFromCache: true);
      }

      // Step 2: Fetch from API
      final String endpoint;
      switch (filter) {
        case 'active':
          endpoint =
              '${ApiEndpoints.promotionCampaignsActiveLatestPage}?page=$page&size=$size';
          break;
        case 'inactive':
          endpoint =
              '${ApiEndpoints.promotionCampaignsAdminInactiveLatestPage}?page=$page&size=$size';
          break;
        case 'valid':
          endpoint =
              '${ApiEndpoints.promotionCampaignsAdminValidLatestPage}?page=$page&size=$size';
          break;
        case 'expired':
          endpoint =
              '${ApiEndpoints.promotionCampaignsAdminExpiredLatestPage}?page=$page&size=$size';
          break;
        case 'all':
        default:
          endpoint =
              '${ApiEndpoints.promotionCampaignsAdminAllLatestPage}?page=$page&size=$size';
      }

      print(' [CampaignsRepo] Fetching from API: $endpoint');
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final newPageData = _parsePageCampaignResponse(response.data!);

      // Step 3: Compare & save cache
      final String newDataJson = jsonEncode(newPageData.toJson());
      final String? cachedDataJson = cachedData != null
          ? jsonEncode(cachedData)
          : null;

      await _cacheManager.set(
        cacheKey,
        newPageData.toJson(),
        CachePolicy.promotions,
      );

      // Step 4: Emit if different
      if (cachedDataJson == null || newDataJson != cachedDataJson) {
        print(' [CampaignsRepo] Data changed, emitting new data');
        onDataReceived(newPageData, isFromCache: false);
      }

      return newPageData;
    } catch (e) {
      print(' [CampaignsRepo] getCampaignsWithCacheFirst error: $e');
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cachedData != null) {
        return PagePromotionCampaignResponse.fromJson(cachedData);
      }
      rethrow;
    }
  }

  @override
  Future<PagePromotionCampaignResponse> searchCampaignsWithCacheFirst({
    required String keyword,
    required String filter,
    required int page,
    required int size,
    required OnPaginatedCampaignsDataReceived onDataReceived,
  }) async {
    print(
      ' [CampaignsRepo] searchCampaignsWithCacheFirst - keyword: $keyword, filter: $filter',
    );
    final cacheKey = 'campaigns_search_${keyword}_${filter}_p${page}_s$size';

    try {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print(' [CampaignsRepo] Search Cache HIT');
        final cachedPageData = PagePromotionCampaignResponse.fromJson(
          cachedData,
        );
        onDataReceived(cachedPageData, isFromCache: true);
      }

      final endpoint =
          '${ApiEndpoints.promotionCampaignsSearch}?keyword=$keyword&tab=$filter&page=$page&size=$size';
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final newPageData = _parsePageCampaignResponse(response.data!);
      final String newDataJson = jsonEncode(newPageData.toJson());
      final String? cachedDataJson = cachedData != null
          ? jsonEncode(cachedData)
          : null;

      await _cacheManager.set(
        cacheKey,
        newPageData.toJson(),
        CachePolicy.promotions,
      );

      if (cachedDataJson == null || newDataJson != cachedDataJson) {
        onDataReceived(newPageData, isFromCache: false);
      }

      return newPageData;
    } catch (e) {
      print(' [CampaignsRepo] searchCampaignsWithCacheFirst error: $e');
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cachedData != null) {
        return PagePromotionCampaignResponse.fromJson(cachedData);
      }
      rethrow;
    }
  }

  @override
  Future<void> removeItemFromCache({
    required String filter,
    required String campaignId,
  }) async {
    print(
      ' [CampaignsRepo] removeItemFromCache - filter: $filter, id: $campaignId',
    );

    final allKeys = _cacheManager.getAllCachedKeys();
    final pattern = 'campaigns_${filter}_p';
    final matchingKeys = allKeys
        .where((key) => key.startsWith(pattern))
        .toList();

    print(
      ' [CampaignsRepo] Found ${matchingKeys.length} cached pages for filter: $filter',
    );

    for (final cacheKey in matchingKeys) {
      try {
        final cachedData = _cacheManager.get<Map<String, dynamic>>(
          cacheKey,
          (data) => data as Map<String, dynamic>,
        );

        if (cachedData != null) {
          final pageResponse = PagePromotionCampaignResponse.fromJson(
            cachedData,
          );
          final itemIndex = pageResponse.content.indexWhere(
            (c) => c.id == campaignId,
          );

          if (itemIndex != -1) {
            pageResponse.content.removeAt(itemIndex);

            // Create new PagePromotionCampaignResponse với totalElements giảm 1
            final updatedPageResponse = PagePromotionCampaignResponse(
              content: pageResponse.content,
              page: pageResponse.page,
              size: pageResponse.size,
              totalElements: pageResponse.totalElements - 1,
              totalPages: pageResponse.totalPages,
              isLast: pageResponse.isLast,
              isEmpty: pageResponse.isEmpty,
            );

            await _cacheManager.set(
              cacheKey,
              updatedPageResponse.toJson(),
              CachePolicy.promotions,
            );

            print(' [CampaignsRepo] Removed campaign from cache: $cacheKey');
          }
        }
      } catch (e) {
        print(' [CampaignsRepo] Error removing from cache $cacheKey: $e');
      }
    }
  }

  @override
  Future<void> updateCampaignInCache({
    required String filter,
    required String campaignId,
    required bool newIsActive,
  }) async {
    print(
      ' [CampaignsRepo] updateCampaignInCache - filter: $filter, id: $campaignId, newIsActive: $newIsActive',
    );

    final allKeys = _cacheManager.getAllCachedKeys();
    final pattern = 'campaigns_${filter}_p';
    final matchingKeys = allKeys
        .where((key) => key.startsWith(pattern))
        .toList();

    print(
      ' [CampaignsRepo] Found ${matchingKeys.length} cached pages for filter: $filter',
    );

    for (final cacheKey in matchingKeys) {
      try {
        final cachedData = _cacheManager.get<Map<String, dynamic>>(
          cacheKey,
          (data) => data as Map<String, dynamic>,
        );

        if (cachedData != null) {
          final pageResponse = PagePromotionCampaignResponse.fromJson(
            cachedData,
          );
          final itemIndex = pageResponse.content.indexWhere(
            (c) => c.id == campaignId,
          );

          if (itemIndex != -1) {
            final existingCampaign = pageResponse.content[itemIndex];
            final updatedCampaign = existingCampaign.copyWith(
              isActive: newIsActive,
            );

            pageResponse.content[itemIndex] = updatedCampaign;

            await _cacheManager.set(
              cacheKey,
              pageResponse.toJson(),
              CachePolicy.promotions,
            );

            print(' [CampaignsRepo] Updated campaign in cache: $cacheKey');
          }
        }
      } catch (e) {
        print(' [CampaignsRepo] Error updating cache $cacheKey: $e');
      }
    }
  }

  @override
  Future<PromotionCampaign> createCampaign(
    PromotionCampaignCreateRequest request,
  ) async {
    print(' [CampaignsRepo] createCampaign: ${request.campaignName}');
    try {
      if (!request.validate()) {
        throw Exception('Invalid campaign data');
      }

      final headers = await _getHeadersWithToken();
      final requestBody = request.toJson();

      // 🐛 DEBUG: Print full request body
      print('📤 [DEBUG] Request Body JSON:');
      print(requestBody);

      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.promotionCampaignsCreate,
        data: requestBody,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final campaign = _parseCampaignResponse(response.data!);

      // ✅ Update dropdown cache if campaign is active
      if (campaign.isActive) {
        await _updateDropdownCacheAfterCreate(campaign);
      }

      return campaign;
    } catch (e) {
      print(' [CampaignsRepo] createCampaign error: $e');
      rethrow;
    }
  }

  @override
  Future<PromotionCampaign> updateCampaign(
    String id,
    PromotionCampaignUpdateRequest request,
  ) async {
    print(' [CampaignsRepo] updateCampaign: $id');
    try {
      if (!request.hasChanges()) {
        throw Exception('No changes to update');
      }

      final headers = await _getHeadersWithToken();
      final endpoint = ApiEndpoints.promotionCampaignsUpdate.replaceAll(
        '{campaignId}',
        id,
      );

      final response = await _apiClient.put<Map<String, dynamic>>(
        endpoint,
        data: request.toJson(),
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final campaign = _parseCampaignResponse(response.data!);

      print(
        ' [CampaignsRepo] 🖼️ Updated campaign coverBannerUrl: "${campaign.coverBannerUrl}"',
      );

      // ✅ Invalidate campaign detail cache để force reload lần sau
      final cacheKey = CacheKey.promotionById(id);
      await _cacheManager.delete(cacheKey);
      print(' Cache INVALIDATED: $cacheKey');

      // ✅ Update dropdown cache
      await _updateDropdownCacheAfterUpdate(campaign);

      return campaign;
    } catch (e) {
      print(' [CampaignsRepo] updateCampaign error: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteCampaign(String id) async {
    print(' [CampaignsRepo] deleteCampaign: $id');
    try {
      final headers = await _getHeadersWithToken();
      final endpoint = ApiEndpoints.promotionCampaignsDelete.replaceAll(
        '{id}',
        id,
      );

      final response = await _apiClient.delete<Map<String, dynamic>>(
        endpoint,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      if (!response.success) {
        throw Exception('API Error: ${response.message}');
      }

      // KHÔNG clear cache - để UI tự reload
    } catch (e) {
      print(' [CampaignsRepo] deleteCampaign error: $e');
      rethrow;
    }
  }

  @override
  Future<PromotionCampaign> toggleCampaignStatus(
    String id,
    bool isActive,
  ) async {
    print('📦 [CampaignsRepo] toggleCampaignStatus: $id -> $isActive');
    try {
      final headers = await _getHeadersWithToken();

      // ✅ Backend dùng PUT /promotion-campaigns/update/{campaignId} với body chứa isActive
      // Server sẽ tự động update discount cho variants
      final endpoint = ApiEndpoints.promotionCampaignsUpdate.replaceAll(
        '{campaignId}',
        id,
      );

      // 🔑 Chỉ gửi isActive field - backend tự handle update variants
      final response = await _apiClient.put<Map<String, dynamic>>(
        endpoint,
        data: {'isActive': isActive},
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print('📦 [CampaignsRepo] Toggle response success: ${response.success}');
      print('📦 [CampaignsRepo] Toggle response data: ${response.data}');

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message ?? 'Unknown error'}');
      }

      // ✅ Parse response - Server trả về full campaign data với field "active" (not "isActive")
      final campaignResponse = _parseCampaignResponse(response.data!);
      print('✅ [CampaignsRepo] toggleCampaignStatus success');
      return campaignResponse;
    } catch (e, stackTrace) {
      print('❌ [CampaignsRepo] toggleCampaignStatus error: $e');
      print('❌ [CampaignsRepo] Stack trace: $stackTrace');
      rethrow;
    }
  }

  @override
  Future<void> clearCache() async {
    print(' [CampaignsRepo] clearCache - all campaigns cache');
    try {
      await _cacheManager.deleteByPattern('campaigns_');
      print(' [CampaignsRepo] All campaign cache cleared');
    } catch (e) {
      print(' [CampaignsRepo] clearCache error: $e');
    }
  }

  @override
  Future<void> clearCacheForFilter(String filter) async {
    print(' [CampaignsRepo] clearCacheForFilter: $filter');
    try {
      await _cacheManager.deleteByPattern('campaigns_$filter');
      print(' [CampaignsRepo] Cache cleared for filter: $filter');
    } catch (e) {
      print(' [CampaignsRepo] clearCacheForFilter error: $e');
    }
  }

  @override
  Future<void> clearCampaignCache(String id) async {
    final key = CacheKey.promotionById(id);
    await _cacheManager.delete(key);
  }

  // ============================================
  // � PRODUCTS FOR CAMPAIGN - SWR Pattern
  // ============================================

  @override
  Future<PageProductResponse> getProductsForCampaignWithCacheFirst({
    String? categoryId,
    required int page,
    required int size,
    required OnPaginatedProductsDataReceived onDataReceived,
  }) async {
    // ✅ Build cache key với UUID category (sử dụng CacheKey helper)
    final cacheKey = CacheKey.campaignProducts(
      categoryId: categoryId,
      page: page,
      size: size,
    );

    print(
      '📦 [CampaignsRepo] getProductsForCampaignWithCacheFirst: categoryId=$categoryId, page=$page, size=$size',
    );
    print('   Cache key: $cacheKey');

    try {
      // 1️ SWR Strategy: Return cache FIRST (stale data)
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [CampaignsRepo] Cache HIT: $cacheKey');
        final cachedPageData = PageProductResponse.fromJson(cachedData);
        onDataReceived(cachedPageData, isFromCache: true);
      } else {
        print('❌ [CampaignsRepo] Cache MISS: $cacheKey');
      }

      // 2️ Fetch fresh data from API (in background)
      final headers = await _getHeadersWithToken();

      // Build query parameters
      final queryParams = <String, dynamic>{'page': page, 'size': size};
      if (categoryId != null) {
        queryParams['categoryId'] = categoryId;
      }

      print(
        '🌐 [CampaignsRepo] Fetching from API: ${ApiEndpoints.promotionAllProductForAddCampain}',
      );

      final response = await _apiClient.get(
        ApiEndpoints.promotionAllProductForAddCampain,
        headers: headers,
        queryParameters: queryParams,
      );

      if (response.success && response.data != null) {
        final Map<String, dynamic> responseData =
            response.data as Map<String, dynamic>;
        if (responseData['code'] == 1000 && responseData['data'] != null) {
          final freshPageData = PageProductResponse.fromJson(
            responseData['data'] as Map<String, dynamic>,
          );

          print(
            '✅ [CampaignsRepo] API success: ${freshPageData.content.length} products',
          );

          // 3️ Compare fresh data with cache
          final hasChanged =
              cachedData == null ||
              json.encode(freshPageData.toJson()) != json.encode(cachedData);

          if (hasChanged) {
            print('🔄 [CampaignsRepo] Data changed, updating cache & emitting');

            // 4️ Update cache with fresh data
            await _cacheManager.set(
              cacheKey,
              freshPageData.toJson(),
              CachePolicy.promotions,
            );

            // 5️ Emit fresh data to UI
            onDataReceived(freshPageData, isFromCache: false);
          } else {
            print('⏭️  [CampaignsRepo] Data unchanged, skipping emit');
          }

          return freshPageData;
        }
      }

      throw Exception(
        response.message ?? 'Failed to load products for campaign',
      );
    } catch (e) {
      print('❌ [CampaignsRepo] Error: $e');
      rethrow;
    }
  }

  // ============================================
  // �🔧 HELPER METHODS - Dropdown Cache Management
  // ============================================

  /// Update dropdown cache after creating a new campaign
  Future<void> _updateDropdownCacheAfterCreate(
    PromotionCampaign campaign,
  ) async {
    const cacheKey = 'campaigns_dropdown_active';

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        final cachedCampaigns = cachedData
            .map(
              (json) =>
                  PromotionCampaign.fromJson(json as Map<String, dynamic>),
            )
            .toList();

        // Add new campaign to beginning of list
        cachedCampaigns.insert(0, campaign);

        // Keep only 50 items
        final updatedList = cachedCampaigns.take(50).toList();

        await _cacheManager.set(
          cacheKey,
          updatedList.map((c) => c.toJson()).toList(),
          CachePolicy.promotions,
        );

        print(' [CampaignsRepo] Added new campaign to dropdown cache');
      }
    } catch (e) {
      print(' [CampaignsRepo] Error updating dropdown cache after create: $e');
    }
  }

  /// Update dropdown cache after updating a campaign
  Future<void> _updateDropdownCacheAfterUpdate(
    PromotionCampaign campaign,
  ) async {
    const cacheKey = 'campaigns_dropdown_active';

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        final cachedCampaigns = cachedData
            .map(
              (json) =>
                  PromotionCampaign.fromJson(json as Map<String, dynamic>),
            )
            .toList();

        final index = cachedCampaigns.indexWhere((c) => c.id == campaign.id);

        if (index != -1) {
          if (campaign.isActive) {
            cachedCampaigns[index] = campaign;
            print(' [CampaignsRepo] Updated campaign in dropdown cache');
          } else {
            cachedCampaigns.removeAt(index);
            print(
              ' [CampaignsRepo] Removed inactive campaign from dropdown cache',
            );
          }
        } else if (campaign.isActive) {
          // Add if changed from inactive to active
          cachedCampaigns.insert(0, campaign);
          print(
            '[CampaignsRepo] Added newly activated campaign to dropdown cache',
          );
        }

        // Keep only 50 items
        final updatedList = cachedCampaigns.take(50).toList();

        await _cacheManager.set(
          cacheKey,
          updatedList.map((c) => c.toJson()).toList(),
          CachePolicy.promotions,
        );
      }
    } catch (e) {
      print(' [CampaignsRepo] Error updating dropdown cache after update: $e');
    }
  }

  // ============================================
  // 📦 PRODUCTS IN CAMPAIGN (FOR EDIT) - SWR Pattern
  // ============================================

  @override
  Future<PageProductInCampaignResponse> getProductsInCampaignWithCacheFirst({
    required String campaignId,
    String? categoryId,
    required int page,
    required int size,
    required OnPaginatedProductsInCampaignDataReceived onDataReceived,
  }) async {
    print(
      '📦 [CampaignsRepo] getProductsInCampaignWithCacheFirst: campaignId=$campaignId, categoryId=$categoryId, page=$page, size=$size',
    );

    // Generate cache key
    final cacheKeyStr = categoryId != null && categoryId.isNotEmpty
        ? 'products_in_campaign_${campaignId}_${categoryId}_$page\_$size'
        : 'products_in_campaign_${campaignId}_all_$page\_$size';

    try {
      // Step 1: Try to get from cache first
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKeyStr,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [CampaignsRepo] Cache HIT for $cacheKeyStr');
        final cachedPage = PageProductInCampaignResponse.fromJson(cachedData);

        // Emit cached data immediately
        onDataReceived(cachedPage, isFromCache: true);
      } else {
        print('❌ [CampaignsRepo] Cache MISS for $cacheKeyStr');
      }

      // Step 2: Fetch from API in background
      final headers = await _getHeadersWithToken();
      final queryParams = <String, dynamic>{
        'page': page.toString(),
        'size': size.toString(),
      };

      if (categoryId != null && categoryId.isNotEmpty) {
        queryParams['categoryId'] = categoryId;
      }

      final response = await _apiClient.get(
        '/promotion-campaigns/$campaignId/products/page',
        headers: headers,
        queryParameters: queryParams,
      );

      // Step 3: Parse API response
      if (response.statusCode == 200 && response.data['code'] == 1000) {
        final apiPageData = PageProductInCampaignResponse.fromJson(
          response.data['data'],
        );

        // Step 4: Compare with cache
        bool shouldEmit = false;
        if (cachedData == null) {
          shouldEmit = true; // No cache → emit
        } else {
          final cachedPage = PageProductInCampaignResponse.fromJson(cachedData);

          // Compare essential data
          if (cachedPage.totalElements != apiPageData.totalElements ||
              cachedPage.content.length != apiPageData.content.length) {
            shouldEmit = true;
          } else {
            // Compare product IDs and isInCampaign status
            for (int i = 0; i < cachedPage.content.length; i++) {
              if (cachedPage.content[i].id != apiPageData.content[i].id ||
                  cachedPage.content[i].isInCampaign !=
                      apiPageData.content[i].isInCampaign) {
                shouldEmit = true;
                break;
              }
            }
          }
        }

        // Step 5: Save to cache
        await _cacheManager.set(
          cacheKeyStr,
          apiPageData.toJson(),
          CachePolicy.products, // Use products policy
        );

        // Step 6: Emit if data changed
        if (shouldEmit) {
          print(
            '🔄 [CampaignsRepo] Data changed, emitting new data (${apiPageData.content.length} items)',
          );
          onDataReceived(apiPageData, isFromCache: false);
        } else {
          print('✅ [CampaignsRepo] Data unchanged, no emit needed');
        }

        return apiPageData;
      } else {
        throw Exception(
          'Failed to load products in campaign: ${response.data['message']}',
        );
      }
    } catch (e) {
      print('❌ [CampaignsRepo] getProductsInCampaignWithCacheFirst error: $e');

      // If have cached data, return it
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKeyStr,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        return PageProductInCampaignResponse.fromJson(cachedData);
      }

      rethrow;
    }
  }

  @override
  Future<void> addProductsToCampaign({
    required String campaignId,
    required List<String> productIds,
  }) async {
    print(
      '➕ [CampaignsRepo] addProductsToCampaign: campaignId=$campaignId, productIds=$productIds',
    );

    try {
      final headers = await _getHeadersWithToken();

      final response = await _apiClient.post(
        '/promotion-campaigns/add/$campaignId/products/batch',
        headers: headers,
        data: productIds,
      );

      if (response.statusCode == 200 && response.data['code'] == 1000) {
        print('✅ [CampaignsRepo] Products added successfully');

        // Clear cache for this campaign
        await _clearProductsInCampaignCache(campaignId);
      } else {
        throw Exception('Failed to add products: ${response.data['message']}');
      }
    } catch (e) {
      print('❌ [CampaignsRepo] addProductsToCampaign error: $e');
      rethrow;
    }
  }

  @override
  Future<void> removeProductsFromCampaign({
    required String campaignId,
    required List<String> productIds,
  }) async {
    print(
      '➖ [CampaignsRepo] removeProductsFromCampaign: campaignId=$campaignId, count=${productIds.length}',
    );
    print('   Product IDs to remove: $productIds');

    try {
      final headers = await _getHeadersWithToken();

      print(
        '   → Calling DELETE /promotion-campaigns/remove/$campaignId/products/batch',
      );
      print('   → Request body: $productIds');

      // ✅ Dùng DELETE method để match với @DeleteMapping ở backend
      final response = await _apiClient.delete<Map<String, dynamic>>(
        '/promotion-campaigns/remove/$campaignId/products/batch',
        headers: headers,
        data: productIds,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print('   → Response status: ${response.statusCode}');
      print('   → Response success: ${response.success}');
      print('   → Response data: ${response.data}');

      // ✅ FIX: Check response.success và response.data['code'] đúng cách
      final responseData = response.data;
      final code = responseData?['code'];

      if (response.success && code == 1000) {
        print('✅ [CampaignsRepo] Products removed successfully');

        // KHÔNG clear cache - để SWR tự nhiên revalidate
        await _clearProductsInCampaignCache(campaignId);
      } else {
        throw Exception(
          'Failed to remove products: ${responseData?['message'] ?? response.message ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      print('❌ [CampaignsRepo] removeProductsFromCampaign error: $e');
      rethrow;
    }
  }

  /// KHÔNG clear cache - để SWR tự nhiên hoạt động với cache-first strategy
  ///
  /// Flow:
  /// 1. User lướt qua trang → SWR emit cache cũ ngay (fast UI)
  /// 2. SWR gọi API trong background
  /// 3. API trả về data mới (products đã add/remove có tick đúng)
  /// 4. So sánh với cache → khác nhau → update UI + cache
  ///
  /// Lợi ích:
  /// - UI luôn responsive (cache-first)
  /// - Data tự động sync (background revalidation)
  /// - Không cần manual cache invalidation
  /// - Mỗi trang có cache riêng, SWR tự compare và update
  Future<void> _clearProductsInCampaignCache(String campaignId) async {
    print(
      '✅ [CampaignsRepo] Keeping cache for SWR pattern - campaignId: $campaignId',
    );
    print('   → SWR sẽ tự động revalidate khi user lướt qua các trang');
    print('   → Cache cũ = UI nhanh, API mới = data đúng, compare → update');

    // ⚠️ KHÔNG xóa cache - để SWR pattern tự hoạt động
    // Khi user lướt qua trang khác:
    // 1. Hiện cache ngay (stale data nhưng UI fast)
    // 2. Gọi API background (fresh data với tick đúng)
    // 3. Compare data → nếu khác → update UI seamlessly
  }
}
