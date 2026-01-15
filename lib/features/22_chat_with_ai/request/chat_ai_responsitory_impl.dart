import 'dart:convert';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'chat_ai_repositori.dart';

class AiChatRepositoryImpl implements AiChatRepository {
  final ApiClient _apiClient = ApiClient();
  final CacheManager _cacheManager = CacheManager();

  @override
  Future<Map<String, dynamic>> sendMessage({required String userQuery}) async {
    // CHỈ GỬI userQuery! Backend tự động xử lý userId từ JWT
    final response = await _apiClient.post(
      AiChatEndpoints.ask,
      data: {'userQuery': userQuery},
    );

    if (!response.success || response.data == null) {
      throw Exception(response.message ?? 'Gửi tin nhắn thất bại');
    }

    // Backend response trực tiếp: {sessionId, botMessage, products}
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> loadChatHistoryWithCacheFirst({
    required int page,
    required int size,
    required OnChatHistoryDataReceived onDataReceived,
  }) async {
    // Generate cache key
    final cacheKey = 'ai_chat_history_page_${page}_size_$size';

    // Step 1: Try to get from cache
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        // Emit cached data immediately
        onDataReceived(cachedData, isFromCache: true);
        print('📦 [AiChatRepo] Loaded history from cache (page $page)');
      } catch (e) {
        print('⚠️ [AiChatRepo] Cache corrupted: $e');
        // Cache corrupted, continue to API
      }
    }

    // Step 2: Fetch from API in background
    final response = await _apiClient.get(
      AiChatEndpoints.history,
      queryParameters: {'page': page, 'size': size},
    );

    if (!response.success || response.data == null) {
      // If API fails and we have cache, return cached data
      if (cachedData != null) {
        return cachedData;
      }
      throw Exception(response.message ?? 'Không thể tải lịch sử chat');
    }

    final newData = response.data as Map<String, dynamic>;

    // Step 3: Compare with cache
    if (cachedData == null || jsonEncode(newData) != jsonEncode(cachedData)) {
      // Data changed, update cache and emit
      await _cacheManager.set(cacheKey, newData, CachePolicy.messages);
      onDataReceived(newData, isFromCache: false);
      print('🔄 [AiChatRepo] Updated history from API (page $page)');
    } else {
      print('✅ [AiChatRepo] Cache up-to-date (page $page)');
    }

    return newData;
  }
}
