// 📊 Report Repository - Gọi các API báo cáo nâng cao

import 'models/report_models.dart';
import 'models/analytical_report_models.dart';

abstract class ReportRepository {
  /// So sánh doanh thu theo tháng (năm nay vs năm trước)
  Future<MonthlyRevenueComparisonResponse> getMonthlyRevenueComparison({
    int? year,
    int? compareYear,
  });

  /// Phân bổ khách hàng theo khu vực
  Future<CustomersByRegionResponse> getCustomersByRegion({
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Tỷ lệ khách hàng quay lại
  Future<CustomerRetentionResponse> getCustomerRetention({
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Mục tiêu kinh doanh tháng
  Future<BusinessTargetsResponse> getBusinessTargets({int? month, int? year});

  /// Heatmap đơn hàng theo giờ/ngày
  Future<OrdersHeatmapResponse> getOrdersHeatmap({
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Top khách hàng VIP
  Future<VipCustomersResponse> getVipCustomers({
    int limit = 10,
    DateTime? startDate,
    DateTime? endDate,
    String sortBy = 'totalSpent',
  });

  /// Xu hướng 7 ngày (sparkline)
  Future<WeeklyTrendsResponse> getWeeklyTrends({DateTime? endDate});

  /// Lấy tất cả dữ liệu báo cáo
  Future<ReportData> getAllReportData({DateTime? startDate, DateTime? endDate});

  // ==================== ANALYTICAL REPORT API (MỚI) ====================

  /// Lấy báo cáo phân tích theo tab với SWR pattern
  /// SWR: Stale-While-Revalidate
  /// - Trả về data cached ngay lập tức (stale)
  /// - Đồng thời gọi API server để revalidate
  /// - Nếu có thay đổi, emit state mới
  Future<AnalyticalReportResponse> getAnalyticalReport({
    required TabType tab,
    required TimePreset preset,
    DateTime? startDate,
    DateTime? endDate,
  });
}
