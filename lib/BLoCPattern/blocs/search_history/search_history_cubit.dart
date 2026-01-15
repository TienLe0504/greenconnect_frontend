import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/search_history/search_history_repository.dart';
import 'package:green_connect/BLoCPattern/core/requests/search_history/save_search_history_request.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/auth/jwt_helper.dart';
import 'search_history_state.dart';

/// 🔍 Search History Cubit
/// ✅ Kiểm tra authentication bằng cách:
/// 1. Lấy access token từ AuthCacheService (SecureStorage)
/// 2. Decode token bằng JwtHelper để lấy danh sách roles
/// 3. Kiểm tra roles có chứa 'CUSTOMER' không
class SearchHistoryCubit extends Cubit<SearchHistoryState> {
  final SearchHistoryRepository _repository;
  final AuthCacheService _authCache =
      AuthCacheService(); // ✅ Singleton instance

  SearchHistoryCubit({required SearchHistoryRepository repository})
    : _repository = repository,
      super(SearchHistoryInitial());

  /// 🔍 Helper: So sánh dữ liệu mới với cũ
  bool _isDataChanged(List<dynamic> oldData, List<dynamic> newData) {
    if (oldData.length != newData.length) return true;

    for (int i = 0; i < oldData.length; i++) {
      if (oldData[i].id != newData[i].id) return true;
      if (oldData[i].searchKeyword != newData[i].searchKeyword) return true;
    }

    return false;
  }

  /// 🔍 Load recent searches với SWR pattern
  /// ⚠️ Chỉ load nếu user đã đăng nhập và là CUSTOMER
  Future<void> loadRecentSearches({bool forceRefresh = false}) async {
    print('🔍 [SearchHistoryCubit] loadRecentSearches called');

    // ✅ Bước 1: Lấy access token từ cache để kiểm tra đăng nhập
    final accessToken = await _authCache.getStoredAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      print('🚫 [SearchHistoryCubit] Not authenticated - Skip loading');
      emit(SearchHistoryLoaded(searches: [])); // Emit empty state
      return;
    }

    // ✅ Bước 2: Decode token để lấy danh sách roles
    final roles = JwtHelper.getRolesFromToken(accessToken);
    print('👤 [SearchHistoryCubit] Roles from token: $roles');

    // ✅ Bước 3: Kiểm tra nếu KHÔNG chứa role CUSTOMER → skip
    if (!roles.contains('CUSTOMER')) {
      print(
        '🚫 [SearchHistoryCubit] Roles: $roles - Not CUSTOMER - Skip loading',
      );
      emit(SearchHistoryLoaded(searches: [])); // Emit empty state
      return;
    }

    print('✅ [SearchHistoryCubit] User is CUSTOMER - Proceeding to load');

    // ✅ SWR PATTERN: Nếu đã có data (cache), LUÔN giữ và refresh background
    // ⚠️ Không quan tâm forceRefresh, chỉ cần có data là giữ (tránh skeleton)
    if (state is SearchHistoryLoaded) {
      final currentState = state as SearchHistoryLoaded;

      print(
        '💾 [SearchHistoryCubit] Cache hit: ${currentState.searches.length} items (forceRefresh=$forceRefresh)',
      );

      // Emit state với isRefreshing = true (không hiện skeleton)
      emit(
        SearchHistoryLoaded(
          searches: currentState.searches,
          isRefreshing: true,
        ),
      );

      try {
        final searches = await _repository.getRecentSearches();
        print(
          '✅ [SearchHistoryCubit] Background refresh: ${searches.length} items',
        );

        // ✅ So sánh dữ liệu mới với cũ
        final hasChanges = _isDataChanged(currentState.searches, searches);

        if (hasChanges) {
          print('🔄 [SearchHistoryCubit] Data changed, emit new state');
          emit(SearchHistoryLoaded(searches: searches, isRefreshing: false));
        } else {
          print('✅ [SearchHistoryCubit] Data unchanged, keep current state');
          emit(
            SearchHistoryLoaded(
              searches: currentState.searches,
              isRefreshing: false,
            ),
          );
        }
      } catch (e) {
        print('❌ [SearchHistoryCubit] Background refresh error: $e');
        // Nếu lỗi, giữ nguyên data cũ
        emit(
          SearchHistoryLoaded(
            searches: currentState.searches,
            isRefreshing: false,
          ),
        );
      }
      return;
    }

    // ✅ KHÔNG CÓ CACHE: Hiển thị loading skeleton
    print('🔄 [SearchHistoryCubit] Cache miss: Show loading skeleton');
    emit(SearchHistoryLoading());

    try {
      final searches = await _repository.getRecentSearches();
      print('✅ [SearchHistoryCubit] Initial load: ${searches.length} searches');

      emit(SearchHistoryLoaded(searches: searches));
    } catch (e) {
      print('❌ [SearchHistoryCubit] Initial load error: $e');

      emit(SearchHistoryError(message: e.toString(), cachedData: null));
    }
  }

  /// 💾 Save search history (và refresh list sau khi save)
  /// ⚠️ Chỉ save nếu user đã đăng nhập và là CUSTOMER
  Future<void> saveSearchHistory(String keyword) async {
    print('💾 [SearchHistoryCubit] Saving keyword: "$keyword"');

    try {
      // ✅ Bước 1: Lấy access token từ cache để kiểm tra đăng nhập
      final accessToken = await _authCache.getStoredAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        print('🚫 [SearchHistoryCubit] Not authenticated - Skip saving');
        return;
      }

      // ✅ Bước 2: Decode token để lấy danh sách roles
      final roles = JwtHelper.getRolesFromToken(accessToken);
      print('👤 [SearchHistoryCubit] Roles from token: $roles');

      // ✅ Bước 3: Kiểm tra nếu KHÔNG chứa role CUSTOMER → skip
      if (!roles.contains('CUSTOMER')) {
        print(
          '🚫 [SearchHistoryCubit] Roles: $roles - Not CUSTOMER - Skip saving',
        );
        return;
      }

      print('✅ [SearchHistoryCubit] User is CUSTOMER - Proceeding to save');

      // ✅ User là CUSTOMER → Tiến hành save
      final request = SaveSearchHistoryRequest(searchKeyword: keyword);
      await _repository.saveSearchHistory(request);

      print('✅ [SearchHistoryCubit] Saved successfully');

      // Refresh list để hiển thị keyword mới
      await loadRecentSearches(forceRefresh: true);
    } catch (e) {
      print('❌ [SearchHistoryCubit] Save error: $e');
      // Không emit error state, chỉ log
    }
  }

  /// 🗑️ Delete một search history với Optimistic Update
  Future<void> deleteSearchHistory(String searchHistoryId) async {
    print('🗑️ [SearchHistoryCubit] Deleting ID: $searchHistoryId');

    // Lấy current state
    if (state is! SearchHistoryLoaded) return;

    final currentState = state as SearchHistoryLoaded;

    // ✅ OPTIMISTIC UPDATE: Xóa item khỏi UI ngay lập tức
    final updatedSearches = currentState.searches
        .where((search) => search.id != searchHistoryId)
        .toList();

    emit(SearchHistoryLoaded(searches: updatedSearches));
    print('✅ [SearchHistoryCubit] Optimistic update: Removed from UI');

    try {
      // Gọi API trong background
      await _repository.deleteSearchHistory(searchHistoryId);
      print('✅ [SearchHistoryCubit] API: Deleted successfully');

      // ✅ Refresh để đồng bộ với server (không hiện loading)
      final searches = await _repository.getRecentSearches();
      emit(SearchHistoryLoaded(searches: searches));
    } catch (e) {
      print('❌ [SearchHistoryCubit] Delete error: $e');

      // ❌ Nếu API lỗi, khôi phục data cũ
      emit(SearchHistoryLoaded(searches: currentState.searches));
    }
  }

  /// 🗑️ Delete all search history
  Future<void> deleteAllSearchHistory() async {
    print('🗑️ [SearchHistoryCubit] Deleting all');

    if (state is! SearchHistoryLoaded) return;

    final currentState = state as SearchHistoryLoaded;

    try {
      await _repository.deleteAllSearchHistory();
      print('✅ [SearchHistoryCubit] Deleted all successfully');

      // Emit empty list
      emit(SearchHistoryLoaded(searches: []));
    } catch (e) {
      print('❌ [SearchHistoryCubit] Delete all error: $e');

      emit(
        SearchHistoryError(
          message: e.toString(),
          cachedData: currentState.searches,
        ),
      );
    }
  }

  /// 🔄 Refresh (pull-to-refresh)
  Future<void> refresh() async {
    await loadRecentSearches(forceRefresh: true);
  }
}
