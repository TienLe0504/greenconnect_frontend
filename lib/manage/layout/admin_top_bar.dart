import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_state.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notification_read_tracker.dart';
import 'package:green_connect/BLoCPattern/core/services/notification_event_bus.dart';
import 'package:green_connect/manage/notify/admin_popup_notify.dart';
import 'package:green_connect/features/0_auth/hover_popup.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_state.dart';
import 'package:green_connect/BLoCPattern/core/auth/auth_notifier.dart';
import 'package:green_connect/BLoCPattern/core/auth/user_role.dart';

class AdminTopBar extends StatefulWidget {
  final String pageTitle;

  const AdminTopBar({Key? key, required this.pageTitle}) : super(key: key);

  @override
  State<AdminTopBar> createState() => _AdminTopBarState();
}

class _AdminTopBarState extends State<AdminTopBar>
    with SingleTickerProviderStateMixin {
  // Stream subscription cho read events
  StreamSubscription<NotificationReadEvent>? _readEventSubscription;
  final NotificationReadTracker _readTracker = NotificationReadTracker();

  // 🚌 FCM Event Bus subscription
  StreamSubscription<NotificationEvent>? _fcmEventSubscription;

  // Optimistic tracking - local state cho unread indicator
  bool _hasOptimisticUnread = false;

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
      context.read<NotificationCubit>().loadRecentManagerNotifications();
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

  /// 🔔 Handle FCM events - trigger bell animation và reload
  void _handleFcmEvent(NotificationEvent event) {
    print('🔔 [AdminTopBar] Received FCM event: ${event.type}');

    if (event.type == NotificationEventType.received) {
      // Chỉ xử lý nếu là manager notification
      if (event.isManagerNotification) {
        print(
          '🔔 [AdminTopBar] Manager notification received - animating bell',
        );

        // 1. Set hasUnread = true
        if (mounted) {
          setState(() {
            _hasOptimisticUnread = true;
          });
        }

        // 2. Trigger bell animation
        _ringBell();

        // 3. Reload recent notifications cho popup
        if (mounted) {
          context.read<NotificationCubit>().loadRecentManagerNotifications();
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

  void _handleReadEvent(NotificationReadEvent event) {
    // Update local state khi có sự kiện read
    if (event.type == NotificationReadEventType.optimisticUpdate) {
      // Không làm gì - giữ nguyên optimistic state cho đến khi API confirm
      // (Tránh tắt chấm đỏ quá sớm khi vẫn còn unread khác)
    } else if (event.type == NotificationReadEventType.reverted) {
      // Revert nếu API fail
      if (mounted) {
        setState(() {
          _hasOptimisticUnread = true;
        });
      }
    } else if (event.type == NotificationReadEventType.confirmed) {
      // 🔄 Chỉ reset khi API confirm VÀ không còn unread
      // Sẽ được kiểm tra lại khi state thay đổi (RecentNotificationsLoaded)
      // Không cần reset ngay ở đây để tránh race condition
    }
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // ✅ Gọi AuthCubit để logout
              context.read<AuthCubit>().logout();
              print('🔓 Admin logged out');
              // GoRouter sẽ tự động redirect về /manage/login
            },
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: AdminColors.white,
        border: Border(bottom: BorderSide(color: AdminColors.border, width: 1)),
        boxShadow: AdminColors.cardShadow,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          // Title
          Text(
            widget.pageTitle,
            style: const TextStyle(
              color: AdminColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Spacer(),

          // Right Side Actions
          Row(
            children: [
              // Notifications - CHỈ ADMIN và CUSTOMER_SUPPORT
              if (AuthNotifier.instance.userRoles.contains(UserRole.admin) ||
                  AuthNotifier.instance.userRoles.contains(
                    UserRole.customerSupport,
                  ))
                BlocBuilder<NotificationCubit, NotificationState>(
                  builder: (context, state) {
                    // ✅ Lấy cubit để check cache
                    final cubit = context.read<NotificationCubit>();
                    final cachedData = cubit.cachedRecentManagerNotifications;

                    // ✅ Check có thông báo chưa đọc không - ưu tiên cache trước (SWR pattern)
                    bool hasUnread = false;

                    // 1. Check từ cache trước (luôn có sẵn ngay lập tức)
                    if (cachedData != null && cachedData.isNotEmpty) {
                      hasUnread = cachedData.any((n) => !(n.isRead ?? true));
                    }

                    // 2. Check từ state loaded (data mới nhất từ API)
                    if (state is RecentNotificationsLoaded) {
                      hasUnread = state.unreadCount > 0;

                      // 🔄 Chỉ reset optimistic state khi KHÔNG CÒN unread nào
                      // (Tránh tắt chấm đỏ khi vẫn còn thông báo chưa đọc khác)
                      if (_hasOptimisticUnread && !hasUnread) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            setState(() {
                              _hasOptimisticUnread = false;
                            });
                          }
                        });
                      }
                    }

                    // 3. Override với optimistic state (khi nhận FCM mới)
                    if (_hasOptimisticUnread) {
                      hasUnread = true;
                    }

                    return HoverPopup(
                      offsetX: -120,
                      offsetY: 8,
                      popup: const AdminPopupNotify(),
                      child: _buildIconButton(
                        icon: Icons.notifications_outlined,
                        showBadge: hasUnread,
                        animated: true, // 🔔 Enable bell animation
                        onTap: () {
                          // Navigate to notifications page
                          context.go('/manage/notifications/this_month/0');
                        },
                      ),
                    );
                  },
                ),

              // Divider - CHỈ hiển thị nếu có notification bell
              if (AuthNotifier.instance.userRoles.contains(UserRole.admin) ||
                  AuthNotifier.instance.userRoles.contains(
                    UserRole.customerSupport,
                  )) ...[
                const SizedBox(width: 16),
                Container(width: 1, height: 30, color: AdminColors.border),
                const SizedBox(width: 16),
              ],

              // Profile - with Dropdown Menu
              PopupMenuButton<String>(
                offset: const Offset(0, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (value) {
                  if (value == 'profile') {
                    // Navigate to profile screen using GoRouter
                    context.go('/manage/profile');
                  } else if (value == 'logout') {
                    // TODO: Implement logout logic
                    _handleLogout(context);
                  }
                },
                itemBuilder: (BuildContext context) => [
                  PopupMenuItem<String>(
                    value: 'profile',
                    child: Row(
                      children: const [
                        Icon(
                          Icons.person_outline,
                          size: 18,
                          color: AdminColors.textPrimary,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Hồ sơ của tôi',
                          style: TextStyle(
                            fontSize: 14,
                            color: AdminColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: const [
                        Icon(Icons.logout, size: 18, color: AdminColors.error),
                        SizedBox(width: 12),
                        Text(
                          'Đăng xuất',
                          style: TextStyle(
                            fontSize: 14,
                            color: AdminColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                child: BlocBuilder<ProfileCubit, ProfileState>(
                  builder: (context, profileState) {
                    // Lấy thông tin user từ ProfileCubit
                    String displayName = 'Admin';
                    String displayEmail = 'admin@system.vn';
                    String? avatarUrl;

                    if (profileState is ProfileLoaded) {
                      displayName = profileState.profile.fullName ?? 'Admin';
                      displayEmail = profileState.profile.email;
                      avatarUrl = profileState.profile.avatarUrl;
                    } else if (profileState is ProfileRevalidating) {
                      displayName =
                          profileState.cachedProfile.fullName ?? 'Admin';
                      displayEmail = profileState.cachedProfile.email;
                      avatarUrl = profileState.cachedProfile.avatarUrl;
                    } else if (profileState is ProfileError &&
                        profileState.hasCachedData) {
                      displayName =
                          profileState.cachedProfile!.fullName ?? 'Admin';
                      displayEmail = profileState.cachedProfile!.email;
                      avatarUrl = profileState.cachedProfile!.avatarUrl;
                    }

                    // Lấy chữ cái đầu của tên để hiển thị avatar text
                    String avatarInitial = displayName.isNotEmpty
                        ? displayName[0].toUpperCase()
                        : 'A';

                    return Row(
                      children: [
                        // Avatar
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AdminColors.primary,
                            borderRadius: BorderRadius.circular(50),
                            boxShadow: AdminColors.cardShadow,
                          ),
                          child: avatarUrl != null && avatarUrl.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(50),
                                  child: Image.network(
                                    avatarUrl,
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Center(
                                        child: Text(
                                          avatarInitial,
                                          style: const TextStyle(
                                            color: AdminColors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    avatarInitial,
                                    style: const TextStyle(
                                      color: AdminColors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                        ),

                        const SizedBox(width: 12),

                        // Admin Info
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: const TextStyle(
                                color: AdminColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              displayEmail,
                              style: const TextStyle(
                                color: AdminColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(width: 8),

                        // Dropdown arrow
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: AdminColors.textSecondary,
                          size: 20,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    bool showBadge = false,
    required VoidCallback onTap,
    bool animated = false,
  }) {
    Widget iconWidget = Icon(icon, color: AdminColors.textPrimary, size: 20);

    // Wrap với animation nếu cần
    if (animated) {
      iconWidget = AnimatedBuilder(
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
        child: iconWidget,
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AdminColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AdminColors.border),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            iconWidget,
            // Chấm đỏ indicator (thay vì số lượng)
            if (showBadge)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AdminColors.error,
                    shape: BoxShape.circle,
                    border: Border.all(color: AdminColors.white, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AdminColors.error.withOpacity(0.4),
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
    );
  }
}
