import 'package:green_connect/BLoCPattern/common/error_handler.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/repositories/base_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/search_history/search_history_repository.dart';
import 'package:green_connect/BLoCPattern/core/requests/search_history/save_search_history_request.dart';
import 'package:green_connect/BLoCPattern/core/responses/search_history_response.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';

/// 🔍 Search History Repository Implementation với SWR Pattern
class SearchHistoryRepositoryImpl extends BaseRepository
    implements SearchHistoryRepository {
  final CacheManager _cacheManager;
  final LoggerService _logger = LoggerService();
  late final ErrorHandler _errorHandler;

  static const String _cacheKey = 'search_history_recent';

  SearchHistoryRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
  }) : _cacheManager = cacheManager ?? CacheManager(),
       super(apiClient: apiClient) {
    _errorHandler = ErrorHandler(logger: _logger, tag: 'SEARCH_HISTORY');
  }

  /// 💾 Lưu lịch sử tìm kiếm
  @override
  Future<void> saveSearchHistory(SaveSearchHistoryRequest request) async {
    _logger.info(
      '💾 [SearchHistory] Lưu lịch sử: "${request.searchKeyword}"',
      'SEARCH_HISTORY',
    );

    try {
      final response = await apiClient.post(
        '/search-history',
        data: request.toJson(),
      );

      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Response data is null');
      }

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : int.tryParse(rawMap['code']?.toString() ?? '') ?? -1;

      if (code != 1000) {
        final message = rawMap['message'] as String? ?? 'Unknown error';
        _logger.error(
          '❌ [SearchHistory] Save failed: $message',
          'SEARCH_HISTORY',
        );
        throw Exception(message);
      }

      _logger.success('✅ [SearchHistory] Saved successfully', 'SEARCH_HISTORY');

      // Invalidate cache để force refresh lần sau
      await _cacheManager.delete(_cacheKey);
    } catch (e) {
      _logger.error('❌ [SearchHistory] Error saving: $e', 'SEARCH_HISTORY');
      rethrow;
    }
  }

  /// 🔍 Lấy 3 lịch sử tìm kiếm mới nhất với SWR
  @override
  Future<List<SearchHistoryResponse>> getRecentSearches() async {
    _logger.info(
      '🔍 [SearchHistory] Fetching recent searches',
      'SEARCH_HISTORY',
    );

    // 1. STALE: Đọc từ cache
    List<SearchHistoryResponse>? cachedData;
    try {
      final cachedList = _cacheManager.get<List<dynamic>>(
        _cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedList != null) {
        cachedData = cachedList
            .map(
              (item) =>
                  SearchHistoryResponse.fromJson(item as Map<String, dynamic>),
            )
            .toList();
        _logger.success(
          '✅ [SearchHistory] Cache HIT: ${cachedData.length} items',
          'SEARCH_HISTORY',
        );
      } else {
        _logger.info('❌ [SearchHistory] Cache MISS', 'SEARCH_HISTORY');
      }
    } catch (e) {
      _logger.warning(
        '⚠️ [SearchHistory] Cache read error: $e',
        'SEARCH_HISTORY',
      );
    }

    // 2. REVALIDATE: Gọi API trong background
    try {
      final response = await apiClient.get('/search-history/recent');

      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Response data is null');
      }

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : int.tryParse(rawMap['code']?.toString() ?? '') ?? -1;

      if (code != 1000) {
        final message = rawMap['message'] as String? ?? 'Unknown error';
        throw Exception(message);
      }

      final data = rawMap['data'];
      if (data == null) {
        throw Exception('Data is null');
      }

      final List<dynamic> dataList = data is List ? data : [];
      final freshData = dataList
          .map(
            (item) =>
                SearchHistoryResponse.fromJson(item as Map<String, dynamic>),
          )
          .toList();

      _logger.success(
        '✅ [SearchHistory] API SUCCESS: ${freshData.length} items',
        'SEARCH_HISTORY',
      );

      // 3. Cập nhật cache
      await _cacheManager.set(_cacheKey, dataList, CachePolicy.products);
      _logger.info('💾 [SearchHistory] Cache updated', 'SEARCH_HISTORY');

      return freshData;
    } catch (e) {
      _logger.error('❌ [SearchHistory] API error: $e', 'SEARCH_HISTORY');

      // 4. Nếu có cache, trả về cache
      if (cachedData != null) {
        _logger.info(
          '🔄 [SearchHistory] Returning stale cache',
          'SEARCH_HISTORY',
        );
        return cachedData;
      }

      // 5. Không có cache, throw error
      rethrow;
    }
  }

  /// 🗑️ Xóa 1 lịch sử tìm kiếm
  @override
  Future<void> deleteSearchHistory(String searchHistoryId) async {
    _logger.info(
      '🗑️ [SearchHistory] Deleting ID: $searchHistoryId',
      'SEARCH_HISTORY',
    );

    try {
      final response = await apiClient.delete(
        '/search-history/$searchHistoryId',
      );

      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Response data is null');
      }

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : int.tryParse(rawMap['code']?.toString() ?? '') ?? -1;

      if (code != 1000) {
        final message = rawMap['message'] as String? ?? 'Unknown error';
        throw Exception(message);
      }

      _logger.success(
        '✅ [SearchHistory] Deleted successfully',
        'SEARCH_HISTORY',
      );

      // Invalidate cache
      await _cacheManager.delete(_cacheKey);
    } catch (e) {
      _logger.error('❌ [SearchHistory] Delete error: $e', 'SEARCH_HISTORY');
      rethrow;
    }
  }

  /// 🗑️ Xóa tất cả lịch sử tìm kiếm
  @override
  Future<void> deleteAllSearchHistory() async {
    _logger.info('🗑️ [SearchHistory] Deleting all', 'SEARCH_HISTORY');

    try {
      final response = await apiClient.delete('/search-history/all');

      final rawMap = _errorHandler.extractResponseMap(response);

      if (rawMap == null) {
        throw Exception('Response data is null');
      }

      final code = rawMap['code'] is int
          ? rawMap['code'] as int
          : int.tryParse(rawMap['code']?.toString() ?? '') ?? -1;

      if (code != 1000) {
        final message = rawMap['message'] as String? ?? 'Unknown error';
        throw Exception(message);
      }

      _logger.success(
        '✅ [SearchHistory] All deleted successfully',
        'SEARCH_HISTORY',
      );

      // Invalidate cache
      await _cacheManager.delete(_cacheKey);
    } catch (e) {
      _logger.error('❌ [SearchHistory] Delete all error: $e', 'SEARCH_HISTORY');
      rethrow;
    }
  }

  @override
  Future<void> clearCache() async {
    await _cacheManager.delete(_cacheKey);
  }

  @override
  Future<void> refresh() async {
    await getRecentSearches();
  }
}
