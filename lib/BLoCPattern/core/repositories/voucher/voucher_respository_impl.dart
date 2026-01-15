import 'dart:async';
import 'dart:convert';

import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/models/cache_key.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/voucher_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_update.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_page.dart';

/// Voucher Repository Implementation - SWR Pattern
class VoucherRepositoryImpl implements VoucherRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;
  final AuthCacheService _authCache;

  VoucherRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
    AuthCacheService? authCache,
  }) : _apiClient = apiClient ?? ApiClient(),
       _cacheManager = cacheManager ?? CacheManager(),
       _authCache = authCache ?? AuthCacheService();

  Future<Map<String, dynamic>> _getHeadersWithToken() async {
    try {
      final token = await _authCache.getAccessToken();
      return token != null ? {'Authorization': 'Bearer $token'} : {};
    } catch (e) {
      print('? [VoucherRepo] Error getting token: $e');
      return {};
    }
  }

  /// Helper: Generate cache key
  String _getCacheKey(String filter, int page, int size) {
    return CacheKey.vouchersAdminPaginated(
      page: page,
      size: size,
      isActive: filter == 'active'
          ? true
          : (filter == 'inactive' ? false : null),
    );
  }

  /// Helper: Parse page voucher response
  PageVoucherResponse _parsePageVoucherResponse(
    Map<String, dynamic> responseData,
  ) {
    if (responseData['code'] == 1000 && responseData['data'] != null) {
      return PageVoucherResponse.fromJson(
        responseData['data'] as Map<String, dynamic>,
      );
    }
    throw Exception(
      'Failed to parse voucher response: ${responseData['message'] ?? 'Unknown error'}',
    );
  }

  /// Helper: Parse single voucher response
  VoucherModel _parseVoucherResponse(Map<String, dynamic> responseData) {
    if (responseData['code'] == 1000 && responseData['data'] != null) {
      return VoucherModel.fromJson(
        responseData['data'] as Map<String, dynamic>,
      );
    }
    throw Exception(
      'Failed to parse voucher: ${responseData['message'] ?? 'Unknown error'}',
    );
  }

  @override
  Future<PageVoucherResponse> getVouchersWithCacheFirst({
    required String filter,
    required int page,
    required int size,
    required OnPaginatedVouchersDataReceived onDataReceived,
  }) async {
    print(
      '?? [VoucherRepo] getVouchersWithCacheFirst filter=$filter, page=$page',
    );
    final cacheKey = _getCacheKey(filter, page, size);

    try {
      // Step 1: Read cache (SYNC - giống supplier)
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (json) => json as Map<String, dynamic>,
      );

      PageVoucherResponse? cachedPage;
      if (cachedData != null) {
        print('✅ [VoucherRepo] Cache HIT: $cacheKey');
        cachedPage = PageVoucherResponse.fromJson(cachedData);
        onDataReceived(cachedPage, isFromCache: true);
      } else {
        print('⚠️ [VoucherRepo] Cache MISS: $cacheKey');
      }

      // 2. Fetch t? API background
      String endpoint;
      switch (filter) {
        case 'active':
          endpoint =
              '${ApiEndpoints.vouchersAdminActiveLatestPage}?page=$page&size=$size';
          break;
        case 'inactive':
          endpoint =
              '${ApiEndpoints.vouchersAdminInactiveLatestPage}?page=$page&size=$size';
          break;
        default:
          endpoint =
              '${ApiEndpoints.vouchersAdminAllLatestPage}?page=$page&size=$size';
      }

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get(
        endpoint,
        headers: headers,
        fromJson: null,
      );

      if (response.success && response.data != null) {
        final newPageData = _parsePageVoucherResponse(response.data!);
        print(
          '🌐 [VoucherRepo] API success - got ${newPageData.content.length} vouchers',
        );

        // Step 3: Compare & save cache
        final String newDataJson = jsonEncode(newPageData.toJson());
        final String? cachedDataJson = cachedData != null
            ? jsonEncode(cachedData)
            : null;

        await _cacheManager.set(
          cacheKey,
          newPageData.toJson(),
          CachePolicy.vouchers,
        );

        // Step 4: Emit if different
        if (cachedDataJson == null || newDataJson != cachedDataJson) {
          print('🔄 [VoucherRepo] Data changed, emitting new data');
          onDataReceived(newPageData, isFromCache: false);
        } else {
          print('✅ [VoucherRepo] Data unchanged, no emit needed');
        }

        return newPageData;
      } else {
        throw Exception(response.message ?? 'Failed to load vouchers');
      }
    } catch (e) {
      print('❌ [VoucherRepo] getVouchersWithCacheFirst error: $e');
      // Fallback to cache if API fails
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cachedData != null) {
        print(
          '✅ [VoucherRepo] API failed, serving stale cache from catch block',
        );
        final cachedPageData = PageVoucherResponse.fromJson(cachedData);
        onDataReceived(
          cachedPageData,
          isFromCache: true,
        ); // ⭐ FIX: Gọi callback
        return cachedPageData;
      }
      rethrow;
    }
  }

  @override
  Future<PageVoucherResponse> searchVouchersWithCacheFirst({
    required String keyword,
    required String filter,
    required int page,
    required int size,
    required OnPaginatedVouchersDataReceived onDataReceived,
  }) async {
    print(
      '🔍 [VoucherRepo] searchVouchersWithCacheFirst - keyword: $keyword, filter: $filter',
    );
    final cacheKey = 'vouchers_search_${keyword}_${filter}_p${page}_s$size';

    try {
      // Step 1: Read cache (SYNC - giống supplier)
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [VoucherRepo] Search Cache HIT');
        final cachedPageData = PageVoucherResponse.fromJson(cachedData);
        onDataReceived(cachedPageData, isFromCache: true);
      } else {
        print('⚠️ [VoucherRepo] Search Cache MISS');
      }

      // Step 2: Fetch from API
      final endpoint =
          '${ApiEndpoints.vouchersSearch}?keyword=$keyword&tab=$filter&page=$page&size=$size';
      final headers = await _getHeadersWithToken();

      final response = await _apiClient.get(
        endpoint,
        headers: headers,
        fromJson: null,
      );

      if (response.success && response.data != null) {
        final newPageData = _parsePageVoucherResponse(response.data!);

        // Step 3: Compare & save cache
        final String newDataJson = jsonEncode(newPageData.toJson());
        final String? cachedDataJson = cachedData != null
            ? jsonEncode(cachedData)
            : null;

        await _cacheManager.set(
          cacheKey,
          newPageData.toJson(),
          CachePolicy.vouchers,
        );

        // Step 4: Emit if different
        if (cachedDataJson == null || newDataJson != cachedDataJson) {
          print('🔄 [VoucherRepo] Search data changed, emitting new data');
          onDataReceived(newPageData, isFromCache: false);
        } else {
          print('✅ [VoucherRepo] Search data unchanged');
        }

        return newPageData;
      } else {
        throw Exception(response.message ?? 'Failed to search vouchers');
      }
    } catch (e) {
      print('❌ [VoucherRepo] searchVouchersWithCacheFirst error: $e');
      // Fallback to cache if API fails
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cachedData != null) {
        print(
          '✅ [VoucherRepo] API failed, serving stale cache from catch block',
        );
        final cachedPageData = PageVoucherResponse.fromJson(cachedData);
        onDataReceived(cachedPageData, isFromCache: true);
        return cachedPageData;
      }
      rethrow;
    }
  }

  @override
  Future<VoucherModel> getVoucherById(String voucherId) async {
    print('?? [VoucherRepo] getVoucherById: $voucherId');
    final cacheKey = CacheKey.voucherById(voucherId);

    try {
      // Try cache first
      final cachedData = await _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (json) => json as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('? [VoucherRepo] Cache HIT for voucher $voucherId');
        return VoucherModel.fromJson(cachedData);
      }

      // Fetch from API
      final endpoint = ApiEndpoints.replaceParams(ApiEndpoints.voucherById, {
        'voucherId': voucherId,
      });
      final headers = await _getHeadersWithToken();

      final response = await _apiClient.get(
        endpoint,
        headers: headers,
        fromJson: null,
      );

      if (response.success && response.data != null) {
        final voucher = _parseVoucherResponse(response.data!);

        // Cache the result
        await _cacheManager.set(
          cacheKey,
          voucher.toJson(),
          CachePolicy.vouchers,
        );

        return voucher;
      } else {
        throw Exception(response.message ?? 'Failed to load voucher');
      }
    } catch (e) {
      print('? [VoucherRepo] Error getting voucher: $e');
      rethrow;
    }
  }

  @override
  Future<VoucherModel> createVoucher(VoucherCreateRequest request) async {
    print('?? [VoucherRepo] createVoucher: ${request.voucherCode}');

    try {
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.post(
        ApiEndpoints.vouchersCreate,
        data: request.toJson(),
        headers: headers,
        fromJson: null,
      );

      if (response.success && response.data != null) {
        final voucher = _parseVoucherResponse(response.data!);

        //await clearCache();
        return voucher;
      } else {
        throw Exception(response.message ?? 'Failed to create voucher');
      }
    } catch (e) {
      print('? [VoucherRepo] Error creating voucher: $e');
      rethrow;
    }
  }

  @override
  Future<VoucherModel> updateVoucher(
    String voucherId,
    VoucherUpdateRequest request,
  ) async {
    print('?? [VoucherRepo] updateVoucher: $voucherId');

    try {
      final endpoint = ApiEndpoints.replaceParams(ApiEndpoints.vouchersUpdate, {
        'voucherId': voucherId,
      });
      final headers = await _getHeadersWithToken();

      final response = await _apiClient.put(
        endpoint,
        data: request.toJson(),
        headers: headers,
        fromJson: null,
      );

      if (response.success && response.data != null) {
        final voucher = _parseVoucherResponse(response.data!);

        //await clearCache();
        await _cacheManager.delete(CacheKey.voucherById(voucherId));

        return voucher;
      } else {
        throw Exception(response.message ?? 'Thât bại khi cập nhật voucher');
      }
    } catch (e) {
      print('? [VoucherRepo] Error updating voucher: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteVoucher(String voucherId) async {
    print('?? [VoucherRepo] deleteVoucher: $voucherId');

    try {
      final endpoint = ApiEndpoints.replaceParams(ApiEndpoints.vouchersDelete, {
        'voucherId': voucherId,
      });
      final headers = await _getHeadersWithToken();

      final response = await _apiClient.delete(
        endpoint,
        headers: headers,
        fromJson: null,
      );

      if (response.success) {
        //await clearCache();
        await _cacheManager.delete(CacheKey.voucherById(voucherId));
      } else {
        throw Exception(response.message ?? 'Failed to delete voucher');
      }
    } catch (e) {
      print('? [VoucherRepo] Error deleting voucher: $e');
      rethrow;
    }
  }

  @override
  Future<VoucherModel> toggleVoucherStatus(
    String voucherId,
    bool isActive,
  ) async {
    print('?? [VoucherRepo] toggleVoucherStatus: $voucherId to $isActive');

    try {
      final endpoint = ApiEndpoints.replaceParams(
        ApiEndpoints.vouchersToggleStatus,
        {'voucherId': voucherId},
      );
      final headers = await _getHeadersWithToken();

      final response = await _apiClient.patch(
        endpoint,
        headers: headers,
        fromJson: null,
      );

      if (response.success && response.data != null) {
        final voucher = _parseVoucherResponse(response.data!);

        //await clearCache();

        return voucher;
      } else {
        throw Exception(response.message ?? 'Failed to toggle voucher status');
      }
    } catch (e) {
      print('? [VoucherRepo] Error toggling status: $e');
      rethrow;
    }
  }

  @override
  Future<void> removeItemFromCache({
    required String filter,
    required String voucherId,
  }) async {
    print(
      '🗑️ [VoucherRepo] removeItemFromCache - filter: $filter, id: $voucherId',
    );

    // Get all cached keys and filter by pattern
    final allKeys = _cacheManager.getAllCachedKeys();
    final pattern = 'vouchers_${filter}_p';
    final matchingKeys = allKeys
        .where((key) => key.startsWith(pattern))
        .toList();

    print(
      '🗑️ [VoucherRepo] Found ${matchingKeys.length} cached pages for filter: $filter',
    );

    for (final cacheKey in matchingKeys) {
      try {
        final cachedData = await _cacheManager.get<Map<String, dynamic>>(
          cacheKey,
          (data) => data as Map<String, dynamic>,
        );

        if (cachedData != null) {
          final pageResponse = PageVoucherResponse.fromJson(cachedData);
          final itemIndex = pageResponse.content.indexWhere(
            (v) => v.id == voucherId,
          );

          if (itemIndex != -1) {
            print(
              '🎯 [VoucherRepo] Found voucher in cache: $cacheKey at index $itemIndex',
            );

            final updatedContent = List<VoucherResponse>.from(
              pageResponse.content,
            )..removeAt(itemIndex);

            final updatedPageData = pageResponse.copyWith(
              content: updatedContent,
              totalElements: pageResponse.totalElements - 1,
            );

            await _cacheManager.set(
              cacheKey,
              updatedPageData.toJson(),
              CachePolicy.vouchers,
            );
            print('✅ [VoucherRepo] Removed voucher from cache: $cacheKey');
          }
        }
      } catch (e) {
        print('⚠️ [VoucherRepo] Error removing from cache $cacheKey: $e');
      }
    }
  }

  @override
  Future<void> updateVoucherInCache({
    required String filter,
    required String voucherId,
    required bool newIsActive,
  }) async {
    print(
      '🔄 [VoucherRepo] updateVoucherInCache - filter: $filter, id: $voucherId, newIsActive: $newIsActive',
    );

    // Get all cached keys and filter by pattern
    final allKeys = _cacheManager.getAllCachedKeys();
    final pattern = 'vouchers_${filter}_p';
    final matchingKeys = allKeys
        .where((key) => key.startsWith(pattern))
        .toList();

    print(
      '🔄 [VoucherRepo] Found ${matchingKeys.length} cached pages for filter: $filter',
    );

    for (final cacheKey in matchingKeys) {
      try {
        final cachedData = await _cacheManager.get<Map<String, dynamic>>(
          cacheKey,
          (data) => data as Map<String, dynamic>,
        );

        if (cachedData != null) {
          final pageResponse = PageVoucherResponse.fromJson(cachedData);
          final itemIndex = pageResponse.content.indexWhere(
            (v) => v.id == voucherId,
          );

          if (itemIndex != -1) {
            print(
              '🎯 [VoucherRepo] Found voucher to update in cache: $cacheKey',
            );

            final updatedContent = List<VoucherResponse>.from(
              pageResponse.content,
            );

            // Create new VoucherResponse with updated isActive
            final oldJson = updatedContent[itemIndex].toJson();
            oldJson['isActive'] = newIsActive;
            updatedContent[itemIndex] = VoucherResponse.fromJson(oldJson);

            final updatedPageData = pageResponse.copyWith(
              content: updatedContent,
            );

            await _cacheManager.set(
              cacheKey,
              updatedPageData.toJson(),
              CachePolicy.vouchers,
            );
            print('✅ [VoucherRepo] Updated voucher status in cache: $cacheKey');
          }
        }
      } catch (e) {
        print('⚠️ [VoucherRepo] Error updating cache $cacheKey: $e');
      }
    }
  }

  @override
  Future<PageVoucherWithUsageResponse> getVouchersWithUserUsageWithCacheFirst({
    required String userId,
    required int page,
    required int size,
    required OnPaginatedVouchersWithUsageDataReceived onDataReceived,
  }) async {
    print(
      '🎟️ [VoucherRepo] getVouchersWithUserUsageWithCacheFirst userId=$userId, page=$page',
    );
    final cacheKey = 'vouchers_user_${userId}_p${page}_s$size';

    try {
      // Step 1: Read cache (SYNC)
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (json) => json as Map<String, dynamic>,
      );

      PageVoucherWithUsageResponse? cachedPage;
      if (cachedData != null) {
        print('✅ [VoucherRepo] Cache HIT: $cacheKey');
        cachedPage = PageVoucherWithUsageResponse.fromJson(cachedData);
        onDataReceived(cachedPage, isFromCache: true);
      } else {
        print('⚠️ [VoucherRepo] Cache MISS: $cacheKey');
      }

      // Step 2: Fetch from API in background
      final endpoint = ApiEndpoints.replaceParams(
        ApiEndpoints.vouchersWithUserUsage,
        {'userId': userId},
      );
      final fullEndpoint = '$endpoint?page=$page&size=$size';

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get(
        fullEndpoint,
        headers: headers,
        fromJson: null,
      );

      if (response.success && response.data != null) {
        final responseData = response.data as Map<String, dynamic>;
        if (responseData['code'] == 1000 && responseData['data'] != null) {
          final newPageData = PageVoucherWithUsageResponse.fromJson(
            responseData['data'] as Map<String, dynamic>,
          );
          print(
            '🌐 [VoucherRepo] API success - got ${newPageData.content.length} vouchers with usage',
          );

          // Step 3: Compare & save cache
          final String newDataJson = jsonEncode(newPageData.toJson());
          final String? cachedDataJson = cachedData != null
              ? jsonEncode(cachedData)
              : null;

          await _cacheManager.set(
            cacheKey,
            newPageData.toJson(),
            CachePolicy.vouchers,
          );

          // Step 4: Emit if different
          if (cachedDataJson == null || newDataJson != cachedDataJson) {
            print('🔄 [VoucherRepo] Data changed, emitting new data');
            onDataReceived(newPageData, isFromCache: false);
          } else {
            print('✅ [VoucherRepo] Data unchanged, no emit needed');
          }

          return newPageData;
        } else {
          throw Exception(
            'Failed to parse voucher response: ${responseData['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception(
          response.message ?? 'Failed to load vouchers with usage',
        );
      }
    } catch (e) {
      print('❌ [VoucherRepo] getVouchersWithUserUsageWithCacheFirst error: $e');
      // Fallback to cache if API fails
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cachedData != null) {
        print(
          '✅ [VoucherRepo] API failed, serving stale cache from catch block',
        );
        final cachedPageData = PageVoucherWithUsageResponse.fromJson(
          cachedData,
        );
        onDataReceived(cachedPageData, isFromCache: true);
        return cachedPageData;
      }
      rethrow;
    }
  }

  @override
  Future<void> clearCache() async {
    print('🗑️ [VoucherRepo] Clearing all voucher cache');
    await _cacheManager.deleteByPattern('vouchers_');
    await _cacheManager.deleteByPattern('voucher_');
  }

  @override
  Future<void> clearCacheForFilter(String filter) async {
    print('🗑️ [VoucherRepo] Clearing cache for filter: $filter');
    await _cacheManager.deleteByPattern('vouchers_admin_${filter}_');
  }
}
