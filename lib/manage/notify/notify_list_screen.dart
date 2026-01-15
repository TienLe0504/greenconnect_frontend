// lib/manage/notifications/screens/notifications_list_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_state.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notification_read_tracker.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response.dart';
import 'package:green_connect/BLoCPattern/core/services/notification_event_bus.dart';
import 'package:intl/intl.dart';

class NotificationsListScreen extends StatefulWidget {
  final String
  initialFilter; // 'all', 'today', 'this_week', 'this_month', '6_month', '1_year'
  final int initialPage; // 0-indexed (matches backend API)

  const NotificationsListScreen({
    Key? key,
    this.initialFilter = 'this_month',
    this.initialPage = 0,
  }) : super(key: key);

  @override
  State<NotificationsListScreen> createState() =>
      _NotificationsListScreenState();
}

class _NotificationsListScreenState extends State<NotificationsListScreen> {
  int currentPage = 0;

  // So items moi page
  static const int itemsPerPage = 20;

  // Trang thai bo loc (theo thoi gian)
  String filterStatus = 'this_month';

  // Track expanded cards
  final Set<String> _expandedCards = {};

  // Search controller
  final TextEditingController _searchController = TextEditingController();

  // Search mode tracking
  bool _isSearchMode = false;
  String _lastSearchKeyword = '';

  // Read tracker singleton
  final NotificationReadTracker _readTracker = NotificationReadTracker();
  StreamSubscription<NotificationReadEvent>? _readEventSubscription;

  // 🚌 FCM Event Bus subscription
  StreamSubscription<NotificationEvent>? _fcmEventSubscription;

  // Filter options mapping
  static const Map<String, String> filterOptions = {
    'all': 'Tất cả',
    'today': 'Hôm nay',
    'this_week': 'Tuần này',
    'this_month': 'Tháng này',
    '6_month': '6 tháng gần đây',
    '1_year': '1 năm gần đây',
  };

  // Type mapping to Vietnamese (theo enum NotificationType tu server)
  static const Map<String, String> typeToVietnamese = {
    'DON_HANG': 'Đơn hàng',
    'HOAN_TIEN': 'Hoàn tiền',
    'HO_TRO': 'Hỗ trợ',
    'TU_VAN': 'Tư vấn',
    'LOI': 'Lỗi',
    'GOP_Y': 'Góp ý',
    'YEU_CAU': 'Yêu cầu',
  };

  @override
  void initState() {
    super.initState();

    // Khoi tao state tu URL parameters
    currentPage = widget.initialPage;
    filterStatus = widget.initialFilter;

    print('[NotifyList] initState - filter=$filterStatus, page=$currentPage');

    // Listen read events de update UI
    _readEventSubscription = _readTracker.eventStream.listen((event) {
      if (event.type == NotificationReadEventType.reverted && mounted) {
        // Reload khi server fail
        _loadNotificationsFromCubit();
      }
    });

    // 🚌 Listen FCM events để auto-reload khi có notification mới
    _fcmEventSubscription = NotificationEventBus().stream.listen(
      _handleFcmEvent,
    );

    // Load data (SWR se tu dong: cache first -> API background)
    _loadNotificationsFromCubit();
  }

  /// 🔔 Handle FCM events - auto reload list khi có notification mới
  void _handleFcmEvent(NotificationEvent event) {
    if (event.type == NotificationEventType.received &&
        event.isManagerNotification) {
      print(
        '[NotifyList] 🔔 New manager notification received - reloading list',
      );
      if (mounted) {
        _loadNotificationsFromCubit();
      }
    }
  }

  /// Track visible notifications trong danh sách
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

  /// Detect khi GoRouter navigate back voi params moi
  @override
  void didUpdateWidget(NotificationsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final filterChanged = oldWidget.initialFilter != widget.initialFilter;
    final pageChanged = oldWidget.initialPage != widget.initialPage;

    if (filterChanged || pageChanged) {
      print(
        '[NotifyList] didUpdateWidget - filter changed: $filterChanged, page changed: $pageChanged',
      );
      filterStatus = widget.initialFilter;
      currentPage = widget.initialPage;
      _loadNotificationsFromCubit();
    }
  }

  /// Load notifications tu Cubit - SWR pattern
  void _loadNotificationsFromCubit() {
    final cubit = context.read<NotificationCubit>();

    // Neu dang search mode, goi search API
    if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
      cubit.searchManagerNotifications(
        keyword: _lastSearchKeyword,
        filter: filterStatus,
        page: currentPage,
        size: itemsPerPage,
      );
    } else {
      // Goi API load thong thuong
      cubit.loadManagerNotifications(
        filter: filterStatus,
        page: currentPage,
        size: itemsPerPage,
      );
    }
  }

  /// Handle search
  void _handleSearch(String keyword) {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) {
      // Thoat search mode va load lai du lieu thong thuong
      _exitSearchMode();
      return;
    }

    setState(() {
      _isSearchMode = true;
      _lastSearchKeyword = trimmed;
      currentPage = 0;
    });

    final cubit = context.read<NotificationCubit>();
    cubit.searchManagerNotifications(
      keyword: trimmed,
      filter: filterStatus,
      page: 0,
      size: itemsPerPage,
    );
  }

  /// Thoat search mode
  void _exitSearchMode() {
    setState(() {
      _isSearchMode = false;
      _lastSearchKeyword = '';
      _searchController.clear();
      currentPage = 0;
    });

    final cubit = context.read<NotificationCubit>();
    cubit.exitSearchMode();
    cubit.loadManagerNotifications(
      filter: filterStatus,
      page: 0,
      size: itemsPerPage,
    );
  }

  /// Convert type to Vietnamese
  String _getTypeVietnamese(String? type) {
    if (type == null) return 'Khac';
    return typeToVietnamese[type.toUpperCase()] ?? type;
  }

  /// Toggle card expansion
  void _toggleCardExpansion(String id) {
    setState(() {
      if (_expandedCards.contains(id)) {
        _expandedCards.remove(id);
      } else {
        _expandedCards.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        return AdminLayout(
          pageTitle: 'Quan ly Thong bao',
          currentRoute: '/manage/notifications',
          child: _buildContentOrLoading(state),
        );
      },
    );
  }

  Widget _buildContentOrLoading(NotificationState state) {
    // Debug log để kiểm tra state
    print('[NotifyList] Current state: ${state.runtimeType}');

    // Neu co data (cache hoac loaded) -> hien thi full page
    if (state is NotificationsPageLoaded) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(state),
            const SizedBox(height: 24),
            _buildFilters(),
            const SizedBox(height: 20),
            _buildNotificationsTable(state),
            const SizedBox(height: 20),
            _buildPagination(state),
          ],
        ),
      );
    }

    // Giữ UI khi đang marking as read
    if (state is NotificationMarkingAsRead && state.currentPageData != null) {
      final loadedState = NotificationsPageLoaded(
        pageData: state.currentPageData!,
        isFromCache: true,
      );
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(loadedState),
            const SizedBox(height: 24),
            _buildFilters(),
            const SizedBox(height: 20),
            _buildNotificationsTable(loadedState),
            const SizedBox(height: 20),
            _buildPagination(loadedState),
          ],
        ),
      );
    }

    // Error state
    if (state is NotificationError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AdminColors.error),
            const SizedBox(height: 16),
            Text(
              'Loi: ${state.message}',
              style: GoogleFonts.montserrat(color: AdminColors.error),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadNotificationsFromCubit,
              child: const Text('Thu lai'),
            ),
          ],
        ),
      );
    }

    // Default fallback (Initial, Loading, RecentNotificationsLoaded, etc.) - skeleton
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSkeleton(),
          const SizedBox(height: 24),
          _buildFilters(),
          const SizedBox(height: 20),
          _buildSkeletonLoading(),
        ],
      ),
    );
  }

  Widget _buildHeader(NotificationsPageLoaded state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thong bao he thong',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tong: ${state.pageData.totalElements ?? 0} thong bao',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderSkeleton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 200,
              height: 20,
              decoration: BoxDecoration(
                color: AdminColors.background,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 120,
              height: 14,
              decoration: BoxDecoration(
                color: AdminColors.background,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Search box
          SizedBox(
            width: 280,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tim kiem theo tieu de, noi dung...',
                hintStyle: GoogleFonts.montserrat(
                  fontSize: 12,
                  color: AdminColors.textHint,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  size: 18,
                  color: AdminColors.textHint,
                ),
                suffixIcon: _isSearchMode
                    ? IconButton(
                        icon: Icon(
                          Icons.close,
                          size: 18,
                          color: AdminColors.textHint,
                        ),
                        onPressed: _exitSearchMode,
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AdminColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AdminColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AdminColors.primary),
                ),
              ),
              style: GoogleFonts.montserrat(fontSize: 12),
              onSubmitted: _handleSearch,
            ),
          ),
          const SizedBox(width: 12),
          // Search button
          ElevatedButton.icon(
            onPressed: () => _handleSearch(_searchController.text),
            icon: const Icon(Icons.search, size: 16),
            label: Text(
              'Tim kiem',
              style: GoogleFonts.montserrat(fontSize: 12),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(width: 24),
          // Divider
          Container(width: 1, height: 32, color: AdminColors.border),
          const SizedBox(width: 24),
          // Filter by time
          Text(
            'Loc theo thoi gian:',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AdminColors.textPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: AdminColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: filterStatus,
                icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  color: AdminColors.textPrimary,
                ),
                items: filterOptions.entries.map((entry) {
                  return DropdownMenuItem<String>(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null && value != filterStatus) {
                    setState(() {
                      filterStatus = value;
                      currentPage = 0;
                    });
                    // Neu dang search mode, search lai voi filter moi
                    if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
                      final cubit = context.read<NotificationCubit>();
                      cubit.searchManagerNotifications(
                        keyword: _lastSearchKeyword,
                        filter: value,
                        page: 0,
                        size: itemsPerPage,
                      );
                    } else {
                      // Navigate with new filter
                      context.go('/manage/notifications/$value/0');
                    }
                  }
                },
              ),
            ),
          ),
          const Spacer(),
          // Hien thi badge khi dang search mode
          if (_isSearchMode)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AdminColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AdminColors.info.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search, size: 14, color: AdminColors.info),
                  const SizedBox(width: 6),
                  Text(
                    'Dang tim: "$_lastSearchKeyword"',
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AdminColors.info,
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: _exitSearchMode,
                    child: Icon(Icons.close, size: 14, color: AdminColors.info),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationsTable(NotificationsPageLoaded state) {
    final notifications = state.pageData.content ?? [];

    if (notifications.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: AdminColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AdminColors.border),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.notifications_off_outlined,
                size: 48,
                color: AdminColors.textHint,
              ),
              const SizedBox(height: 16),
              Text(
                'Khong co thong bao nao',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  color: AdminColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Track visible notifications khi table hien thi
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _trackVisibleNotifications(notifications);
    });

    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AdminColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: AdminColors.border)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 40), // Cho cham trang thai
                Expanded(flex: 2, child: _buildHeaderCell('Ma nguoi dung')),
                Expanded(flex: 2, child: _buildHeaderCell('Loai')),
                Expanded(flex: 6, child: _buildHeaderCell('Noi dung')),
                Expanded(flex: 3, child: _buildHeaderCell('Ngay tao')),
              ],
            ),
          ),

          // Table Rows
          ...notifications.map((notification) {
            return _buildNotificationRow(notification);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildNotificationRow(NotificationResponse notification) {
    final id = notification.id ?? '';
    final isExpanded = _expandedCards.contains(id);
    final message = notification.message ?? '';
    final needsExpansion = message.length > 80;

    // Check optimistic read state
    final isRead =
        (notification.isRead ?? true) || _readTracker.isMarkedAsRead(id);

    return Container(
      decoration: BoxDecoration(
        color: isRead
            ? Colors.transparent
            : AdminColors.background.withOpacity(0.5),
        border: Border(bottom: BorderSide(color: AdminColors.border)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Trang thai doc
                SizedBox(
                  width: 40,
                  child: isRead
                      ? null
                      : Icon(Icons.circle, size: 8, color: AdminColors.primary),
                ),
                // Ma nguoi dung
                Expanded(
                  flex: 2,
                  child: Text(
                    notification.userCode != null
                        ? '#${notification.userCode}'
                        : 'N/A',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                // Loai
                Expanded(flex: 2, child: _buildTypeBadge(notification.type)),

                // Noi dung
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title ?? 'Khong co tieu de',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AdminColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              isExpanded || !needsExpansion
                                  ? message
                                  : '${message.substring(0, 80)}...',
                              style: GoogleFonts.montserrat(
                                fontSize: 11,
                                color: AdminColors.textSecondary,
                              ),
                              maxLines: isExpanded ? null : 2,
                              overflow: isExpanded
                                  ? TextOverflow.visible
                                  : TextOverflow.ellipsis,
                            ),
                          ),
                          if (needsExpansion)
                            InkWell(
                              onTap: () => _toggleCardExpansion(id),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  size: 18,
                                  color: AdminColors.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Ngay tao
                Expanded(
                  flex: 3,
                  child: Text(
                    notification.createdAt != null
                        ? DateFormat(
                            'dd/MM/yyyy HH:mm',
                          ).format(notification.createdAt!)
                        : 'N/A',
                    style: GoogleFonts.montserrat(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Text(
      text,
      style: GoogleFonts.montserrat(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AdminColors.textSecondary,
      ),
    );
  }

  // Badge cho Loai thong bao (theo enum NotificationType tu server)
  Widget _buildTypeBadge(String? type) {
    Color color;
    IconData icon;
    final typeUpper = type?.toUpperCase() ?? '';

    switch (typeUpper) {
      case 'DON_HANG':
        color = AdminColors.primary;
        icon = Icons.shopping_cart_outlined;
        break;
      case 'HOAN_TIEN':
        color = AdminColors.error;
        icon = Icons.currency_exchange;
        break;
      case 'HO_TRO':
        color = Colors.cyan;
        icon = Icons.support_agent_outlined;
        break;
      case 'TU_VAN':
        color = AdminColors.info;
        icon = Icons.headset_mic_outlined;
        break;
      case 'LOI':
        color = Colors.red.shade700;
        icon = Icons.error_outline;
        break;
      case 'GOP_Y':
        color = AdminColors.warning;
        icon = Icons.feedback_outlined;
        break;
      case 'YEU_CAU':
        color = Colors.purple;
        icon = Icons.assignment_outlined;
        break;
      default:
        color = AdminColors.textHint;
        icon = Icons.notifications_none;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            _getTypeVietnamese(type),
            style: GoogleFonts.montserrat(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Widget phan trang
  Widget _buildPagination(NotificationsPageLoaded state) {
    final totalPages = state.pageData.totalPages ?? 1;
    final displayPage = currentPage + 1; // Display 1-based to users

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Trang $displayPage / $totalPages (Tong: ${state.pageData.totalElements ?? 0})',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: currentPage > 0
                    ? () => _goToPage(currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left, size: 20),
              ),
              ...List.generate(totalPages <= 5 ? totalPages : 5, (index) {
                int pageNum;
                if (totalPages <= 5) {
                  pageNum = index;
                } else if (currentPage < 3) {
                  pageNum = index;
                } else if (currentPage > totalPages - 4) {
                  pageNum = totalPages - 5 + index;
                } else {
                  pageNum = currentPage - 2 + index;
                }

                if (pageNum < 0 || pageNum >= totalPages) {
                  return const SizedBox.shrink();
                }

                final displayNum = pageNum + 1;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => _goToPage(pageNum),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: currentPage == pageNum
                            ? AdminColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: currentPage == pageNum
                              ? AdminColors.primary
                              : AdminColors.border,
                        ),
                      ),
                      child: Text(
                        '$displayNum',
                        style: GoogleFonts.montserrat(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: currentPage == pageNum
                              ? Colors.white
                              : AdminColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              IconButton(
                onPressed: currentPage < totalPages - 1
                    ? () => _goToPage(currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Navigate to page - ho tro ca search mode
  void _goToPage(int page) {
    setState(() {
      currentPage = page;
    });

    if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
      // Trong search mode: goi search API
      final cubit = context.read<NotificationCubit>();
      cubit.searchManagerNotifications(
        keyword: _lastSearchKeyword,
        filter: filterStatus,
        page: page,
        size: itemsPerPage,
      );
    } else {
      // Normal mode: navigate via URL
      context.go('/manage/notifications/$filterStatus/$page');
    }
  }

  /// Skeleton Loading - chi cho table
  Widget _buildSkeletonLoading() {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AdminColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: AdminColors.border)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 40),
                Expanded(flex: 2, child: _buildHeaderCell('Ma nguoi dung')),
                Expanded(flex: 2, child: _buildHeaderCell('Loai')),
                Expanded(flex: 6, child: _buildHeaderCell('Noi dung')),
                Expanded(flex: 3, child: _buildHeaderCell('Ngay tao')),
              ],
            ),
          ),

          // Skeleton rows
          ...List.generate(5, (index) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AdminColors.border)),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 40),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 60, height: 14, radius: 4),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 70, height: 24, radius: 4),
                  ),
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSkeletonBox(width: 150, height: 14, radius: 4),
                        const SizedBox(height: 4),
                        _buildSkeletonBox(width: 250, height: 12, radius: 4),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: _buildSkeletonBox(width: 100, height: 14, radius: 4),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildSkeletonBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _readEventSubscription?.cancel();
    _fcmEventSubscription?.cancel(); // 🚌 Cancel FCM event subscription
    // Flush pending khi rời trang
    _readTracker.flushPending();
    super.dispose();
  }
}
