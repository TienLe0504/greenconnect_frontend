// 📊 Dashboard Cubit - Quản lý state cho Dashboard

import 'package:flutter_bloc/flutter_bloc.dart';
import 'dashboard_repository.dart';
import 'dashboard_repository_impl.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository _repository;

  DashboardCubit({DashboardRepository? repository})
    : _repository = repository ?? DashboardRepositoryImpl(),
      super(DashboardState.initial());

  /// Load dữ liệu từ cache khi vào màn hình
  Future<void> loadFromCache() async {
    try {
      final cachedData = await _repository.getCachedData();

      if (cachedData != null) {
        emit(state.loaded(cachedData));
      } else {
        // Không có cache, cần refresh
        await refreshData();
      }
    } catch (e) {
      // Lỗi đọc cache, thử refresh
      await refreshData();
    }
  }

  /// Refresh dữ liệu từ API
  Future<void> refreshData() async {
    // Nếu đang loading thì không làm gì
    if (state.isLoading) return;

    try {
      // Nếu đã có data thì hiển thị refreshing (giữ data cũ)
      if (state.hasData) {
        emit(state.refreshing());
      } else {
        emit(state.loading());
      }

      final dashboardData = await _repository.getAllDashboardData();
      emit(state.loaded(dashboardData));
    } catch (e) {
      emit(state.error(e.toString()));
    }
  }

  /// Refresh dữ liệu với khoảng thời gian cụ thể (đồng bộ tất cả tab)
  Future<void> refreshDataWithDateRange({
    required int revenueDays,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // Nếu đang loading thì không làm gì
    if (state.isLoading) return;

    try {
      // ✅ Xóa cache cũ trước khi load dữ liệu mới với thời gian khác
      await _repository.clearCache();

      // ✅ Lưu thời gian vào state TRƯỚC khi loading
      emit(
        state.copyWith(
          status: DashboardStatus.loading,
          isRefreshing: false,
          startDate: startDate,
          endDate: endDate,
          revenueDays: revenueDays,
        ),
      );

      final dashboardData = await _repository.getAllDashboardData(
        revenueDays: revenueDays,
      );

      // ✅ Giữ lại thời gian đã lưu khi emit loaded
      emit(
        state.copyWith(
          status: DashboardStatus.loaded,
          data: dashboardData,
          errorMessage: null,
          isRefreshing: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DashboardStatus.error,
          errorMessage: e.toString(),
          isRefreshing: false,
        ),
      );
    }
  }

  /// Lấy từng phần dữ liệu (nếu cần refresh riêng)
  Future<void> refreshComparisonStats() async {
    try {
      final stats = await _repository.getComparisonStats();
      if (state.data != null) {
        final newData = state.data!.copyWith(
          comparisonStats: stats,
          lastUpdated: DateTime.now(),
        );
        await _repository.saveCacheData(newData);
        emit(state.loaded(newData));
      }
    } catch (e) {
      // Không emit error, giữ data cũ
    }
  }

  Future<void> refreshRevenueChart({int? days}) async {
    try {
      // ✅ Sử dụng thời gian từ state nếu không truyền vào
      final effectiveDays = days ?? state.revenueDays ?? 30;

      final chart = await _repository.getRevenueChart(days: effectiveDays);
      if (state.data != null) {
        final newData = state.data!.copyWith(
          revenueChart: chart,
          lastUpdated: DateTime.now(),
        );
        await _repository.saveCacheData(newData);
        emit(state.copyWith(status: DashboardStatus.loaded, data: newData));
      }
    } catch (e) {
      // Không emit error, giữ data cũ
    }
  }

  /// Xóa cache và reset state
  Future<void> clearCache() async {
    await _repository.clearCache();
    emit(DashboardState.initial());
  }
}
