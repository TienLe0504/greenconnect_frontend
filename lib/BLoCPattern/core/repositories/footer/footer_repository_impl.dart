// 📦 Footer Repository Implementation - SWR Pattern

import 'dart:convert';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/footer/footer_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/footer/footer_model.dart';

class FooterRepositoryImpl implements FooterRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;
  final AuthCacheService _authCache;

  FooterRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
    AuthCacheService? authCache,
  }) : _apiClient = apiClient ?? ApiClient(),
       _cacheManager = cacheManager ?? CacheManager(),
       _authCache = authCache ?? AuthCacheService();

  Future<Map<String, dynamic>> _getHeadersWithToken() async {
    final token = await _authCache.getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<FooterResponseModel> getFooterWithCacheFirst({
    bool includeInactive = false,
    required OnFooterDataReceived onDataReceived,
  }) async {
    final cacheKey = 'footer_all_$includeInactive';
    print(
      '📦 [FooterRepository] getFooterWithCacheFirst: includeInactive=$includeInactive',
    );

    // 1. Check cache - Emit cache data ngay lập tức
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );
    if (cachedData != null) {
      print('📦 [FooterRepository] Found cache data, emitting...');
      final cachedFooter = FooterResponseModel.fromJson(cachedData);
      onDataReceived(data: cachedFooter, isFromCache: true);
    } else {
      print('📦 [FooterRepository] No cache found');
    }

    // 2. Fetch from API in background
    try {
      final headers = await _getHeadersWithToken();
      print('📦 [FooterRepository] Calling API: ${ApiEndpoints.footerGetAll}');

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.footerGetAll,
        queryParameters: {'includeInactive': includeInactive},
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print(
        '📦 [FooterRepository] API response: success=${response.success}, hasData=${response.data != null}',
      );

      if (response.success && response.data != null) {
        // ✅ Unwrap: Server trả về {"code": 1000, "data": {...FooterResponse...}}
        // response.data = toàn bộ JSON wrapper
        // response.data['data'] = FooterResponse thực sự
        final rawData = response.data!;
        final footerData = rawData['data'] as Map<String, dynamic>?;

        if (footerData == null) {
          print('📦 [FooterRepository] No footer data in response');
          throw Exception('Không có dữ liệu footer từ server');
        }

        final apiFooter = FooterResponseModel.fromJson(footerData);
        print(
          '📦 [FooterRepository] Parsed ${apiFooter.sections.length} sections from API',
        );

        // 3. So sánh data mới với cache
        final isDataChanged =
            cachedData == null ||
            jsonEncode(cachedData) != jsonEncode(footerData);

        if (isDataChanged) {
          print(
            '📦 [FooterRepository] Data changed, updating cache and emitting fresh data',
          );
          // 4. Update cache (lưu footerData, không lưu wrapper)
          await _cacheManager.set(cacheKey, footerData, CachePolicy.footer);

          // 5. Emit fresh data
          onDataReceived(data: apiFooter, isFromCache: false);
        } else {
          print('📦 [FooterRepository] Data unchanged, skip emit');
        }

        return apiFooter;
      } else {
        print('📦 [FooterRepository] API failed: ${response.message}');
        throw Exception(response.message ?? 'Lỗi khi tải footer');
      }
    } catch (e) {
      print('📦 [FooterRepository] Error: $e');
      // Nếu có lỗi và có cache → return cache
      if (cachedData != null) {
        return FooterResponseModel.fromJson(cachedData);
      }
      rethrow;
    }
  }

  @override
  Future<FooterBulkUpdateResponse> bulkUpdate(
    FooterBulkUpdateRequest request,
  ) async {
    try {
      final headers = await _getHeadersWithToken();
      print(
        '📦 [FooterRepository] bulkUpdate: ${request.sections.length} sections',
      );

      final response = await _apiClient.put<Map<String, dynamic>>(
        ApiEndpoints.footerBulkUpdate,
        data: request.toJson(),
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print(
        '📦 [FooterRepository] bulkUpdate response: success=${response.success}',
      );

      if (response.success && response.data != null) {
        // ✅ Unwrap: Server trả về {"code": 1000, "data": {...FooterBulkUpdateResponse...}}
        final rawData = response.data!;
        final updateData = rawData['data'] as Map<String, dynamic>?;

        if (updateData == null) {
          print('📦 [FooterRepository] No update data in response');
          throw Exception('Không có dữ liệu phản hồi từ server');
        }

        print('📦 [FooterRepository] bulkUpdate success: $updateData');

        // ✅ SWR Pattern: KHÔNG clear cache, để loadFooter() tự fetch lại
        // → loadFooter() sẽ fetch API → compare → update cache nếu có thay đổi
        return FooterBulkUpdateResponse.fromJson(updateData);
      } else {
        print('📦 [FooterRepository] bulkUpdate failed: ${response.message}');
        throw Exception(response.message ?? 'Lỗi khi cập nhật footer');
      }
    } catch (e) {
      print('📦 [FooterRepository] bulkUpdate error: $e');
      rethrow;
    }
  }

  @override
  Future<void> clearCache() async {
    await _cacheManager.clearAll();
  }

  @override
  Future<void> clearFooterCache() async {
    // Clear all footer-related cache keys
    await _cacheManager.deleteByPattern('footer_');
  }
}
