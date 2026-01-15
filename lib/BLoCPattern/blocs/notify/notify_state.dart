import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/notify/model/notify_response_page.dart';

/// Base state cho Notifications
abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

/// Trang thai khoi tao
class NotificationInitial extends NotificationState {}

/// Dang tai danh sach notifications (page)
class NotificationsPageLoading extends NotificationState {}

/// ♻️ Dang load more notifications (infinite scroll)
class NotificationsPageLoadingMore extends NotificationState {
  final List<NotificationResponse> currentNotifications;
  final NotificationResponsePage currentPageData;

  const NotificationsPageLoadingMore({
    required this.currentNotifications,
    required this.currentPageData,
  });

  @override
  List<Object?> get props => [currentNotifications, currentPageData];
}

/// Da tai danh sach notifications thanh cong
class NotificationsPageLoaded extends NotificationState {
  final NotificationResponsePage pageData;
  final bool isFromCache;

  const NotificationsPageLoaded({
    required this.pageData,
    this.isFromCache = false,
  });

  @override
  List<Object?> get props => [pageData, isFromCache];
}

/// Dang danh dau da doc (giu data cu de UI khong bi trang)
class NotificationMarkingAsRead extends NotificationState {
  final NotificationResponsePage? currentPageData;

  const NotificationMarkingAsRead({this.currentPageData});

  @override
  List<Object?> get props => [currentPageData];
}

/// Danh dau da doc thanh cong
class NotificationMarkedAsRead extends NotificationState {
  final int markedCount;

  const NotificationMarkedAsRead({required this.markedCount});

  @override
  List<Object?> get props => [markedCount];
}

/// Danh dau tat ca da doc thanh cong
class NotificationAllMarkedAsRead extends NotificationState {}

/// Da lay so thong bao chua doc
class NotificationUnreadCountLoaded extends NotificationState {
  final int unreadCount;

  const NotificationUnreadCountLoaded({required this.unreadCount});

  @override
  List<Object?> get props => [unreadCount];
}

/// Loi thao tac
class NotificationError extends NotificationState {
  final String message;

  const NotificationError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Thao tac thanh cong - UI nen reload data
class NotificationOperationSuccess extends NotificationState {
  const NotificationOperationSuccess();

  @override
  List<Object?> get props => [];
}

/// Dang tai recent notifications (cho popup)
class RecentNotificationsLoading extends NotificationState {}

/// Da tai recent notifications thanh cong (cho popup)
class RecentNotificationsLoaded extends NotificationState {
  final List<NotificationResponse> notifications;
  final bool isFromCache;
  final int? _explicitUnreadCount;

  const RecentNotificationsLoaded({
    required this.notifications,
    this.isFromCache = false,
    int? unreadCount,
  }) : _explicitUnreadCount = unreadCount;

  /// So thong bao chua doc (ưu tiên explicit count, fallback tính toán)
  int get unreadCount =>
      _explicitUnreadCount ??
      notifications.where((n) => n.isRead != true).length;

  @override
  List<Object?> get props => [notifications, isFromCache, _explicitUnreadCount];
}
