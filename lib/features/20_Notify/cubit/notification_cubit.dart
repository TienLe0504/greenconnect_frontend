import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/20_Notify/cubit/notification_state.dart';
import 'package:green_connect/features/20_Notify/models/notification_model.dart';
import 'package:green_connect/features/20_Notify/repositories/notification_repository.dart';

class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepository repository;

  NotificationCubit({required this.repository}) : super(NotificationInitial());

  static const int _pageSize = 15;
  int _currentPage = 1;
  final List<NotificationItem> _allNotifications = [];

  Future<void> loadNotifications({int daysFilter = 30}) async {
    try {
      emit(NotificationLoading());

      final notifications = await repository.fetchNotifications(
        page: 1,
        pageSize: _pageSize,
      );

      final filtered = _filterByDays(notifications, daysFilter);

      if (filtered.isEmpty) {
        emit(NotificationEmpty());
      } else {
        _currentPage = 1;
        _allNotifications.clear();
        _allNotifications.addAll(filtered);

        emit(
          NotificationLoaded(
            notifications: List.from(_allNotifications),
            isLoadingMore: false,
            hasMoreData: filtered.length >= _pageSize,
            totalCount: _allNotifications.length,
          ),
        );
      }
    } catch (e) {
      emit(NotificationError('Lỗi tải thông báo: ${e.toString()}'));
    }
  }

  Future<void> loadMoreNotifications() async {
    final currentState = state;
    if (currentState is! NotificationLoaded) return;
    if (currentState.isLoadingMore || !currentState.hasMoreData) return;

    try {
      emit(NotificationLoadingMore(_allNotifications));

      final newNotifications = await repository.fetchNotifications(
        page: _currentPage + 1,
        pageSize: _pageSize,
      );

      if (newNotifications.isEmpty) {
        emit(currentState.copyWith(hasMoreData: false, isLoadingMore: false));
      } else {
        _currentPage++;
        _allNotifications.addAll(newNotifications);

        emit(
          NotificationLoaded(
            notifications: List.from(_allNotifications),
            isLoadingMore: false,
            hasMoreData: newNotifications.length >= _pageSize,
            totalCount: _allNotifications.length,
          ),
        );
      }
    } catch (e) {
      emit(NotificationError('Lỗi tải thêm thông báo: ${e.toString()}'));
    }
  }

  Future<void> markAsRead(String notificationId) async {
    // TODO: Implement API call to mark notification as read
    final index = _allNotifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _allNotifications[index] = _allNotifications[index].copyWith(
        isRead: true,
      );

      final currentState = state;
      if (currentState is NotificationLoaded) {
        emit(
          currentState.copyWith(notifications: List.from(_allNotifications)),
        );
      }
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    // TODO: Implement API call to delete notification
    _allNotifications.removeWhere((n) => n.id == notificationId);

    final currentState = state;
    if (currentState is NotificationLoaded) {
      if (_allNotifications.isEmpty) {
        emit(NotificationEmpty());
      } else {
        emit(
          currentState.copyWith(notifications: List.from(_allNotifications)),
        );
      }
    }
  }

  Future<void> changeDaysFilter(int days) async {
    await loadNotifications(daysFilter: days);
  }

  List<NotificationItem> _filterByDays(
    List<NotificationItem> notifications,
    int days,
  ) {
    if (days == 0) {
      return notifications;
    }

    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return notifications.where((n) => n.timestamp.isAfter(cutoffDate)).toList();
  }
}
