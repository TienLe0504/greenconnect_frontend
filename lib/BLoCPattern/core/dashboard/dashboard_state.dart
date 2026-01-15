// 📊 Dashboard State - Trạng thái cho Dashboard Cubit

import 'package:equatable/equatable.dart';
import 'models/dashboard_models.dart';

enum DashboardStatus { initial, loading, loaded, error }

class DashboardState extends Equatable {
  final DashboardStatus status;
  final DashboardData? data;
  final String? errorMessage;
  final bool isRefreshing;

  // ✅ Lưu trữ khoảng thời gian đã chọn để đồng bộ giữa các tab
  final DateTime? startDate;
  final DateTime? endDate;
  final int? revenueDays;

  const DashboardState({
    this.status = DashboardStatus.initial,
    this.data,
    this.errorMessage,
    this.isRefreshing = false,
    this.startDate,
    this.endDate,
    this.revenueDays,
  });

  /// Initial state
  factory DashboardState.initial() => const DashboardState();

  /// Loading state
  DashboardState loading() =>
      copyWith(status: DashboardStatus.loading, isRefreshing: false);

  /// Refreshing state (giữ data cũ, hiển thị loading indicator)
  DashboardState refreshing() => copyWith(isRefreshing: true);

  /// Loaded state
  DashboardState loaded(DashboardData data) => copyWith(
    status: DashboardStatus.loaded,
    data: data,
    errorMessage: null,
    isRefreshing: false,
  );

  /// Error state
  DashboardState error(String message) => copyWith(
    status: DashboardStatus.error,
    errorMessage: message,
    isRefreshing: false,
  );

  DashboardState copyWith({
    DashboardStatus? status,
    DashboardData? data,
    String? errorMessage,
    bool? isRefreshing,
    DateTime? startDate,
    DateTime? endDate,
    int? revenueDays,
  }) {
    return DashboardState(
      status: status ?? this.status,
      data: data ?? this.data,
      errorMessage: errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      revenueDays: revenueDays ?? this.revenueDays,
    );
  }

  /// Kiểm tra xem có data hay không
  bool get hasData => data != null;

  /// Kiểm tra xem đang loading hay không
  bool get isLoading => status == DashboardStatus.loading || isRefreshing;

  @override
  List<Object?> get props => [
    status,
    data,
    errorMessage,
    isRefreshing,
    startDate,
    endDate,
    revenueDays,
  ];
}
