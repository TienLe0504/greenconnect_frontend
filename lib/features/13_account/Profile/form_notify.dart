// lib/features/13_account/Profile/form_notify.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_state.dart';

import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response.dart';
import 'package:green_connect/BLoCPattern/core/services/notification_event_bus.dart';
import 'package:green_connect/features/20_Notify/widgets/notification_card_skeleton.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';
import 'package:green_connect/features/11_footer/Footer.dart';

class FormNotify extends StatefulWidget {
  const FormNotify({Key? key}) : super(key: key);

  @override
  State<FormNotify> createState() => _FormNotifyState();
}

class _FormNotifyState extends State<FormNotify> {
  late ScrollController _scrollController;
  late int _lastResetTime = 0;
  late Map<String, bool> _expandedNotifications = {};

  // Current page for pagination
  int _currentPage = 0;
  static const int _pageSize = 20;
  bool _isLoadingMore = false; // Track infinite scroll loading

  // 🚌 FCM Event Bus subscription
  StreamSubscription<NotificationEvent>? _fcmEventSubscription;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Listen signal reset scroll
    scrollSignal.addListener(_onScrollResetSignal);

    // ✅ Load thông báo khi khởi tạo - sử dụng API thật
    _loadNotifications();

    // ✅ Setup infinite scroll listener
    _scrollController.addListener(_onScroll);

    // 🚌 Listen FCM events để auto-reload khi có notification mới
    _fcmEventSubscription = NotificationEventBus().stream.listen(
      _handleFcmEvent,
    );
  }

  void _loadNotifications() {
    context.read<NotificationCubit>().loadCustomerNotifications(
      page: _currentPage,
      size: _pageSize,
    );
  }

  /// �🔔 Handle FCM events - auto reload list khi có notification mới
  void _handleFcmEvent(NotificationEvent event) {
    // ✅ Customer nhận tất cả notification (backend gửi type: manager_notification cho cả customer)
    if (event.type == NotificationEventType.received && mounted) {
      print('🔔 [FormNotify] FCM event received - reloading list...');
      // Reset về trang đầu và reload
      setState(() => _currentPage = 0);
      _loadNotifications();
    }
  }

  void _onScrollResetSignal() {
    if (scrollSignal.lastResetTime != _lastResetTime) {
      _lastResetTime = scrollSignal.lastResetTime;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      // Reset page và reload
      setState(() => _currentPage = 0);
      _loadNotifications();
    }
  }

  @override
  void dispose() {
    scrollSignal.removeListener(_onScrollResetSignal);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _fcmEventSubscription?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      _loadMoreNotifications();
    }
  }

  void _loadMoreNotifications() {
    if (_isLoadingMore) return; // Prevent duplicate calls

    final state = context.read<NotificationCubit>().state;
    if (state is NotificationsPageLoaded) {
      final hasMore = !(state.pageData.isLast ?? true);
      if (hasMore) {
        setState(() {
          _currentPage++;
          _isLoadingMore = true;
        });
        // ✅ Gọi loadMoreCustomerNotifications để APPEND data (giống OrderListView)
        context.read<NotificationCubit>().loadMoreCustomerNotifications(
          page: _currentPage,
          size: _pageSize,
        );
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9); // Load khi scroll 90%
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color.fromARGB(255, 255, 255, 255),
      child: SafeArea(
        child: Column(
          children: [
            // ✅ Header + Content cuộn cùng nhau
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop = constraints.maxWidth >= 1160;

                    final mainContent = Column(
                      children: [_buildHeader(), _buildContent()],
                    );

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: mainContent),
                        if (isDesktop) const SizedBox(width: 60),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        int unreadCount = 0;

        // ✅ Ưu tiên lấy unread count từ customer/recent (backend sort unread lên trước)
        final cubit = context.read<NotificationCubit>();
        final recentNotifications = cubit.cachedRecentCustomerNotifications;

        if (recentNotifications != null && recentNotifications.isNotEmpty) {
          unreadCount = recentNotifications
              .where((n) => !(n.isRead ?? true))
              .length;
        }
        // Fallback: Lấy từ page data nếu không có recent cache
        else if (state is NotificationsPageLoaded) {
          unreadCount =
              state.pageData.content
                  ?.where((n) => !(n.isRead ?? true))
                  .length ??
              0;
        } else if (state is NotificationsPageLoadingMore) {
          unreadCount = state.currentNotifications
              .where((n) => !(n.isRead ?? true))
              .length;
        } else if (state is RecentNotificationsLoaded) {
          unreadCount = state.unreadCount;
        } else {
          // Fallback cuối: lấy từ lastPageData
          final lastPageData = cubit.lastPageData;
          if (lastPageData != null && lastPageData.content != null) {
            unreadCount = lastPageData.content!
                .where((n) => !(n.isRead ?? true))
                .length;
          }
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title + Unread badge + Mark All Read button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Thông báo',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  Row(
                    children: [
                      if (unreadCount > 0) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 255, 59, 48),
                            borderRadius: BorderRadius.circular(12),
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
                        const SizedBox(width: 12),
                      ],
                      // Mark All as Read button (always visible)
                      OutlinedButton.icon(
                        onPressed: unreadCount > 0
                            ? () async {
                                final cubit = context.read<NotificationCubit>();
                                // ✅ Gọi đúng hàm cho Customer
                                await cubit.markAllCustomerAsRead();
                                // ✅ Reset về trang đầu và reload để cập nhật UI
                                setState(() => _currentPage = 0);
                                _loadNotifications();
                                // ✅ Reload recent notifications để cập nhật badge
                                cubit.loadRecentCustomerNotifications();
                              }
                            : null,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          side: BorderSide(
                            color: unreadCount > 0
                                ? const Color(0xFF4CAF50)
                                : Colors.grey.shade300,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: Icon(
                          Icons.done_all,
                          size: 18,
                          color: unreadCount > 0
                              ? const Color(0xFF4CAF50)
                              : Colors.grey.shade400,
                        ),
                        label: Text(
                          'Đánh dấu tất cả đã đọc',
                          style: TextStyle(
                            color: unreadCount > 0
                                ? const Color(0xFF4CAF50)
                                : Colors.grey.shade400,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        // ✅ NotificationInitial - Hiện skeleton để tránh màn hình trắng chớp nháy
        // State này xuất hiện khi mới vào trang, trước khi load data
        if (state is NotificationInitial) {
          return Column(
            children: [
              ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 8,
                separatorBuilder: (context, index) =>
                    Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  return const NotificationCardSkeleton();
                },
              ),
              const SizedBox(height: 60),
              const Footer(),
            ],
          );
        }

        // ✅ NotificationsPageLoading - Hiện skeleton khi đang load (trường hợp không có cache)
        // Nếu có cache → SWR emit NotificationsPageLoaded ngay lập tức, bỏ qua state này
        if (state is NotificationsPageLoading) {
          return Column(
            children: [
              ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 8,
                separatorBuilder: (context, index) =>
                    Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  return const NotificationCardSkeleton();
                },
              ),
              const SizedBox(height: 60),
              const Footer(),
            ],
          );
        }

        // ♻️ NotificationsPageLoadingMore - Hiện current data + skeleton (Infinite Scroll)
        // Giống FormOrderLoadingMore trong OrderListView
        if (state is NotificationsPageLoadingMore) {
          final notifications = state.currentNotifications;

          // Reset loading flag
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_isLoadingMore) {
              setState(() => _isLoadingMore = false);
            }
          });

          return Column(
            children: [
              // Current notifications
              ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: notifications.length,
                separatorBuilder: (context, index) =>
                    Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  return _buildNotificationCard(notifications[index]);
                },
              ),
              // Loading skeletons below
              const SizedBox(height: 12),
              ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 3,
                separatorBuilder: (context, index) =>
                    Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  return const NotificationCardSkeleton();
                },
              ),
              const SizedBox(height: 60),
              const Footer(),
            ],
          );
        }

        // ✅ RecentNotificationsLoading/Loaded - Giữ nguyên data cũ từ lastPageData
        // Đây là state từ popup_notify, không ảnh hưởng đến trang list
        // Hiển thị cached page data để tránh màn hình trắng
        if (state is RecentNotificationsLoading ||
            state is RecentNotificationsLoaded) {
          final cubit = context.read<NotificationCubit>();
          final lastPageData = cubit.lastPageData;

          // Nếu có last page data, hiển thị nó
          if (lastPageData != null) {
            final notifications = lastPageData.content ?? [];

            // Track visible notifications
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_isLoadingMore) {
                setState(() => _isLoadingMore = false);
              }
            });

            return Column(
              children: [
                if (notifications.isEmpty)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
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
                  )
                else ...[
                  ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: notifications.length,
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, color: Colors.grey.shade100),
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return _buildNotificationCard(notification);
                    },
                  ),
                  // Infinite scroll skeleton
                  if (_isLoadingMore || !(lastPageData.isLast ?? true)) ...[
                    const SizedBox(height: 12),
                    ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: 3,
                      separatorBuilder: (context, index) =>
                          Divider(height: 1, color: Colors.grey.shade100),
                      itemBuilder: (context, index) {
                        return const NotificationCardSkeleton();
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
                const SizedBox(height: 60),
                const Footer(),
              ],
            );
          }

          // Fallback: Hiện skeleton nếu không có cache
          return Column(
            children: [
              ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 8,
                separatorBuilder: (context, index) =>
                    Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  return const NotificationCardSkeleton();
                },
              ),
              const SizedBox(height: 60),
              const Footer(),
            ],
          );
        }

        // 📌 Trạng thái lỗi
        if (state is NotificationError) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                state.message,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontFamily: 'Montserrat',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => _loadNotifications(),
                child: const Text('Thử lại'),
              ),
              const SizedBox(height: 60),
              const Footer(),
            ],
          );
        }

        // 📌 Trạng thái đã load xong, đang mark read, hoặc đã mark xong
        // ✅ GỘP XỬ LÝ: Loaded, MarkingAsRead, AllMarkedAsRead để tránh chớp Skeleton
        if (state is NotificationsPageLoaded ||
            state is NotificationMarkingAsRead ||
            state is NotificationAllMarkedAsRead) {
          // Lấy pageData từ state tương ứng
          final pageData = state is NotificationsPageLoaded
              ? state.pageData
              : state is NotificationMarkingAsRead
              ? state.currentPageData
              : context.read<NotificationCubit>().lastPageData;

          // Kiểm tra nếu đang mark read để hiển thị loading overlay
          final isMarking = state is NotificationMarkingAsRead;

          if (pageData == null) {
            // Fallback nếu không có data
            return Column(
              children: [
                ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: 8,
                  separatorBuilder: (context, index) =>
                      Divider(height: 1, color: Colors.grey.shade100),
                  itemBuilder: (context, index) {
                    return const NotificationCardSkeleton();
                  },
                ),
                const SizedBox(height: 60),
                const Footer(),
              ],
            );
          }

          final notifications = pageData.content ?? [];

          if (notifications.isEmpty) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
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
                const SizedBox(height: 60),
                const Footer(),
              ],
            );
          }

          // Reset loading flag
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_isLoadingMore) {
              setState(() => _isLoadingMore = false);
            }
          });

          return Stack(
            children: [
              Column(
                children: [
                  ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: notifications.length,
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, color: Colors.grey.shade100),
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return _buildNotificationCard(notification);
                    },
                  ),
                  // ✅ Infinite scroll skeleton: Hiện khi đang load thêm page HOẶC còn data để load
                  if (_isLoadingMore || !(pageData.isLast ?? true)) ...[
                    const SizedBox(height: 12),
                    ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: 3,
                      separatorBuilder: (context, index) =>
                          Divider(height: 1, color: Colors.grey.shade100),
                      itemBuilder: (context, index) {
                        return const NotificationCardSkeleton();
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 60),
                  const Footer(),
                ],
              ),
              // ✅ Loading overlay khi đang mark all as read
              if (isMarking)
                Positioned.fill(
                  child: Container(
                    color: Colors.white.withOpacity(0.7),
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildNotificationCard(NotificationResponse notification) {
    final content = notification.message ?? '';
    const int maxCharactersToShow = 100;
    final bool isContentTooLong = content.length > maxCharactersToShow;

    final notificationKey = ValueKey<String>(notification.id ?? '');

    if (!_expandedNotifications.containsKey(notification.id)) {
      _expandedNotifications[notification.id ?? ''] = false;
    }

    return StatefulBuilder(
      key: notificationKey,
      builder: (context, setState) {
        final bool isExpanded =
            _expandedNotifications[notification.id ?? ''] ?? false;

        String displayText;
        if (isContentTooLong && !isExpanded) {
          displayText = '${content.substring(0, maxCharactersToShow)}...';
        } else {
          displayText = content;
        }

        final isRead = notification.isRead ?? true;

        return Material(
          color: isRead ? Colors.white : Colors.blue.shade50,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 0),
            child: Column(
              children: [
                InkWell(
                  onTap: () {
                    // Mark as read if needed
                    if (!isRead && notification.id != null) {
                      context.read<NotificationCubit>().markAsRead(
                        notification.id!,
                      );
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
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildNotificationIcon(notification.type),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Tiêu đề
                              Text(
                                notification.title ?? 'Thông báo',
                                style: TextStyle(
                                  fontWeight: isRead
                                      ? FontWeight.normal
                                      : FontWeight.bold,
                                  fontSize: 14,
                                  color: Colors.black87,
                                  fontFamily: 'Montserrat',
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              // Nội dung
                              Text(
                                displayText,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                  height: 1.4,
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                              const SizedBox(height: 4),
                              // Ngày tháng năm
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
                        const SizedBox(width: 8),
                        // Mũi tên dropdown (clickable independently)
                        if (isContentTooLong)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _expandedNotifications[notification.id ??
                                          ''] =
                                      !isExpanded;
                                });
                              },
                              child: AnimatedRotation(
                                turns: isExpanded ? 0.5 : 0,
                                duration: const Duration(milliseconds: 300),
                                child: const Icon(
                                  Icons.expand_more,
                                  size: 20,
                                  color: Color.fromARGB(255, 25, 81, 210),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
        iconColor = const Color(0xFF10B981); // Xanh lá - Cập nhật đơn hàng
        break;
      case 'PHAN_HOI_YEU_CAU':
        icon = Icons.question_answer_outlined;
        iconColor = const Color(0xFF0A34D8); // Xanh dương - Phản hồi yêu cầu
        break;
      case 'TRANG_THAI_YEU_CAU':
        icon = Icons.assignment_outlined;
        iconColor = Colors.orange; // Cam - Trạng thái yêu cầu
        break;
      // === MANAGER NOTIFICATION TYPES (fallback) ===
      case 'DON_HANG':
        icon = Icons.shopping_cart_outlined;
        iconColor = const Color(0xFF10B981);
        break;
      case 'HOAN_TIEN':
        icon = Icons.money_off_outlined;
        iconColor = Colors.orange;
        break;
      case 'HO_TRO':
        icon = Icons.headset_mic_outlined;
        iconColor = const Color(0xFF0A34D8);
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
