// lib/features/20_Notify/popup_notify.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/BLoCPattern/core/auth/auth_notifier.dart';
import 'package:green_connect/BLoCPattern/core/auth/user_role.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_state.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notification_read_tracker.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response.dart';

class PopupNotify extends StatefulWidget {
  const PopupNotify({super.key});

  @override
  State<PopupNotify> createState() => _PopupNotifyState();
}

class _PopupNotifyState extends State<PopupNotify> {
  // 📖 Read tracker singleton cho auto mark as read
  final NotificationReadTracker _readTracker = NotificationReadTracker();

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    final authNotifier = AuthNotifier.instance;

    // ✅ KHÔNG load notifications nếu user chưa đăng nhập (sau logout)
    if (!authNotifier.isAuthenticated) {
      print(
        '🚫 [PopupNotify] User not authenticated - skip loading notifications',
      );
      return;
    }

    final isManagementUser = authNotifier.userRoles.any(
      (role) =>
          role == UserRole.admin ||
          role == UserRole.customerSupport ||
          role == UserRole.productManager ||
          role == UserRole.orderManager ||
          role == UserRole.marketingManager,
    );

    final cubit = context.read<NotificationCubit>();
    if (isManagementUser) {
      cubit.loadRecentManagerNotifications();
    } else {
      cubit.loadRecentCustomerNotifications();
    }
  }

  /// 📖 Track visible notifications để auto mark as read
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
      color: Colors.white,
      elevation: 8.0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: SizedBox(
        width: popupWidth,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 500),
          child: BlocBuilder<NotificationCubit, NotificationState>(
            buildWhen: (previous, current) {
              // ✅ LUÔN rebuild khi state là NotificationInitial (logout clear cache)
              if (current is NotificationInitial) {
                return true;
              }
              // Rebuild cho các state khác
              return current is RecentNotificationsLoading ||
                  current is RecentNotificationsLoaded ||
                  current is NotificationError;
            },
            builder: (context, state) {
              // Handle initial state (after logout clear cache)
              if (state is NotificationInitial) {
                return _buildEmptyState();
              }

              if (state is RecentNotificationsLoading) {
                return _buildLoadingState();
              }

              if (state is NotificationError) {
                return _buildErrorState(state.message);
              }

              if (state is RecentNotificationsLoaded) {
                return _buildLoadedState(context, state.notifications);
              }

              // Fallback: check cached data ONLY if NOT in Initial state
              // ✅ Nếu state là Initial (sau logout) thì không hiển thị cache cũ
              if (state is! NotificationInitial) {
                final cubit = context.read<NotificationCubit>();
                final authNotifier = AuthNotifier.instance;
                final isManagementUser = authNotifier.userRoles.any(
                  (role) =>
                      role == UserRole.admin ||
                      role == UserRole.customerSupport ||
                      role == UserRole.productManager ||
                      role == UserRole.orderManager ||
                      role == UserRole.marketingManager,
                );

                final cachedData = isManagementUser
                    ? cubit.cachedRecentNotifications
                    : cubit.cachedRecentCustomerNotifications;

                if (cachedData != null && cachedData.isNotEmpty) {
                  return _buildLoadedState(context, cachedData);
                }
              }

              return _buildEmptyState();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(0),
        const Divider(height: 1),
        const Padding(
          padding: EdgeInsets.all(40.0),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ],
    );
  }

  Widget _buildErrorState(String message) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(0),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.red.shade400),
              const SizedBox(height: 12),
              Text(
                'Không thể tải thông báo',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(0),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.notifications_off_outlined,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                'Không có thông báo',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadedState(
    BuildContext context,
    List<NotificationResponse> notifications,
  ) {
    // Sắp xếp: thông báo chưa đọc lên trước
    final sortedNotifications = [...notifications]
      ..sort((a, b) {
        final aRead = a.isRead ?? true;
        final bRead = b.isRead ?? true;
        if (aRead == bRead) {
          final aTime = a.createdAt ?? DateTime.now();
          final bTime = b.createdAt ?? DateTime.now();
          return bTime.compareTo(aTime);
        }
        return aRead ? 1 : -1;
      });

    final displayNotifications = sortedNotifications.take(10).toList();
    final unreadCount = displayNotifications
        .where((n) => !(n.isRead ?? true))
        .length;

    // 📖 Track visible notifications khi popup hiển thị - auto mark as read sau 2s
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _trackVisibleNotifications(displayNotifications);
    });

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(unreadCount),
        const Divider(height: 1),
        if (displayNotifications.isEmpty)
          Padding(
            padding: const EdgeInsets.all(40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_off_outlined,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                Text(
                  'Không có thông báo',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ],
            ),
          )
        else
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: displayNotifications
                    .map((n) => _buildNotificationCard(context, n))
                    .toList(),
              ),
            ),
          ),
        if (displayNotifications.isNotEmpty) _buildFooter(context),
      ],
    );
  }

  Widget _buildHeader(int unreadCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          const Text(
            'Thông báo',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              fontFamily: 'Montserrat',
            ),
          ),
          const Spacer(),
          if (unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 59, 48),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
        ],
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
            final authNotifier = AuthNotifier.instance;
            final isManagementUser = authNotifier.userRoles.any(
              (role) =>
                  role == UserRole.admin ||
                  role == UserRole.customerSupport ||
                  role == UserRole.productManager ||
                  role == UserRole.orderManager ||
                  role == UserRole.marketingManager,
            );

            if (isManagementUser) {
              context.go('/manage/notifications/this_month/0');
            } else {
              context.go('/profile/notifications');
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey.shade200, width: 1),
              ),
            ),
            child: Center(
              child: Text(
                'Xem tất cả thông báo',
                style: TextStyle(
                  color: Colors.blue.shade600,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    NotificationResponse notification,
  ) {
    final isRead = notification.isRead ?? true;

    return Material(
      color: isRead ? Colors.white : Colors.blue.shade50,
      child: InkWell(
        onTap: () {
          // Mark as read if needed
          if (!isRead && notification.id != null) {
            context.read<NotificationCubit>().markAsRead(notification.id!);
          }

          // Navigate based on notification type
          final type = notification.type?.toUpperCase();
          if (type == 'CAP_NHAT_DON_HANG' || type == 'DON_HANG') {
            // Order notifications → /profile/orders
            context.go('/profile/orders');
          } else if (type != 'HOAN_TIEN') {
            // All other types (except HOAN_TIEN) → /profile/support/form_request
            context.go('/profile/support/form_request');
          }
          // HOAN_TIEN → No navigation

          // Close popup after navigation
          // Navigator.of(context).pop();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNotificationIcon(notification.type),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      notification.title ?? 'Thông báo',
                      style: TextStyle(
                        fontWeight: isRead
                            ? FontWeight.normal
                            : FontWeight.bold,
                        fontSize: 14,
                        color: const Color.fromARGB(255, 25, 81, 210),
                        fontFamily: 'Montserrat',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Content
                    Text(
                      _truncateContent(notification.message ?? ''),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        height: 1.4,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Date
                    Text(
                      _formatDate(notification.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontFamily: 'Montserrat',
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

  String _truncateContent(String content) {
    const maxLength = 60;
    if (content.length > maxLength) {
      return '${content.substring(0, maxLength)}...';
    }
    return content;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Widget _buildNotificationIcon(String? type) {
    IconData icon;
    Color iconColor;

    switch (type?.toUpperCase()) {
      // === CUSTOMER NOTIFICATION TYPES ===
      case 'CAP_NHAT_DON_HANG':
        icon = Icons.local_shipping_outlined;
        iconColor = const Color(0xFF10B981); // Xanh lá
        break;
      case 'PHAN_HOI_YEU_CAU':
        icon = Icons.question_answer_outlined;
        iconColor = const Color(0xFF0A34D8); // Xanh dương
        break;
      case 'TRANG_THAI_YEU_CAU':
        icon = Icons.assignment_outlined;
        iconColor = Colors.orange;
        break;
      // === MANAGER NOTIFICATION TYPES ===
      case 'DON_HANG':
        icon = Icons.shopping_cart_outlined;
        iconColor = Colors.blue;
        break;
      case 'HOAN_TIEN':
        icon = Icons.money_off_outlined;
        iconColor = Colors.orange;
        break;
      case 'HO_TRO':
        icon = Icons.headset_mic_outlined;
        iconColor = Colors.green;
        break;
      case 'TU_VAN':
        icon = Icons.support_agent_outlined;
        iconColor = Colors.purple;
        break;
      case 'LOI':
        icon = Icons.error_outline;
        iconColor = Colors.red;
        break;
      case 'GOP_Y':
        icon = Icons.feedback_outlined;
        iconColor = Colors.teal;
        break;
      case 'YEU_CAU':
        icon = Icons.request_quote_outlined;
        iconColor = Colors.indigo;
        break;
      default:
        icon = Icons.notifications_outlined;
        iconColor = Colors.grey;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: iconColor.withOpacity(0.1),
      ),
      child: Center(child: Icon(icon, size: 20, color: iconColor)),
    );
  }
}
