import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/ai_message_model.dart';
import 'ai_chat_state.dart';
import '../request/chat_ai_repositori.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/ai_chat_cache_service.dart';

/// Cubit quản lý AI Chat với SWR Pattern + State Persistence
/// Backend tự động lấy userId từ JWT token
/// Frontend CHỈ CẦN gửi userQuery!
class AiChatCubit extends Cubit<AiChatState> {
  final AiChatRepository _repository;
  final AiChatCacheService _cacheService = AiChatCacheService();

  String? _currentSessionId;
  int _currentPage = 0;
  static const int _pageSize = 20; // 20 tin nhắn/page (chuẩn)

  AiChatCubit({required AiChatRepository repository})
    : _repository = repository,
      super(AiChatInitial());

  /// Load initial messages (lịch sử chat gần đây)
  /// Backend tự động lấy userId từ JWT token
  Future<void> loadMessages() async {
    // 1. Nếu đã có messages trong state hiện tại → không cần load lại
    if (state is AiChatLoaded) {
      final currentState = state as AiChatLoaded;
      if (currentState.messages.isNotEmpty) {
        print(
          '✅ Đã có ${currentState.messages.length} tin nhắn trong state - Bỏ qua load API',
        );
        return;
      }
    }

    // 2. Kiểm tra cache trước (nếu đã có session)
    if (_currentSessionId != null) {
      final cachedPage0 = _cacheService.getCachedMessages(
        sessionId: _currentSessionId!,
        page: 0,
      );

      if (cachedPage0 != null && cachedPage0.isNotEmpty) {
        final sessionState = _cacheService.getSessionState(_currentSessionId!);
        final hasMore = sessionState?['hasMoreHistory'] as bool? ?? false;

        emit(AiChatLoaded(messages: cachedPage0, hasMoreHistory: hasMore));
        print('📦 Loaded ${cachedPage0.length} messages from cache');
        return;
      }
    }

    // 3. Không có cache → Load page 0 với SWR
    emit(AiChatLoadingHistory());
    _currentPage = 0;

    try {
      // Repository sẽ gọi callback này 2 lần:
      //    - Lần 1: Cache data (isFromCache=true) - NGAY LẬP TỨC
      //    - Lần 2: API data (isFromCache=false) - SAU KHI API XONG
      await _repository.loadChatHistoryWithCacheFirst(
        page: 0,
        size: _pageSize,
        onDataReceived: (data, {required isFromCache}) {
          _handleHistoryDataReceived(data, isFromCache: isFromCache);
        },
      );
    } catch (e) {
      print('❌ Error loading messages: $e');
      emit(AiChatError('Không thể tải tin nhắn: ${e.toString()}', []));
    }
  }

  /// Xử lý data nhận được từ repository (cache hoặc API)
  Future<void> _handleHistoryDataReceived(
    Map<String, dynamic> data, {
    required bool isFromCache,
  }) async {
    print('[AiChatCubit] Received data (fromCache=$isFromCache)');

    // Update sessionId từ response
    _currentSessionId = data['sessionId'] as String?;

    final messagesList = data['messages'] as List;
    final messages = messagesList
        .map((m) => AiChatMessage.fromJson(m))
        .toList();

    // Nếu không có tin nhắn nào -> Lần đầu chat, hiện welcome message
    if (messages.isEmpty) {
      print('🎉 Lần đầu chat - Hiện tin nhắn chào');

      final welcomeMessage = AiChatMessage(
        id: 'welcome_${DateTime.now().millisecondsSinceEpoch}',
        content:
            'Xin chào! Tôi là AI trợ lý của GreenConnect. Bạn có thể hỏi tôi về thông tin sản phẩm nào bạn cần! 🌿',
        isUser: false,
        timestamp: DateTime.now(),
        status: AiMessageStatus.sent,
      );

      emit(AiChatLoaded(messages: [welcomeMessage], hasMoreHistory: false));
      return;
    }

    final totalPages = data['totalPages'] as int;
    final hasMore = _currentPage < totalPages - 1;

    emit(AiChatLoaded(messages: messages, hasMoreHistory: hasMore));
    print(
      '${isFromCache ? "📦" : "🔄"} Emitted ${messages.length} messages (page $_currentPage)',
    );

    // Lưu messages của page này vào cache riêng biệt
    if (_currentSessionId != null) {
      await _cacheService.cacheMessages(
        sessionId: _currentSessionId!,
        page: _currentPage,
        messages: messages,
      );
    }

    // Lưu state metadata (sessionId + currentPage + hasMore)
    _saveChatState(hasMoreHistory: hasMore);
  }

  /// Load more history (cuộn ngược lên load thêm) với SWR pattern
  Future<void> loadMoreHistory() async {
    final currentState = state;
    if (currentState is! AiChatLoaded ||
        currentState.isLoadingMore ||
        !currentState.hasMoreHistory ||
        _currentSessionId == null) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));
    final nextPage = _currentPage + 1;

    try {
      await _repository.loadChatHistoryWithCacheFirst(
        page: nextPage,
        size: _pageSize,
        onDataReceived: (data, {required isFromCache}) async {
          final messagesList = data['messages'] as List;
          final olderMessages = messagesList
              .map((m) => AiChatMessage.fromJson(m))
              .toList();

          final totalPages = data['totalPages'] as int;
          final hasMore = nextPage < totalPages - 1;

          // Cập nhật currentPage
          _currentPage = nextPage;

          final allMessages = [...olderMessages, ...currentState.messages];

          emit(
            AiChatLoaded(
              messages: allMessages,
              hasMoreHistory: hasMore,
              isLoadingMore: false,
            ),
          );

          print(
            '${isFromCache ? "📦" : "🔄"} Loaded page $_currentPage (${olderMessages.length} messages)',
          );

          // Lưu messages của page mới vào cache riêng biệt
          if (_currentSessionId != null) {
            await _cacheService.cacheMessages(
              sessionId: _currentSessionId!,
              page: _currentPage,
              messages: olderMessages,
            );
          }

          // Lưu state metadata mới
          _saveChatState(hasMoreHistory: hasMore);
        },
      );
    } catch (e) {
      // Không rollback page, giữ nguyên
      emit(currentState.copyWith(isLoadingMore: false));
      print('❌ Error loading page $nextPage: $e');
    }
  }

  /// Send message (optimistic update)
  /// Backend tự động lấy userId từ JWT token
  Future<void> sendMessage(String content) async {
    final currentState = state;
    List<AiChatMessage> currentMessages = [];

    if (currentState is AiChatLoaded) {
      currentMessages = currentState.messages;
    }

    // Tạo tin nhắn user (optimistic)
    final userMessage = AiChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      isUser: true,
      timestamp: DateTime.now(),
      status: AiMessageStatus.pending,
    );

    // Tạo tin nhắn bot placeholder (typing indicator)
    final botMessage = AiChatMessage(
      id: 'bot_${DateTime.now().millisecondsSinceEpoch}',
      content: '...', // Typing indicator
      isUser: false,
      timestamp: DateTime.now(),
      status: AiMessageStatus.pending,
    );

    // Emit optimistic state
    emit(
      AiChatLoaded(
        messages: [...currentMessages, userMessage, botMessage],
        hasMoreHistory: currentState is AiChatLoaded
            ? currentState.hasMoreHistory
            : false,
      ),
    );

    try {
      // Gửi tin nhắn (CHỈ GỬI userQuery!)
      final response = await _repository.sendMessage(userQuery: content);

      // Lưu sessionId nếu là chat mới
      final newSessionId = response['sessionId'] as String;
      if (_currentSessionId == null) {
        _currentSessionId = newSessionId;
      }

      // Tạo bot response thật
      final botContent = response['botMessage'] as String;
      final productsData = response['products'] as List?;
      final products = productsData
          ?.map((p) => AiProductSuggestion.fromJson(p))
          .toList();

      final realBotMessage = AiChatMessage(
        id: 'bot_${DateTime.now().millisecondsSinceEpoch}',
        content: botContent,
        isUser: false,
        timestamp: DateTime.now(),
        status: AiMessageStatus.sent,
        suggestedProducts: products,
      );

      // Update với response thật
      final updatedUserMessage = userMessage.copyWith(
        status: AiMessageStatus.sent,
      );

      final updatedMessages = [
        ...currentMessages,
        updatedUserMessage,
        realBotMessage,
      ];

      final hasMore = currentState is AiChatLoaded
          ? currentState.hasMoreHistory
          : false;

      emit(AiChatLoaded(messages: updatedMessages, hasMoreHistory: hasMore));

      // Lưu state mới vào cache ngay lập tức
      // Lưu 20 tin nhắn MỚI NHẤT vào page 0
      _currentPage = 0;
      if (_currentSessionId != null) {
        // Lấy 20 tin mới nhất để lưu vào page 0
        final latestMessages = updatedMessages.length > _pageSize
            ? updatedMessages.sublist(updatedMessages.length - _pageSize)
            : updatedMessages;

        await _cacheService.cacheMessages(
          sessionId: _currentSessionId!,
          page: 0,
          messages: latestMessages,
        );

        _saveChatState(hasMoreHistory: hasMore);
        print('💾 Cached ${latestMessages.length} latest messages to page 0');
      }
    } catch (e) {
      // Mark user message as failed
      final failedUserMessage = userMessage.copyWith(
        status: AiMessageStatus.failed,
      );
      final updatedMessages = [...currentMessages, failedUserMessage];

      // Remove bot placeholder
      emit(AiChatError('Gửi tin nhắn thất bại: $e', updatedMessages));
    }
  }

  /// Retry failed message
  Future<void> retryMessage(String messageId) async {
    final currentState = state;
    if (currentState is! AiChatLoaded && currentState is! AiChatError) {
      return;
    }

    final currentMessages = currentState is AiChatLoaded
        ? currentState.messages
        : (currentState as AiChatError).messages;

    final failedMessage = currentMessages.firstWhere(
      (m) => m.id == messageId,
      orElse: () => throw Exception('Message not found'),
    );

    if (failedMessage.status != AiMessageStatus.failed) {
      return;
    }

    // Remove failed message and resend
    final messagesWithoutFailed = currentMessages
        .where((m) => m.id != messageId)
        .toList();

    emit(
      AiChatLoaded(
        messages: messagesWithoutFailed,
        hasMoreHistory: currentState is AiChatLoaded
            ? currentState.hasMoreHistory
            : false,
      ),
    );

    await sendMessage(failedMessage.content);
  }

  /// Lưu chat state metadata vào cache (không lưu messages - messages lưu riêng từng page)
  void _saveChatState({required bool hasMoreHistory}) {
    if (_currentSessionId == null) return;

    _cacheService.saveChatState(
      sessionId: _currentSessionId!,
      currentPage: _currentPage,
      hasMoreHistory: hasMoreHistory,
    );

    print(
      '💾 Saved state metadata: page $_currentPage, hasMore=$hasMoreHistory, session $_currentSessionId',
    );
  }

  /// 🗑️ Clear all cache and reset state (called on logout)
  void clearCache() {
    print('🗑️ [AiChatCubit] Clearing all cache and resetting state');

    // Clear cache service
    _cacheService.clearAllCache();

    // Reset state
    _currentSessionId = null;
    _currentPage = 0;

    // Emit initial state
    emit(AiChatInitial());

    print('✅ [AiChatCubit] Cache cleared successfully');
  }
}
