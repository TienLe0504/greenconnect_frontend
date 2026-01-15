// 📊 Dashboard Repository Implementation

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'dashboard_repository.dart';
import 'models/dashboard_models.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final ApiClient _apiClient;
  static const String _cacheKey = 'dashboard_cache';
  static const Duration _cacheExpiry = Duration(minutes: 30);

  DashboardRepositoryImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  @override
  Future<ComparisonStats> getComparisonStats() async {
    final response = await _apiClient.get<ComparisonStats>(
      DashboardApi.comparisonStats,
      fromJson: (data) =>
          ComparisonStats.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(response.message ?? 'Không thể tải thống kê so sánh');
  }

  @override
  Future<RevenueChartData> getRevenueChart({int days = 30}) async {
    final response = await _apiClient.get<RevenueChartData>(
      DashboardApi.revenueChart,
      queryParameters: {'days': days},
      fromJson: (data) =>
          RevenueChartData.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(response.message ?? 'Không thể tải biểu đồ doanh thu');
  }

  @override
  Future<TopProductsData> getTopProducts({int limit = 5}) async {
    final response = await _apiClient.get<TopProductsData>(
      DashboardApi.topProducts,
      queryParameters: {'limit': limit},
      fromJson: (data) =>
          TopProductsData.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(response.message ?? 'Không thể tải top sản phẩm');
  }

  @override
  Future<OrderStatusChartData> getOrderStatusChart() async {
    final response = await _apiClient.get<OrderStatusChartData>(
      DashboardApi.orderStatusChart,
      fromJson: (data) =>
          OrderStatusChartData.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(response.message ?? 'Không thể tải trạng thái đơn hàng');
  }

  @override
  Future<TopCategoriesData> getTopCategories({int limit = 5}) async {
    final response = await _apiClient.get<TopCategoriesData>(
      DashboardApi.topCategories,
      queryParameters: {'limit': limit},
      fromJson: (data) =>
          TopCategoriesData.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(response.message ?? 'Không thể tải top danh mục');
  }

  @override
  Future<TopSuppliersData> getTopSuppliers({int limit = 5}) async {
    final response = await _apiClient.get<TopSuppliersData>(
      DashboardApi.topSuppliers,
      queryParameters: {'limit': limit},
      fromJson: (data) =>
          TopSuppliersData.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(response.message ?? 'Không thể tải top nhà cung cấp');
  }

  @override
  Future<DashboardData> getAllDashboardData({
    int revenueDays = 30,
    int topProductsLimit = 5,
    int topCategoriesLimit = 5,
    int topSuppliersLimit = 5,
  }) async {
    // Gọi song song tất cả các API
    final results = await Future.wait([
      getComparisonStats(),
      getRevenueChart(days: revenueDays),
      getTopProducts(limit: topProductsLimit),
      getOrderStatusChart(),
      getTopCategories(limit: topCategoriesLimit),
      getTopSuppliers(limit: topSuppliersLimit),
    ]);

    final dashboardData = DashboardData(
      comparisonStats: results[0] as ComparisonStats,
      revenueChart: results[1] as RevenueChartData,
      topProducts: results[2] as TopProductsData,
      orderStatusChart: results[3] as OrderStatusChartData,
      topCategories: results[4] as TopCategoriesData,
      topSuppliers: results[5] as TopSuppliersData,
      lastUpdated: DateTime.now(),
    );

    // Lưu vào cache
    await saveCacheData(dashboardData);

    return dashboardData;
  }

  @override
  Future<DashboardData?> getCachedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_cacheKey);

      if (cachedJson == null) return null;

      final cacheData = jsonDecode(cachedJson) as Map<String, dynamic>;
      final lastUpdated = cacheData['lastUpdated'] != null
          ? DateTime.parse(cacheData['lastUpdated'])
          : null;

      // Kiểm tra cache có hết hạn chưa
      if (lastUpdated != null &&
          DateTime.now().difference(lastUpdated) > _cacheExpiry) {
        // Cache đã hết hạn, vẫn trả về để hiển thị nhưng sẽ cần refresh
        return DashboardData.fromJson(cacheData);
      }

      return DashboardData.fromJson(cacheData);
    } catch (e) {
      // Nếu có lỗi khi đọc cache, trả về null
      return null;
    }
  }

  @override
  Future<void> saveCacheData(DashboardData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(data.toJson());
      await prefs.setString(_cacheKey, jsonStr);
    } catch (e) {
      // Bỏ qua lỗi khi lưu cache
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
    } catch (e) {
      // Bỏ qua lỗi khi xóa cache
    }
  }
}
