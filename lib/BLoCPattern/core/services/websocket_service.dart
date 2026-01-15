import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../api/api_config.dart';
import 'logger_service.dart';

/// 🔌 WebSocket Service
///
/// Service quản lý WebSocket connection cho realtime features:
/// - Notifications realtime
/// - Order status updates
/// - Chat messages
/// - Cart sync across devices
class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;

  WebSocketChannel? _channel;
  final LoggerService _logger = LoggerService();

  // Stream controllers
  final _notificationController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _orderUpdateController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _chatMessageController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  bool _isConnected = false;
  Timer? _reconnectTimer;
  Timer? _pingTimer;

  WebSocketService._internal();

  /// Get WebSocket URL based on platform
  String get _wsUrl {
    final baseUrl = ApiConfig.baseUrl;
    // Convert http/https to ws/wss
    final wsUrl = baseUrl
        .replaceFirst('http://', 'ws://')
        .replaceFirst('https://', 'wss://');
    return '$wsUrl/ws';
  }

  /// Public streams
  Stream<Map<String, dynamic>> get notificationStream =>
      _notificationController.stream;
  Stream<Map<String, dynamic>> get orderUpdateStream =>
      _orderUpdateController.stream;
  Stream<Map<String, dynamic>> get chatMessageStream =>
      _chatMessageController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;

  bool get isConnected => _isConnected;

  /// Connect to WebSocket
  Future<void> connect({String? token}) async {
    if (_isConnected) {
      _logger.warning('WebSocket already connected');
      return;
    }

    try {
      _logger.info('Connecting to WebSocket: $_wsUrl');

      final uri = Uri.parse(_wsUrl);
      _channel = WebSocketChannel.connect(uri);

      // Send authentication token if provided
      if (token != null) {
        _channel!.sink.add(jsonEncode({'type': 'auth', 'token': token}));
      }

      // Listen to messages
      _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDone,
        cancelOnError: false,
      );

      _isConnected = true;
      _connectionController.add(true);
      _logger.success('WebSocket connected');

      // Start ping to keep connection alive
      _startPingTimer();
    } catch (e) {
      _logger.error('Failed to connect WebSocket', e);
      _scheduleReconnect();
    }
  }

  /// Disconnect WebSocket
  void disconnect() {
    _logger.info('Disconnecting WebSocket');

    _isConnected = false;
    _connectionController.add(false);

    _reconnectTimer?.cancel();
    _pingTimer?.cancel();

    _channel?.sink.close();
    _channel = null;
  }

  /// Send message through WebSocket
  void send(Map<String, dynamic> message) {
    if (!_isConnected || _channel == null) {
      _logger.warning('Cannot send message: WebSocket not connected');
      return;
    }

    try {
      _channel!.sink.add(jsonEncode(message));
      _logger.debug('Sent WebSocket message: ${message['type']}');
    } catch (e) {
      _logger.error('Failed to send WebSocket message', e);
    }
  }

  /// Handle incoming message
  void _onMessage(dynamic message) {
    try {
      final data = jsonDecode(message as String) as Map<String, dynamic>;
      final type = data['type'] as String?;

      _logger.debug('Received WebSocket message: $type');

      switch (type) {
        case 'notification':
          _notificationController.add(data);
          break;
        case 'order_update':
          _orderUpdateController.add(data);
          break;
        case 'chat_message':
          _chatMessageController.add(data);
          break;
        case 'pong':
          // Heartbeat response
          break;
        default:
          _logger.warning('Unknown WebSocket message type: $type');
      }
    } catch (e) {
      _logger.error('Failed to parse WebSocket message', e);
    }
  }

  /// Handle error
  void _onError(error) {
    _logger.error('WebSocket error', error);
    _isConnected = false;
    _connectionController.add(false);
    _scheduleReconnect();
  }

  /// Handle connection close
  void _onDone() {
    _logger.warning('WebSocket connection closed');
    _isConnected = false;
    _connectionController.add(false);
    _scheduleReconnect();
  }

  /// Schedule reconnection
  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      _logger.info('Attempting to reconnect WebSocket...');
      connect();
    });
  }

  /// Start ping timer to keep connection alive
  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_isConnected) {
        send({'type': 'ping'});
      }
    });
  }

  /// Subscribe to specific channel
  void subscribe(String channel) {
    send({'type': 'subscribe', 'channel': channel});
  }

  /// Unsubscribe from channel
  void unsubscribe(String channel) {
    send({'type': 'unsubscribe', 'channel': channel});
  }

  /// Dispose resources
  void dispose() {
    disconnect();
    _notificationController.close();
    _orderUpdateController.close();
    _chatMessageController.close();
    _connectionController.close();
  }
}
