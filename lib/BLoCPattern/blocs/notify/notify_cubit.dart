import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notify_state.dart';
import 'package:green_connect/BLoCPattern/blocs/notify/notification_read_tracker.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response_page.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/notify_responsitory.dart';

/// Notification Cubit - Quan ly state thong bao voi SWR Pattern
///
/// Xu ly:
/// - Load manager notifications with filter (Admin/Customer Support)
/// - Mark single/multiple/all notifications as read
/// - Get unread notification count
/// - Cache-first strategy with SWR pattern
/// - Optimistic update with read tracker
class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepository _repository;
  final NotificationReadTracker _readTracker = NotificationReadTracker();

  // Stream subscription for read events
  StreamSubscription<NotificationReadEvent>? _readEventSubscription;

  // State tracking (giong request - prevent cross-tab pollution)
  String _currentFilter = 'all';
  int _currentPage = 0;

  // Cache recent notifications để optimistic update
  List<NotificationResponse>? _cachedRecentNotifications;

  // Cache recent customer notifications
  List<NotificationResponse>? _cachedRecentCustomerNotifications;

  // ✅ Cache last page state để không bị overwrite bởi recent notifications
  NotificationResponsePage? _lastPageData;

  NotificationCubit({required NotificationRepository repository})
    : _repository = repository,
      super(NotificationInitial()) {
    _initReadTracker();
    _loadCachedData(); // ✅ Load cache từ local storage ngay khi khởi tạo
  }

  /// Load cached data từ local storage (sync cache -> memory)
  void _loadCachedData() {
    // Load customer cache
    final customerCache = _repository.getCachedRecentCustomerNotifications();
    if (customerCache != null) {
      _cachedRecentCustomerNotifications = customerCache;
      print(
        '[NotificationCubit] ✅ Loaded ${customerCache.length} cached customer notifications',
      );
    }

    // Load manager cache
    final managerCache = _repository.getCachedRecentManagerNotifications();
    if (managerCache != null) {
      _cachedRecentNotifications = managerCache;
      print(
        '[NotificationCubit] ✅ Loaded ${managerCache.length} cached manager notifications',
      );
    }
  }

  /// Khởi tạo read tracker
  void _initReadTracker() {
    // Đăng ký callback gửi batch
    _readTracker.registerBatchSender(
      onBatchSent: (ids) => _repository.markMultipleAsRead(ids),
      onBatchFailed: (ids, error) {
        print('[NotificationCubit] ❌ Batch mark as read failed: $error');
        // Có thể emit error state nếu cần
      },
    );

    // Listen read events để update UI
    _readEventSubscription = _readTracker.eventStream.listen(_handleReadEvent);
  }

  /// Xử lý read events từ tracker
  void _handleReadEvent(NotificationReadEvent event) {
    print(
      '[NotificationCubit] 📢 Read event: ${event.type}, ${event.notificationIds.length} ids',
    );

    switch (event.type) {
      case NotificationReadEventType.optimisticUpdate:
        _updateRecentNotificationsOptimistic(event.notificationIds);
        break;
      case NotificationReadEventType.confirmed:
        // Đã được xử lý trong optimistic, không cần làm gì thêm
        break;
      case NotificationReadEventType.reverted:
        // Reload để lấy lại trạng thái đúng
        loadRecentManagerNotifications();
        break;
    }
  }

  /// Optimistic update recent notifications
  void _updateRecentNotificationsOptimistic(List<String> markedIds) {
    if (_cachedRecentNotifications == null) return;

    // Tạo bản copy với isRead = true cho các ID đã mark
    final updatedList = _cachedRecentNotifications!.map((notification) {
      if (markedIds.contains(notification.id)) {
        return NotificationResponse(
          id: notification.id,
          userId: notification.userId,
          userCode: notification.userCode,
          title: notification.title,
          message: notification.message,
          type: notification.type,
          isRead: true, // Optimistic update
          createdAt: notification.createdAt,
        );
      }
      return notification;
    }).toList();

    _cachedRecentNotifications = updatedList;

    // Chỉ emit new state NẾU đang ở Recent state (không phải List page)
    // Để tránh overwrite NotificationsPageLoaded
    if (state is RecentNotificationsLoaded) {
      emit(
        RecentNotificationsLoaded(
          notifications: updatedList,
          isFromCache: true,
        ),
      );
    }
    // Không emit gì nếu đang ở NotificationsPageLoaded - chỉ cache lại thôi
  }

  /// Check có thông báo chưa đọc không (dựa trên cached recent notifications)
  bool get hasUnreadNotifications {
    if (_cachedRecentNotifications == null) return false;
    return _cachedRecentNotifications!.any((n) => n.isRead != true);
  }

  /// Getter cho cached recent notifications (để popup dùng mà không cần emit state)
  List<NotificationResponse>? get cachedRecentNotifications =>
      _cachedRecentNotifications;

  /// Getter cho cached recent manager notifications (alias cho cachedRecentNotifications)
  List<NotificationResponse>? get cachedRecentManagerNotifications =>
      _cachedRecentNotifications;

  /// Getter cho cached recent customer notifications
  List<NotificationResponse>? get cachedRecentCustomerNotifications =>
      _cachedRecentCustomerNotifications;

  /// Getter cho last page data (để form_notify dùng khi popup load recent)
  NotificationResponsePage? get lastPageData => _lastPageData;

  /// Track notification khi nó hiển thị (gọi từ UI)
  void trackVisibleNotification(String id, {bool isRead = false}) {
    _readTracker.trackVisibleNotification(id, isRead: isRead);
  }

  /// Track nhiều notifications
  void trackVisibleNotifications(List<NotificationResponse> notifications) {
    for (final notification in notifications) {
      if (notification.id != null) {
        _readTracker.trackVisibleNotification(
          notification.id!,
          isRead: notification.isRead ?? false,
        );
      }
    }
  }

  /// Flush pending (gửi batch ngay khi user rời trang)
  Future<void> flushPendingReads() async {
    await _readTracker.flushPending();
  }

  /// Load manager notifications with filter (Admin/Customer Support)
  /// - filter: Filter type (all, today, this_week, this_month, 6_month, 1_year)
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<void> loadManagerNotifications({
    String filter = 'all',
    int page = 0,
    int size = 20,
  }) async {
    try {
      // Update state tracking
      _currentFilter = filter;
      _currentPage = page;

      print(
        '[NotificationCubit] loadManagerNotifications: filter=$filter, page=$page',
      );

      // Emit Loading (de show skeleton neu cache rong)
      emit(NotificationsPageLoading());

      await _repository.getManagerNotifications(
        filter: filter,
        page: page,
        size: size,
        onDataReceived: (pageData, isFromCache) {
          // Validate before emit (prevent cross-tab pollution)
          if (!isClosed && _currentFilter == filter && _currentPage == page) {
            print(
              'Emitting notification data - isFromCache: $isFromCache, filter=$filter, page=$page',
            );
            // ✅ Cache page data để dùng khi popup load recent notifications
            _lastPageData = pageData;
            emit(
              NotificationsPageLoaded(
                pageData: pageData,
                isFromCache: isFromCache,
              ),
            );
          } else {
            print(
              'Skipping emit - state changed (filter=$_currentFilter, page=$_currentPage)',
            );
          }
        },
      );
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  /// Mark multiple notifications as read
  /// - notificationIds: List of notification IDs to mark as read
  Future<void> markMultipleAsRead(List<String> notificationIds) async {
    if (notificationIds.isEmpty) {
      print('[NotificationCubit] No notifications to mark as read');
      return;
    }

    try {
      // 1. Lay data hien tai de giu UI khong bi trang
      NotificationResponsePage? currentData;
      if (state is NotificationsPageLoaded) {
        currentData = (state as NotificationsPageLoaded).pageData;
      }

      // 2. Emit MarkingAsRead kem data cu
      emit(NotificationMarkingAsRead(currentPageData: currentData));

      // 3. Goi API
      final markedCount = await _repository.markMultipleAsRead(notificationIds);

      // 4. Emit success
      emit(NotificationMarkedAsRead(markedCount: markedCount));

      // 5. Emit success signal de trigger reload
      await Future.delayed(const Duration(milliseconds: 100));
      emit(const NotificationOperationSuccess());

      // 6. Reload data de cap nhat UI
      await loadManagerNotifications(
        filter: _currentFilter,
        page: _currentPage,
      );
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  /// Mark single notification as read
  /// - id: Notification ID
  Future<void> markAsRead(String id) async {
    try {
      // 1. Lay data hien tai de giu UI khong bi trang
      NotificationResponsePage? currentData;
      if (state is NotificationsPageLoaded) {
        currentData = (state as NotificationsPageLoaded).pageData;
      }

      // 2. Emit MarkingAsRead kem data cu
      emit(NotificationMarkingAsRead(currentPageData: currentData));

      // 3. Goi API
      await _repository.markAsRead(id);

      // 4. Emit success signal
      emit(const NotificationOperationSuccess());

      // 5. Reload data de cap nhat UI
      await loadManagerNotifications(
        filter: _currentFilter,
        page: _currentPage,
      );
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      // 1. Lay data hien tai de giu UI khong bi trang
      NotificationResponsePage? currentData;
      if (state is NotificationsPageLoaded) {
        currentData = (state as NotificationsPageLoaded).pageData;
      }

      // 2. Emit MarkingAsRead kem data cu
      emit(NotificationMarkingAsRead(currentPageData: currentData));

      // 3. Goi API
      await _repository.markAllAsRead();

      // 4. Emit success
      emit(NotificationAllMarkedAsRead());

      // 5. Emit success signal de trigger reload
      await Future.delayed(const Duration(milliseconds: 100));
      emit(const NotificationOperationSuccess());

      // 6. Reload data de cap nhat UI
      await loadManagerNotifications(
        filter: _currentFilter,
        page: _currentPage,
      );
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  /// Reset state
  void reset() {
    _currentFilter = 'all';
    _currentPage = 0;
    emit(NotificationInitial());
  }

  /// Refresh current page
  Future<void> refresh() async {
    await loadManagerNotifications(filter: _currentFilter, page: _currentPage);
  }

  /// Get current filter
  String get currentFilter => _currentFilter;

  /// Get current page
  int get currentPage => _currentPage;

  // Search mode tracking
  bool _isSearchMode = false;
  String _currentKeyword = '';

  /// Check if in search mode
  bool get isSearchMode => _isSearchMode;

  /// Get current search keyword
  String get currentKeyword => _currentKeyword;

  /// Search manager notifications by keyword
  /// - keyword: Search keyword (search in title and message)
  /// - filter: Filter type (all, today, this_week, this_month, 6_month, 1_year)
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<void> searchManagerNotifications({
    required String keyword,
    String filter = 'all',
    int page = 0,
    int size = 20,
  }) async {
    try {
      // Update state tracking
      _isSearchMode = true;
      _currentKeyword = keyword;
      _currentFilter = filter;
      _currentPage = page;

      print(
        '[NotificationCubit] searchManagerNotifications: keyword=$keyword, filter=$filter, page=$page',
      );

      // Emit Loading (de show skeleton neu cache rong)
      emit(NotificationsPageLoading());

      await _repository.searchManagerNotifications(
        keyword: keyword,
        filter: filter,
        page: page,
        size: size,
        onDataReceived: (pageData, isFromCache) {
          // Validate before emit (prevent cross-tab pollution)
          if (!isClosed &&
              _currentKeyword == keyword &&
              _currentFilter == filter &&
              _currentPage == page) {
            print(
              'Emitting search notification data - isFromCache: $isFromCache, keyword=$keyword',
            );
            // ✅ Cache page data để dùng khi popup load recent notifications
            _lastPageData = pageData;
            emit(
              NotificationsPageLoaded(
                pageData: pageData,
                isFromCache: isFromCache,
              ),
            );
          } else {
            print(
              'Skipping emit - state changed (keyword=$_currentKeyword, filter=$_currentFilter)',
            );
          }
        },
      );
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  /// Exit search mode and reload normal list
  Future<void> exitSearchMode() async {
    _isSearchMode = false;
    _currentKeyword = '';
    await loadManagerNotifications(filter: _currentFilter, page: 0);
  }

  /// Load recent manager notifications for popup (6 items)
  /// Uses SWR pattern: cache first -> API background
  /// CHÚ Ý: Không emit state nếu đang ở trang list (NotificationsPageLoaded)
  Future<void> loadRecentManagerNotifications() async {
    try {
      print('[NotificationCubit] loadRecentManagerNotifications');

      // Kiểm tra nếu đang hiển thị trang list thì KHÔNG emit loading/loaded cho recent
      // Chỉ cache data để dùng cho popup sau này
      final isListPageActive =
          state is NotificationsPageLoaded ||
          state is NotificationsPageLoading ||
          state is NotificationMarkingAsRead;

      // ✅ Chỉ emit loading nếu KHÔNG có cached data VÀ KHÔNG phải đang ở list page
      // Điều này đảm bảo UI hiển thị cache ngay lập tức thay vì flash loading
      if (!isListPageActive && _cachedRecentNotifications == null) {
        emit(RecentNotificationsLoading());
      }

      await _repository.getRecentManagerNotifications(
        onDataReceived: (notifications, isFromCache) {
          if (!isClosed) {
            print(
              'Emitting recent notifications - isFromCache: $isFromCache, count: ${notifications.length}',
            );

            // Cache lại để dùng cho optimistic update
            _cachedRecentNotifications = notifications;

            // Chỉ emit RecentNotificationsLoaded nếu KHÔNG phải đang ở list page
            // Hoặc nếu state hiện tại đã là Recent* state
            final currentIsListPage =
                state is NotificationsPageLoaded ||
                state is NotificationsPageLoading ||
                state is NotificationMarkingAsRead;

            if (!currentIsListPage) {
              emit(
                RecentNotificationsLoaded(
                  notifications: notifications,
                  isFromCache: isFromCache,
                ),
              );
            } else {
              print(
                '[NotificationCubit] Skip emit RecentNotificationsLoaded - list page is active',
              );
            }
          }
        },
      );
    } catch (e) {
      print('[NotificationCubit] loadRecentManagerNotifications error: $e');
      // Chỉ emit error nếu không phải đang ở list page
      if (!(state is NotificationsPageLoaded)) {
        emit(NotificationError(e.toString()));
      }
    }
  }

  /// Refresh recent notifications (for popup)
  Future<void> refreshRecentNotifications() async {
    await loadRecentManagerNotifications();
  }

  /// Load customer notifications with pagination
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<void> loadCustomerNotifications({int page = 0, int size = 20}) async {
    try {
      // Update state tracking
      _currentPage = page;

      print('[NotificationCubit] loadCustomerNotifications: page=$page');

      // ✅ KHÔNG emit Loading - để SWR pattern tự emit cache trước
      // Repository sẽ emit cached data ngay lập tức nếu có
      // Chỉ khi không có cache, UI mới thấy NotificationInitial → skeleton

      await _repository.getCustomerNotifications(
        page: page,
        size: size,
        onDataReceived: (pageData, isFromCache) {
          // Validate before emit (prevent cross-tab pollution)
          if (!isClosed && _currentPage == page) {
            print(
              'Emitting customer notification data - isFromCache: $isFromCache, page=$page',
            );
            // ✅ Cache page data để dùng khi popup load recent notifications
            _lastPageData = pageData;
            emit(
              NotificationsPageLoaded(
                pageData: pageData,
                isFromCache: isFromCache,
              ),
            );
          } else {
            print('Skipping emit - state changed (page=$_currentPage)');
          }
        },
      );
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  /// ♻️ Load MORE customer notifications (Infinite Scroll)
  /// APPEND new page data to existing notifications
  Future<void> loadMoreCustomerNotifications({
    required int page,
    required int size,
  }) async {
    final currentState = state;
    if (currentState is! NotificationsPageLoaded) return;

    print('🔄 [NotificationCubit] loadMoreCustomerNotifications - page: $page');

    // Update state tracking
    _currentPage = page;

    // ✅ Keep current data, emit loading more state
    emit(
      NotificationsPageLoadingMore(
        currentNotifications: currentState.pageData.content ?? [],
        currentPageData: currentState.pageData,
      ),
    );

    await _repository.getCustomerNotifications(
      page: page,
      size: size,
      onDataReceived: (newPageData, isFromCache) {
        // Validate before emit
        if (!isClosed && _currentPage == page) {
          print(
            '👁️ [NotificationCubit] Load more data received - '
            'page: ${newPageData.pageNumber}, new items: ${newPageData.content?.length ?? 0}',
          );

          // ✅ APPEND new notifications to existing list
          final existingNotifications = currentState.pageData.content ?? [];
          final newNotifications = newPageData.content ?? [];
          final mergedNotifications = [
            ...existingNotifications,
            ...newNotifications,
          ];

          // ✅ Create merged page data
          final mergedPageData = NotificationResponsePage(
            content: mergedNotifications,
            pageNumber: newPageData.pageNumber,
            pageSize: newPageData.pageSize,
            totalElements: newPageData.totalElements,
            totalPages: newPageData.totalPages,
            isLast: newPageData.isLast,
            isFirst: currentState.pageData.isFirst, // Keep original isFirst
          );

          // ✅ Save merged data
          _lastPageData = mergedPageData;

          // Emit loaded state with merged data
          emit(
            NotificationsPageLoaded(
              pageData: mergedPageData,
              isFromCache: isFromCache,
            ),
          );
        } else {
          print('Skipping emit - state changed (page=$_currentPage)');
        }
      },
    );
  }

  /// Load recent customer notifications for popup (6 items)
  /// Uses SWR pattern: cache first -> API background
  /// ✅ LUÔN emit state để MobileNotificationBell có thể hiển thị chấm đỏ
  Future<void> loadRecentCustomerNotifications() async {
    try {
      print('[NotificationCubit] loadRecentCustomerNotifications');

      // ✅ LUÔN emit loading nếu chưa có cache
      if (_cachedRecentCustomerNotifications == null) {
        emit(RecentNotificationsLoading());
      }

      await _repository.getRecentCustomerNotifications(
        onDataReceived: (notifications, isFromCache) {
          if (!isClosed) {
            print(
              'Emitting recent customer notifications - isFromCache: $isFromCache, count: ${notifications.length}',
            );

            // Cache lại để dùng cho optimistic update
            _cachedRecentCustomerNotifications = notifications;

            // Debug: Log unread count
            final unreadCount = notifications
                .where((n) => n.isRead != true)
                .length;
            print('[NotificationCubit] 🔔 Customer unread count: $unreadCount');

            // ✅ LUÔN emit RecentNotificationsLoaded để MobileNotificationBell rebuild
            // và hiển thị chấm đỏ đúng cách
            emit(
              RecentNotificationsLoaded(
                notifications: notifications,
                isFromCache: isFromCache,
                unreadCount: unreadCount, // ✅ Explicit unreadCount
              ),
            );
          }
        },
      );
    } catch (e) {
      print('[NotificationCubit] loadRecentCustomerNotifications error: $e');
      emit(NotificationError(e.toString()));
    }
  }

  /// Refresh recent customer notifications (for popup)
  Future<void> refreshRecentCustomerNotifications() async {
    await loadRecentCustomerNotifications();
  }

  /// ✅ Xử lý khi nhận FCM (Realtime)
  /// Kỹ thuật: CLIENT-SIDE INSERTION - Chèn giả lập phía Client để hiện chấm đỏ NGAY LẬP TỨC
  /// Sau đó mới gọi API để đồng bộ ngầm (Background Sync)
  /// Khắc phục vấn đề: Server chưa kịp lưu tin nhắn (lag ~100-500ms) -> API trả về cũ -> Mất chấm đỏ
  void handleRealtimeNotification(dynamic event) {
    print('🔔 [NotificationCubit] Processing Realtime FCM...');

    // 1. Nếu chưa có cache, gọi API load rồi return
    if (_cachedRecentCustomerNotifications == null) {
      print('⚠️ [NotificationCubit] No cache yet, loading from API...');
      loadRecentCustomerNotifications();
      return;
    }

    // 2. CLIENT-SIDE INSERTION: Tự tạo item mới chèn vào đầu danh sách
    final newNotification = NotificationResponse(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}', // ID tạm
      title: event.title ?? 'Thông báo mới',
      message: event.body ?? '',
      type: event.data?['type'] ?? 'GENERAL',
      isRead: false, // 🔥 Quan trọng: CHƯA ĐỌC
      createdAt: DateTime.now(),
      userId: null, // ✅ nullable
      userCode: null, // ✅ int? - không gán String rỗng
    );

    // Tạo list mới có item vừa nhận
    final updatedList = [
      newNotification,
      ..._cachedRecentCustomerNotifications!,
    ];

    // Giới hạn 6 item cho popup
    if (updatedList.length > 6) updatedList.removeLast();

    // 3. Cập nhật Cache
    _cachedRecentCustomerNotifications = updatedList;

    // 4. Emit state mới ngay lập tức -> UI CustomerBell sẽ thấy unreadCount > 0
    final newUnreadCount = updatedList.where((n) => n.isRead != true).length;

    print(
      '✅ [NotificationCubit] Client-side inserted. Unread count: $newUnreadCount',
    );

    emit(
      RecentNotificationsLoaded(
        notifications: updatedList,
        isFromCache: true,
        unreadCount: newUnreadCount, // ✅ Explicit count để UI hiển chấm đỏ
      ),
    );

    // 5. Gọi API chạy ngầm (Silent Background Sync) để lấy dữ liệu thật từ server
    // Không emit loading để tránh nháy màn hình
    print('🔄 [NotificationCubit] Background syncing with server...');
    _repository.getRecentCustomerNotifications(
      onDataReceived: (notifications, isFromCache) {
        if (!isClosed && notifications.isNotEmpty) {
          // Chỉ cập nhật lại nếu server trả về list mới
          _cachedRecentCustomerNotifications = notifications;
          final serverUnreadCount = notifications
              .where((n) => n.isRead != true)
              .length;

          print(
            '🔄 [NotificationCubit] Background sync complete. Server unread: $serverUnreadCount',
          );

          // Update theo server (Tin tưởng server sau khi sync xong)
          emit(
            RecentNotificationsLoaded(
              notifications: notifications,
              isFromCache: isFromCache,
              unreadCount: serverUnreadCount,
            ),
          );
        }
      },
    );
  }

  /// Mark all customer notifications as read
  Future<void> markAllCustomerAsRead() async {
    try {
      // 1. Lấy data hiện tại để giữ UI
      NotificationResponsePage? currentData;
      if (state is NotificationsPageLoaded) {
        currentData = (state as NotificationsPageLoaded).pageData;
      }

      // 2. Emit MarkingAsRead kèm data cũ
      emit(NotificationMarkingAsRead(currentPageData: currentData));

      // 3. Gọi API (dùng chung endpoint với manager)
      await _repository.markAllAsRead();

      // 4. Clear customer cache
      _cachedRecentCustomerNotifications = null;

      // 5. Emit success
      emit(NotificationAllMarkedAsRead());

      // 6. Emit success signal
      await Future.delayed(const Duration(milliseconds: 100));
      emit(const NotificationOperationSuccess());
    } catch (e) {
      print('[NotificationCubit] markAllCustomerAsRead error: $e');
      emit(NotificationError(e.toString()));
    }
  }

  /// Get read tracker stream (để UI listen)
  Stream<NotificationReadEvent> get readEventStream => _readTracker.eventStream;

  /// �🗑️ Clear all notification cache (called on logout)
  Future<void> clearCache() async {
    print('🗑️ [NotificationCubit] Clearing all notification cache');

    try {
      // Clear memory cache
      _cachedRecentNotifications = null;
      _cachedRecentCustomerNotifications = null;
      _lastPageData = null;
      _currentFilter = 'all';
      _currentPage = 0;

      // Clear storage cache via repository
      await _repository.clearAllNotificationCache();

      // Reset state
      emit(NotificationInitial());

      print('✅ [NotificationCubit] Notification cache cleared successfully');
    } catch (e) {
      print('⚠️ [NotificationCubit] Failed to clear cache: $e');
    }
  }

  /// Dispose resources
  @override
  Future<void> close() {
    _readEventSubscription?.cancel();
    return super.close();
  }
}

