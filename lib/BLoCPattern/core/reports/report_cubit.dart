// 📊 Report Cubit - State Management cho báo cáo nâng cao

import 'package:flutter_bloc/flutter_bloc.dart';
import 'report_repository.dart';
import 'report_state.dart';
import 'models/report_models.dart';
import 'models/analytical_report_models.dart';

class ReportCubit extends Cubit<ReportState> {
  final ReportRepository _repository;

  ReportCubit({required ReportRepository repository})
    : _repository = repository,
      super(const ReportState());

  /// Load tất cả dữ liệu báo cáo
  Future<void> loadAllData({DateTime? startDate, DateTime? endDate}) async {
    // ✅ Lưu thời gian vào state TRƯỚC khi loading
    emit(
      state.copyWith(
        status: ReportStatus.loading,
        startDate: startDate,
        endDate: endDate,
      ),
    );

    try {
      final data = await _repository.getAllReportData(
        startDate: startDate,
        endDate: endDate,
      );

      // ✅ Giữ lại thời gian đã lưu khi emit loaded
      emit(state.copyWith(status: ReportStatus.loaded, data: data));
    } catch (e) {
      emit(
        state.copyWith(status: ReportStatus.error, errorMessage: e.toString()),
      );
    }
  }

  /// Refresh dữ liệu (background refresh)
  Future<void> refreshData({DateTime? startDate, DateTime? endDate}) async {
    // ✅ Lưu thời gian vào state TRƯỚC khi loading
    emit(
      state.copyWith(
        status: ReportStatus.loading,
        isRefreshing: true,
        startDate: startDate,
        endDate: endDate,
      ),
    );

    try {
      final data = await _repository.getAllReportData(
        startDate: startDate,
        endDate: endDate,
      );

      // ✅ Giữ lại thời gian đã lưu khi emit loaded
      emit(
        state.copyWith(
          status: ReportStatus.loaded,
          data: data,
          isRefreshing: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ReportStatus.error,
          isRefreshing: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  /// Load từng phần dữ liệu riêng lẻ
  Future<void> loadMonthlyRevenue({int? year, int? compareYear}) async {
    try {
      final monthlyRevenue = await _repository.getMonthlyRevenueComparison(
        year: year,
        compareYear: compareYear,
      );

      final currentData = state.data ?? ReportData();
      emit(
        state.copyWith(
          status: ReportStatus.loaded,
          data: currentData.copyWith(monthlyRevenue: monthlyRevenue),
        ),
      );
    } catch (e) {
      // Silently fail for individual loads
    }
  }

  Future<void> loadCustomersByRegion({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      // ✅ Sử dụng thời gian từ state nếu không truyền vào
      final effectiveStartDate = startDate ?? state.startDate;
      final effectiveEndDate = endDate ?? state.endDate;

      final customersByRegion = await _repository.getCustomersByRegion(
        startDate: effectiveStartDate,
        endDate: effectiveEndDate,
      );

      final currentData = state.data ?? ReportData();
      emit(
        state.copyWith(
          status: ReportStatus.loaded,
          data: currentData.copyWith(customersByRegion: customersByRegion),
        ),
      );
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> loadCustomerRetention({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      // ✅ Sử dụng thời gian từ state nếu không truyền vào
      final effectiveStartDate = startDate ?? state.startDate;
      final effectiveEndDate = endDate ?? state.endDate;

      final customerRetention = await _repository.getCustomerRetention(
        startDate: effectiveStartDate,
        endDate: effectiveEndDate,
      );

      final currentData = state.data ?? ReportData();
      emit(
        state.copyWith(
          status: ReportStatus.loaded,
          data: currentData.copyWith(customerRetention: customerRetention),
        ),
      );
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> loadBusinessTargets({int? month, int? year}) async {
    try {
      final businessTargets = await _repository.getBusinessTargets(
        month: month,
        year: year,
      );

      final currentData = state.data ?? ReportData();
      emit(
        state.copyWith(
          status: ReportStatus.loaded,
          data: currentData.copyWith(businessTargets: businessTargets),
        ),
      );
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> loadOrdersHeatmap({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      // ✅ Sử dụng thời gian từ state nếu không truyền vào
      final effectiveStartDate = startDate ?? state.startDate;
      final effectiveEndDate = endDate ?? state.endDate;

      final ordersHeatmap = await _repository.getOrdersHeatmap(
        startDate: effectiveStartDate,
        endDate: effectiveEndDate,
      );

      final currentData = state.data ?? ReportData();
      emit(
        state.copyWith(
          status: ReportStatus.loaded,
          data: currentData.copyWith(ordersHeatmap: ordersHeatmap),
        ),
      );
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> loadVipCustomers({
    int limit = 10,
    DateTime? startDate,
    DateTime? endDate,
    String sortBy = 'totalSpent',
  }) async {
    try {
      // ✅ Sử dụng thời gian từ state nếu không truyền vào
      final effectiveStartDate = startDate ?? state.startDate;
      final effectiveEndDate = endDate ?? state.endDate;

      final vipCustomers = await _repository.getVipCustomers(
        limit: limit,
        startDate: effectiveStartDate,
        endDate: effectiveEndDate,
        sortBy: sortBy,
      );

      final currentData = state.data ?? ReportData();
      emit(
        state.copyWith(
          status: ReportStatus.loaded,
          data: currentData.copyWith(vipCustomers: vipCustomers),
        ),
      );
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> loadWeeklyTrends({DateTime? endDate}) async {
    try {
      // ✅ Sử dụng thời gian từ state nếu không truyền vào
      final effectiveEndDate = endDate ?? state.endDate;

      final weeklyTrends = await _repository.getWeeklyTrends(
        endDate: effectiveEndDate,
      );

      final currentData = state.data ?? ReportData();
      emit(
        state.copyWith(
          status: ReportStatus.loaded,
          data: currentData.copyWith(weeklyTrends: weeklyTrends),
        ),
      );
    } catch (e) {
      // Silently fail
    }
  }

  /// Reset state
  void reset() {
    emit(const ReportState());
  }

  /// 🔄 Reset dữ liệu analytical của tất cả tab (khi thay đổi thời gian)
  /// Giữ lại startDate và endDate để các tab khác biết thời gian mới
  void resetAnalyticalData({DateTime? startDate, DateTime? endDate}) {
    emit(
      ReportState(
        status: ReportStatus.initial,
        startDate: startDate,
        endDate: endDate,
        // Reset tất cả analytical data = null
        overviewData: null,
        productData: null,
        customerData: null,
        cacheInfo: null,
        // Giữ lại data báo cáo cũ nếu có
        data: state.data,
      ),
    );
  }

  // ==================== ANALYTICAL REPORT METHODS (MỚI) ====================

  /// 📊 Load analytical report cho tab cụ thể với SWR
  Future<void> loadAnalyticalReport({
    required TabType tab,
    required TimePreset preset,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // ✅ Sử dụng thời gian từ state nếu không truyền vào
    final effectiveStartDate = startDate ?? state.startDate;
    final effectiveEndDate = endDate ?? state.endDate;

    // Chỉ set loading nếu chưa có data cho tab này
    final shouldShowLoading = !_hasDataForTab(tab);

    if (shouldShowLoading) {
      emit(
        state.copyWith(
          status: ReportStatus.loading,
          startDate: effectiveStartDate,
          endDate: effectiveEndDate,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isRefreshing: true,
          startDate: effectiveStartDate,
          endDate: effectiveEndDate,
        ),
      );
    }

    try {
      final response = await _repository.getAnalyticalReport(
        tab: tab,
        preset: preset,
        startDate: effectiveStartDate,
        endDate: effectiveEndDate,
      );

      // Update state dựa trên tab
      switch (tab) {
        case TabType.overview:
          emit(
            state.copyWith(
              status: ReportStatus.loaded,
              overviewData: response.overview,
              cacheInfo: response.cacheInfo,
              isRefreshing: false,
            ),
          );
          break;
        case TabType.product:
          emit(
            state.copyWith(
              status: ReportStatus.loaded,
              productData: response.product,
              cacheInfo: response.cacheInfo,
              isRefreshing: false,
            ),
          );
          break;
        case TabType.customer:
          emit(
            state.copyWith(
              status: ReportStatus.loaded,
              customerData: response.customer,
              cacheInfo: response.cacheInfo,
              isRefreshing: false,
            ),
          );
          break;
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: ReportStatus.error,
          errorMessage: e.toString(),
          isRefreshing: false,
        ),
      );
    }
  }

  /// ♻️ Refresh analytical report cho tab hiện tại
  Future<void> refreshAnalyticalReport({
    required TabType tab,
    required TimePreset preset,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // ✅ Sử dụng thời gian từ state nếu không truyền vào
    final effectiveStartDate = startDate ?? state.startDate;
    final effectiveEndDate = endDate ?? state.endDate;

    emit(
      state.copyWith(
        isRefreshing: true,
        startDate: effectiveStartDate,
        endDate: effectiveEndDate,
      ),
    );

    try {
      final response = await _repository.getAnalyticalReport(
        tab: tab,
        preset: preset,
        startDate: effectiveStartDate,
        endDate: effectiveEndDate,
      );

      // Update state dựa trên tab
      switch (tab) {
        case TabType.overview:
          emit(
            state.copyWith(
              status: ReportStatus.loaded,
              overviewData: response.overview,
              cacheInfo: response.cacheInfo,
              isRefreshing: false,
            ),
          );
          break;
        case TabType.product:
          emit(
            state.copyWith(
              status: ReportStatus.loaded,
              productData: response.product,
              cacheInfo: response.cacheInfo,
              isRefreshing: false,
            ),
          );
          break;
        case TabType.customer:
          emit(
            state.copyWith(
              status: ReportStatus.loaded,
              customerData: response.customer,
              cacheInfo: response.cacheInfo,
              isRefreshing: false,
            ),
          );
          break;
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: ReportStatus.error,
          errorMessage: e.toString(),
          isRefreshing: false,
        ),
      );
    }
  }

  /// Helper: Kiểm tra có data cho tab không
  bool _hasDataForTab(TabType tab) {
    switch (tab) {
      case TabType.overview:
        return state.hasOverviewData;
      case TabType.product:
        return state.hasProductData;
      case TabType.customer:
        return state.hasCustomerData;
    }
  }
}
