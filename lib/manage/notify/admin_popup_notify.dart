// lib/manage/notify/admin_popup_notify.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_state.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notification_read_tracker.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response.dart';
import 'package:green_connect/BLoCPattern/core/services/notification_event_bus.dart';
import 'package:intl/intl.dart';

/// Popup thông báo cho Admin (hiển thị 6 thông báo gần nhất)
/// Sử dụng NotificationCubit với SWR pattern
/// Tích hợp visibility tracking để mark as read tự động
class AdminPopupNotify extends StatefulWidget {
  const AdminPopupNotify({super.key});

  @override
  State<AdminPopupNotify> createState() => _AdminPopupNotifyState();
}

class _AdminPopupNotifyState extends State<AdminPopupNotify> {
  final NotificationReadTracker _readTracker = NotificationReadTracker();

  // 🚌 FCM Event Bus subscription
  StreamSubscription<NotificationEvent>? _fcmEventSubscription;

  @override
  void initState() {
    super.initState();
    // Load recent notifications khi popup mở
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationCubit>().loadRecentManagerNotifications();
    });

    // 🚌 Listen FCM events để reload khi có notification mới
    _fcmEventSubscription = NotificationEventBus().stream.listen(
      _handleFcmEvent,
    );
  }

  @override
  void dispose() {
    _fcmEventSubscription?.cancel();
    // Gửi batch pending khi đóng popup
    _readTracker.flushPending();
    super.dispose();
  }

  /// 🔔 Handle FCM events - reload khi có notification mới
  void _handleFcmEvent(NotificationEvent event) {
    if (event.type == NotificationEventType.received &&
        event.isManagerNotification) {
      print(
        '🔔 [AdminPopupNotify] Manager notification received - reloading...',
      );
      if (mounted) {
        context.read<NotificationCubit>().loadRecentManagerNotifications();
      }
    }
  }

  /// Track notifications khi chúng hiển thị
  void _trackVisibleNotifications(List<NotificationResponse> notifications) {
    for (final notification in notifications) {
      if (notification.id != null) {
        _readTracker.trackVisibleNotification(
          notification.id!,
          isRead: notification.isRead ?? false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const double popupWidth = 380.0;

    return Card(
      color: AdminColors.white,
      elevation: 8.0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: SizedBox(
        width: popupWidth,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 500),
          child: BlocBuilder<NotificationCubit, NotificationState>(
            builder: (context, state) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  _buildHeader(state),
                  const Divider(height: 1),

                  // Body
                  _buildBody(state),

                  // Footer
                  _buildFooter(context),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(NotificationState state) {
    int unreadCount = 0;

    if (state is RecentNotificationsLoaded) {
      unreadCount = state.unreadCount;
    } else {
      // Fallback: tính từ cache
      final cached = context
          .read<NotificationCubit>()
          .cachedRecentNotifications;
      if (cached != null) {
        unreadCount = cached.where((n) => !(n.isRead ?? true)).length;
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          Text(
            'Thông báo',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AdminColors.textPrimary,
            ),
          ),
          const Spacer(),
          // Badge số thông báo chưa đọc
          if (unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AdminColors.error,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                unreadCount.toString(),
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(NotificationState state) {
    // Loading state
    if (state is RecentNotificationsLoading) {
      return Padding(
        padding: const EdgeInsets.all(40.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AdminColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Đang tải...',
                style: GoogleFonts.montserrat(
                  color: AdminColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Error state
    if (state is NotificationError) {
      return Padding(
        padding: const EdgeInsets.all(40.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: AdminColors.error),
              const SizedBox(height: 12),
              Text(
                'Lỗi tải thông báo',
                style: GoogleFonts.montserrat(
                  color: AdminColors.error,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Loaded state - Hỗ trợ cả RecentNotificationsLoaded và fallback từ cache
    List<NotificationResponse>? notifications;

    if (state is RecentNotificationsLoaded) {
      notifications = state.notifications;
    } else {
      // Fallback: lấy từ cache khi state là NotificationsPageLoaded (list page active)
      final cubit = context.read<NotificationCubit>();
      notifications = cubit.cachedRecentNotifications;
    }

    // Nếu có data từ cache hoặc state
    if (notifications != null) {
      if (notifications.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(40.0),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.notifications_off_outlined,
                  size: 48,
                  color: AdminColors.textHint,
                ),
                const SizedBox(height: 12),
                Text(
                  'Không có thông báo',
                  style: GoogleFonts.montserrat(
                    color: AdminColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      // Track tất cả visible notifications khi list hiển thị
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _trackVisibleNotifications(notifications!);
      });

      return Flexible(
        child: SingleChildScrollView(
          child: Column(
            children: notifications.map((notification) {
              return _buildNotificationCard(context, notification);
            }).toList(),
          ),
        ),
      );
    }

    // Initial/default state - chưa có data
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none,
              size: 48,
              color: AdminColors.textHint,
            ),
            const SizedBox(height: 12),
            Text(
              'Chưa có thông báo',
              style: GoogleFonts.montserrat(
                color: AdminColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // ✅ Không cần Navigator.pop() - HoverPopup overlay sẽ tự đóng khi GoRouter rebuild
            context.go('/manage/notifications/this_month/0');
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: AdminColors.border, width: 1),
              ),
            ),
            child: Center(
              child: Text(
                'Xem tất cả thông báo',
                style: GoogleFonts.montserrat(
                  color: AdminColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Widget để hiển thị một thẻ thông báo
  Widget _buildNotificationCard(
    BuildContext context,
    NotificationResponse notification,
  ) {
    // Check optimistic read state (nếu đã mark trong tracker thì hiển thị như đã đọc)
    final isRead =
        (notification.isRead ?? true) ||
        _readTracker.isMarkedAsRead(notification.id ?? '');

    return Material(
      color: isRead
          ? AdminColors.white
          : AdminColors.background.withOpacity(0.5),
      child: InkWell(
        onTap: () {
          // ✅ GoRouter sẽ rebuild Widget Tree, HoverPopup overlay tự đóng
          context.go('/manage/notifications/this_month/0');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AdminColors.border, width: 0.5),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon loại thông báo
              _buildNotificationIcon(notification.type),
              const SizedBox(width: 12),

              // Nội dung
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tiêu đề
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title ?? 'Thông báo',
                            style: GoogleFonts.montserrat(
                              fontWeight: isRead
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                              fontSize: 13,
                              color: AdminColors.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Chấm xanh cho thông báo chưa đọc
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AdminColors.primary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Nội dung - tối đa 2 dòng
                    Text(
                      notification.message ?? '',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: AdminColors.textSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Thời gian
                    Text(
                      _formatTime(notification.createdAt),
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        color: AdminColors.textHint,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Format thời gian relative (vd: 5 phút trước, 2 giờ trước)
  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return '';

    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
    }
  }

  /// Widget icon cho từng loại thông báo (theo enum NotificationType từ server)
  Widget _buildNotificationIcon(String? type) {
    IconData icon;
    Color color;

    final typeUpper = type?.toUpperCase() ?? '';

    switch (typeUpper) {
      case 'DON_HANG':
        icon = Icons.shopping_cart_outlined;
        color = AdminColors.primary;
        break;
      case 'HOAN_TIEN':
        icon = Icons.currency_exchange;
        color = AdminColors.error;
        break;
      case 'HO_TRO':
        icon = Icons.support_agent_outlined;
        color = Colors.cyan;
        break;
      case 'TU_VAN':
        icon = Icons.headset_mic_outlined;
        color = AdminColors.info;
        break;
      case 'LOI':
        icon = Icons.error_outline;
        color = Colors.red.shade700;
        break;
      case 'GOP_Y':
        icon = Icons.feedback_outlined;
        color = AdminColors.warning;
        break;
      case 'YEU_CAU':
        icon = Icons.assignment_outlined;
        color = Colors.purple;
        break;
      default:
        icon = Icons.notifications_none;
        color = AdminColors.textHint;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.1),
      ),
      child: Center(child: Icon(icon, size: 20, color: color)),
    );
  }
}
