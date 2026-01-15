// lib/features/mobilePlaform/7_notify/widgets/mobile_notification_bell.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_state.dart';
import 'package:green_connect/BLoCPattern/core/services/notification_event_bus.dart';

/// 🔔 Mobile Notification Bell Widget
///
/// Widget icon chuông thông báo cho Mobile Bottom Navigation với:
/// - FCM listener → chuông rung animation khi có notification mới
/// - Badge đỏ hiển thị khi có thông báo chưa đọc
/// - Auto reload danh sách khi nhận FCM
/// - Auto load khi user đăng nhập
/// - Hoạt động cả foreground, background và terminated
class MobileNotificationBell extends StatefulWidget {
  /// Callback khi tap vào icon
  final VoidCallback? onTap;

  /// Icon size
  final double iconSize;

  /// Icon khi không active
  final IconData icon;

  /// Icon khi active
  final IconData activeIcon;

  /// Có đang active không (tab hiện tại)
  final bool isActive;

  /// Màu khi active
  final Color activeColor;

  /// Màu khi không active
  final Color inactiveColor;

  const MobileNotificationBell({
    super.key,
    this.onTap,
    this.iconSize = 22,
    this.icon = Icons.notifications_outlined,
    this.activeIcon = Icons.notifications,
    this.isActive = false,
    this.activeColor = const Color.fromARGB(255, 39, 29, 146),
    this.inactiveColor = const Color(0xFF757575),
  });

  @override
  State<MobileNotificationBell> createState() => _MobileNotificationBellState();
}

class _MobileNotificationBellState extends State<MobileNotificationBell>
    with SingleTickerProviderStateMixin {
  // 🚌 FCM Event Bus subscription
  StreamSubscription<NotificationEvent>? _fcmEventSubscription;

  // 🔐 Auth state subscription
  StreamSubscription? _authSubscription;

  // 🔔 Animation controller cho chuông rung
  late AnimationController _bellAnimationController;
  bool _isRinging = false;

  // Optimistic tracking - local state cho unread indicator
  bool _hasOptimisticUnread = false;

  // Track auth state để biết khi nào reload
  bool _wasAuthenticated = false;

  @override
  void initState() {
    super.initState();

    // Setup bell animation
    _bellAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    // Load initial notifications (nếu đã đăng nhập)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthAndLoadNotifications();
    });

    // 🚌 Listen FCM events từ Event Bus
    _fcmEventSubscription = NotificationEventBus().stream.listen(
      _handleFcmEvent,
    );
  }

  /// 🔐 Kiểm tra auth state và load notifications nếu đã đăng nhập
  void _checkAuthAndLoadNotifications() {
    try {
      final authCubit = context.read<AuthCubit>();
      final authState = authCubit.state;

      // Nếu đã đăng nhập thì load notifications
      if (authState is AuthAuthenticated) {
        _wasAuthenticated = true;
        _loadNotifications();
      }

      // Listen auth changes để reload khi login/logout
      _authSubscription = authCubit.stream.listen(_handleAuthChange);
    } catch (e) {
      print('⚠️ [MobileNotificationBell] AuthCubit not found: $e');
    }
  }

  /// 🔐 Handle auth state changes
  void _handleAuthChange(AuthState authState) {
    if (authState is AuthAuthenticated && !_wasAuthenticated) {
      // User vừa đăng nhập → load notifications
      _wasAuthenticated = true;
      _loadNotifications();
    } else if (authState is AuthUnauthenticated && _wasAuthenticated) {
      // User vừa đăng xuất → clear state
      _wasAuthenticated = false;
      if (mounted) {
        setState(() {
          _hasOptimisticUnread = false;
        });
      }
    }
  }

  void _loadNotifications() {
    try {
      // Load customer notifications cho mobile
      context.read<NotificationCubit>().loadRecentCustomerNotifications();
    } catch (e) {
      print('⚠️ [MobileNotificationBell] Cannot load notifications: $e');
    }
  }

  @override
  void dispose() {
    _fcmEventSubscription?.cancel();
    _authSubscription?.cancel();
    _bellAnimationController.dispose();
    super.dispose();
  }

  /// 🔔 Handle FCM events - trigger bell animation và reload
  void _handleFcmEvent(NotificationEvent event) {
    if (event.type == NotificationEventType.received) {
      // 1. Set hasUnread = true
      if (mounted) {
        setState(() {
          _hasOptimisticUnread = true;
        });
      }

      // 2. Trigger bell animation
      _ringBell();

      // 3. Reload recent notifications
      if (mounted) {
        try {
          context.read<NotificationCubit>().loadRecentCustomerNotifications();
        } catch (e) {
          print('⚠️ [MobileNotificationBell] Cannot reload notifications: $e');
        }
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
    // 🔐 Kiểm tra auth state trước
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        // Nếu chưa đăng nhập → không hiển thị badge
        if (authState is! AuthAuthenticated) {
          return GestureDetector(
            onTap: widget.onTap,
            child: Icon(
              widget.isActive ? widget.activeIcon : widget.icon,
              size: widget.iconSize,
              color: widget.isActive
                  ? widget.activeColor
                  : widget.inactiveColor,
            ),
          );
        }

        // Đã đăng nhập → hiển thị với badge
        return BlocBuilder<NotificationCubit, NotificationState>(
          buildWhen: (previous, current) {
            // ✅ Rebuild khi có data mới từ API hoặc khi state thay đổi
            return current is RecentNotificationsLoaded ||
                current is RecentNotificationsLoading ||
                current is NotificationInitial;
          },
          builder: (context, state) {
            // ✅ Lấy cubit để check cache
            final cubit = context.read<NotificationCubit>();
            final cachedData = cubit.cachedRecentCustomerNotifications;

            // ✅ Check có thông báo chưa đọc không - ưu tiên cache trước (SWR pattern)
            bool hasUnread = false;

            // 1. Check từ cache trước (luôn có sẵn ngay lập tức)
            if (cachedData != null && cachedData.isNotEmpty) {
              hasUnread = cachedData.any((n) => !(n.isRead ?? true));
            }

            // 2. Check từ state loaded (data mới nhất từ API)
            if (state is RecentNotificationsLoaded) {
              hasUnread = state.unreadCount > 0;
            }

            // 3. Override với optimistic state (khi nhận FCM mới)
            if (_hasOptimisticUnread) {
              hasUnread = true;
            }

            // 🐛 Debug log cuối cùng
            if (hasUnread) {
              print('🔔 [Bell] HAS UNREAD - Badge visible');
            }

            return GestureDetector(
              onTap: widget.onTap,
              child: Stack(
                clipBehavior: Clip.none,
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
                      widget.isActive ? widget.activeIcon : widget.icon,
                      size: widget.iconSize,
                      color: widget.isActive
                          ? widget.activeColor
                          : widget.inactiveColor,
                    ),
                  ),
                  // 🔴 Badge thông báo chưa đọc - hiển thị khi có tin chưa đọc
                  if (hasUnread)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
