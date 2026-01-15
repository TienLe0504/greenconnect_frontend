import 'package:green_connect/BLoCPattern/core/responses/search_history_response.dart';

/// 🔍 Search History State
abstract class SearchHistoryState {}

/// Initial state
class SearchHistoryInitial extends SearchHistoryState {}

/// Loading state (khi fetch lần đầu và chưa có cache)
class SearchHistoryLoading extends SearchHistoryState {}

/// Success state với dữ liệu
class SearchHistoryLoaded extends SearchHistoryState {
  final List<SearchHistoryResponse> searches;
  final bool isRefreshing; // true khi đang revalidate trong background

  SearchHistoryLoaded({required this.searches, this.isRefreshing = false});

  SearchHistoryLoaded copyWith({
    List<SearchHistoryResponse>? searches,
    bool? isRefreshing,
  }) {
    return SearchHistoryLoaded(
      searches: searches ?? this.searches,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}

/// Error state
class SearchHistoryError extends SearchHistoryState {
  final String message;
  final List<SearchHistoryResponse>? cachedData; // Có thể có cache cũ

  SearchHistoryError({required this.message, this.cachedData});
}

/// State khi đang save/delete (không ảnh hưởng UI chính)
class SearchHistoryActionLoading extends SearchHistoryState {
  final List<SearchHistoryResponse> currentSearches;

  SearchHistoryActionLoading({required this.currentSearches});
}
