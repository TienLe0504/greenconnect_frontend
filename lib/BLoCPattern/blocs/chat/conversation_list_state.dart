import '../../core/models/chat/conversation_model.dart';

/// 📋 Conversation List State
abstract class ConversationListState {
  const ConversationListState();
}

/// ⏳ Initial state
class ConversationListInitial extends ConversationListState {
  const ConversationListInitial();
}

/// 🔄 Loading state (lần đầu load)
class ConversationListLoading extends ConversationListState {
  const ConversationListLoading();
}

/// ✅ Loaded state
class ConversationListLoaded extends ConversationListState {
  final List<ConversationModel> conversations;
  final bool hasMoreData; // Còn data để load nữa không
  final bool isLoadingMore; // Đang load thêm (pagination)
  final String? error; // Error message (nếu có)
  final bool isSearching; // Đang ở chế độ search
  final String searchKeyword; // Từ khóa đang search
  final List<ConversationModel>?
  allConversationsCache; // Cache toàn bộ list khi search

  const ConversationListLoaded({
    required this.conversations,
    this.hasMoreData = true,
    this.isLoadingMore = false,
    this.error,
    this.isSearching = false,
    this.searchKeyword = '',
    this.allConversationsCache,
  });

  /// CopyWith để update state
  ConversationListLoaded copyWith({
    List<ConversationModel>? conversations,
    bool? hasMoreData,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
    bool? isSearching,
    String? searchKeyword,
    List<ConversationModel>? allConversationsCache,
  }) {
    return ConversationListLoaded(
      conversations: conversations ?? this.conversations,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      isSearching: isSearching ?? this.isSearching,
      searchKeyword: searchKeyword ?? this.searchKeyword,
      allConversationsCache:
          allConversationsCache ?? this.allConversationsCache,
    );
  }

  /// Helper methods
  bool get hasError => error != null;
  bool get isEmpty => conversations.isEmpty;
  int get count => conversations.length;
}

/// ❌ Error state
class ConversationListError extends ConversationListState {
  final String message;
  final Object? exception;
  final StackTrace? stackTrace;

  const ConversationListError({
    required this.message,
    this.exception,
    this.stackTrace,
  });
}

/// 🔄 Refreshing state (khi pull-to-refresh)
class ConversationListRefreshing extends ConversationListState {
  final List<ConversationModel> oldConversations;

  const ConversationListRefreshing(this.oldConversations);
}
