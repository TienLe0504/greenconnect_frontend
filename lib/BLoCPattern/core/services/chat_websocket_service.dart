import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../api/api_config.dart';
import '../cache/services/auth_cache_service.dart';
import '../models/chat/chat_message_model.dart';
import '../responses/chat/chat_responses.dart';
import '../services/logger_service.dart';

/// 🔌 Chat WebSocket Service
///
/// Service quản lý WebSocket connection cho chat system:
/// - STOMP qua SockJS
/// - JWT Authentication
/// - Auto reconnect
/// - Message broadcast/ACK handling
/// - Support notifications
class ChatWebSocketService {
  static final ChatWebSocketService _instance =
      ChatWebSocketService._internal();
  factory ChatWebSocketService() => _instance;

  final AuthCacheService _authCache = AuthCacheService();
  final LoggerService _logger = LoggerService();

  StompClient? _stompClient;
  bool _isConnected = false;
  Timer? _reconnectTimer;
  String? _currentAccessToken;

  // ✅ Reconnect attempts tracking
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 3;

  // ⭐ NEW: Completer để đợi connection hoàn thành
  Completer<bool>? _connectionCompleter;

  // ⭐ NEW: Queue cho pending subscriptions
  final List<void Function()> _pendingSubscriptions = [];

  // Stream controllers
  final _messageController = StreamController<ChatMessageModel>.broadcast();
  final _ackController = StreamController<ChatMessageModel>.broadcast();
  final _errorController = StreamController<ChatMessageModel>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();
  final _newConversationController =
      StreamController<NewConversationNotification>.broadcast();

  // Subscription tracking
  final Map<String, StompUnsubscribe> _subscriptions = {};

  ChatWebSocketService._internal();

  /// Public streams
  Stream<ChatMessageModel> get messageStream => _messageController.stream;
  Stream<ChatMessageModel> get ackStream => _ackController.stream;
  Stream<ChatMessageModel> get errorStream => _errorController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;
  Stream<NewConversationNotification> get newConversationStream =>
      _newConversationController.stream;

  bool get isConnected => _isConnected;

  /// Get WebSocket URL
  String get _wsUrl {
    try {
      final baseUrl = ApiConfig.baseUrl.trim();

      // Parse URL để lấy components
      final uri = Uri.parse(baseUrl);

      // ⭐ Platform-specific WebSocket URL
      String finalUrl;

      if (kIsWeb) {
        // ✅ WEB: Giữ nguyên scheme http/https (SockJS sẽ tự xử lý)
        // Browser tự động upgrade lên ws/wss
        final cleanUrl = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl;
        finalUrl = '$cleanUrl/ws/websocket';
        _logger.info('🌐 [WEB] WebSocket URL: $finalUrl', 'CHAT_WS');
      } else {
        // ✅ MOBILE: BẮT BUỘC phải dùng ws/wss scheme
        // dart:io WebSocket không chấp nhận http/https
        String wsScheme;
        if (uri.scheme == 'https') {
          wsScheme = 'wss';
        } else if (uri.scheme == 'http') {
          wsScheme = 'ws';
        } else {
          // Nếu đã là ws/wss thì giữ nguyên
          wsScheme = uri.scheme;
        }

        // Xây dựng lại URL với scheme mới
        final wsUri = Uri(
          scheme: wsScheme,
          host: uri.host,
          port: uri.port,
          path: '/ws/websocket',
        );

        finalUrl = wsUri.toString();
        _logger.info('📱 [MOBILE] BaseURL: $baseUrl', 'CHAT_WS');
        _logger.info('📱 [MOBILE] Converted to: $finalUrl', 'CHAT_WS');
        _logger.info(
          '📱 [MOBILE] Scheme: ${uri.scheme} → $wsScheme',
          'CHAT_WS',
        );
      }

      return finalUrl;
    } catch (e) {
      _logger.error('❌ Error building WebSocket URL', e, null, 'CHAT_WS');
      // Fallback
      return kIsWeb
          ? '${ApiConfig.baseUrl}/ws/websocket'
          : 'ws://10.0.2.2:8080/ws/websocket';
    }
  }

  /// 🔌 Connect to WebSocket với JWT Authentication
  Future<void> connect() async {
    if (_isConnected) {
      _logger.warning('WebSocket already connected', 'CHAT_WS');
      return;
    }

    try {
      // ✅ BƯỚC 1: LẤY TOKEN MỚI NHẤT
      _currentAccessToken = await _authCache.getStoredAccessToken();
      if (_currentAccessToken == null || _currentAccessToken!.isEmpty) {
        _logger.error(
          'No access token available for WebSocket connection',
          null,
          null,
          'CHAT_WS',
        );
        return;
      }

      // ✅ BƯỚC 2: KIỂM TRA TOKEN CÓ EXPIRED KHÔNG
      if (await _isTokenExpiringSoon()) {
        _logger.warning(
          '⏰ Token expiring soon or expired, refreshing before connect...',
          'CHAT_WS',
        );

        final refreshed = await _refreshTokenBeforeConnect();

        if (!refreshed) {
          _logger.error(
            'Token refresh failed, cannot connect WebSocket',
            null,
            null,
            'CHAT_WS',
          );

          // Nếu refresh thất bại và đã retry nhiều lần, dừng lại
          if (_reconnectAttempts >= _maxReconnectAttempts) {
            _logger.error(
              'Max reconnect attempts reached, giving up',
              null,
              null,
              'CHAT_WS',
            );
            _reconnectAttempts = 0; // Reset counter
            return;
          }

          _scheduleReconnect();
          return;
        }

        _logger.success('✅ Token refreshed successfully', 'CHAT_WS');
      }

      final wsUrl = _wsUrl;

      // ⭐ CRITICAL: Validate URL scheme cho mobile
      if (!kIsWeb) {
        final uri = Uri.parse(wsUrl);
        if (uri.scheme != 'ws' && uri.scheme != 'wss') {
          _logger.error(
            '❌ Invalid WebSocket scheme for mobile: ${uri.scheme}. Must be ws:// or wss://',
            null,
            null,
            'CHAT_WS',
          );
          return;
        }
      }

      _logger.info('🔌 Connecting to Chat WebSocket: $wsUrl', 'CHAT_WS');

      // ⭐ CRITICAL: Nếu có _stompClient cũ, phải deactivate trước
      if (_stompClient != null) {
        try {
          _stompClient!.deactivate();
        } catch (e) {
          _logger.warning('Error deactivating old STOMP client: $e', 'CHAT_WS');
        }
        _stompClient = null;
      }

      _stompClient = StompClient(
        config: StompConfig(
          url: wsUrl,

          // ⭐ CRITICAL: Gửi JWT token trong header khi CONNECT
          stompConnectHeaders: {'Authorization': 'Bearer $_currentAccessToken'},

          // ⭐ WebSocket headers (cũng gửi token)
          webSocketConnectHeaders: {
            'Authorization': 'Bearer $_currentAccessToken',
          },

          onConnect: _onConnect,
          onDisconnect: _onDisconnect,
          onStompError: _onStompError,
          onWebSocketError: _onWebSocketError,

          // ⭐ DISABLE auto-reconnect để tự quản lý (tránh cache URL cũ)
          reconnectDelay: Duration.zero, // Disable auto-reconnect
          // ⭐⭐⭐ HEARTBEAT: 25 giây theo yêu cầu backend
          // Giúp phát hiện connection loss nhanh hơn và tránh bị server ngắt kết nối
          heartbeatIncoming: const Duration(milliseconds: 25000),
          heartbeatOutgoing: const Duration(milliseconds: 25000),

          // ⭐ Connection timeout
          connectionTimeout: const Duration(seconds: 10),
        ),
      );

      _stompClient!.activate();
      _logger.info('✅ WebSocket activation initiated', 'CHAT_WS');

      // ⭐ Tạo Completer mới cho connection này
      _connectionCompleter = Completer<bool>();

      // ✅ Đợi connection với timeout để phát hiện lỗi sớm
      final connected = await _connectionCompleter!.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () {
          _logger.warning(
            '⏰ WebSocket connection timeout after 12s',
            'CHAT_WS',
          );
          return false;
        },
      );

      if (!connected) {
        _logger.warning(
          '⏰ WebSocket connection failed, scheduling retry',
          'CHAT_WS',
        );
        _scheduleReconnect();
      } else {
        _logger.success(
          '✅ WebSocket connection ready for subscriptions',
          'CHAT_WS',
        );
      }
    } catch (e, stackTrace) {
      _logger.error('❌ Failed to connect WebSocket', e, stackTrace, 'CHAT_WS');
      _connectionController.add(false);
      _scheduleReconnect();
    }
  }

  /// 🎯 Callback khi kết nối thành công
  void _onConnect(StompFrame frame) {
    _isConnected = true;
    _connectionController.add(true);
    _logger.success('✅ Chat WebSocket connected successfully', 'CHAT_WS');
    _logger.info('🎉 STOMP Connection established', 'CHAT_WS');

    // ✅ Reset reconnect counter khi connect thành công
    _reconnectAttempts = 0;

    // Reset reconnect timer
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    // ⭐ Complete completer để thông báo connection đã sẵn sàng
    if (_connectionCompleter != null && !_connectionCompleter!.isCompleted) {
      _connectionCompleter!.complete(true);
      _logger.info('✅ Connection completer resolved', 'CHAT_WS');
    }

    // ⭐ Xử lý pending subscriptions
    if (_pendingSubscriptions.isNotEmpty) {
      _logger.info(
        '📥 Processing ${_pendingSubscriptions.length} pending subscriptions',
        'CHAT_WS',
      );
      for (final subscription in _pendingSubscriptions) {
        subscription();
      }
      _pendingSubscriptions.clear();
    }

    // ✅ CRITICAL: Re-subscribe to all previous subscriptions after reconnect
    if (_subscriptions.isNotEmpty) {
      _logger.info(
        '🔄 Re-subscribing to ${_subscriptions.length} previous subscriptions after reconnect',
        'CHAT_WS',
      );
      final destinationsToRestore = _subscriptions.keys.toList();
      _subscriptions.clear(); // Clear old references

      for (final destination in destinationsToRestore) {
        _logger.info('🔄 Re-subscribing to $destination', 'CHAT_WS');

        if (destination.startsWith('/topic/conversations/')) {
          final conversationId = destination.split('/').last;
          subscribeToConversation(conversationId);
        } else if (destination == '/user/queue/acks') {
          subscribeToAcks();
        } else if (destination == '/user/queue/errors') {
          subscribeToErrors();
        } else if (destination == '/topic/support/notifications') {
          subscribeToSupportNotifications();
        }
      }
    }
  }

  /// 🔌 Callback khi ngắt kết nối
  void _onDisconnect(StompFrame frame) {
    _isConnected = false;
    _connectionController.add(false);
    _logger.warning('⚠️ Chat WebSocket disconnected', 'CHAT_WS');
    _logger.info('🔌 STOMP Disconnected', 'CHAT_WS');

    // ✅ Keep subscriptions map to re-subscribe after reconnect
    // Don't clear _subscriptions here - we need to restore them

    // ✅ Don't null out _stompClient - STOMP will auto-reconnect
    // Nulling it breaks the reconnection mechanism
  }

  /// ❌ Callback khi có lỗi STOMP
  void _onStompError(StompFrame frame) {
    _logger.error('❌ STOMP Error: ${frame.body}', null, null, 'CHAT_WS');
    _isConnected = false;
    _connectionController.add(false);

    // ✅ KIỂM TRA NẾU LÀ TOKEN_EXPIRED
    if (frame.body != null &&
        (frame.body!.contains('TOKEN_EXPIRED') ||
            frame.body!.contains('TOKEN_EXPIRED_OR_INVALID'))) {
      _logger.warning(
        '⏰ Token expired during WebSocket connect, will refresh and retry',
        'CHAT_WS',
      );

      // Đóng connection hiện tại
      _stompClient?.deactivate();
      _stompClient = null;

      // Tăng counter
      _reconnectAttempts++;

      // Schedule reconnect (sẽ tự động refresh token)
      _scheduleReconnect();
    }
  }

  /// ❌ Callback khi có lỗi WebSocket
  void _onWebSocketError(dynamic error) {
    final errorMsg = error.toString();

    // ⭐ Log chi tiết hơn để debug
    _logger.error('❌ WebSocket Error: $errorMsg', error, null, 'CHAT_WS');

    _isConnected = false;
    _connectionController.add(false);

    // ⭐ CRITICAL: Clean up _stompClient để force tạo mới với URL đúng
    if (_stompClient != null) {
      try {
        _stompClient!.deactivate();
      } catch (e) {
        _logger.warning(
          'Error deactivating STOMP client after error: $e',
          'CHAT_WS',
        );
      }
      _stompClient = null;
    }

    // ⭐ Schedule reconnect cho tất cả lỗi WebSocket
    if (_reconnectTimer == null || !_reconnectTimer!.isActive) {
      _scheduleReconnect();
    }
  }

  /// 📥 Subscribe vào conversation channel để nhận tin nhắn
  ///
  /// Destination: /topic/conversations/{conversationId}
  void subscribeToConversation(String conversationId) {
    if (!_isConnected) {
      _logger.warning('Cannot subscribe: WebSocket not connected', 'CHAT_WS');
      return;
    }

    final destination = '/topic/conversations/$conversationId';

    // Nếu đã subscribe rồi thì bỏ qua
    if (_subscriptions.containsKey(destination)) {
      _logger.info('Already subscribed to $destination', 'CHAT_WS');
      return;
    }

    _logger.info('📥 Subscribing to $destination', 'CHAT_WS');

    final unsubscribeFn = _stompClient!.subscribe(
      destination: destination,
      callback: (StompFrame frame) {
        _logger.info('📨 Received message from $destination', 'CHAT_WS');
        _handleConversationMessage(frame, conversationId);
      },
    );

    _subscriptions[destination] = unsubscribeFn;
    _logger.success('✅ Subscribed to $destination', 'CHAT_WS');
  }

  /// 📥 Subscribe vào user queue để nhận ACK
  ///
  /// Destination: /user/queue/acks
  void subscribeToAcks() {
    if (!_isConnected) {
      _logger.warning(
        'Cannot subscribe to ACKs: WebSocket not connected',
        'CHAT_WS',
      );
      return;
    }

    const destination = '/user/queue/acks';

    if (_subscriptions.containsKey(destination)) {
      _logger.info('Already subscribed to $destination', 'CHAT_WS');
      return;
    }

    _logger.info('📥 Subscribing to $destination', 'CHAT_WS');

    final unsubscribeFn = _stompClient!.subscribe(
      destination: destination,
      callback: (StompFrame frame) {
        _logger.info('✅ Received ACK from server', 'CHAT_WS');
        _handleAckMessage(frame);
      },
    );

    _subscriptions[destination] = unsubscribeFn;
    _logger.success('✅ Subscribed to ACKs', 'CHAT_WS');
  }

  /// 📥 Subscribe vào user queue để nhận error notifications
  ///
  /// Destination: /user/queue/errors
  void subscribeToErrors() {
    if (!_isConnected) {
      _logger.warning(
        'Cannot subscribe to errors: WebSocket not connected',
        'CHAT_WS',
      );
      return;
    }

    const destination = '/user/queue/errors';

    if (_subscriptions.containsKey(destination)) {
      _logger.info('Already subscribed to $destination', 'CHAT_WS');
      return;
    }

    _logger.info('📥 Subscribing to $destination', 'CHAT_WS');

    final unsubscribeFn = _stompClient!.subscribe(
      destination: destination,
      callback: (StompFrame frame) {
        _logger.error(
          '❌ Received error notification from server',
          null,
          null,
          'CHAT_WS',
        );
        _handleErrorMessage(frame);
      },
    );

    _subscriptions[destination] = unsubscribeFn;
    _logger.success('✅ Subscribed to error notifications', 'CHAT_WS');
  }

  /// 📥 Subscribe vào support notifications (dành cho Admin/Support)
  ///
  /// Destination: /topic/support/notifications
  void subscribeToSupportNotifications() {
    if (!_isConnected) {
      _logger.warning(
        'Cannot subscribe to support notifications: WebSocket not connected',
        'CHAT_WS',
      );
      return;
    }

    const destination = '/topic/support/notifications';

    if (_subscriptions.containsKey(destination)) {
      _logger.info('Already subscribed to $destination', 'CHAT_WS');
      return;
    }

    _logger.info('📥 Subscribing to $destination (Admin/Support)', 'CHAT_WS');

    final unsubscribeFn = _stompClient!.subscribe(
      destination: destination,
      callback: (StompFrame frame) {
        _logger.info('🔔 Received new conversation notification', 'CHAT_WS');
        _handleNewConversationNotification(frame);
      },
    );

    _subscriptions[destination] = unsubscribeFn;
    _logger.success('✅ Subscribed to support notifications', 'CHAT_WS');
  }

  /// 📤 Gửi tin nhắn qua WebSocket
  ///
  /// Destination: /app/chat.send/{conversationId}
  void sendMessage(String conversationId, Map<String, dynamic> messageData) {
    if (!_isConnected) {
      _logger.error(
        'Cannot send message: WebSocket not connected',
        null,
        null,
        'CHAT_WS',
      );
      // Tạo error message để UI xử lý
      final errorMsg = ChatMessageModel(
        tempMessageId: messageData['tempMessageId'] as String,
        conversationId: conversationId,
        senderId: '',
        senderName: '',
        senderRole: '',
        content: messageData['content'] as String,
        messageType: MessageType.text,
        status: MessageStatus.failed,
        createdAt: DateTime.now(),
        errorMessage: 'WebSocket not connected',
      );
      _errorController.add(errorMsg);
      return;
    }

    final destination = '/app/chat.send/$conversationId';

    _logger.info('📤 Sending message to $destination', 'CHAT_WS');
    _logger.debug('Message data: $messageData', 'CHAT_WS');

    try {
      _stompClient!.send(
        destination: destination,
        body: jsonEncode(messageData),
      );
      _logger.success('✅ Message sent successfully', 'CHAT_WS');
    } catch (e, stackTrace) {
      _logger.error('❌ Failed to send message', e, stackTrace, 'CHAT_WS');

      // Tạo error message
      final errorMsg = ChatMessageModel(
        tempMessageId: messageData['tempMessageId'] as String,
        conversationId: conversationId,
        senderId: '',
        senderName: '',
        senderRole: '',
        content: messageData['content'] as String,
        messageType: MessageType.text,
        status: MessageStatus.failed,
        createdAt: DateTime.now(),
        errorMessage: e.toString(),
      );
      _errorController.add(errorMsg);
    }
  }

  /// 📖 Đánh dấu conversation đã đọc qua WebSocket
  ///
  /// Destination: /app/chat.markRead/{conversationId}
  void markAsRead(String conversationId) {
    if (!_isConnected) {
      _logger.warning(
        'Cannot mark as read: WebSocket not connected',
        'CHAT_WS',
      );
      return;
    }

    final destination = '/app/chat.markRead/$conversationId';

    _logger.info('📖 Marking conversation as read: $destination', 'CHAT_WS');

    try {
      _stompClient!.send(
        destination: destination,
        body: jsonEncode({}), // Empty body
      );
      _logger.success('✅ Marked as read successfully', 'CHAT_WS');
    } catch (e, stackTrace) {
      _logger.error('❌ Failed to mark as read', e, stackTrace, 'CHAT_WS');
    }
  }

  /// 🔄 Unsubscribe khỏi conversation
  void unsubscribeFromConversation(String conversationId) {
    final destination = '/topic/conversations/$conversationId';

    if (_subscriptions.containsKey(destination)) {
      _logger.info('📤 Unsubscribing from $destination', 'CHAT_WS');
      _subscriptions[destination]!.call();
      _subscriptions.remove(destination);
      _logger.success('✅ Unsubscribed from $destination', 'CHAT_WS');
    }
  }

  /// 🔄 Xử lý tin nhắn từ conversation channel
  void _handleConversationMessage(StompFrame frame, String conversationId) {
    try {
      if (frame.body == null || frame.body!.isEmpty) {
        _logger.warning('Received empty message body', 'CHAT_WS');
        return;
      }

      final messageData = jsonDecode(frame.body!) as Map<String, dynamic>;
      _logger.debug('Parsed message data: $messageData', 'CHAT_WS');

      // ⭐ FIX: Nếu backend không gửi conversationId, lấy từ destination path
      if (messageData['conversationId'] == null ||
          (messageData['conversationId'] as String).isEmpty) {
        messageData['conversationId'] = conversationId;
        _logger.info(
          '🔧 [FIX] Added missing conversationId: $conversationId',
          'CHAT_WS',
        );
      }

      final message = ChatMessageModel.fromJson(messageData);
      _messageController.add(message);

      _logger.success('✅ Message added to stream', 'CHAT_WS');
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to parse conversation message',
        e,
        stackTrace,
        'CHAT_WS',
      );
    }
  }

  /// 🔄 Xử lý ACK message
  void _handleAckMessage(StompFrame frame) {
    try {
      if (frame.body == null || frame.body!.isEmpty) {
        _logger.warning('Received empty ACK body', 'CHAT_WS');
        return;
      }

      final ackData = jsonDecode(frame.body!) as Map<String, dynamic>;
      _logger.debug('Parsed ACK data: $ackData', 'CHAT_WS');

      final message = ChatMessageModel.fromJson(ackData);
      _ackController.add(message);

      _logger.success('✅ ACK added to stream', 'CHAT_WS');
    } catch (e, stackTrace) {
      _logger.error('❌ Failed to parse ACK message', e, stackTrace, 'CHAT_WS');
    }
  }

  /// 🔄 Xử lý error message
  void _handleErrorMessage(StompFrame frame) {
    try {
      if (frame.body == null || frame.body!.isEmpty) {
        _logger.warning('Received empty error body', 'CHAT_WS');
        return;
      }

      final errorData = jsonDecode(frame.body!) as Map<String, dynamic>;
      _logger.debug('Parsed error data: $errorData', 'CHAT_WS');

      final message = ChatMessageModel.fromJson(errorData);
      _errorController.add(message);

      _logger.success('✅ Error message added to stream', 'CHAT_WS');
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to parse error message',
        e,
        stackTrace,
        'CHAT_WS',
      );
    }
  }

  /// 🔄 Xử lý new conversation notification
  void _handleNewConversationNotification(StompFrame frame) {
    try {
      if (frame.body == null || frame.body!.isEmpty) {
        _logger.warning('Received empty notification body', 'CHAT_WS');
        return;
      }

      final notificationData = jsonDecode(frame.body!) as Map<String, dynamic>;
      _logger.debug('Parsed notification data: $notificationData', 'CHAT_WS');

      final notification = NewConversationNotification.fromJson(
        notificationData,
      );
      _newConversationController.add(notification);

      _logger.success(
        '✅ New conversation notification added to stream',
        'CHAT_WS',
      );
    } catch (e, stackTrace) {
      _logger.error(
        '❌ Failed to parse new conversation notification',
        e,
        stackTrace,
        'CHAT_WS',
      );
    }
  }

  /// ⏰ Kiểm tra token có sắp hết hạn không (< 1 phút)
  Future<bool> _isTokenExpiringSoon() async {
    try {
      if (_currentAccessToken == null) return true;

      // Parse JWT để lấy exp time
      final parts = _currentAccessToken!.split('.');
      if (parts.length != 3) return true;

      // Decode payload (base64)
      final payload = parts[1];
      final normalized = base64.normalize(payload);
      final resp = utf8.decode(base64.decode(normalized));
      final payloadMap = json.decode(resp) as Map<String, dynamic>;

      if (!payloadMap.containsKey('exp')) return true;

      final exp = payloadMap['exp'] as int;
      // ✅ FIX: JWT exp là UTC timestamp, phải so sánh với UTC time
      final expTime = DateTime.fromMillisecondsSinceEpoch(
        exp * 1000,
        isUtc: true,
      );
      final now = DateTime.now().toUtc();

      // Nếu còn < 60 giây hoặc đã hết hạn thì cần refresh
      final timeLeft = expTime.difference(now).inSeconds;

      _logger.info(
        '⏰ Token expires at ${expTime.toIso8601String()}, now is ${now.toIso8601String()}, $timeLeft seconds left',
        'CHAT_WS',
      );

      return timeLeft < 60;
    } catch (e) {
      _logger.warning('Cannot parse token expiry, assuming expired', 'CHAT_WS');
      return true;
    }
  }

  /// 🔄 Refresh token trước khi connect WebSocket
  Future<bool> _refreshTokenBeforeConnect() async {
    try {
      _logger.info(
        '🔄 Refreshing token before WebSocket connect...',
        'CHAT_WS',
      );

      final refreshToken = await _authCache.getStoredRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        _logger.error('No refresh token available', null, null, 'CHAT_WS');
        return false;
      }

      // ✅ Gọi API refresh token
      final dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));

      final response = await dio.post(
        '/users/refresh',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        if (data['code'] == 1000 && data.containsKey('data')) {
          final tokenData = data['data'] as Map<String, dynamic>;
          final newAccessToken = tokenData['accessToken'] as String;
          final newRefreshToken = tokenData['refreshToken'] as String;

          // Lưu token mới
          await _authCache.tokenStorage.saveAccessToken(newAccessToken);
          await _authCache.tokenStorage.saveRefreshToken(newRefreshToken);

          // Cập nhật token hiện tại
          _currentAccessToken = newAccessToken;

          _logger.success('✅ Token refreshed successfully', 'CHAT_WS');
          return true;
        }
      }

      return false;
    } catch (e, stackTrace) {
      _logger.error('❌ Failed to refresh token', e, stackTrace, 'CHAT_WS');
      return false;
    }
  }

  /// 🔄 Schedule reconnect
  void _scheduleReconnect() {
    if (_reconnectTimer != null && _reconnectTimer!.isActive) {
      return;
    }

    // ✅ Tăng delay theo số lần retry (exponential backoff)
    // Bắt đầu từ 2 giây, tăng dần lên tối đa 30 giây
    int delaySeconds;
    if (_reconnectAttempts == 0) {
      delaySeconds = 2; // Lần đầu: 2 giây
    } else if (_reconnectAttempts == 1) {
      delaySeconds = 3; // Lần 2: 3 giây
    } else if (_reconnectAttempts == 2) {
      delaySeconds = 5; // Lần 3: 5 giây
    } else {
      // Exponential backoff: 5 * (attempt + 1), max 30 giây
      delaySeconds = 5 * (_reconnectAttempts + 1);
      if (delaySeconds > 30) delaySeconds = 30; // Max 30 seconds
    }

    _logger.info(
      '⏰ Scheduling reconnect in $delaySeconds seconds (attempt ${_reconnectAttempts + 1})...',
      'CHAT_WS',
    );

    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      _logger.info('🔄 Attempting to reconnect...', 'CHAT_WS');
      connect(); // Sẽ tự động refresh token nếu cần
    });
  }

  /// 🔌 Disconnect WebSocket
  void disconnect() {
    _logger.info('🔌 Disconnecting Chat WebSocket', 'CHAT_WS');

    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    // Unsubscribe tất cả
    for (final unsubscribe in _subscriptions.values) {
      unsubscribe.call();
    }
    _subscriptions.clear();

    // Deactivate STOMP client
    _stompClient?.deactivate();
    _stompClient = null;

    _isConnected = false;
    _connectionController.add(false);

    _logger.success('✅ Chat WebSocket disconnected', 'CHAT_WS');
  }

  /// 🧹 Cleanup resources
  void dispose() {
    disconnect();
    _messageController.close();
    _ackController.close();
    _errorController.close();
    _connectionController.close();
    _newConversationController.close();
  }
}
