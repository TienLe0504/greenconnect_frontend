import 'dart:convert';
import 'package:green_connect/BLoCPattern/common/error_handler.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/chat_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/models/chat/chat_message_model.dart';
import 'package:green_connect/BLoCPattern/core/models/chat/conversation_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/base_repository.dart';
import 'package:green_connect/BLoCPattern/core/requests/chat/chat_requests.dart';
import 'package:green_connect/BLoCPattern/core/responses/chat/chat_responses.dart';
import 'package:green_connect/BLoCPattern/core/responses/chat/conversation_response.dart';
import 'package:green_connect/BLoCPattern/core/services/chat_websocket_service.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';

import 'chat_callbacks.dart';
import 'chat_repository.dart';

/// 💬 Chat Repository Implementation
///
/// Kết hợp cả REST API, WebSocket và SWR caching
class ChatRepositoryImpl extends BaseRepository implements ChatRepository {
  final LoggerService _logger = LoggerService();
  late final ErrorHandler _errorHandler;
  final ChatWebSocketService _wsService = ChatWebSocketService();
  final ChatCacheService _cacheService = ChatCacheService();

  ChatRepositoryImpl({ApiClient? apiClient}) : super(apiClient: apiClient) {
    _errorHandler = ErrorHandler(logger: _logger, tag: 'CHAT_REPO');
  }

  /// 🔍 Lấy conversation của user theo email
  @override
  Future<ConversationResponse> getUserConversation(String email) async {
    _logger.info('🔍 [Get User Conversation] email: $email', 'CHAT_REPO');

    try {
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.conversationsEndpoints.userConversation(email),
      );

      final rawMap = _errorHandler.extractResponseMap(response);
      if (rawMap == null) {
        _logger.warning('No conversation found for user', 'CHAT_REPO');
        return ConversationResponse(); // Empty response
      }

      final code = rawMap['code'] as int? ?? response.statusCode ?? 5000;
      final message = rawMap['message'] as String? ?? '';

      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.warning(
          'No conversation - code: $code, message: $message',
          'CHAT_REPO',
        );
        return ConversationResponse(); // Empty response
      }

      final data = rawMap['data'] as Map<String, dynamic>?;
      if (data == null) {
        _logger.info('User has no conversation yet', 'CHAT_REPO');
        return ConversationResponse(); // Empty response
      }

      final conversationResponse = ConversationResponse.fromJson(data);
      _logger.success(
        '✅ Found conversation: ${conversationResponse.conversationId}',
        'CHAT_REPO',
      );
      return conversationResponse;
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Error getting user conversation',
        e,
        stackTrace,
        'CHAT_REPO',
      );
      return ConversationResponse(); // Return empty on error
    }
  }

  /// 🔍 Lấy conversation đang active của customer hiện tại
  @override
  Future<ConversationModel?> getActiveConversation() async {
    _logger.info('🔍 [Get Active Conversation]', 'CHAT_REPO');

    try {
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.conversationsEndpoints.active,
      );

      final rawMap = _errorHandler.extractResponseMap(response);
      if (rawMap == null) {
        _logger.warning('No active conversation found', 'CHAT_REPO');
        return null;
      }

      final code = rawMap['code'] as int? ?? response.statusCode ?? 5000;
      final message = rawMap['message'] as String? ?? '';

      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.warning(
          'No active conversation - code: $code, message: $message',
          'CHAT_REPO',
        );
        return null;
      }

      final data = rawMap['data'] as Map<String, dynamic>?;
      if (data == null) {
        _logger.info('No active conversation exists', 'CHAT_REPO');
        return null;
      }

      final conversation = ConversationModel.fromJson(data);
      _logger.success(
        '✅ Found active conversation: ${conversation.conversationId}',
        'CHAT_REPO',
      );
      return conversation;
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Error getting active conversation',
        e,
        stackTrace,
        'CHAT_REPO',
      );
      return null; // Không throw error - trả về null để cho phép tạo mới
    }
  }

  /// 🆕 Khách hàng bắt đầu cuộc trò chuyện mới
  @override
  Future<StartConversationResponse> startConversation(
    StartConversationRequest request,
  ) async {
    _logger.info(
      '🆕 [Start Conversation] Bắt đầu cuộc trò chuyện mới',
      'CHAT_REPO',
    );
    _logger.info(
      '📤 [Start Conversation] Request: ${request.toJson()}',
      'CHAT_REPO',
    );

    try {
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.conversationsEndpoints.startConversation,
        data: request.toJson(),
      );

      _logger.info(
        '📥 [Start Conversation] Response status: ${response.statusCode}',
        'CHAT_REPO',
      );

      final rawMap = _errorHandler.extractResponseMap(response);
      if (rawMap == null) {
        _logger.error(
          '❌ [Start Conversation] No response data from server',
          null,
          null,
          'CHAT_REPO',
        );
        throw Exception('Không nhận được dữ liệu từ server');
      }

      _logger.info(
        '📦 [Start Conversation] Response data: $rawMap',
        'CHAT_REPO',
      );

      final code = rawMap['code'] as int? ?? response.statusCode ?? 5000;
      final message = rawMap['message'] as String? ?? '';

      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server returned error - code: $code, message: $message',
          null,
          null,
          'CHAT_REPO',
        );

        // ⭐ Cung cấp error message chi tiết hơn
        String detailedError = message.isNotEmpty
            ? message
            : 'Lỗi không xác định';

        // Xử lý các mã lỗi phổ biến
        if (response.statusCode == 403) {
          detailedError =
              'Bạn không có quyền tạo cuộc trò chuyện. Vui lòng đăng nhập lại.';
        } else if (response.statusCode == 401) {
          detailedError = 'Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại.';
        } else if (response.statusCode == 500) {
          detailedError = 'Lỗi server. Vui lòng thử lại sau.';
        } else if (code == 5000) {
          detailedError =
              'Không thể kết nối với server. Vui lòng kiểm tra kết nối mạng.';
        }

        throw Exception(detailedError);
      }

      final data = rawMap['data'] as Map<String, dynamic>;
      final conversationResponse = StartConversationResponse.fromJson(data);

      _logger.success(
        '✅ Cuộc trò chuyện được tạo: ${conversationResponse.conversationId}',
        'CHAT_REPO',
      );
      return conversationResponse;
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Lỗi khi tạo cuộc trò chuyện',
        e,
        stackTrace,
        'CHAT_REPO',
      );
      rethrow;
    }
  }

  /// 📋 Lấy danh sách messages của conversation với SWR pattern
  @override
  Future<List<ChatMessageModel>> getConversationMessages({
    required String conversationId,
    int page = 0,
    int size = 20,
    OnMessagesDataReceived? onDataReceived,
  }) async {
    _logger.info(
      '📋 [Get Messages] conversationId: $conversationId, page: $page (SWR)',
      'CHAT_REPO',
    );

    // 1️⃣ Check cache
    if (_cacheService.hasValidMessages(conversationId, page)) {
      final cached = await _cacheService.getMessages(conversationId, page);
      if (cached != null) {
        final messages = _parseMessagesFromCache(cached);
        _logger.success(
          '💾 [Cache Hit] ${messages.length} messages từ cache',
          'CHAT_REPO',
        );

        // Emit cache data
        onDataReceived?.call(messages, true);

        // Revalidate in background
        _revalidateMessages(conversationId, page, size, cached, onDataReceived);
        return messages;
      }
    }

    // 2️⃣ Cache miss - fetch from server
    _logger.info('🌐 [Cache Miss] Fetching messages from server', 'CHAT_REPO');
    return await _fetchMessagesFromServer(
      conversationId: conversationId,
      page: page,
      size: size,
      onDataReceived: onDataReceived,
    );
  }

  /// 📋 Lấy danh sách tất cả conversations (Admin/Support) với SWR
  @override
  Future<List<ConversationModel>> getAllConversations({
    int page = 0,
    int size = 20,
    OnConversationsDataReceived? onDataReceived,
  }) async {
    _logger.info('📋 [Get All Conversations] page: $page (SWR)', 'CHAT_REPO');

    final params = {'prefix': 'all', 'page': page, 'size': size};

    // 1️⃣ Check cache
    if (_cacheService.hasValidConversations(params)) {
      final cached = await _cacheService.getConversations(params);
      if (cached != null) {
        final conversations = _parseConversationsFromCache(cached);
        _logger.success(
          '💾 [Cache Hit] ${conversations.length} conversations từ cache',
          'CHAT_REPO',
        );

        onDataReceived?.call(conversations, true);
        _revalidateConversations(params, cached, onDataReceived);
        return conversations;
      }
    }

    // 2️⃣ Cache miss
    _logger.info('🌐 [Cache Miss] Fetching from server', 'CHAT_REPO');
    return await _fetchConversationsFromServer(
      endpoint: ApiEndpoints.conversationsEndpoints.getAll,
      params: params,
      queryParams: {'page': page, 'size': size},
      onDataReceived: onDataReceived,
    );
  }

  /// 📋 Lấy conversations theo status với SWR
  @override
  Future<List<ConversationModel>> getConversationsByStatus({
    required String status,
    int page = 0,
    int size = 20,
    OnConversationsDataReceived? onDataReceived,
  }) async {
    _logger.info(
      '📋 [Get By Status] status: $status, page: $page (SWR)',
      'CHAT_REPO',
    );

    final params = {
      'prefix': 'status',
      'status': status,
      'page': page,
      'size': size,
    };

    if (_cacheService.hasValidConversations(params)) {
      final cached = await _cacheService.getConversations(params);
      if (cached != null) {
        final conversations = _parseConversationsFromCache(cached);
        _logger.success(
          '💾 [Cache Hit] ${conversations.length} conversations',
          'CHAT_REPO',
        );

        onDataReceived?.call(conversations, true);
        _revalidateConversations(params, cached, onDataReceived);
        return conversations;
      }
    }

    return await _fetchConversationsFromServer(
      endpoint: ApiEndpoints.conversationsEndpoints.byStatus(status),
      params: params,
      queryParams: {'page': page, 'size': size},
      onDataReceived: onDataReceived,
    );
  }

  /// 📋 Lấy conversations của customer hiện tại với SWR
  @override
  Future<List<ConversationModel>> getMyConversations({
    int page = 0,
    int size = 20,
    OnConversationsDataReceived? onDataReceived,
  }) async {
    _logger.info('📋 [Get My Conversations] page: $page (SWR)', 'CHAT_REPO');

    final params = {'prefix': 'my', 'page': page, 'size': size};

    if (_cacheService.hasValidConversations(params)) {
      final cached = await _cacheService.getConversations(params);
      if (cached != null) {
        final conversations = _parseConversationsFromCache(cached);
        _logger.success(
          '💾 [Cache Hit] ${conversations.length} my conversations',
          'CHAT_REPO',
        );

        onDataReceived?.call(conversations, true);
        _revalidateConversations(params, cached, onDataReceived);
        return conversations;
      }
    }

    return await _fetchConversationsFromServer(
      endpoint: ApiEndpoints.conversationsEndpoints.my,
      params: params,
      queryParams: {'page': page, 'size': size},
      onDataReceived: onDataReceived,
    );
  }

  /// 📋 Lấy conversations được assign với SWR
  @override
  Future<List<ConversationModel>> getAssignedConversations({
    int page = 0,
    int size = 20,
    OnConversationsDataReceived? onDataReceived,
  }) async {
    _logger.info(
      '📋 [Get Assigned Conversations] page: $page (SWR)',
      'CHAT_REPO',
    );

    final params = {'prefix': 'assigned', 'page': page, 'size': size};

    if (_cacheService.hasValidConversations(params)) {
      final cached = await _cacheService.getConversations(params);
      if (cached != null) {
        final conversations = _parseConversationsFromCache(cached);
        _logger.success(
          '💾 [Cache Hit] ${conversations.length} assigned conversations',
          'CHAT_REPO',
        );

        onDataReceived?.call(conversations, true);
        _revalidateConversations(params, cached, onDataReceived);
        return conversations;
      }
    }

    return await _fetchConversationsFromServer(
      endpoint: ApiEndpoints.conversationsEndpoints.assigned,
      params: params,
      queryParams: {'page': page, 'size': size},
      onDataReceived: onDataReceived,
    );
  }

  // ==================== SWR HELPER METHODS ====================

  /// 🔄 Revalidate messages in background
  Future<void> _revalidateMessages(
    String conversationId,
    int page,
    int size,
    Map<String, dynamic> cachedData,
    OnMessagesDataReceived? onDataReceived,
  ) async {
    try {
      final freshMessages = await _fetchMessagesFromServer(
        conversationId: conversationId,
        page: page,
        size: size,
        skipCache: true,
      );

      // Compare với cache
      final freshData = _messagesToCacheFormat(freshMessages);
      if (_hasDataChanged(cachedData, freshData)) {
        _logger.info('🔄 [Revalidate] Messages changed, updating', 'CHAT_REPO');
        onDataReceived?.call(freshMessages, false);
      } else {
        _logger.info('✅ [Revalidate] Messages unchanged', 'CHAT_REPO');
      }
    } catch (e, stackTrace) {
      _logger.error(
        '⚠️ [Revalidate] Failed but cache is valid',
        e,
        stackTrace,
        'CHAT_REPO',
      );
    }
  }

  /// 🔄 Revalidate conversations in background
  Future<void> _revalidateConversations(
    Map<String, dynamic> params,
    Map<String, dynamic> cachedData,
    OnConversationsDataReceived? onDataReceived,
  ) async {
    try {
      final endpoint = _getEndpointFromParams(params);
      final queryParams = {'page': params['page'], 'size': params['size']};

      final freshConversations = await _fetchConversationsFromServer(
        endpoint: endpoint,
        params: params,
        queryParams: queryParams,
        skipCache: true,
      );

      final freshData = _conversationsToCacheFormat(freshConversations);
      if (_hasDataChanged(cachedData, freshData)) {
        _logger.info(
          '🔄 [Revalidate] Conversations changed, updating',
          'CHAT_REPO',
        );
        onDataReceived?.call(freshConversations, false);
      } else {
        _logger.info('✅ [Revalidate] Conversations unchanged', 'CHAT_REPO');
      }
    } catch (e, stackTrace) {
      _logger.error(
        '⚠️ [Revalidate] Failed but cache is valid',
        e,
        stackTrace,
        'CHAT_REPO',
      );
    }
  }

  /// 🌐 Fetch messages from server
  Future<List<ChatMessageModel>> _fetchMessagesFromServer({
    required String conversationId,
    required int page,
    required int size,
    OnMessagesDataReceived? onDataReceived,
    bool skipCache = false,
  }) async {
    try {
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.conversationsEndpoints.messagesOf(conversationId),
        queryParameters: {'page': page, 'size': size},
      );

      final rawMap = _errorHandler.extractResponseMap(response);
      if (rawMap == null) {
        throw Exception('Không nhận được dữ liệu từ server');
      }

      final code = rawMap['code'] as int? ?? response.statusCode ?? 5000;
      final message = rawMap['message'] as String? ?? '';

      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server error - code: $code, message: $message',
          null,
          null,
          'CHAT_REPO',
        );
        throw Exception(message);
      }

      final pageData = rawMap['data'] as Map<String, dynamic>;
      final content = pageData['content'] as List<dynamic>;

      final messages = content
          .map(
            (json) => ChatMessageModel.fromJson(json as Map<String, dynamic>),
          )
          .toList();

      // Save to cache
      if (!skipCache) {
        final cacheData = _messagesToCacheFormat(messages);
        await _cacheService.setMessages(conversationId, page, cacheData);
        _logger.info(
          '💾 Saved ${messages.length} messages to cache',
          'CHAT_REPO',
        );
      }

      onDataReceived?.call(messages, false);
      return messages;
    } catch (e, stackTrace) {
      _logger.error('❌ Lỗi khi lấy messages', e, stackTrace, 'CHAT_REPO');
      rethrow;
    }
  }

  /// 🌐 Fetch conversations from server
  Future<List<ConversationModel>> _fetchConversationsFromServer({
    required String endpoint,
    required Map<String, dynamic> params,
    required Map<String, dynamic> queryParams,
    OnConversationsDataReceived? onDataReceived,
    bool skipCache = false,
  }) async {
    try {
      final response = await apiClient.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: queryParams,
      );

      final rawMap = _errorHandler.extractResponseMap(response);
      if (rawMap == null) {
        throw Exception('Không nhận được dữ liệu từ server');
      }

      final code = rawMap['code'] as int? ?? response.statusCode ?? 5000;
      final message = rawMap['message'] as String? ?? '';

      if (code != 1000 || !rawMap.containsKey('data')) {
        _logger.error(
          'Server error - code: $code, message: $message',
          null,
          null,
          'CHAT_REPO',
        );
        throw Exception(message);
      }

      final pageData = rawMap['data'] as Map<String, dynamic>;
      final content = pageData['content'] as List<dynamic>;

      final conversations = content
          .map(
            (json) => ConversationModel.fromJson(json as Map<String, dynamic>),
          )
          .toList();

      // Save to cache
      if (!skipCache) {
        final cacheData = _conversationsToCacheFormat(conversations);
        await _cacheService.setConversations(params, cacheData);
        _logger.info(
          '💾 Saved ${conversations.length} conversations to cache',
          'CHAT_REPO',
        );
      }

      onDataReceived?.call(conversations, false);
      return conversations;
    } catch (e, stackTrace) {
      _logger.error('❌ Lỗi khi lấy conversations', e, stackTrace, 'CHAT_REPO');
      rethrow;
    }
  }

  /// � Get endpoint from params
  String _getEndpointFromParams(Map<String, dynamic> params) {
    final prefix = params['prefix'] as String;
    switch (prefix) {
      case 'all':
        return ApiEndpoints.conversationsEndpoints.getAll;
      case 'my':
        return ApiEndpoints.conversationsEndpoints.my;
      case 'assigned':
        return ApiEndpoints.conversationsEndpoints.assigned;
      case 'status':
        final status = params['status'] as String;
        return ApiEndpoints.conversationsEndpoints.byStatus(status);
      default:
        throw Exception('Unknown prefix: $prefix');
    }
  }

  /// 📦 Convert messages to cache format (primitive Map)
  Map<String, dynamic> _messagesToCacheFormat(List<ChatMessageModel> messages) {
    return {
      'messages': messages.map((m) => m.toJson()).toList(),
      'count': messages.length,
    };
  }

  /// 📦 Convert conversations to cache format
  Map<String, dynamic> _conversationsToCacheFormat(
    List<ConversationModel> conversations,
  ) {
    return {
      'conversations': conversations.map((c) => c.toJson()).toList(),
      'count': conversations.length,
    };
  }

  /// 📖 Parse messages from cache
  List<ChatMessageModel> _parseMessagesFromCache(Map<String, dynamic> cached) {
    final messagesList = cached['messages'] as List<dynamic>;
    return messagesList
        .map((json) => ChatMessageModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// 📖 Parse conversations from cache
  List<ConversationModel> _parseConversationsFromCache(
    Map<String, dynamic> cached,
  ) {
    final conversationsList = cached['conversations'] as List<dynamic>;
    return conversationsList
        .map((json) => ConversationModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// ⚖️ Check if data has changed
  bool _hasDataChanged(
    Map<String, dynamic> cachedData,
    Map<String, dynamic> freshData,
  ) {
    try {
      final cachedJson = jsonEncode(cachedData);
      final freshJson = jsonEncode(freshData);
      return cachedJson != freshJson;
    } catch (e) {
      _logger.warning('⚠️ Error comparing data, assuming changed', 'CHAT_REPO');
      return true;
    }
  }

  // ==================== WEBSOCKET METHODS ====================

  @override
  Future<void> connectWebSocket() async {
    _logger.info('🔌 [Connect WebSocket]', 'CHAT_REPO');
    await _wsService.connect();
  }

  @override
  void disconnectWebSocket() {
    _logger.info('🔌 [Disconnect WebSocket]', 'CHAT_REPO');
    _wsService.disconnect();
  }

  @override
  void subscribeToConversation(String conversationId) {
    _logger.info('📥 [Subscribe] Conversation: $conversationId', 'CHAT_REPO');
    _wsService.subscribeToConversation(conversationId);
  }

  @override
  void unsubscribeFromConversation(String conversationId) {
    _logger.info('📤 [Unsubscribe] Conversation: $conversationId', 'CHAT_REPO');
    _wsService.unsubscribeFromConversation(conversationId);
  }

  @override
  void subscribeToAcks() {
    _logger.info('📥 [Subscribe] ACKs', 'CHAT_REPO');
    _wsService.subscribeToAcks();
  }

  @override
  void subscribeToErrors() {
    _logger.info('📥 [Subscribe] Errors', 'CHAT_REPO');
    _wsService.subscribeToErrors();
  }

  @override
  void subscribeToSupportNotifications() {
    _logger.info('📥 [Subscribe] Support Notifications', 'CHAT_REPO');
    _wsService.subscribeToSupportNotifications();
  }

  @override
  void sendMessage(String conversationId, SendMessageRequest request) {
    _logger.info(
      '📤 [Send Message] Conversation: $conversationId',
      'CHAT_REPO',
    );
    _wsService.sendMessage(conversationId, request.toJson());
  }

  @override
  Future<void> markConversationAsRead(String conversationId) async {
    _logger.info(
      '📖 [Mark Read - REST] Conversation: $conversationId',
      'CHAT_REPO',
    );

    try {
      final endpoint = ApiEndpoints.conversationsEndpoints.markRead(
        conversationId,
      );

      await apiClient.post<Map<String, dynamic>>(endpoint, data: {});

      _logger.success('✅ Marked conversation as read', 'CHAT_REPO');
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to mark conversation as read',
        e,
        stackTrace,
        'CHAT_REPO',
      );
      // Không throw error vì đây không phải critical operation
    }
  }

  @override
  void markConversationAsReadWebSocket(String conversationId) {
    _logger.info(
      '📖 [Mark Read - WebSocket] Conversation: $conversationId',
      'CHAT_REPO',
    );
    _wsService.markAsRead(conversationId);
  }

  @override
  Future<int> getUnreadCount(String conversationId) async {
    _logger.info(
      '📊 [Get Unread Count] Conversation: $conversationId',
      'CHAT_REPO',
    );

    try {
      final endpoint = ApiEndpoints.conversationsEndpoints.unreadCount(
        conversationId,
      );

      final response = await apiClient.get<Map<String, dynamic>>(endpoint);

      final rawMap = _errorHandler.extractResponseMap(response);
      if (rawMap == null) {
        _logger.warning('No unread count data', 'CHAT_REPO');
        return 0;
      }

      final code = rawMap['code'] as int? ?? response.statusCode ?? 5000;
      if (code != 1000) {
        _logger.warning(
          'Failed to get unread count: ${rawMap['message']}',
          'CHAT_REPO',
        );
        return 0;
      }

      final count = rawMap['data'] as int? ?? 0;
      _logger.success('✅ Unread count: $count', 'CHAT_REPO');

      return count;
    } catch (e, stackTrace) {
      _logger.error('❌ Failed to get unread count', e, stackTrace, 'CHAT_REPO');
      return 0;
    }
  }

  @override
  Stream<ChatMessageModel> get messageStream => _wsService.messageStream;

  @override
  Stream<ChatMessageModel> get ackStream => _wsService.ackStream;

  @override
  Stream<ChatMessageModel> get errorStream => _wsService.errorStream;

  @override
  Stream<bool> get connectionStream => _wsService.connectionStream;

  @override
  Stream<NewConversationNotification> get newConversationStream =>
      _wsService.newConversationStream;

  @override
  bool get isConnected => _wsService.isConnected;

  // ==================== BASE REPOSITORY METHODS ====================

  @override
  Future<void> refresh() async {
    _logger.info('🔄 [Refresh] Chat Repository', 'CHAT_REPO');

    // Clear all cache
    await _cacheService.clearAll();

    // Reconnect WebSocket if needed
    if (!_wsService.isConnected) {
      await connectWebSocket();
    }
  }

  @override
  Future<void> clearCache() async {
    _logger.info('🧹 [Clear Cache] Chat Repository', 'CHAT_REPO');

    // Clear all chat cache
    await _cacheService.clearAll();

    // Disconnect WebSocket
    disconnectWebSocket();
  }
}
