// lib/BLoCPattern/blocs/notify/notification_read_tracker.dart

import 'dart:async';
import 'package:flutter/foundation.dart';

/// Callback khi batch được gửi thành công
typedef OnBatchSent = Future<int> Function(List<String> notificationIds);

/// Callback khi batch gửi thất bại
typedef OnBatchFailed =
    void Function(List<String> notificationIds, dynamic error);

/// Service theo dõi và đánh dấu đã đọc notifications
///
/// Features:
/// - Thu thập ID khi notification hiển thị trên màn hình
/// - Debounce 2 giây trước khi gửi batch
/// - Optimistic update UI
/// - Revert nếu server fail
/// - Broadcast stream cho các widget khác
class NotificationReadTracker {
  /// Singleton instance
  static final NotificationReadTracker _instance =
      NotificationReadTracker._internal();
  factory NotificationReadTracker() => _instance;
  NotificationReadTracker._internal();

  /// Set IDs đang chờ gửi
  final Set<String> _pendingIds = {};

  /// Set IDs đã được optimistic mark as read (chưa confirm từ server)
  final Set<String> _optimisticReadIds = {};

  /// Set IDs đã được server confirm
  final Set<String> _confirmedReadIds = {};

  /// Timer debounce
  Timer? _debounceTimer;

  /// Thời gian debounce (ms)
  static const int _debounceMs = 2000;

  /// Callback gửi batch đến server
  OnBatchSent? _onBatchSent;

  /// Callback khi batch fail
  OnBatchFailed? _onBatchFailed;

  /// Stream controller để broadcast sự kiện
  final StreamController<NotificationReadEvent> _eventController =
      StreamController<NotificationReadEvent>.broadcast();

  /// Stream để các widget listen
  Stream<NotificationReadEvent> get eventStream => _eventController.stream;

  /// Check có thông báo chưa đọc không (dựa trên optimistic state)
  bool hasUnread(List<String> notificationIds) {
    for (final id in notificationIds) {
      if (!_optimisticReadIds.contains(id) && !_confirmedReadIds.contains(id)) {
        return true;
      }
    }
    return false;
  }

  /// Check một notification có được đánh dấu đã đọc (optimistic) không
  bool isMarkedAsRead(String id) {
    return _optimisticReadIds.contains(id) || _confirmedReadIds.contains(id);
  }

  /// Đăng ký callback gửi batch
  void registerBatchSender({
    required OnBatchSent onBatchSent,
    OnBatchFailed? onBatchFailed,
  }) {
    _onBatchSent = onBatchSent;
    _onBatchFailed = onBatchFailed;
  }

  /// Track notification khi nó hiển thị trên màn hình
  /// Chỉ track nếu notification chưa đọc (isRead = false)
  void trackVisibleNotification(String id, {bool isRead = false}) {
    // Bỏ qua nếu đã đọc hoặc đang trong pending/optimistic
    if (isRead ||
        _pendingIds.contains(id) ||
        _optimisticReadIds.contains(id) ||
        _confirmedReadIds.contains(id)) {
      return;
    }

    print('[ReadTracker] 👁️ Tracking visible notification: $id');
    _pendingIds.add(id);

    // Optimistic update ngay lập tức
    _optimisticReadIds.add(id);
    _broadcastOptimisticUpdate([id]);

    // Reset debounce timer
    _debounceTimer?.cancel();
    _debounceTimer = Timer(Duration(milliseconds: _debounceMs), _sendBatch);
  }

  /// Track nhiều notifications cùng lúc
  void trackVisibleNotifications(List<String> ids, {List<bool>? isReadList}) {
    for (int i = 0; i < ids.length; i++) {
      final isRead = isReadList != null && i < isReadList.length
          ? isReadList[i]
          : false;
      trackVisibleNotification(ids[i], isRead: isRead);
    }
  }

  /// Gửi batch đến server
  Future<void> _sendBatch() async {
    if (_pendingIds.isEmpty) return;

    final idsToSend = List<String>.from(_pendingIds);
    _pendingIds.clear();

    print('[ReadTracker] 📤 Sending batch: ${idsToSend.length} notifications');

    try {
      if (_onBatchSent != null) {
        final count = await _onBatchSent!(idsToSend);
        print('[ReadTracker] ✅ Server confirmed: $count notifications');

        // Move từ optimistic sang confirmed
        for (final id in idsToSend) {
          _optimisticReadIds.remove(id);
          _confirmedReadIds.add(id);
        }

        // Broadcast confirmed
        _broadcastConfirmed(idsToSend);
      }
    } catch (e) {
      print('[ReadTracker] ❌ Batch failed: $e');

      // Revert optimistic update
      for (final id in idsToSend) {
        _optimisticReadIds.remove(id);
      }

      // Broadcast revert
      _broadcastRevert(idsToSend);

      // Notify callback
      _onBatchFailed?.call(idsToSend, e);
    }
  }

  /// Force gửi batch ngay (không đợi debounce)
  Future<void> flushPending() async {
    _debounceTimer?.cancel();
    await _sendBatch();
  }

  /// Broadcast optimistic update
  void _broadcastOptimisticUpdate(List<String> ids) {
    if (!_eventController.isClosed) {
      _eventController.add(
        NotificationReadEvent(
          type: NotificationReadEventType.optimisticUpdate,
          notificationIds: ids,
        ),
      );
    }
  }

  /// Broadcast confirmed
  void _broadcastConfirmed(List<String> ids) {
    if (!_eventController.isClosed) {
      _eventController.add(
        NotificationReadEvent(
          type: NotificationReadEventType.confirmed,
          notificationIds: ids,
        ),
      );
    }
  }

  /// Broadcast revert
  void _broadcastRevert(List<String> ids) {
    if (!_eventController.isClosed) {
      _eventController.add(
        NotificationReadEvent(
          type: NotificationReadEventType.reverted,
          notificationIds: ids,
        ),
      );
    }
  }

  /// Clear tất cả state (khi logout)
  void clear() {
    _debounceTimer?.cancel();
    _pendingIds.clear();
    _optimisticReadIds.clear();
    _confirmedReadIds.clear();
  }

  /// Dispose
  void dispose() {
    _debounceTimer?.cancel();
    _eventController.close();
  }
}

/// Enum loại event
enum NotificationReadEventType {
  /// Optimistic update (UI cập nhật ngay, chưa confirm từ server)
  optimisticUpdate,

  /// Server đã confirm
  confirmed,

  /// Server fail, revert lại
  reverted,
}

/// Event class
class NotificationReadEvent {
  final NotificationReadEventType type;
  final List<String> notificationIds;

  const NotificationReadEvent({
    required this.type,
    required this.notificationIds,
  });

  @override
  String toString() =>
      'NotificationReadEvent($type, ${notificationIds.length} ids)';
}
