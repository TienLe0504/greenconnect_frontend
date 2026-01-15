// lib/features/mobilePlaform/7_notify/notify_mobile.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart'
    as bloc_notify;
import 'package:green_connect/BLoCPattern/blocs/notify/notify_state.dart'
    as bloc_state;
import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response.dart';
import 'package:green_connect/BLoCPattern/core/services/notification_event_bus.dart';
import 'package:green_connect/features/20_Notify/widgets/notification_card_skeleton.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/bottom_navigation.dart';
import 'package:intl/intl.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';

class NotifyMobileScreen extends StatefulWidget {
  const NotifyMobileScreen({Key? key}) : super(key: key);

  @override
  State<NotifyMobileScreen> createState() => _NotifyMobileScreenState();
}

class _NotifyMobileScreenState extends State<NotifyMobileScreen> {
  late ScrollController _scrollController;
  late int _lastResetTime = 0;
  late Map<String, bool> _expandedNotifications = {};

  // FCM listener
  StreamSubscription<NotificationEvent>? _fcmSubscription;

  // Pagination state
  int _currentPage = 0;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  // Current notifications list (for pagination)
  List<NotificationResponse> _allNotifications = [];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Listen signal reset scroll
    scrollSignal.addListener(_onScrollResetSignal);

    // ✅ Setup FCM listener để nhận thông báo realtime
    _setupFCMListener();

    // ✅ Đồng bộ data ngay nếu Cubit đã có lastPageData (tránh màn hình trắng)
    // Logic này chỉ chạy 1 lần khi Init để lấy cache, không ảnh hưởng luồng sau này
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<bloc_notify.NotificationCubit>();
      final lastPageData = cubit.lastPageData;

      if (lastPageData != null && mounted) {
        setState(() {
          _allNotifications = List.from(lastPageData.content ?? []);
          _hasMore = !(lastPageData.isLast ?? true);
        });
      }

      // Load customer notifications
      _loadNotifications();
    });

    // ✅ Setup infinite scroll listener
    _scrollController.addListener(_onScroll);
  }

  void _setupFCMListener() {
    _fcmSubscription = NotificationEventBus().stream.listen((event) {
      if (event.type == NotificationEventType.received ||
          event.type == NotificationEventType.shouldRefresh) {
        print('[NotifyMobile] 🔔 FCM event received, refreshing...');
        _refreshNotifications();
      }
    });
  }

  void _loadNotifications() {
    _currentPage = 0;
    _hasMore = true;
    try {
      print('🔔 [NotifyMobile] Loading customer notifications page=0, size=20');
      context.read<bloc_notify.NotificationCubit>().loadCustomerNotifications(
        page: 0,
        size: 20,
      );
    } catch (e) {
      debugPrint('[NotifyMobile] NotificationCubit not found: $e');
    }
  }

  void _refreshNotifications() {
    _currentPage = 0;
    _hasMore = true;
    _allNotifications.clear();
    try {
      context.read<bloc_notify.NotificationCubit>().loadCustomerNotifications(
        page: 0,
        size: 20,
      );
    } catch (e) {
      debugPrint('[NotifyMobile] Error refreshing: $e');
    }
  }

  void _loadMoreNotifications() {
    if (_isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    _currentPage++;
    try {
      context.read<bloc_notify.NotificationCubit>().loadCustomerNotifications(
        page: _currentPage,
        size: 20,
      );
    } catch (e) {
      debugPrint('[NotifyMobile] Error loading more: $e');
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  void _onScrollResetSignal() {
    if (scrollSignal.lastResetTime != _lastResetTime) {
      _lastResetTime = scrollSignal.lastResetTime;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _refreshNotifications();
    }
  }

  @override
  void dispose() {
    scrollSignal.removeListener(_onScrollResetSignal);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _fcmSubscription?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom && !_isLoadingMore && _hasMore) {
      _loadMoreNotifications();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Listen auth state để clear notifications khi logout
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, authState) {
        if (authState is AuthUnauthenticated ||
            authState is AuthLogoutSuccess) {
          // Clear widget state khi logout
          if (mounted) {
            setState(() {
              _allNotifications.clear();
              _currentPage = 0;
              _hasMore = true;
              _expandedNotifications.clear();
            });
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          automaticallyImplyLeading: false,
          title: const Text(
            'Thông báo',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0A34D8),
              fontFamily: 'Montserrat',
            ),
          ),
          actions: [
            // ✅ Nút đánh dấu tất cả đã đọc
            IconButton(
              icon: const Icon(Icons.done_all, color: Color(0xFF0A34D8)),
              onPressed: _markAllAsRead,
              tooltip: 'Đánh dấu tất cả đã đọc',
            ),
          ],
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              _refreshNotifications();
            },
            child: ListView(
              controller: _scrollController,
              padding: EdgeInsets.zero,
              children: [_buildContent()],
            ),
          ),
        ),
        bottomNavigationBar: const BottomNavigationWidget(
          currentIndex: 2, // Tab thông báo
        ),
      ),
    );
  }

  void _markAllAsRead() {
    try {
      context.read<bloc_notify.NotificationCubit>().markAllCustomerAsRead();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã đánh dấu tất cả đã đọc'),
          duration: Duration(seconds: 2),
        ),
      );
      // Refresh list after marking all as read
      Future.delayed(const Duration(milliseconds: 500), () {
        _refreshNotifications();
      });
    } catch (e) {
      debugPrint('[NotifyMobile] Error mark all as read: $e');
    }
  }

  Widget _buildContent() {
    return BlocConsumer<
      bloc_notify.NotificationCubit,
      bloc_state.NotificationState
    >(
      // 1️⃣ LISTEN_WHEN: Chỉ nghe khi có dữ liệu Page mới (giống Web)
      listenWhen: (previous, current) {
        return current is bloc_state.NotificationsPageLoaded;
      },
      listener: (context, state) {
        // ✅ Cập nhật pagination state khi data loaded
        if (state is bloc_state.NotificationsPageLoaded) {
          final pageData = state.pageData;
          print(
            '🔔 [NotifyMobile] Data loaded: ${pageData.content?.length ?? 0} items',
          );
          setState(() {
            _isLoadingMore = false;
            _hasMore = !(pageData.isLast ?? true);

            // Merge notifications cho pagination
            if (_currentPage == 0) {
              _allNotifications = List.from(pageData.content ?? []);
            } else {
              // Append new items, avoid duplicates
              final newItems = pageData.content ?? [];
              for (final item in newItems) {
                if (!_allNotifications.any((n) => n.id == item.id)) {
                  _allNotifications.add(item);
                }
              }
            }
          });
        }
      },
      // 2️⃣ BUILD_WHEN: QUAN TRỌNG NHẤT - Lọc bỏ state của cái chuông (Recent...)
      buildWhen: (previous, current) {
        return current is bloc_state.NotificationsPageLoaded ||
            current is bloc_state.NotificationsPageLoading ||
            current is bloc_state.NotificationsPageLoadingMore ||
            current is bloc_state.NotificationInitial ||
            current is bloc_state.NotificationError;
        // ❌ Return false cho RecentNotificationsLoaded để tránh xung đột UI
      },
      builder: (context, state) {
        // 📌 Initial state - show skeleton on first load
        if (state is bloc_state.NotificationInitial) {
          return _buildLoadingSkeleton();
        }

        // 📌 Loading state
        if (state is bloc_state.NotificationsPageLoading &&
            _allNotifications.isEmpty) {
          return _buildLoadingSkeleton();
        }

        // ⚠️ Đã loại bỏ đoạn check RecentNotificationsLoaded ở đây
        // Vì chúng ta dùng _allNotifications làm source of truth cho list mobile

        // 📌 Error state
        if (state is bloc_state.NotificationError &&
            _allNotifications.isEmpty) {
          return _buildErrorWidget(state.message);
        }

        // 📌 Empty state
        if ((state is bloc_state.NotificationsPageLoaded &&
                (state.pageData.content?.isEmpty ?? true)) &&
            _allNotifications.isEmpty) {
          return _buildEmptyWidget();
        }

        // 📌 Display notifications (Ưu tiên hiển thị list đã có)
        if (_allNotifications.isNotEmpty) {
          return _buildNotificationsList();
        }

        // ✅ Fallback: Hiện skeleton thay vì SizedBox.shrink()
        return _buildLoadingSkeleton();
      },
    );
  }

  // ... Các hàm Widget con (_buildLoadingSkeleton, _buildNotificationsList...) giữ nguyên như cũ
  Widget _buildLoadingSkeleton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: 8,
        separatorBuilder: (context, index) =>
            Divider(height: 1, color: Colors.grey.shade100),
        itemBuilder: (context, index) {
          return const NotificationCardSkeleton();
        },
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontFamily: 'Montserrat',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _refreshNotifications,
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Padding(
      padding: const EdgeInsets.all(16),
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
    );
  }

  Widget _buildNotificationsList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: _allNotifications.length,
            separatorBuilder: (context, index) =>
                Divider(height: 1, color: Colors.grey.shade100),
            itemBuilder: (context, index) {
              final notification = _allNotifications[index];
              return _buildNotificationCard(notification);
            },
          ),
          // Loading more indicator
          if (_isLoadingMore)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 3,
                separatorBuilder: (context, index) =>
                    Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  return const NotificationCardSkeleton();
                },
              ),
            ),
          // End of list indicator
          if (!_hasMore && _allNotifications.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Đã hiển thị tất cả thông báo',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(NotificationResponse notification) {
    final message = notification.message ?? '';
    const int maxCharactersToShow = 100;
    final bool isContentTooLong = message.length > maxCharactersToShow;
    final notificationId = notification.id ?? '';

    if (!_expandedNotifications.containsKey(notificationId)) {
      _expandedNotifications[notificationId] = false;
    }

    final isRead = notification.isRead ?? false;

    return StatefulBuilder(
      key: ValueKey<String>(notificationId),
      builder: (context, setState) {
        final bool isExpanded = _expandedNotifications[notificationId] ?? false;

        String displayText;
        if (isContentTooLong && !isExpanded) {
          displayText = '${message.substring(0, maxCharactersToShow)}...';
        } else {
          displayText = message;
        }

        return Material(
          color: isRead ? Colors.white : Colors.blue.shade50,
          child: InkWell(
            onTap: isContentTooLong
                ? () {
                    setState(() {
                      _expandedNotifications[notificationId] = !isExpanded;
                    });
                  }
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ Icon
                  _buildNotificationIcon(notification.type),
                  const SizedBox(width: 12),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                notification.title ?? 'Thông báo',
                                style: TextStyle(
                                  fontWeight: isRead
                                      ? FontWeight.w500
                                      : FontWeight.bold,
                                  fontSize: 14,
                                  color: Colors.black87,
                                  fontFamily: 'Montserrat',
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // ✅ Unread indicator dot
                            if (!isRead)
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(left: 8),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF0A34D8),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),

                        Text(
                          displayText,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade800,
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
                  const SizedBox(width: 8),

                  // Expand arrow
                  if (isContentTooLong)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 300),
                        child: Icon(
                          Icons.expand_more,
                          size: 20,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) {
      return 'Vừa xong';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes} phút trước';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} giờ trước';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} ngày trước';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    }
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
