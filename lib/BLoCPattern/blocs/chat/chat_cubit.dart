import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/models/chat/chat_user_model.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/cache/services/chat_cache_service.dart';
import '../../core/models/chat/chat_message_model.dart';
import '../../core/models/chat/conversation_model.dart';
import '../../core/repositories/conversations/chat_repository.dart';
import '../../core/repositories/conversations/chat_repository_impl.dart';
import '../../core/requests/chat/chat_requests.dart';
import '../../core/services/logger_service.dart';
import '../../core/services/message_queue_service.dart';

import 'chat_state.dart';

/// 💬 Chat Cubit
///
/// Quản lý state của một conversation cụ thể
///
/// Lifecycle:
/// 1. startConversation() hoặc loadConversation() để khởi tạo
/// 2. subscribeToConversation() tự động được gọi để lắng nghe realtime
/// 3. sendMessage() để gửi tin nhắn
/// 4. loadMoreMessages() để pagination
/// 5. dispose() để cleanup và unsubscribe
///
/// Note: WebSocket connection được quản lý bởi AuthCubit (kết nối khi đăng nhập)
class ChatCubit extends Cubit<ChatState> {
  late final ChatRepository _repository;
  final LoggerService _logger = LoggerService();
  final MessageQueueService _queueService = MessageQueueService();
  final ChatCacheService _cacheService = ChatCacheService();

  // Subscriptions
  StreamSubscription<ChatMessageModel>? _messageSubscription;
  StreamSubscription<ChatMessageModel>? _ackSubscription;
  StreamSubscription<ChatMessageModel>? _errorSubscription;
  StreamSubscription<bool>? _connectionSubscription;
  StreamSubscription<List<PendingMessage>>? _queueSubscription;

  String? _currentConversationId;
  String? _currentUserId;
  String? _userRole; // ADMIN, CUSTOMER_SUPPORT, hoặc CUSTOMER
  String? _cachedEmail; // ⭐ Lưu email để tái sử dụng

  // ⭐ GETTERS để truy cập cached data từ bên ngoài
  String? get currentConversationId => _currentConversationId;
  String? get currentUserId => _currentUserId;
  String? get cachedEmail => _cachedEmail;

  /// ⭐ Kiểm tra đã có conversation cached chưa
  bool get hasConversation => _currentConversationId != null;

  /// ⭐ Kiểm tra đã có dữ liệu chat loaded chưa
  bool get hasCachedData => state is ChatLoaded;

  ChatCubit({ChatRepository? repository}) : super(const ChatInitial()) {
    // ✅ Sử dụng repository được truyền vào hoặc tạo mới
    _repository = repository ?? ChatRepositoryImpl();

    _logger.info('💬 [ChatCubit] Initialized', 'CHAT_CUBIT');

    // Setup message queue service
    _queueService.setRepository(_repository);

    // Listen to queue changes
    _queueSubscription = _queueService.pendingMessagesStream.listen(
      _handleQueueUpdate,
    );
  }

  /// 🔍 Khởi tạo chat với email user
  ///
  /// 1. Gọi API GET /conversations/user/{email} để lấy conversationId
  /// 2. Nếu có conversationId → load conversation đó
  /// 3. Nếu không có → giữ ChatInitial chờ tin nhắn đầu tiên
  ///
  /// ⭐ SILENT REFRESH: Nếu đã có dữ liệu, KHÔNG hiện loading, chỉ cập nhật ngầm
  Future<void> initializeChatWithEmail({
    required String email,
    required String userId,
  }) async {
    _logger.info(
      '🔍 [Initialize Chat] email: $email, userId: $userId',
      'CHAT_CUBIT',
    );
    _logger.info(
      '📊 [Cache Status] _currentConversationId: $_currentConversationId, state: ${state.runtimeType}',
      'CHAT_CUBIT',
    );

    // ⭐ Lưu email và userId ngay lập tức
    _cachedEmail = email;
    _currentUserId = userId;

    // ⭐ SILENT REFRESH: Kiểm tra đã có dữ liệu chưa
    // Ưu tiên: 1) state ChatLoaded, 2) có _currentConversationId cached
    final currentState = state;
    final bool hasLoadedState = currentState is ChatLoaded;
    final bool hasCachedConversationId = _currentConversationId != null;
    final bool shouldSilentRefresh = hasLoadedState || hasCachedConversationId;

    // ⭐ CHỈ emit ChatLoading khi CHƯA có dữ liệu nào
    if (!shouldSilentRefresh) {
      emit(const ChatLoading());
    } else {
      _logger.info(
        '🔄 [Silent Refresh] hasCachedConversationId: $hasCachedConversationId, hasLoadedState: $hasLoadedState',
        'CHAT_CUBIT',
      );
    }

    try {
      // ⭐ Nếu đã có cached conversationId và state loaded → dùng luôn, không gọi API
      if (hasCachedConversationId && hasLoadedState) {
        _logger.info(
          '✅ [Using Cached] conversationId: $_currentConversationId',
          'CHAT_CUBIT',
        );
        // Chỉ refresh messages ngầm
        await loadConversation(
          _currentConversationId!,
          userId,
          silentRefresh: true,
        );
        return;
      }

      // ✅ GỌI API LẤY CONVERSATION THEO EMAIL
      final conversationResponse = await _repository.getUserConversation(email);

      if (conversationResponse.hasConversation) {
        final conversationId = conversationResponse.conversationId!;

        // ⭐⭐⭐ QUAN TRỌNG: Lưu conversationId ngay lập tức vào cache
        _currentConversationId = conversationId;

        _logger.info(
          '✅ Found & CACHED conversationId: $conversationId',
          'CHAT_CUBIT',
        );

        // ⭐ Load conversation với flag silentRefresh nếu đã có dữ liệu
        await loadConversation(
          conversationId,
          userId,
          silentRefresh: shouldSilentRefresh,
        );
      } else {
        _logger.info(
          '📭 No existing conversation for $email, waiting for first message',
          'CHAT_CUBIT',
        );
        // ⭐ Chỉ emit ChatInitial nếu chưa có dữ liệu
        if (!shouldSilentRefresh) {
          emit(const ChatInitial());
        }
      }
    } catch (e, stackTrace) {
      _logger.error('❌ Failed to initialize chat', e, stackTrace, 'CHAT_CUBIT');
      // ⭐ Nếu đã có dữ liệu → giữ nguyên, không emit error
      if (!shouldSilentRefresh) {
        emit(const ChatInitial());
      }
    }
  }

  /// 🔍 Khởi tạo chat - tự động kiểm tra conversation hiện có (deprecated)
  ///
  /// Nếu user đã có conversation → load conversation đó
  /// Nếu chưa có → giữ trạng thái ChatInitial chờ tin nhắn đầu tiên
  @Deprecated('Use initializeChatWithEmail instead')
  Future<void> initializeChat(String userId) async {
    _logger.info('🔍 [Initialize Chat] userId: $userId', 'CHAT_CUBIT');

    // ⭐ SILENT REFRESH: Kiểm tra đã có dữ liệu chưa
    final currentState = state;
    final bool hasCachedData = currentState is ChatLoaded;

    if (!hasCachedData) {
      emit(const ChatLoading());
    }
    _currentUserId = userId;

    try {
      // Kiểm tra xem user đã có conversation chưa
      final existingConversation = await _repository.getActiveConversation();

      if (existingConversation != null) {
        _logger.info(
          '✅ Found existing conversation: ${existingConversation.conversationId}',
          'CHAT_CUBIT',
        );
        await loadConversation(
          existingConversation.conversationId,
          userId,
          silentRefresh: hasCachedData,
        );
      } else {
        _logger.info(
          '📭 No existing conversation, waiting for first message',
          'CHAT_CUBIT',
        );
        if (!hasCachedData) {
          emit(const ChatInitial());
        }
      }
    } catch (e, stackTrace) {
      _logger.error('❌ Failed to initialize chat', e, stackTrace, 'CHAT_CUBIT');
      // Nếu đã có dữ liệu → giữ nguyên, không emit error
      if (!hasCachedData) {
        emit(const ChatInitial());
      }
    }
  }

  /// 🆕 Khách hàng bắt đầu cuộc trò chuyện mới
  Future<void> startConversation({
    required String firstMessage,
    required String userId,
  }) async {
    _logger.info(
      '🆕 [Start Conversation] First message: $firstMessage',
      'CHAT_CUBIT',
    );

    emit(const ChatLoading());

    try {
      _currentUserId = userId;

      // Gọi API tạo conversation
      final request = StartConversationRequest(firstMessage: firstMessage);
      final response = await _repository.startConversation(request);

      _currentConversationId = response.conversationId;
      _logger.success(
        '✅ Conversation created: $_currentConversationId',
        'CHAT_CUBIT',
      );

      // Load messages của conversation
      await loadConversation(response.conversationId, userId);
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to start conversation',
        e,
        stackTrace,
        'CHAT_CUBIT',
      );

      // ⭐ Extract clean error message
      String errorMessage = e.toString();
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.substring('Exception: '.length);
      }

      emit(
        ChatError(message: errorMessage, exception: e, stackTrace: stackTrace),
      );
    }
  }

  /// 📋 Load conversation hiện có (customer đã có conversation)
  ///
  /// @param conversationId - ID của conversation
  /// @param userId - ID của user hiện tại
  /// @param userRole - Role của user (CUSTOMER, ADMIN, CUSTOMER_SUPPORT)
  /// @param silentRefresh - Nếu true, KHÔNG emit ChatLoading (dùng cho silent refresh)
  Future<void> loadConversation(
    String conversationId,
    String userId, {
    String userRole = 'CUSTOMER',
    bool silentRefresh = false,
  }) async {
    _logger.info(
      '📋 [Load Conversation] ID: $conversationId, silentRefresh: $silentRefresh',
      'CHAT_CUBIT',
    );

    // ⭐ SILENT REFRESH: Kiểm tra xem đã có dữ liệu của conversation này chưa
    final currentState = state;
    final bool hasCachedDataForSameConversation =
        currentState is ChatLoaded &&
        currentState.conversation.conversationId == conversationId;

    // ⭐ Kiểm tra ChatCubit có đang ACTIVE (đang lắng nghe WebSocket) không
    final bool isActivelyListening = _messageSubscription != null;

    // ⭐⭐⭐ TRÁNH LOAD TRÙNG KÊNH:
    // CHỈ skip reload khi:
    // 1. Đã có dữ liệu của đúng conversation này
    // 2. VÀ đang silentRefresh
    // 3. VÀ _currentConversationId đã khớp (đã subscribe WebSocket trước đó)
    // 4. VÀ đang ACTIVE lắng nghe (có _messageSubscription)
    //
    // Nếu không active → cần load từ cache vì có thể có tin nhắn mới
    // được thêm bởi ConversationListCubit khi ở trang khác
    if (hasCachedDataForSameConversation &&
        silentRefresh &&
        _currentConversationId == conversationId &&
        isActivelyListening) {
      _logger.info(
        '⏭️ [Skip Reload] Already active for: $conversationId, just re-subscribe',
        'CHAT_CUBIT',
      );
      // Chỉ cần đảm bảo WebSocket subscription hoạt động
      await subscribeToConversation();
      return;
    }

    // ⭐ Kiểm tra có bất kỳ dữ liệu chat nào không (bất kể conversation nào)
    final bool hasAnyCachedData = currentState is ChatLoaded;

    // ⭐ TUYỆT ĐỐI KHÔNG emit ChatLoading nếu:
    // 1. silentRefresh = true (được yêu cầu refresh ngầm)
    // 2. Hoặc đã có dữ liệu của cùng conversation
    // 3. Hoặc đã có dữ liệu bất kỳ và đang refresh
    final bool shouldShowLoading =
        !silentRefresh &&
        !hasCachedDataForSameConversation &&
        !hasAnyCachedData;

    if (shouldShowLoading) {
      emit(const ChatLoading());
    } else {
      _logger.info(
        '🔄 [Silent Refresh] Skipping loading indicator',
        'CHAT_CUBIT',
      );
    }

    try {
      _currentConversationId = conversationId;
      _currentUserId = userId;
      _userRole = userRole; // ⭐ Lưu role

      // ⭐⭐⭐ CRITICAL FIX: LƯU STATE GỐC TRƯỚC KHI LOAD
      // Để giữ lại tin nhắn pending/failed và tin nhắn WebSocket mới
      final List<ChatMessageModel> originalMessages = [];
      if (currentState is ChatLoaded &&
          currentState.conversation.conversationId == conversationId) {
        originalMessages.addAll(currentState.conversation.messages);
        _logger.info(
          '💾 [Saved Original State] ${originalMessages.length} messages (including pending/failed)',
          'CHAT_CUBIT',
        );
      }

      // Load messages với SWR callback để nhận fresh data
      final messages = await _repository.getConversationMessages(
        conversationId: conversationId,
        page: 0,
        size: 20,
        onDataReceived: (freshMessages, isFromCache) {
          // ✅ Nhận fresh data từ revalidation
          // ⭐⭐⭐ FIX: MERGE tin nhắn từ 3 nguồn:
          // 1. originalMessages (tin nhắn pending/failed + WebSocket messages TRƯỚC khi load)
          // 2. currentState.messages (tin nhắn hiện tại SAU khi emit)
          // 3. freshMessages (tin nhắn mới từ Server)
          if (!isFromCache && state is ChatLoaded) {
            final currentLoadedState = state as ChatLoaded;
            final currentCount =
                currentLoadedState.conversation.messages.length;

            _logger.info(
              '🔄 [Revalidate] Merging: original=${originalMessages.length}, current=$currentCount, fresh=${freshMessages.length}',
              'CHAT_CUBIT',
            );

            // 1. Tạo Map để dễ xử lý trùng lặp (Key là ID)
            final Map<String, ChatMessageModel> messageMap = {};

            // ⭐ BƯỚC 1: Add tin nhắn GỐC (bao gồm pending/failed và WebSocket messages)
            // Ưu tiên giữ lại tin nhắn pending/failed để không bị mất
            for (var msg in originalMessages) {
              final key = msg.messageId ?? msg.tempMessageId;
              messageMap[key] = msg;
            }

            // ⭐ BƯỚC 2: Add tin nhắn hiện tại (có thể có tin nhắn mới từ WebSocket trong lúc load)
            for (var msg in currentLoadedState.conversation.messages) {
              final key = msg.messageId ?? msg.tempMessageId;
              // Chỉ ghi đè nếu tin nhắn hiện tại có status tốt hơn
              final existing = messageMap[key];
              if (existing == null || _shouldReplaceMessage(existing, msg)) {
                messageMap[key] = msg;
              }
            }

            // ⭐ BƯỚC 3: Add tin nhắn từ Server (Server là nguồn chuẩn cho tin nhắn ĐÃ GỬI THÀNH CÔNG)
            // Chỉ ghi đè tin nhắn KHÔNG phải pending/failed
            for (var freshMsg in freshMessages) {
              final key = freshMsg.messageId ?? freshMsg.tempMessageId;
              final existing = messageMap[key];

              // ⭐⭐⭐ LOGIC QUAN TRỌNG:
              // - Nếu tin nhắn gốc là PENDING/FAILED → KHÔNG ghi đè (giữ lại để user thấy)
              // - Nếu tin nhắn gốc đã SENT → ghi đè bằng server version (có thể có update)
              // - Nếu chưa có → thêm mới
              if (existing == null) {
                messageMap[key] = freshMsg;
              } else if (existing.status == MessageStatus.sent) {
                // Tin nhắn đã gửi thành công → có thể cập nhật từ server
                messageMap[key] = freshMsg;
              }
              // Nếu existing là pending/failed → KHÔNG GHI ĐÈ
            }

            // 3. Chuyển lại thành List và Sort
            final mergedMessages = messageMap.values.toList();

            // Sort: Mới nhất lên đầu (createdAt giảm dần)
            mergedMessages.sort((a, b) => b.createdAt.compareTo(a.createdAt));

            _logger.info(
              '✅ [Revalidate] Merged result: ${mergedMessages.length} total messages',
              'CHAT_CUBIT',
            );

            final updatedConversation = currentLoadedState.conversation
                .copyWith(
                  messages: mergedMessages,
                  // Update total messages nếu server trả về nhiều hơn
                  totalMessages:
                      mergedMessages.length >
                          currentLoadedState.conversation.totalMessages
                      ? mergedMessages.length
                      : currentLoadedState.conversation.totalMessages,
                  // Giữ nguyên logic hasMoreMessages
                  hasMoreMessages:
                      currentLoadedState.conversation.hasMoreMessages ||
                      freshMessages.length >= 20,
                );

            emit(
              currentLoadedState.copyWith(conversation: updatedConversation),
            );

            // ⭐ Đồng bộ lại Cache ngay lập tức với dữ liệu đã gộp
            _syncCacheWithState();
          }
        },
      );

      _logger.success('✅ Loaded ${messages.length} messages', 'CHAT_CUBIT');

      // ⭐⭐⭐ CRITICAL FIX: MERGE với originalMessages TRƯỚC khi emit
      // Đảm bảo không mất tin nhắn pending/failed và WebSocket messages
      List<ChatMessageModel> initialMessages;
      if (originalMessages.isNotEmpty) {
        final Map<String, ChatMessageModel> messageMap = {};

        // Add tin nhắn từ cache/server trước
        for (var msg in messages) {
          final key = msg.messageId ?? msg.tempMessageId;
          messageMap[key] = msg;
        }

        // Add tin nhắn gốc (pending/failed và WebSocket) - KHÔNG ghi đè tin nhắn server
        for (var msg in originalMessages) {
          final key = msg.messageId ?? msg.tempMessageId;
          final existing = messageMap[key];

          // ⭐ Giữ lại tin nhắn pending/failed từ state gốc
          // ⭐ Giữ lại tin nhắn WebSocket mới hơn
          if (existing == null) {
            messageMap[key] = msg;
          } else if (msg.status == MessageStatus.pending ||
              msg.status == MessageStatus.failed) {
            // Tin nhắn pending/failed → giữ lại
            messageMap[key] = msg;
          } else if (msg.createdAt.isAfter(existing.createdAt)) {
            // Tin nhắn mới hơn → giữ lại
            messageMap[key] = msg;
          }
        }

        initialMessages = messageMap.values.toList();
        initialMessages.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        _logger.info(
          '✅ [Initial Merge] Combined ${messages.length} cached + ${originalMessages.length} original → ${initialMessages.length} messages',
          'CHAT_CUBIT',
        );
      } else {
        initialMessages = messages;
      }

      // Tạo conversation model với tin nhắn đã merge
      final conversation = ConversationModel(
        conversationId: conversationId,
        status: ConversationStatus.open,
        customer: ChatUserModel(
          id: userId,
          name: 'Current User',
          email: '',
          role: 'CUSTOMER',
        ),
        messages: initialMessages,
        totalMessages: initialMessages.length,
        unreadMessages: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        hasMoreMessages: initialMessages.length >= 20 || messages.length >= 20,
      );

      emit(ChatLoaded(conversation: conversation));

      // ⭐ Setup stream listeners để nhận tin nhắn
      _setupStreamListeners();

      // ⭐ Quyết định subscribe dựa trên role
      final isAdminOrSupport =
          _userRole == 'ADMIN' || _userRole == 'CUSTOMER_SUPPORT';

      print('\n🔍 === SUBSCRIPTION DECISION ===');
      print('👤 UserRole: $_userRole');
      print('🆔 ConversationId: $_currentConversationId');
      print('🔧 isAdminOrSupport: $isAdminOrSupport');
      print('🔍 ============================\n');

      // ✅ CRITICAL FIX: CẢ Admin và Customer đều PHẢI subscribe vào conversation
      // Global subscription (/topic/support/notifications) CHỈ thông báo NEW conversations
      // Để nhận tin nhắn trong conversation cụ thể, PHẢI subscribe vào:
      // /topic/conversations/{conversationId}
      _logger.info(
        '📡 [${_userRole ?? 'UNKNOWN'}] Subscribing to conversation: $_currentConversationId',
        'CHAT_CUBIT',
      );
      print('\n📡 === SUBSCRIBING TO CONVERSATION ===');
      print('👤 Role: $_userRole');
      print('🆔 ConversationId: $_currentConversationId');
      print('📡 ====================================\n');
      await subscribeToConversation();

      // ✅ Đánh dấu đã đọc khi load conversation (WebSocket)
      _markConversationAsRead();
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to load conversation',
        e,
        stackTrace,
        'CHAT_CUBIT',
      );
      emit(
        ChatError(
          message: 'Không thể tải cuộc trò chuyện: ${e.toString()}',
          exception: e,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  /// 📡 Subscribe vào kênh conversation (WebSocket đã kết nối sẵn)
  ///
  /// Chỉ subscribe vào kênh của conversation cụ thể.
  /// WebSocket connection đã được quản lý bởi AuthCubit.
  Future<void> subscribeToConversation() async {
    if (_currentConversationId == null) {
      _logger.warning('Cannot subscribe: No conversation loaded', 'CHAT_CUBIT');
      print('\n❌ === SUBSCRIBE FAILED ===');
      print('❌ Reason: No conversation ID');
      print('❌ ========================\n');
      return;
    }

    _logger.info(
      '📡 [Subscribe] Conversation: $_currentConversationId',
      'CHAT_CUBIT',
    );

    print('\n📡 === SUBSCRIBING TO WEBSOCKET ===');
    print('🆔 ConversationId: $_currentConversationId');
    print('🎧 Channels: /topic/conversations/$_currentConversationId');
    print('🎧         : /user/queue/acks');
    print('🎧         : /user/queue/errors');
    print('📡 =================================\n');

    try {
      // 1️⃣ Setup stream listeners (nếu chưa setup)
      _setupStreamListeners();

      // 2️⃣ Subscribe vào kênh conversation
      _repository.subscribeToConversation(_currentConversationId!);
      _repository.subscribeToAcks();
      _repository.subscribeToErrors();

      _logger.success('✅ Subscribed to conversation channels', 'CHAT_CUBIT');
      print('\n✅ === SUBSCRIPTION SUCCESS ===');
      print('✅ Listening on: /topic/conversations/$_currentConversationId');
      print('✅ =============================\n');
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to subscribe to conversation',
        e,
        stackTrace,
        'CHAT_CUBIT',
      );

      // Không emit error state, vì WebSocket sẽ tự động retry
      _logger.info('ℹ️ WebSocket will auto-retry connection', 'CHAT_CUBIT');
    }
  }

  /// ⭐ Helper method: Kiểm tra có nên thay thế tin nhắn cũ bằng tin nhắn mới không
  ///
  /// Logic ưu tiên:
  /// - pending → sent: Thay thế (tin nhắn đã gửi thành công)
  /// - pending → failed: Thay thế (tin nhắn gửi thất bại)
  /// - failed → sent: Thay thế (retry thành công)
  /// - sent → sent: Thay thế nếu mới hơn
  /// - sent → pending/failed: KHÔNG thay thế (giữ tin nhắn thành công)
  bool _shouldReplaceMessage(
    ChatMessageModel existing,
    ChatMessageModel newMsg,
  ) {
    // Nếu existing là sent → chỉ thay thế bằng sent mới hơn
    if (existing.status == MessageStatus.sent) {
      return newMsg.status == MessageStatus.sent &&
          newMsg.createdAt.isAfter(existing.createdAt);
    }

    // Nếu existing là pending → thay thế bằng sent hoặc failed (có kết quả)
    if (existing.status == MessageStatus.pending) {
      return newMsg.status == MessageStatus.sent ||
          newMsg.status == MessageStatus.failed;
    }

    // Nếu existing là failed → thay thế bằng sent (retry thành công)
    if (existing.status == MessageStatus.failed) {
      return newMsg.status == MessageStatus.sent;
    }

    return false;
  }

  /// 📡 Setup stream listeners
  /// 🎧 Setup stream listeners để lắng nghe WebSocket events
  void _setupStreamListeners() {
    // ✅ Chỉ setup một lần để tránh duplicate listeners
    if (_messageSubscription != null) {
      _logger.info('Stream listeners already setup, skipping', 'CHAT_CUBIT');
      return;
    }

    // Listen to incoming messages
    _messageSubscription = _repository.messageStream.listen(
      _handleIncomingMessage,
      onError: (error) {
        _logger.error('❌ Message stream error', error, null, 'CHAT_CUBIT');
      },
    );

    // Listen to ACKs
    _ackSubscription = _repository.ackStream.listen(
      _handleAckMessage,
      onError: (error) {
        _logger.error('❌ ACK stream error', error, null, 'CHAT_CUBIT');
      },
    );

    // Listen to errors
    _errorSubscription = _repository.errorStream.listen(
      _handleErrorMessage,
      onError: (error) {
        _logger.error('❌ Error stream error', error, null, 'CHAT_CUBIT');
      },
    );

    // Listen to connection status
    _connectionSubscription = _repository.connectionStream.listen(
      _handleConnectionChange,
      onError: (error) {
        _logger.error('❌ Connection stream error', error, null, 'CHAT_CUBIT');
      },
    );

    _logger.success('✅ Stream listeners setup complete', 'CHAT_CUBIT');
  }

  /// ⭐⭐⭐ CRITICAL: Đồng bộ cache với state hiện tại
  ///
  /// Được gọi khi:
  /// - Nhận tin nhắn mới từ WebSocket
  /// - Gửi tin nhắn thành công (ACK)
  /// - Load more tin nhắn
  /// - Gửi tin nhắn (pending)
  ///
  /// Cache sẽ lưu TẤT CẢ tin nhắn hiện có trong state,
  /// khi quay lại màn hình sẽ hiển thị đầy đủ
  Future<void> _syncCacheWithState() async {
    if (state is! ChatLoaded) return;
    if (_currentConversationId == null) return;

    final currentState = state as ChatLoaded;
    final allMessages = currentState.conversation.messages;

    _logger.info(
      '💾 [Sync Cache] Syncing ${allMessages.length} messages to cache',
      'CHAT_CUBIT',
    );

    try {
      // ⭐ Lưu TẤT CẢ tin nhắn vào cache page 0
      // Khi load lại, sẽ lấy từ cache này và hiển thị đầy đủ
      final cacheData = {
        'messages': allMessages.map((m) => m.toJson()).toList(),
        'totalMessages': allMessages.length,
        'hasMore': currentState.conversation.hasMoreMessages,
      };

      await _cacheService.setMessages(
        _currentConversationId!,
        0, // Luôn lưu vào page 0
        cacheData,
      );

      _logger.success(
        '✅ [Sync Cache] Saved ${allMessages.length} messages',
        'CHAT_CUBIT',
      );
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [Sync Cache] Failed to sync',
        e,
        stackTrace,
        'CHAT_CUBIT',
      );
    }
  }

  /// 📨 Handle incoming message from server
  void _handleIncomingMessage(ChatMessageModel message) {
    print('\n🔔 === WEBSOCKET MESSAGE RECEIVED ===');
    print('📨 From: ${message.senderName}');
    print('📝 Content: ${message.content}');
    print('🆔 ConversationId: ${message.conversationId}');
    print('⏰ Time: ${message.createdAt}');
    print('🔔 =================================\n');

    _logger.info(
      '📨 [Incoming Message] From: ${message.senderName}',
      'CHAT_CUBIT',
    );

    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    // ✅ KIỂM TRA: Chỉ nhận tin nhắn của conversation hiện tại
    if (message.conversationId != _currentConversationId) {
      _logger.info(
        '⏭️ [Skip Message] Wrong conversation: ${message.conversationId} != $_currentConversationId',
        'CHAT_CUBIT',
      );
      return;
    }

    // Kiểm tra xem tin nhắn đã tồn tại chưa (dựa vào tempMessageId)
    final existingMessageIndex = currentState.conversation.messages.indexWhere(
      (msg) => msg.tempMessageId == message.tempMessageId,
    );

    ConversationModel updatedConversation;

    if (existingMessageIndex != -1) {
      // ✅ Tin nhắn đã tồn tại (tin nhắn của mình đã gửi, giờ nhận broadcast)
      // Chỉ cần update status từ PENDING -> SENT nếu cần
      _logger.info(
        '📝 [Update Existing Message] tempId: ${message.tempMessageId}',
        'CHAT_CUBIT',
      );

      final existingMessage =
          currentState.conversation.messages[existingMessageIndex];
      if (existingMessage.isPending) {
        updatedConversation = currentState.conversation.updateMessage(
          message.tempMessageId,
          message.copyWith(status: MessageStatus.sent),
        );
      } else {
        // Message đã SENT rồi, không cần update
        return;
      }
    } else {
      // ✅ Tin nhắn mới từ người khác
      _logger.info('✨ [New Message] From: ${message.senderName}', 'CHAT_CUBIT');
      updatedConversation = currentState.conversation.addMessage(message);
    }

    emit(
      currentState.copyWith(
        conversation: updatedConversation,
        clearError: true,
      ),
    );

    // ⭐ Đồng bộ cache sau khi nhận tin nhắn mới
    _syncCacheWithState();
  }

  /// ✅ Handle ACK message (tin nhắn đã gửi thành công)
  void _handleAckMessage(ChatMessageModel ackMessage) {
    print('\n✅ === MESSAGE ACK RECEIVED ===');
    print('🆔 TempId: ${ackMessage.tempMessageId}');
    print('📝 Content: ${ackMessage.content}');
    print('✅ ===========================\n');

    _logger.info(
      '✅ [ACK Received] tempId: ${ackMessage.tempMessageId}',
      'CHAT_CUBIT',
    );

    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    // Update message status từ PENDING -> SENT
    final updatedConversation = currentState.conversation.updateMessage(
      ackMessage.tempMessageId,
      ackMessage.copyWith(status: MessageStatus.sent),
    );

    emit(
      currentState.copyWith(
        conversation: updatedConversation,
        clearError: true,
      ),
    );

    // ⭐ Đồng bộ cache sau khi tin nhắn được gửi thành công
    _syncCacheWithState();
  }

  /// ❌ Handle error message
  void _handleErrorMessage(ChatMessageModel errorMessage) {
    _logger.error(
      '❌ [Error Message] tempId: ${errorMessage.tempMessageId}, error: ${errorMessage.errorMessage}',
      null,
      null,
      'CHAT_CUBIT',
    );

    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    // Update message status to FAILED
    final updatedConversation = currentState.conversation.updateMessage(
      errorMessage.tempMessageId,
      errorMessage.copyWith(status: MessageStatus.failed),
    );

    emit(
      currentState.copyWith(
        conversation: updatedConversation,
        error: errorMessage.errorMessage ?? 'Không thể gửi tin nhắn',
      ),
    );
  }

  /// 🔌 Handle connection status change
  void _handleConnectionChange(bool isConnected) {
    print('\n🔌 === WEBSOCKET CONNECTION STATUS ===');
    print(isConnected ? '✅ CONNECTED' : '❌ DISCONNECTED');
    print('🔌 ==================================\n');

    _logger.info(
      '🔌 [Connection Changed] isConnected: $isConnected',
      'CHAT_CUBIT',
    );

    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;
    emit(currentState.copyWith(isConnected: isConnected));
  }

  /// 📤 Gửi tin nhắn
  Future<void> sendMessage(String content) async {
    if (_currentConversationId == null || _currentUserId == null) {
      _logger.error(
        'Cannot send message: No conversation loaded',
        null,
        null,
        'CHAT_CUBIT',
      );
      return;
    }

    if (content.trim().isEmpty) {
      _logger.warning('Cannot send empty message', 'CHAT_CUBIT');
      return;
    }

    _logger.info(
      '📤 [Send Message] Content: ${content.substring(0, content.length > 50 ? 50 : content.length)}...',
      'CHAT_CUBIT',
    );

    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    print('\n📤 === SENDING MESSAGE VIA WEBSOCKET ===');
    print('📝 Content: $content');
    print('🆔 ConversationId: $_currentConversationId');
    print('👤 SenderId: $_currentUserId');
    print('📤 ====================================\n');

    // ✅ Xác định sender info (Admin/Support hoặc Customer)
    final senderName = _userRole == 'CUSTOMER'
        ? currentState.conversation.customer.name
        : 'Admin';
    final senderRole = _userRole ?? 'CUSTOMER';

    // ✅ SỬ DỤNG MESSAGE QUEUE SERVICE
    final tempId = _queueService.enqueueMessage(
      conversationId: _currentConversationId!,
      senderId: _currentUserId!,
      senderName: senderName,
      content: content,
      messageType: MessageType.text,
      onSent: (sentMessage) {
        print('\n✅ === MESSAGE SENT SUCCESSFULLY ===');
        print('📝 Content: ${sentMessage.content}');
        print('✅ ================================\n');
        _logger.success('✅ Text message sent successfully', 'CHAT_CUBIT');
      },
      onFailed: (error) {
        print('\n❌ === MESSAGE SEND FAILED ===');
        print('❌ Error: $error');
        print('❌ ==========================\n');
        _logger.error(
          '❌ Failed to send text message: $error',
          null,
          null,
          'CHAT_CUBIT',
        );
      },
    );

    // Thêm pending message vào UI ngay lập tức
    final pendingMessage = ChatMessageModel(
      tempMessageId: tempId,
      conversationId: _currentConversationId!,
      senderId: _currentUserId!,
      senderName: senderName,
      senderRole: senderRole,
      content: content,
      messageType: MessageType.text,
      status: MessageStatus.pending,
      createdAt: DateTime.now(),
    );

    final updatedConversation = currentState.conversation.addMessage(
      pendingMessage,
    );
    emit(currentState.copyWith(conversation: updatedConversation));

    // ⭐ Đồng bộ cache sau khi thêm pending message
    _syncCacheWithState();
  }

  /// 📤 Gửi nhiều tin nhắn (text + media)
  ///
  /// Dùng khi user gửi text kèm nhiều ảnh/video cùng lúc
  Future<void> sendMultipleMessages({
    String? textContent,
    List<XFile>? mediaFiles,
  }) async {
    if (_currentConversationId == null || _currentUserId == null) {
      _logger.error(
        'Cannot send messages: No conversation loaded',
        null,
        null,
        'CHAT_CUBIT',
      );
      return;
    }

    if (state is! ChatLoaded) return;
    final currentState = state as ChatLoaded;

    _logger.info(
      '📤 [Send Multiple Messages] Text: ${textContent != null}, Media: ${mediaFiles?.length ?? 0}',
      'CHAT_CUBIT',
    );

    final List<ChatMessageModel> pendingMessages = [];

    // ✅ Xác định sender info (Admin/Support hoặc Customer)
    final senderName = _userRole == 'CUSTOMER'
        ? currentState.conversation.customer.name
        : 'Admin'; // TODO: Lấy tên thực từ AuthCubit nếu cần
    final senderRole = _userRole ?? 'CUSTOMER';

    // 1. Gửi text message trước (nếu có)
    if (textContent != null && textContent.trim().isNotEmpty) {
      final tempId = _queueService.enqueueMessage(
        conversationId: _currentConversationId!,
        senderId: _currentUserId!,
        senderName: senderName,
        content: textContent,
        messageType: MessageType.text,
        onSent: (sentMessage) {
          _logger.success('✅ Text message sent', 'CHAT_CUBIT');
        },
        onFailed: (error) {
          _logger.error(
            '❌ Text message failed: $error',
            null,
            null,
            'CHAT_CUBIT',
          );
        },
      );

      pendingMessages.add(
        ChatMessageModel(
          tempMessageId: tempId,
          conversationId: _currentConversationId!,
          senderId: _currentUserId!,
          senderName: senderName,
          senderRole: senderRole,
          content: textContent,
          messageType: MessageType.text,
          status: MessageStatus.pending,
          createdAt: DateTime.now(),
        ),
      );
    }

    // 2. Gửi từng media file
    if (mediaFiles != null && mediaFiles.isNotEmpty) {
      for (final mediaFile in mediaFiles) {
        final isImage =
            mediaFile.mimeType?.startsWith('image/') ??
            mediaFile.name.endsWith('.jpg') || mediaFile.name.endsWith('.png');
        final messageType = isImage ? MessageType.image : MessageType.video;
        final contentLabel = isImage ? '📷 Ảnh' : '🎬 Video';

        final tempId = _queueService.enqueueMessage(
          conversationId: _currentConversationId!,
          senderId: _currentUserId!,
          senderName: senderName,
          content: contentLabel,
          messageType: messageType,
          mediaFile: mediaFile,
          onMediaUploaded: (mediaUrl) {
            _logger.info('☁️ Media uploaded: $mediaUrl', 'CHAT_CUBIT');
          },
          onSent: (sentMessage) {
            _logger.success('✅ Media message sent', 'CHAT_CUBIT');
          },
          onFailed: (error) {
            _logger.error(
              '❌ Media message failed: $error',
              null,
              null,
              'CHAT_CUBIT',
            );
          },
        );

        pendingMessages.add(
          ChatMessageModel(
            tempMessageId: tempId,
            conversationId: _currentConversationId!,
            senderId: _currentUserId!,
            senderName: senderName,
            senderRole: senderRole,
            content: contentLabel,
            messageType: messageType,
            status: MessageStatus.pending,
            createdAt: DateTime.now(),
          ),
        );
      }
    }

    // 3. Thêm tất cả pending messages vào UI ngay lập tức
    var updatedConversation = currentState.conversation;
    for (final message in pendingMessages) {
      updatedConversation = updatedConversation.addMessage(message);
    }

    emit(currentState.copyWith(conversation: updatedConversation));

    // ⭐ Đồng bộ cache sau khi thêm pending messages
    _syncCacheWithState();

    _logger.success(
      '✅ Enqueued ${pendingMessages.length} messages',
      'CHAT_CUBIT',
    );
  }

  /// 📥 Handle queue update từ MessageQueueService
  void _handleQueueUpdate(List<PendingMessage> pendingMessages) {
    _logger.info(
      '📥 [Queue Update] ${pendingMessages.length} messages in queue',
      'CHAT_CUBIT',
    );
    // Queue updates được xử lý tự động qua callbacks
    // UI đã được update khi add message vào conversation
  }

  /// 📋 Load more messages (pagination)
  Future<void> loadMoreMessages() async {
    if (_currentConversationId == null) return;

    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;

    if (currentState.isLoadingMore ||
        !currentState.conversation.hasMoreMessages) {
      return;
    }

    _logger.info('📋 [Load More Messages]', 'CHAT_CUBIT');

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final currentMessagesCount = currentState.conversation.messages.length;
      final page = (currentMessagesCount / 20).floor();

      final newMessages = await _repository.getConversationMessages(
        conversationId: _currentConversationId!,
        page: page,
        size: 20,
      );

      _logger.success(
        '✅ Loaded ${newMessages.length} more messages',
        'CHAT_CUBIT',
      );

      final updatedConversation = currentState.conversation.appendMessages(
        newMessages,
        newMessages.length >= 20,
      );

      emit(
        currentState.copyWith(
          conversation: updatedConversation,
          isLoadingMore: false,
        ),
      );

      // ⭐ Đồng bộ cache sau khi load more messages
      _syncCacheWithState();
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to load more messages',
        e,
        stackTrace,
        'CHAT_CUBIT',
      );

      emit(
        currentState.copyWith(
          isLoadingMore: false,
          error: 'Không thể tải thêm tin nhắn',
        ),
      );
    }
  }

  /// 🔄 Retry sending failed message
  Future<void> retryMessage(String tempMessageId) async {
    if (state is! ChatLoaded) return;

    final currentState = state as ChatLoaded;
    final failedMessage = currentState.conversation.messages.firstWhere(
      (msg) => msg.tempMessageId == tempMessageId,
      orElse: () => throw Exception('Message not found'),
    );

    if (!failedMessage.isFailed) return;

    _logger.info('🔄 [Retry Message] tempId: $tempMessageId', 'CHAT_CUBIT');

    // Update status to PENDING
    final updatedConversation = currentState.conversation.updateMessage(
      tempMessageId,
      failedMessage.copyWith(status: MessageStatus.pending, errorMessage: null),
    );

    emit(currentState.copyWith(conversation: updatedConversation));

    // Resend
    final request = SendMessageRequest(
      tempMessageId: tempMessageId,
      content: failedMessage.content,
      messageType: failedMessage.messageType.name.toUpperCase(),
    );

    _repository.sendMessage(_currentConversationId!, request);
  }

  /// 🗑️ Xóa tin nhắn failed
  void removeFailedMessage(String tempMessageId) {
    if (state is! ChatLoaded) return;

    _logger.info(
      '🗑️ [Remove Failed Message] tempId: $tempMessageId',
      'CHAT_CUBIT',
    );

    final currentState = state as ChatLoaded;
    final updatedConversation = currentState.conversation.removeMessage(
      tempMessageId,
    );

    emit(currentState.copyWith(conversation: updatedConversation));
  }

  /// 📖 Đánh dấu conversation đã đọc
  ///
  /// Sử dụng WebSocket để đánh dấu realtime
  void _markConversationAsRead() {
    if (_currentConversationId == null) return;

    _logger.info(
      '📖 [Mark As Read] Conversation: $_currentConversationId',
      'CHAT_CUBIT',
    );

    try {
      // Gọi WebSocket để đánh dấu đã đọc
      _repository.markConversationAsReadWebSocket(_currentConversationId!);

      _logger.success('✅ Marked conversation as read', 'CHAT_CUBIT');
    } catch (e, stackTrace) {
      _logger.error('❌ Failed to mark as read', e, stackTrace, 'CHAT_CUBIT');
      // Không throw error vì đây không phải critical operation
    }
  }

  /// 📖 Đánh dấu conversation đã đọc khi gửi tin nhắn
  ///
  /// ⭐ Public method để gọi từ UI khi gửi tin nhắn
  /// Sẽ gọi WebSocket + cập nhật ConversationListCubit thông qua stream
  void markConversationAsReadWhenSending() {
    if (_currentConversationId == null) return;

    _logger.info(
      '📖 [Mark As Read When Sending] Conversation: $_currentConversationId',
      'CHAT_CUBIT',
    );

    try {
      // ✅ Gọi WebSocket để đánh dấu đã đọc
      // Backend sẽ broadcast event này cho ConversationListCubit
      _repository.markConversationAsReadWebSocket(_currentConversationId!);

      _logger.success(
        '✅ Marked conversation as read (when sending)',
        'CHAT_CUBIT',
      );
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to mark as read when sending',
        e,
        stackTrace,
        'CHAT_CUBIT',
      );
      // Không throw error vì đây không phải critical operation
    }
  }

  /// 🚪 Clear all state khi logout
  ///
  /// Được gọi từ AuthCubit khi user logout để:
  /// - Clear conversation ID hiện tại (tránh conflict khi login account khác)
  /// - Reset state về initial
  void clearForLogout() {
    _logger.info('🚪 [ChatCubit] Clearing for logout...', 'CHAT_CUBIT');

    // 1️⃣ Cancel stream subscriptions
    _messageSubscription?.cancel();
    _messageSubscription = null;
    _ackSubscription?.cancel();
    _ackSubscription = null;
    _errorSubscription?.cancel();
    _errorSubscription = null;
    _connectionSubscription?.cancel();
    _connectionSubscription = null;
    _queueSubscription?.cancel();
    _queueSubscription = null;

    // 2️⃣ Clear cached data
    _currentConversationId = null;
    _currentUserId = null;
    _userRole = null;
    _cachedEmail = null;

    // 3️⃣ Clear queue
    _queueService.clearQueue();

    // 4️⃣ Emit initial state (KHÔNG close cubit, chỉ reset state)
    emit(const ChatInitial());

    _logger.success('✅ [ChatCubit] Cleared for logout', 'CHAT_CUBIT');
  }

  /// 🧹 Cleanup
  @override
  Future<void> close() {
    _logger.info('🧹 [ChatCubit] Disposing...', 'CHAT_CUBIT');

    // Cancel subscriptions nội bộ (Stream listeners)
    _messageSubscription?.cancel();
    _ackSubscription?.cancel();
    _errorSubscription?.cancel();
    _connectionSubscription?.cancel();
    _queueSubscription?.cancel();

    // ⭐ CRITICAL FIX: KHÔNG UNSUBSCRIBE khi dispose ChatCubit
    //
    // GIẢI THÍCH MỚI:
    // - ConversationListCubit (Global) đã giữ PERMANENT SUBSCRIPTIONS cho TẤT CẢ conversations
    // - Khi ChatCubit dispose, ConversationListCubit VẪN TIẾP TỤC lắng nghe tin nhắn
    // - Tin nhắn mới sẽ được ConversationListCubit cập nhật vào State và Cache
    // - Khi user quay lại trang tin nhắn, dữ liệu đã được đồng bộ sẵn
    //
    // ❌ BỎ ĐOẠN UNSUBSCRIBE NÀY:
    // if (_currentConversationId != null) {
    //   _repository.unsubscribeFromConversation(_currentConversationId!);
    // }
    //
    // ✅ LÝ DO:
    // - Nếu unsubscribe ở đây, khi user thoát trang chat và có tin nhắn mới đến
    //   các conversation khác, ConversationListCubit sẽ không nhận được
    // - ConversationListCubit cần giữ subscription vĩnh viễn để đồng bộ tất cả kênh

    _logger.info(
      '✅ [ChatCubit] Disposed UI listeners only - ConversationListCubit maintains subscriptions',
      'CHAT_CUBIT',
    );

    // Clear queue
    _queueService.clearQueue();

    return super.close();
  }
}
