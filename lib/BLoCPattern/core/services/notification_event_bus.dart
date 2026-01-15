// lib/BLoCPattern/core/services/notification_event_bus.dart

import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';

/// 🔔 Event types for notification events
enum NotificationEventType {
  /// New notification received (foreground)
  received,

  /// Notification tapped by user
  tapped,

  /// Notification list should refresh
  shouldRefresh,
}

/// 🔔 Notification Event - Chứa thông tin về notification event
class NotificationEvent {
  final NotificationEventType type;
  final String? title;
  final String? body;
  final Map<String, dynamic>? data;
  final DateTime timestamp;

  NotificationEvent({
    required this.type,
    this.title,
    this.body,
    this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Tạo event từ RemoteMessage
  factory NotificationEvent.fromRemoteMessage(
    RemoteMessage message, {
    NotificationEventType type = NotificationEventType.received,
  }) {
    return NotificationEvent(
      type: type,
      title: message.notification?.title,
      body: message.notification?.body,
      data: message.data,
    );
  }

  /// Check xem notification có phải cho manager không
  bool get isManagerNotification {
    return data?['type'] == 'manager_notification';
  }

  /// Check xem notification có phải cho customer không
  bool get isCustomerNotification {
    return data?['type'] == 'customer_notification';
  }

  @override
  String toString() {
    return 'NotificationEvent(type: $type, title: $title, isManager: $isManagerNotification)';
  }
}

/// 🚌 Notification Event Bus - Singleton để broadcast FCM events
///
/// Sử dụng:
/// ```dart
/// // Listen events
/// NotificationEventBus().stream.listen((event) {
///   if (event.type == NotificationEventType.received) {
///     // Handle new notification
///   }
/// });
///
/// // Emit event
/// NotificationEventBus().emit(NotificationEvent(...));
/// ```
class NotificationEventBus {
  // Singleton
  static final NotificationEventBus _instance =
      NotificationEventBus._internal();
  factory NotificationEventBus() => _instance;
  NotificationEventBus._internal();

  // Stream controller - broadcast để nhiều listener cùng nhận
  final _controller = StreamController<NotificationEvent>.broadcast();

  /// Stream để listen events
  Stream<NotificationEvent> get stream => _controller.stream;

  /// Emit một notification event
  void emit(NotificationEvent event) {
    print('🚌 [NotificationEventBus] Emitting: $event');
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  /// Emit event từ RemoteMessage (tiện lợi)
  void emitFromRemoteMessage(
    RemoteMessage message, {
    NotificationEventType type = NotificationEventType.received,
  }) {
    emit(NotificationEvent.fromRemoteMessage(message, type: type));
  }

  /// Emit refresh signal (khi cần reload list)
  void emitRefresh() {
    emit(NotificationEvent(type: NotificationEventType.shouldRefresh));
  }

  /// Dispose (thường không cần gọi vì singleton)
  void dispose() {
    _controller.close();
  }
}
