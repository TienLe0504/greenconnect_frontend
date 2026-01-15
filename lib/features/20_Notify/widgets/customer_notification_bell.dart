// lib/features/20_Notify/widgets/customer_notification_bell.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_state.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notification_read_tracker.dart';
import 'package:green_connect/BLoCPattern/core/services/notification_event_bus.dart';
import 'package:green_connect/features/20_Notify/popup_notify.dart';
import 'package:green_connect/features/0_auth/hover_popup.dart';

/// 🔔 Customer Notification Bell Widget
///
/// Widget chuông thông báo với:
/// - FCM listener → chuông rung animation khi có notification mới
/// - Badge đỏ hiển thị số lượng chưa đọc
/// - Auto reload danh sách khi nhận FCM
/// - HoverPopup hiển thị danh sách thông báo gần đây
class CustomerNotificationBell extends StatefulWidget {
  /// Offset X cho popup (điều chỉnh vị trí popup)
  final double popupOffsetX;

  /// Offset Y cho popup
  final double popupOffsetY;

  /// Icon size
  final double iconSize;

  const CustomerNotificationBell({
    super.key,
    this.popupOffsetX = -55,
    this.popupOffsetY = 8,
    this.iconSize = 25,
  });

  @override
  State<CustomerNotificationBell> createState() =>
      _CustomerNotificationBellState();
}

class _CustomerNotificationBellState extends State<CustomerNotificationBell>
    with SingleTickerProviderStateMixin {
  // Stream subscription cho read events
  StreamSubscription<NotificationReadEvent>? _readEventSubscription;
  final NotificationReadTracker _readTracker = NotificationReadTracker();

  // 🚌 FCM Event Bus subscription
  StreamSubscription<NotificationEvent>? _fcmEventSubscription;

  // 🔔 Animation controller cho chuông rung
  late AnimationController _bellAnimationController;
  bool _isRinging = false;

  @override
  void initState() {
    super.initState();

    // Setup bell animation
    _bellAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    // Load initial notifications
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationCubit>().loadRecentCustomerNotifications();
    });

    // Listen read events để update UI
    _readEventSubscription = _readTracker.eventStream.listen(_handleReadEvent);

    // 🚌 Listen FCM events từ Event Bus
    _fcmEventSubscription = NotificationEventBus().stream.listen(
      _handleFcmEvent,
    );
  }

  @override
  void dispose() {
    _readEventSubscription?.cancel();
    _fcmEventSubscription?.cancel();
    _bellAnimationController.dispose();
    super.dispose();
  }

  /// 🔄 Handle read events từ NotificationReadTracker
  void _handleReadEvent(NotificationReadEvent event) {
    // Không cần xử lý gì đặc biệt vì dùng client-side insertion
  }

  /// 🔔 Khi có FCM đến - CLIENT-SIDE INSERTION + Background Sync
  void _handleFcmEvent(NotificationEvent event) {
    if (event.type == NotificationEventType.received) {
      print('🔔 [CustomerBell] Notification received');

      // 1. Rung chuông
      _ringBell();

      // 2. ✅ Gọi Cubit xử lý: CLIENT-SIDE INSERTION (chèn giả + sync ngầm)
      // KHÔNG gọi loadRecentCustomerNotifications() trực tiếp vì server chưa kịp lưu
      if (mounted) {
        context.read<NotificationCubit>().handleRealtimeNotification(event);
      }
    }
  }

  /// 🔔 Ring the bell animation
  void _ringBell() {
    if (_isRinging) return;
    _isRinging = true;

    // Rung 3 lần
    int count = 0;
    void doRing() {
      if (count < 3 && mounted) {
        _bellAnimationController.forward().then((_) {
          _bellAnimationController.reverse().then((_) {
            count++;
            doRing();
          });
        });
      } else {
        _isRinging = false;
      }
    }

    doRing();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        final cubit = context.read<NotificationCubit>();

        bool hasUnread = false;

        // ✅ Xử lý các state rõ ràng
        // 1. NotificationInitial (sau logout) → không hiện chấm đỏ
        if (state is NotificationInitial) {
          hasUnread = false;
          print('🔔 [CustomerBell] State: NotificationInitial → No badge');
        }
        // 2. RecentNotificationsLoaded → check unreadCount
        else if (state is RecentNotificationsLoaded) {
          hasUnread = state.unreadCount > 0;
          print('🔔 [CustomerBell] State unreadCount: ${state.unreadCount}');
        }
        // 3. Fallback: Check cache nếu state khác (RecentNotificationsLoading, etc.)
        else {
          final cachedData = cubit.cachedRecentCustomerNotifications;
          if (cachedData != null && cachedData.isNotEmpty) {
            hasUnread = cachedData.any((n) => n.isRead != true);
            print('🔔 [CustomerBell] Cache hasUnread: $hasUnread');
          } else {
            print('🔔 [CustomerBell] No cache data → No badge');
          }
        }

        return HoverPopup(
          offsetX: widget.popupOffsetX,
          offsetY: widget.popupOffsetY,
          popup: const PopupNotify(),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                context.go('/profile/notifications');
              },
              borderRadius: BorderRadius.circular(6),
              hoverColor: Colors.grey.shade100,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Stack(
                  children: [
                    // 🔔 Animated bell icon
                    AnimatedBuilder(
                      animation: _bellAnimationController,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle:
                              _bellAnimationController.value *
                              0.5 *
                              ((_bellAnimationController.value > 0.5) ? -1 : 1),
                          child: child,
                        );
                      },
                      child: Icon(
                        Icons.notifications_none,
                        size: widget.iconSize,
                        color: Colors.black87,
                      ),
                    ),
                    // Badge thông báo chưa đọc
                    if (hasUnread)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color.fromARGB(255, 255, 59, 48),
                            border: Border.all(color: Colors.white, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color.fromARGB(
                                  255,
                                  255,
                                  59,
                                  48,
                                ).withOpacity(0.4),
                                blurRadius: 4,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
