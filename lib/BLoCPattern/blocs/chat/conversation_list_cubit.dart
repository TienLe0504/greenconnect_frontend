import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/models/chat/chat_user_model.dart';
import 'package:green_connect/BLoCPattern/core/models/chat/chat_message_model.dart';

import '../../core/models/chat/conversation_model.dart';
import '../../core/repositories/conversations/chat_repository.dart';
import '../../core/responses/chat/chat_responses.dart';
import '../../core/services/logger_service.dart';
import '../../core/cache/services/chat_cache_service.dart';

import 'conversation_list_state.dart';

/// 📋 Conversation List Cubit
///
/// Quản lý danh sách conversations
/// Support cho cả Customer, Admin và Support Agent
class ConversationListCubit extends Cubit<ConversationListState> {
  final ChatRepository _repository;
  final LoggerService _logger = LoggerService();
  final ChatCacheService _cacheService = ChatCacheService();

  // Subscription for new conversation notifications (Admin/Support only)
  StreamSubscription<NewConversationNotification>? _newConversationSubscription;
  StreamSubscription<bool>? _connectionSubscription;
  StreamSubscription<ChatMessageModel>?
  _messageSubscription; // ✅ Lắng nghe tin nhắn mới

  // ⭐ Lưu trữ các IDs đã subscribe để tránh subscribe trùng lặp
  // KHÔNG BAO GIỜ unsubscribe - giữ kết nối vĩnh viễn cho tất cả kênh
  final Set<String> _activeSubscriptions = {};

  // Pagination state
  int _currentPage = 0;
  static const int _pageSize = 20;

  // User role (để biết gọi API nào)
  String? _userRole;

  // Filter state
  String? _statusFilter;

  ConversationListCubit(this._repository)
    : super(const ConversationListInitial()) {
    _logger.info('📋 [ConversationListCubit] Initialized', 'CONV_LIST_CUBIT');
  }

  /// 🎯 Khởi tạo lắng nghe toàn cục cho Admin/Support
  ///
  /// ⭐ GỌI TRƯỚC loadConversations để đảm bảo nhận được mọi sự kiện
  Future<void> initializeGlobalListeners(String userRole) async {
    _userRole = userRole;

    // ✅ CHỈ setup cho Admin/Support
    if (userRole != 'ADMIN' && userRole != 'CUSTOMER_SUPPORT') {
      _logger.info(
        '⏭️ Skip global listeners for role: $userRole',
        'CONV_LIST_CUBIT',
      );
      return;
    }

    _logger.info(
      '🎯 [Initialize Global Listeners] Role: $userRole',
      'CONV_LIST_CUBIT',
    );

    try {
      // ✅ BƯỚC 1: Connect WebSocket nếu chưa connect
      // (Completer bên trong sẽ đợi _onConnect callback thực sự chạy)
      if (!_repository.isConnected) {
        await _repository.connectWebSocket();
      }

      // ✅ BƯỚC 2: Subscribe vào kênh thông báo TOÀN CỤC
      // (Nếu chưa connected, sẽ tự động queue và chạy sau khi _onConnect)
      _repository.subscribeToSupportNotifications();

      // ✅ BƯỚC 3: Lắng nghe stream events
      _newConversationSubscription = _repository.newConversationStream.listen(
        _handleNewConversationNotification,
        onError: (error) {
          _logger.error(
            '❌ New conversation stream error',
            error,
            null,
            'CONV_LIST_CUBIT',
          );
        },
      );

      _messageSubscription = _repository.messageStream.listen(
        _handleIncomingMessage,
        onError: (error) {
          _logger.error(
            '❌ Message stream error',
            error,
            null,
            'CONV_LIST_CUBIT',
          );
        },
      );

      _connectionSubscription = _repository.connectionStream.listen(
        _handleConnectionChange,
        onError: (error) {
          _logger.error(
            '❌ Connection stream error',
            error,
            null,
            'CONV_LIST_CUBIT',
          );
        },
      );

      // ✅ BƯỚC 4: Subscribe vào TẤT CẢ conversations ngay từ đầu (Admin/Support)
      // Điều này đảm bảo nhận được tin nhắn từ MỌI conversation,
      // kể cả những conversation chưa được load trong UI (pagination)
      await _subscribeToAllConversations();

      _logger.success(
        '✅ Global listeners initialized successfully',
        'CONV_LIST_CUBIT',
      );
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to initialize global listeners',
        e,
        stackTrace,
        'CONV_LIST_CUBIT',
      );
    }
  }

  /// 📡 Subscribe vào TẤT CẢ conversations cho Admin/Support
  ///
  /// ⭐ Mục đích: Đảm bảo Admin nhận được tin nhắn từ MỌI conversation
  /// kể cả những conversation chưa được load trong UI (do pagination)
  Future<void> _subscribeToAllConversations() async {
    _logger.info(
      '📡 [Subscribe All Conversations] Starting...',
      'CONV_LIST_CUBIT',
    );

    try {
      // ✅ Fetch TẤT CẢ conversations (không pagination)
      // Sử dụng size lớn để lấy hết
      int page = 0;
      const int batchSize = 100;
      List<String> allConversationIds = [];

      while (true) {
        final conversations = await _repository.getAllConversations(
          page: page,
          size: batchSize,
        );

        if (conversations.isEmpty) break;

        // Chỉ lấy IDs, không cần lưu full data
        for (var conv in conversations) {
          if (!_activeSubscriptions.contains(conv.conversationId)) {
            allConversationIds.add(conv.conversationId);
          }
        }

        // Nếu số lượng ít hơn batchSize → đã hết data
        if (conversations.length < batchSize) break;

        page++;
      }

      _logger.info(
        '📡 Found ${allConversationIds.length} NEW conversations to subscribe',
        'CONV_LIST_CUBIT',
      );

      // ✅ Subscribe vào tất cả conversations
      for (var conversationId in allConversationIds) {
        _repository.subscribeToConversation(conversationId);
        _activeSubscriptions.add(conversationId);
      }

      _logger.success(
        '✅ Subscribed to ${allConversationIds.length} conversations (total active: ${_activeSubscriptions.length})',
        'CONV_LIST_CUBIT',
      );
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to subscribe to all conversations',
        e,
        stackTrace,
        'CONV_LIST_CUBIT',
      );
    }
  }

  /// 📋 Load conversations dựa vào role
  ///
  /// - CUSTOMER: load /conversations/my
  /// - ADMIN/SUPPORT: load /conversations/getAll hoặc /conversations/assigned
  Future<void> loadConversations({
    required String userRole,
    String? statusFilter,
    bool loadAssigned =
        false, // Admin/Support có thể chọn xem assigned hoặc all
  }) async {
    _logger.info(
      '📋 [Load Conversations] Role: $userRole, Filter: $statusFilter, Assigned: $loadAssigned',
      'CONV_LIST_CUBIT',
    );

    _userRole = userRole;
    _statusFilter = statusFilter;
    _currentPage = 0;

    emit(const ConversationListLoading());

    try {
      List<ConversationModel> conversations;

      if (userRole == 'CUSTOMER') {
        // Customer chỉ xem conversations của mình
        conversations = await _repository.getMyConversations(
          page: _currentPage,
          size: _pageSize,
        );
      } else if (loadAssigned) {
        // Admin/Support xem conversations được assign
        conversations = await _repository.getAssignedConversations(
          page: _currentPage,
          size: _pageSize,
        );
      } else if (statusFilter != null && statusFilter.isNotEmpty) {
        // Admin/Support filter theo status
        conversations = await _repository.getConversationsByStatus(
          status: statusFilter,
          page: _currentPage,
          size: _pageSize,
        );
      } else {
        // Admin/Support xem tất cả
        conversations = await _repository.getAllConversations(
          page: _currentPage,
          size: _pageSize,
        );
      }

      _logger.success(
        '✅ Loaded ${conversations.length} conversations',
        'CONV_LIST_CUBIT',
      );

      // ✅ Sort theo lastMessageTime DESC (mới nhất lên đầu)
      conversations.sort((a, b) {
        final timeA = a.lastMessageTime ?? a.createdAt;
        final timeB = b.lastMessageTime ?? b.createdAt;
        return timeB.compareTo(timeA);
      });

      emit(
        ConversationListLoaded(
          conversations: conversations,
          hasMoreData: conversations.length >= _pageSize,
        ),
      );

      // ✅ Nếu là Admin/Support, subscribe vào các conversations cụ thể
      // (Global listeners đã được setup qua initializeGlobalListeners)
      if (userRole == 'ADMIN' || userRole == 'CUSTOMER_SUPPORT') {
        await _subscribeToConversationChannels(conversations);
      }
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to load conversations',
        e,
        stackTrace,
        'CONV_LIST_CUBIT',
      );
      emit(
        ConversationListError(
          message: 'Không thể tải danh sách cuộc trò chuyện: ${e.toString()}',
          exception: e,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  /// 📥 Subscribe vào các conversation channels cụ thể
  ///
  /// ⭐ PERMANENT SUBSCRIPTION: Chỉ subscribe nếu chưa có trong _activeSubscriptions
  /// ⭐ KHÔNG BAO GIỜ unsubscribe - giữ kết nối vĩnh viễn
  Future<void> _subscribeToConversationChannels(
    List<ConversationModel> conversations,
  ) async {
    _logger.info(
      '📥 [Subscribe Channels] for ${conversations.length} conversations (active: ${_activeSubscriptions.length})',
      'CONV_LIST_CUBIT',
    );

    int newSubscriptions = 0;

    try {
      // ✅ Subscribe vào từng conversation CHƯA CÓ trong _activeSubscriptions
      for (var conversation in conversations) {
        if (!_activeSubscriptions.contains(conversation.conversationId)) {
          _repository.subscribeToConversation(conversation.conversationId);
          _activeSubscriptions.add(conversation.conversationId);
          newSubscriptions++;
          _logger.info(
            '📡 [Permanent Subscribe] ${conversation.conversationId}',
            'CONV_LIST_CUBIT',
          );
        }
      }

      _logger.success(
        '✅ Added $newSubscriptions new subscriptions (total active: ${_activeSubscriptions.length})',
        'CONV_LIST_CUBIT',
      );
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to subscribe to conversation channels',
        e,
        stackTrace,
        'CONV_LIST_CUBIT',
      );
    }
  }

  /// 🔔 Handle new conversation notification
  void _handleNewConversationNotification(
    NewConversationNotification notification,
  ) {
    _logger.info(
      '🔔 [New Conversation] ID: ${notification.conversationId}, Customer: ${notification.customerName}',
      'CONV_LIST_CUBIT',
    );

    if (state is! ConversationListLoaded) return;

    final currentState = state as ConversationListLoaded;

    // ⭐⭐⭐ CRITICAL: Kiểm tra conversation đã tồn tại chưa để tránh trùng lặp
    final alreadyExists = currentState.conversations.any(
      (c) => c.conversationId == notification.conversationId,
    );
    if (alreadyExists) {
      _logger.info(
        '⏭️ [Skip] Conversation already exists: ${notification.conversationId}',
        'CONV_LIST_CUBIT',
      );
      return;
    }

    // Tạo conversation model từ notification
    final newConversation = ConversationModel(
      conversationId: notification.conversationId,
      status: ConversationStatus.newConversation,
      customer: ChatUserModel(
        id: '',
        name: notification.customerName,
        email: notification.customerEmail,
        role: 'CUSTOMER',
      ),
      messages: [],
      lastMessageContent: notification.firstMessage,
      lastMessageTime: notification.createdAt,
      lastSenderName: notification.customerName,
      totalMessages: 1,
      unreadMessages: 1,
      createdAt: notification.createdAt,
      updatedAt: notification.createdAt,
    );

    // Thêm vào đầu danh sách
    final updatedConversations = [
      newConversation,
      ...currentState.conversations,
    ];

    // ✅ NẾU ĐANG SEARCH: Cập nhật CẢ allConversationsCache
    if (currentState.isSearching &&
        currentState.allConversationsCache != null) {
      // Kiểm tra xem conversation mới có khớp từ khóa không
      final keyword = currentState.searchKeyword.toLowerCase();
      final customerName = notification.customerName.toLowerCase();
      final matchesKeyword = customerName.contains(keyword);

      // Update allConversationsCache (luôn thêm vào cache)
      final updatedCache = [
        newConversation,
        ...currentState.allConversationsCache!,
      ];

      if (matchesKeyword) {
        // Khớp từ khóa: Thêm vào cả UI search
        emit(
          currentState.copyWith(
            conversations: updatedConversations,
            allConversationsCache: updatedCache,
          ),
        );
        _logger.info(
          '🔍 [Search Mode] New conversation MATCHES keyword - Added to UI',
          'CONV_LIST_CUBIT',
        );
      } else {
        // KHÔNG khớp: Chỉ update cache, không thêm vào UI search
        emit(currentState.copyWith(allConversationsCache: updatedCache));
        _logger.info(
          '🔍 [Search Mode] New conversation does NOT match keyword - Added to cache only',
          'CONV_LIST_CUBIT',
        );
      }

      // Cập nhật cache service
      _updateCacheWithLatestConversations(updatedCache);
    } else {
      // Không search: Thêm vào conversations và update cache
      emit(currentState.copyWith(conversations: updatedConversations));

      // Cập nhật cache service
      _updateCacheWithLatestConversations(updatedConversations);
    }

    // ⭐ Subscribe vào conversation mới NGAY LẬP TỨC
    if (!_activeSubscriptions.contains(notification.conversationId)) {
      _repository.subscribeToConversation(notification.conversationId);
      _activeSubscriptions.add(notification.conversationId);
      _logger.info(
        '📥 [New Conversation] Subscribed to: ${notification.conversationId}',
        'CONV_LIST_CUBIT',
      );
    }

    _logger.success('✅ New conversation added to list', 'CONV_LIST_CUBIT');
  }

  /// 📨 Handle incoming message - Cập nhật conversation list
  ///
  /// ⭐ QUAN TRỌNG: Hàm này được gọi cho TẤT CẢ tin nhắn từ TẤT CẢ các kênh
  /// vì ConversationListCubit giữ permanent subscriptions cho mọi conversation
  ///
  /// Khi nhận tin nhắn mới từ WebSocket:
  /// 1. Tìm conversation tương ứng trong TOÀN BỘ danh sách (bao gồm cache)
  /// 2. Cập nhật lastMessage, lastMessageTime, unreadMessages
  /// 3. Sort lại toàn bộ list theo lastMessageTime DESC
  /// 4. CẬP NHẬT CACHE NGAY LẬP TỨC
  void _handleIncomingMessage(ChatMessageModel message) {
    print('\n🔍 === CONVERSATION LIST: MESSAGE RECEIVED (GLOBAL LISTENER) ===');
    print('📨 From: ${message.senderName}');
    print('📝 Content: ${message.content}');
    print('🆔 ConversationId: "${message.conversationId}"');
    print('👤 Role: ${message.senderRole}');
    print('📡 Active subscriptions: ${_activeSubscriptions.length}');
    print(
      '🔍 ==============================================================\n',
    );

    _logger.info(
      '📨 [Global Listener] Conversation: ${message.conversationId}, From: ${message.senderName}',
      'CONV_LIST_CUBIT',
    );

    if (state is! ConversationListLoaded) {
      print('❌ State is not ConversationListLoaded: ${state.runtimeType}');
      return;
    }

    final currentState = state as ConversationListLoaded;

    // ⭐ QUAN TRỌNG: Luôn làm việc với TOÀN BỘ danh sách (bao gồm cache search)
    List<ConversationModel> allConversations = List.from(
      currentState.allConversationsCache ?? currentState.conversations,
    );

    print('📋 Total conversations in memory: ${allConversations.length}');

    // Tìm conversation cần cập nhật
    final conversationIndex = allConversations.indexWhere(
      (conv) => conv.conversationId == message.conversationId,
    );

    if (conversationIndex == -1) {
      print('❌ Conversation NOT FOUND: "${message.conversationId}"');
      print('📋 Available conversations:');
      for (var conv in allConversations) {
        print('   - ${conv.conversationId} (${conv.customer.name})');
      }

      _logger.warning(
        '⚠️ Conversation ${message.conversationId} not in current list - Fetching...',
        'CONV_LIST_CUBIT',
      );

      // ✅ Fetch và thêm conversation mới vào list
      _fetchMissingConversation(message.conversationId, message);
      return;
    }

    print('✅ Found conversation at index: $conversationIndex');

    final targetConversation = allConversations[conversationIndex];

    // ✅ Cập nhật conversation với tin nhắn mới
    final updatedConversation = targetConversation.copyWith(
      lastMessageContent: message.content,
      lastMessageTime: message.createdAt,
      lastSenderName: message.senderName,
      // ✅ Chỉ tăng unread nếu tin nhắn từ CUSTOMER (không phải Admin/Support)
      unreadMessages: message.senderRole == 'CUSTOMER'
          ? targetConversation.unreadMessages + 1
          : targetConversation.unreadMessages,
      updatedAt: message.createdAt,
    );

    // ✅ Cập nhật trong allConversations
    allConversations[conversationIndex] = updatedConversation;

    // ✅ Sort lại: Tin mới nhất lên đầu
    allConversations.sort((a, b) {
      final timeA = a.lastMessageTime ?? a.createdAt;
      final timeB = b.lastMessageTime ?? b.createdAt;
      return timeB.compareTo(timeA);
    });

    // ✅ NẾU ĐANG SEARCH: Lọc lại kết quả hiển thị dựa trên keyword
    if (currentState.isSearching && currentState.searchKeyword.isNotEmpty) {
      final keyword = currentState.searchKeyword.toLowerCase();

      // Lọc để hiển thị trên UI search
      final searchResults = allConversations.where((conv) {
        return conv.customer.name.toLowerCase().contains(keyword);
      }).toList();

      emit(
        currentState.copyWith(
          conversations: searchResults,
          allConversationsCache: allConversations,
        ),
      );

      _logger.success(
        '✅ [Search Mode] Updated all ${allConversations.length} conversations, showing ${searchResults.length} matching "$keyword"',
        'CONV_LIST_CUBIT',
      );
    } else {
      // Không search: Hiển thị toàn bộ
      emit(currentState.copyWith(conversations: allConversations));

      _logger.success(
        '✅ Updated conversation ${message.conversationId} and sorted. Unread: ${updatedConversation.unreadMessages}',
        'CONV_LIST_CUBIT',
      );
    }

    // 💾 CẬP NHẬT CACHE DANH SÁCH CONVERSATIONS
    _updateCacheWithLatestConversations(allConversations);

    // ⭐⭐⭐ CRITICAL: CẬP NHẬT CACHE TIN NHẮN CỦA CONVERSATION
    // Đảm bảo khi ở trang khác mà có tin nhắn đến,
    // quay lại trang tin nhắn sẽ hiện tin nhắn mới luôn
    _cacheService.addMessageToCache(message.conversationId, message.toJson());

    print(
      '💾 === CACHE UPDATED FOR ALL ${allConversations.length} CONVERSATIONS + MESSAGE ===\n',
    );
  }

  /// 🔌 Handle connection status change
  void _handleConnectionChange(bool isConnected) {
    _logger.info(
      '🔌 [Connection Changed] isConnected: $isConnected',
      'CONV_LIST_CUBIT',
    );
    // Có thể update UI để hiển thị trạng thái kết nối nếu cần
  }

  /// 🔍 Fetch conversation không có trong list hiện tại
  ///
  /// ⭐ Xử lý tin nhắn đến từ conversation ở trang khác (pagination)
  Future<void> _fetchMissingConversation(
    String conversationId,
    ChatMessageModel message,
  ) async {
    _logger.info(
      '🔍 [Fetch Missing Conversation] ID: $conversationId',
      'CONV_LIST_CUBIT',
    );

    try {
      // ⭐⭐⭐ CRITICAL: Kiểm tra lại một lần nữa để tránh race condition
      if (state is ConversationListLoaded) {
        final currentState = state as ConversationListLoaded;
        final alreadyExists = currentState.conversations.any(
          (c) => c.conversationId == conversationId,
        );
        if (alreadyExists) {
          _logger.info(
            '⏭️ [Skip] Conversation already exists: $conversationId',
            'CONV_LIST_CUBIT',
          );
          return;
        }
      }

      // ✅ OPTION 1: Tạo conversation tạm từ message
      // (Nếu backend không có API get single conversation)
      final tempConversation = ConversationModel(
        conversationId: conversationId,
        status:
            ConversationStatus.open, // ⭐ FIX: Sử dụng 'open' thay vì 'active'
        customer: ChatUserModel(
          id: message.senderId,
          name: message.senderName,
          email: '',
          role: message.senderRole,
        ),
        messages: [],
        lastMessageContent: message.content,
        lastMessageTime: message.createdAt,
        lastSenderName: message.senderName,
        totalMessages: 1,
        unreadMessages: message.senderRole == 'CUSTOMER' ? 1 : 0,
        createdAt: message.createdAt,
        updatedAt: message.createdAt,
      );

      if (state is ConversationListLoaded) {
        final currentState = state as ConversationListLoaded;
        final updatedConversations = [
          tempConversation,
          ...currentState.conversations,
        ];

        emit(currentState.copyWith(conversations: updatedConversations));

        // ✅ Subscribe vào conversation mới (nếu chưa có)
        if (!_activeSubscriptions.contains(conversationId)) {
          _repository.subscribeToConversation(conversationId);
          _activeSubscriptions.add(conversationId);
        }

        _logger.success(
          '✅ Added missing conversation to list',
          'CONV_LIST_CUBIT',
        );
      }

      // ✅ OPTION 2: Nếu có API get single conversation, uncomment:
      // final conversation = await _repository.getConversationById(conversationId);
      // if (state is ConversationListLoaded) {
      //   final currentState = state as ConversationListLoaded;
      //   final updatedConversations = [conversation, ...currentState.conversations];
      //   emit(currentState.copyWith(conversations: updatedConversations));
      // }
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to fetch missing conversation',
        e,
        stackTrace,
        'CONV_LIST_CUBIT',
      );
    }
  }

  /// 📋 Load more conversations (pagination)
  Future<void> loadMore() async {
    if (state is! ConversationListLoaded) return;

    final currentState = state as ConversationListLoaded;

    if (currentState.isLoadingMore || !currentState.hasMoreData) {
      return;
    }

    _logger.info('📋 [Load More Conversations]', 'CONV_LIST_CUBIT');

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      _currentPage++;

      List<ConversationModel> newConversations;

      if (_userRole == 'CUSTOMER') {
        newConversations = await _repository.getMyConversations(
          page: _currentPage,
          size: _pageSize,
        );
      } else if (_statusFilter != null && _statusFilter!.isNotEmpty) {
        newConversations = await _repository.getConversationsByStatus(
          status: _statusFilter!,
          page: _currentPage,
          size: _pageSize,
        );
      } else {
        newConversations = await _repository.getAllConversations(
          page: _currentPage,
          size: _pageSize,
        );
      }

      _logger.success(
        '✅ Loaded ${newConversations.length} more conversations',
        'CONV_LIST_CUBIT',
      );

      // ⭐⭐⭐ CRITICAL: Loại bỏ conversations trùng lặp
      // Trường hợp: Conversation ở page > 0 nhận tin nhắn mới → được đưa lên đầu
      // Khi load more page đó, conversation vẫn còn → bị trùng
      final existingIds = currentState.conversations
          .map((c) => c.conversationId)
          .toSet();

      final uniqueNewConversations = newConversations
          .where((c) => !existingIds.contains(c.conversationId))
          .toList();

      _logger.info(
        '🔍 [Deduplicate] Filtered ${newConversations.length - uniqueNewConversations.length} duplicates',
        'CONV_LIST_CUBIT',
      );

      final updatedConversations = [
        ...currentState.conversations,
        ...uniqueNewConversations,
      ];

      emit(
        currentState.copyWith(
          conversations: updatedConversations,
          hasMoreData: newConversations.length >= _pageSize,
          isLoadingMore: false,
        ),
      );

      // ✅ Subscribe vào các conversations mới load thêm
      if (_userRole == 'ADMIN' || _userRole == 'CUSTOMER_SUPPORT') {
        await _subscribeToConversationChannels(uniqueNewConversations);
      }
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to load more conversations',
        e,
        stackTrace,
        'CONV_LIST_CUBIT',
      );

      emit(
        currentState.copyWith(
          isLoadingMore: false,
          error: 'Không thể tải thêm cuộc trò chuyện',
        ),
      );
    }
  }

  /// 🔄 Refresh danh sách
  Future<void> refresh() async {
    _logger.info('🔄 [Refresh Conversations]', 'CONV_LIST_CUBIT');

    if (state is ConversationListLoaded) {
      emit(
        ConversationListRefreshing(
          (state as ConversationListLoaded).conversations,
        ),
      );
    }

    _currentPage = 0;

    try {
      List<ConversationModel> conversations;

      if (_userRole == 'CUSTOMER') {
        conversations = await _repository.getMyConversations(
          page: _currentPage,
          size: _pageSize,
        );
      } else if (_statusFilter != null && _statusFilter!.isNotEmpty) {
        conversations = await _repository.getConversationsByStatus(
          status: _statusFilter!,
          page: _currentPage,
          size: _pageSize,
        );
      } else {
        conversations = await _repository.getAllConversations(
          page: _currentPage,
          size: _pageSize,
        );
      }

      _logger.success(
        '✅ Refreshed with ${conversations.length} conversations',
        'CONV_LIST_CUBIT',
      );

      // ✅ Sort theo lastMessageTime DESC (mới nhất lên đầu)
      conversations.sort((a, b) {
        final timeA = a.lastMessageTime ?? a.createdAt;
        final timeB = b.lastMessageTime ?? b.createdAt;
        return timeB.compareTo(timeA);
      });

      emit(
        ConversationListLoaded(
          conversations: conversations,
          hasMoreData: conversations.length >= _pageSize,
        ),
      );
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to refresh conversations',
        e,
        stackTrace,
        'CONV_LIST_CUBIT',
      );

      // Giữ lại data cũ nếu refresh thất bại
      if (state is ConversationListRefreshing) {
        final oldConversations =
            (state as ConversationListRefreshing).oldConversations;
        emit(
          ConversationListLoaded(
            conversations: oldConversations,
            hasMoreData: true,
            error: 'Không thể làm mới danh sách',
          ),
        );
      }
    }
  }

  /// 🔍 Filter by status (Admin/Support only)
  Future<void> filterByStatus(String status) async {
    _logger.info('🔍 [Filter By Status] Status: $status', 'CONV_LIST_CUBIT');

    _statusFilter = status;
    await loadConversations(
      userRole: _userRole ?? 'CUSTOMER',
      statusFilter: status,
    );
  }

  /// 🧹 Clear filter
  Future<void> clearFilter() async {
    _logger.info('🧹 [Clear Filter]', 'CONV_LIST_CUBIT');

    _statusFilter = null;
    await loadConversations(userRole: _userRole ?? 'CUSTOMER');
  }

  /// 📖 Đánh dấu conversation đã đọc
  ///
  /// Gọi khi user click vào conversation để:
  /// 1. Gọi API đánh dấu đã đọc
  /// 2. Cập nhật local state (optimistic update)
  Future<void> markConversationAsRead(String conversationId) async {
    _logger.info(
      '📖 [Mark As Read] Conversation: $conversationId',
      'CONV_LIST_CUBIT',
    );

    if (state is! ConversationListLoaded) return;

    final currentState = state as ConversationListLoaded;

    // ✅ Optimistic update: Cập nhật UI ngay lập tức
    final updatedConversations = currentState.conversations.map((conv) {
      if (conv.conversationId == conversationId) {
        return conv.copyWith(unreadMessages: 0);
      }
      return conv;
    }).toList();

    // ✅ NẾU ĐANG SEARCH: Cập nhật CẢ allConversationsCache
    if (currentState.isSearching &&
        currentState.allConversationsCache != null) {
      final updatedCache = currentState.allConversationsCache!.map((conv) {
        if (conv.conversationId == conversationId) {
          return conv.copyWith(unreadMessages: 0);
        }
        return conv;
      }).toList();

      emit(
        currentState.copyWith(
          conversations: updatedConversations,
          allConversationsCache: updatedCache,
        ),
      );

      // Cập nhật cache service với allConversationsCache
      _updateCacheWithLatestConversations(updatedCache);
    } else {
      emit(currentState.copyWith(conversations: updatedConversations));

      // Cập nhật cache service với conversations
      _updateCacheWithLatestConversations(updatedConversations);
    }

    // ✅ Gọi API đánh dấu đã đọc (background)
    try {
      await _repository.markConversationAsRead(conversationId);
      _logger.success('✅ Marked conversation as read', 'CONV_LIST_CUBIT');
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to mark conversation as read',
        e,
        stackTrace,
        'CONV_LIST_CUBIT',
      );
      // Không rollback vì đã có optimistic update
      // Backend sẽ xử lý qua WebSocket nếu cần
    }
  }

  /// 🔍 Search conversations by customer name
  /// ⭐ LỌC CLIENT-SIDE từ danh sách hiện tại
  Future<void> searchConversations(String keyword) async {
    _logger.info('🔍 [Search] Keyword: "$keyword"', 'CONV_LIST_CUBIT');

    if (state is! ConversationListLoaded) return;

    final currentState = state as ConversationListLoaded;

    // Nếu từ khóa rỗng, clear search
    if (keyword.trim().isEmpty) {
      clearSearch();
      return;
    }

    // ✅ LẤY DANH SÁCH ĐẦY ĐỦ
    // Nếu đang search → dùng allConversationsCache
    // Nếu không → dùng conversations hiện tại
    final allConversations = currentState.isSearching
        ? (currentState.allConversationsCache ?? currentState.conversations)
        : currentState.conversations;

    // ✅ LỌC CLIENT-SIDE theo từ khóa
    final searchKeyword = keyword.trim().toLowerCase();
    final searchResults = allConversations.where((conv) {
      return conv.customer.name.toLowerCase().contains(searchKeyword);
    }).toList();

    _logger.success(
      '✅ Found ${searchResults.length}/${allConversations.length} conversations matching "$keyword"',
      'CONV_LIST_CUBIT',
    );

    // ✅ Chuyển sang chế độ search
    emit(
      ConversationListLoaded(
        conversations: searchResults,
        hasMoreData: false,
        isSearching: true,
        searchKeyword: keyword.trim(),
        allConversationsCache: allConversations, // ⭐ Lưu full list
      ),
    );
  }

  /// 🧹 Clear search và trở về danh sách ban đầu
  /// ⭐ TRỞ VỀ CACHE LIST ĐÃ LƯU
  Future<void> clearSearch() async {
    _logger.info('🧹 [Clear Search] Restoring full list...', 'CONV_LIST_CUBIT');

    if (state is! ConversationListLoaded) return;

    final currentState = state as ConversationListLoaded;

    if (!currentState.isSearching) {
      _logger.info('⚠️ Not in search mode, skipping', 'CONV_LIST_CUBIT');
      return;
    }

    // ✅ Trở về danh sách đầy đủ từ allConversationsCache
    final allConversations =
        currentState.allConversationsCache ?? currentState.conversations;

    emit(
      ConversationListLoaded(
        conversations: allConversations,
        hasMoreData: allConversations.length >= _pageSize,
        isSearching: false,
        searchKeyword: '',
        allConversationsCache: null,
      ),
    );

    _logger.success(
      '✅ Restored ${allConversations.length} conversations',
      'CONV_LIST_CUBIT',
    );
  }

  /// 💾 Cập nhật cache với danh sách conversations mới nhất
  Future<void> _updateCacheWithLatestConversations(
    List<ConversationModel> conversations,
  ) async {
    try {
      // ✅ Tạo params key GIỐNG CHÍNH XÁC như repository sử dụng
      Map<String, dynamic> params;

      if (_userRole == 'CUSTOMER') {
        // Key cho getMyConversations
        params = {'prefix': 'my', 'page': 0, 'size': _pageSize};
      } else if (_statusFilter != null && _statusFilter!.isNotEmpty) {
        // Key cho getConversationsByStatus - phải match chính xác với repository
        params = {
          'prefix': 'status',
          'status': _statusFilter,
          'page': 0,
          'size': _pageSize,
        };
      } else {
        // Key cho getAllConversations
        params = {'prefix': 'all', 'page': 0, 'size': _pageSize};
      }

      // ✅ Convert conversations sang format cache GIỐNG CHÍNH XÁC repository
      final cacheData = {
        'conversations': conversations.map((c) => c.toJson()).toList(),
        'count': conversations.length,
      };

      await _cacheService.setConversations(params, cacheData);

      _logger.success(
        '💾 Cache updated with ${conversations.length} conversations (prefix: ${params['prefix']})',
        'CONV_LIST_CUBIT',
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Thất bại khi cập nhật cache conversations',
        e,
        stackTrace,
        'CONV_LIST_CUBIT',
      );
    }
  }

  /// 🚪 Clear all state và subscriptions khi logout
  ///
  /// Được gọi từ AuthCubit khi user logout để:
  /// - Clear _activeSubscriptions (tránh conflict khi login account khác)
  /// - Clear chat cache
  /// - Reset state về initial
  Future<void> clearForLogout() async {
    _logger.info(
      '🚪 [ConversationListCubit] Clearing for logout...',
      'CONV_LIST_CUBIT',
    );

    try {
      // 1️⃣ Clear _activeSubscriptions để tránh conflict khi login account khác
      _logger.info(
        '🔔 Clearing ${_activeSubscriptions.length} active subscriptions',
        'CONV_LIST_CUBIT',
      );
      _activeSubscriptions.clear();

      // 2️⃣ Cancel stream subscriptions
      _newConversationSubscription?.cancel();
      _newConversationSubscription = null;
      _connectionSubscription?.cancel();
      _connectionSubscription = null;
      _messageSubscription?.cancel();
      _messageSubscription = null;

      // 3️⃣ Clear chat cache
      await _cacheService.clearAll();
      _logger.info('💾 Chat cache cleared', 'CONV_LIST_CUBIT');

      // 4️⃣ Reset pagination state
      _currentPage = 0;
      _userRole = null;
      _statusFilter = null;

      // 5️⃣ Emit initial state (KHÔNG close cubit, chỉ reset state)
      emit(const ConversationListInitial());

      _logger.success(
        '✅ [ConversationListCubit] Cleared for logout',
        'CONV_LIST_CUBIT',
      );
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to clear for logout',
        e,
        stackTrace,
        'CONV_LIST_CUBIT',
      );
    }
  }

  /// 🧹 Cleanup
  @override
  Future<void> close() {
    _logger.info('🧹 [ConversationListCubit] Disposing...', 'CONV_LIST_CUBIT');

    _newConversationSubscription?.cancel();
    _connectionSubscription?.cancel();
    _messageSubscription?.cancel(); // ✅ Hủy subscription

    return super.close();
  }
}
