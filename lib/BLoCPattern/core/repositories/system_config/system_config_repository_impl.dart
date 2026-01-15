// 📦 System Configuration Repository Implementation - SWR Pattern

import 'dart:convert';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/system_config/system_config_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/system_config/system_config_model.dart';

class SystemConfigRepositoryImpl implements SystemConfigRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;
  final AuthCacheService _authCache;

  SystemConfigRepositoryImpl({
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
  Future<SystemConfigResponse> getChatbotPromptWithCacheFirst({
    required OnSystemConfigDataReceived onDataReceived,
  }) async {
    const cacheKey = 'system_config_chatbot_prompt';
    print('🤖 [SystemConfigRepository] getChatbotPromptWithCacheFirst');

    // 1. Check cache - Emit cache data ngay lập tức
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );
    if (cachedData != null) {
      print('🤖 [SystemConfigRepository] Found cache data, emitting...');
      final cachedConfig = SystemConfigResponse.fromJson(cachedData);
      onDataReceived(data: cachedConfig, isFromCache: true);
    } else {
      print('🤖 [SystemConfigRepository] No cache found');
    }

    // 2. Fetch from API in background
    try {
      final headers = await _getHeadersWithToken();
      print(
        '🤖 [SystemConfigRepository] Calling API: ${ApiEndpoints.systemConfigGetChatbotPrompt}',
      );

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.systemConfigGetChatbotPrompt,
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print(
        '🤖 [SystemConfigRepository] API response: success=${response.success}',
      );

      if (response.success && response.data != null) {
        // ✅ Unwrap: Server trả về {"code": 1000, "message": "...", "data": {...}}
        final rawData = response.data!;
        final configData = rawData['data'] as Map<String, dynamic>?;

        if (configData == null) {
          print('🤖 [SystemConfigRepository] No config data in response');
          throw Exception('Không có dữ liệu cấu hình từ server');
        }

        final apiConfig = SystemConfigResponse.fromJson(configData);
        print('🤖 [SystemConfigRepository] Parsed config from API');

        // 3. So sánh data mới với cache
        final isDataChanged =
            cachedData == null ||
            jsonEncode(cachedData) != jsonEncode(configData);

        if (isDataChanged) {
          print(
            '🤖 [SystemConfigRepository] Data changed, updating cache and emitting fresh data',
          );
          // 4. Update cache
          await _cacheManager.set(cacheKey, configData, CachePolicy.footer);

          // 5. Emit fresh data
          onDataReceived(data: apiConfig, isFromCache: false);
        } else {
          print('🤖 [SystemConfigRepository] Data unchanged, skip emit');
        }

        return apiConfig;
      } else {
        print('🤖 [SystemConfigRepository] API failed: ${response.message}');
        throw Exception(response.message ?? 'Lỗi khi tải cấu hình');
      }
    } catch (e) {
      print('🤖 [SystemConfigRepository] Error: $e');
      // Nếu có lỗi và có cache → return cache
      if (cachedData != null) {
        return SystemConfigResponse.fromJson(cachedData);
      }
      rethrow;
    }
  }

  @override
  Future<SystemConfigResponse> updateChatbotPrompt(
    SystemConfigUpdateRequest request,
  ) async {
    try {
      final headers = await _getHeadersWithToken();
      print('🤖 [SystemConfigRepository] updateChatbotPrompt');

      final response = await _apiClient.put<Map<String, dynamic>>(
        ApiEndpoints.systemConfigUpdateChatbotPrompt,
        data: request.toJson(),
        headers: headers,
        fromJson: (data) => data as Map<String, dynamic>,
      );

      print(
        '🤖 [SystemConfigRepository] Update response: success=${response.success}',
      );

      if (response.success && response.data != null) {
        // ✅ Unwrap: Server trả về {"code": 1000, "message": "...", "data": {...}}
        final rawData = response.data!;
        final configData = rawData['data'] as Map<String, dynamic>?;

        if (configData == null) {
          print(
            '🤖 [SystemConfigRepository] No config data in update response',
          );
          throw Exception('Không có dữ liệu phản hồi từ server');
        }

        print('🤖 [SystemConfigRepository] Update success');

        // ✅ SWR Pattern: KHÔNG clear cache, để getChatbotPromptWithCacheFirst() tự fetch lại
        return SystemConfigResponse.fromJson(configData);
      } else {
        print('🤖 [SystemConfigRepository] Update failed: ${response.message}');
        throw Exception(response.message ?? 'Lỗi khi cập nhật cấu hình');
      }
    } catch (e) {
      print('🤖 [SystemConfigRepository] Update error: $e');
      rethrow;
    }
  }

  @override
  Future<void> clearCache() async {
    await _cacheManager.clearAll();
  }

  @override
  Future<void> clearChatbotPromptCache() async {
    await _cacheManager.deleteByPattern('system_config_');
  }
}
