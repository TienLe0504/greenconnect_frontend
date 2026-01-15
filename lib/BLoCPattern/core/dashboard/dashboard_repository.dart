// 📊 Dashboard Repository - Interface cho Dashboard API

import 'models/dashboard_models.dart';

/// Abstract Repository cho Dashboard
abstract class DashboardRepository {
  /// Lấy thống kê so sánh tuần này vs tuần trước
  Future<ComparisonStats> getComparisonStats();

  /// Lấy dữ liệu biểu đồ doanh thu
  /// [days] - Số ngày muốn lấy (mặc định 30)
  Future<RevenueChartData> getRevenueChart({int days = 30});

  /// Lấy top sản phẩm bán chạy
  /// [limit] - Số sản phẩm muốn lấy (mặc định 5)
  Future<TopProductsData> getTopProducts({int limit = 5});

  /// Lấy phân bố trạng thái đơn hàng
  Future<OrderStatusChartData> getOrderStatusChart();

  /// Lấy top danh mục bán chạy
  /// [limit] - Số danh mục muốn lấy (mặc định 5)
  Future<TopCategoriesData> getTopCategories({int limit = 5});

  /// Lấy top nhà cung cấp
  /// [limit] - Số nhà cung cấp muốn lấy (mặc định 5)
  Future<TopSuppliersData> getTopSuppliers({int limit = 5});

  /// Lấy tất cả dữ liệu dashboard (gọi song song)
  Future<DashboardData> getAllDashboardData({
    int revenueDays = 30,
    int topProductsLimit = 5,
    int topCategoriesLimit = 5,
    int topSuppliersLimit = 5,
  });

  /// Lấy dữ liệu từ cache
  Future<DashboardData?> getCachedData();

  /// Lưu dữ liệu vào cache
  Future<void> saveCacheData(DashboardData data);

  /// Xóa cache
  Future<void> clearCache();
}
