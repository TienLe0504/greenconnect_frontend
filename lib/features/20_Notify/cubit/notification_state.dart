import 'package:green_connect/features/20_Notify/models/notification_model.dart';

abstract class NotificationState {}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<NotificationItem> notifications;
  final bool isLoadingMore;
  final bool hasMoreData;
  final int totalCount;

  NotificationLoaded({
    required this.notifications,
    this.isLoadingMore = false,
    this.hasMoreData = true,
    this.totalCount = 0,
  });

  NotificationLoaded copyWith({
    List<NotificationItem>? notifications,
    bool? isLoadingMore,
    bool? hasMoreData,
    int? totalCount,
  }) {
    return NotificationLoaded(
      notifications: notifications ?? this.notifications,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class NotificationEmpty extends NotificationState {}

class NotificationError extends NotificationState {
  final String message;

  NotificationError(this.message);
}

class NotificationLoadingMore extends NotificationState {
  final List<NotificationItem> notifications;

  NotificationLoadingMore(this.notifications);
}
