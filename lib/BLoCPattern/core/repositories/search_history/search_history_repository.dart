import 'package:green_connect/BLoCPattern/core/requests/search_history/save_search_history_request.dart';
import 'package:green_connect/BLoCPattern/core/responses/search_history_response.dart';

/// 🔍 Search History Repository Interface
abstract class SearchHistoryRepository {
  /// Lưu lịch sử tìm kiếm
  Future<void> saveSearchHistory(SaveSearchHistoryRequest request);

  /// Lấy 3 lịch sử tìm kiếm mới nhất
  Future<List<SearchHistoryResponse>> getRecentSearches();

  /// Xóa 1 lịch sử tìm kiếm theo ID
  Future<void> deleteSearchHistory(String searchHistoryId);

  /// Xóa tất cả lịch sử tìm kiếm
  Future<void> deleteAllSearchHistory();
}
