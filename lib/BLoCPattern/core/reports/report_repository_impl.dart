// 📊 Report Repository Implementation

import 'dart:convert';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/models/dashboard_models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'report_repository.dart';
import 'models/report_models.dart';
import 'models/analytical_report_models.dart';

/// API Endpoints cho Reports
class ReportApi {
  static const String _base = '/api/reports';

  static const String monthlyRevenueComparison =
      '$_base/monthly-revenue-comparison';
  static const String customersByRegion = '$_base/customers-by-region';
  static const String customerRetention = '$_base/customer-retention';
  static const String businessTargets = '$_base/business-targets';
  static const String ordersHeatmap = '$_base/orders-heatmap';
  static const String vipCustomers = '$_base/vip-customers';
  static const String weeklyTrends = '$_base/weekly-trends';

  // ✅ Analytical Report API (MỚI)
  static const String analytical = '$_base/analytical';
}

class ReportRepositoryImpl implements ReportRepository {
  final ApiClient _apiClient;

  ReportRepositoryImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<MonthlyRevenueComparisonResponse> getMonthlyRevenueComparison({
    int? year,
    int? compareYear,
  }) async {
    final queryParams = <String, dynamic>{};
    if (year != null) queryParams['year'] = year;
    if (compareYear != null) queryParams['compareYear'] = compareYear;

    final response = await _apiClient.get<MonthlyRevenueComparisonResponse>(
      ReportApi.monthlyRevenueComparison,
      queryParameters: queryParams,
      fromJson: (data) => MonthlyRevenueComparisonResponse.fromJson(
        data as Map<String, dynamic>,
      ),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(
      response.message ?? 'Không thể tải dữ liệu so sánh doanh thu',
    );
  }

  @override
  Future<CustomersByRegionResponse> getCustomersByRegion({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final queryParams = <String, dynamic>{};
    if (startDate != null) queryParams['startDate'] = _formatDate(startDate);
    if (endDate != null) queryParams['endDate'] = _formatDate(endDate);

    final response = await _apiClient.get<CustomersByRegionResponse>(
      ReportApi.customersByRegion,
      queryParameters: queryParams,
      fromJson: (data) =>
          CustomersByRegionResponse.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(
      response.message ?? 'Không thể tải dữ liệu khách hàng theo khu vực',
    );
  }

  @override
  Future<CustomerRetentionResponse> getCustomerRetention({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final queryParams = <String, dynamic>{};
    if (startDate != null) queryParams['startDate'] = _formatDate(startDate);
    if (endDate != null) queryParams['endDate'] = _formatDate(endDate);

    final response = await _apiClient.get<CustomerRetentionResponse>(
      ReportApi.customerRetention,
      queryParameters: queryParams,
      fromJson: (data) =>
          CustomerRetentionResponse.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(
      response.message ?? 'Không thể tải dữ liệu tỷ lệ khách quay lại',
    );
  }

  @override
  Future<BusinessTargetsResponse> getBusinessTargets({
    int? month,
    int? year,
  }) async {
    final queryParams = <String, dynamic>{};
    if (month != null) queryParams['month'] = month;
    if (year != null) queryParams['year'] = year;

    final response = await _apiClient.get<BusinessTargetsResponse>(
      ReportApi.businessTargets,
      queryParameters: queryParams,
      fromJson: (data) =>
          BusinessTargetsResponse.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(
      response.message ?? 'Không thể tải dữ liệu mục tiêu kinh doanh',
    );
  }

  @override
  Future<OrdersHeatmapResponse> getOrdersHeatmap({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final queryParams = <String, dynamic>{};
    if (startDate != null) queryParams['startDate'] = _formatDate(startDate);
    if (endDate != null) queryParams['endDate'] = _formatDate(endDate);

    final response = await _apiClient.get<OrdersHeatmapResponse>(
      ReportApi.ordersHeatmap,
      queryParameters: queryParams,
      fromJson: (data) =>
          OrdersHeatmapResponse.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(
      response.message ?? 'Không thể tải dữ liệu heatmap đơn hàng',
    );
  }

  @override
  Future<VipCustomersResponse> getVipCustomers({
    int limit = 10,
    DateTime? startDate,
    DateTime? endDate,
    String sortBy = 'totalSpent',
  }) async {
    final queryParams = <String, dynamic>{'limit': limit, 'sortBy': sortBy};
    if (startDate != null) queryParams['startDate'] = _formatDate(startDate);
    if (endDate != null) queryParams['endDate'] = _formatDate(endDate);

    final response = await _apiClient.get<VipCustomersResponse>(
      ReportApi.vipCustomers,
      queryParameters: queryParams,
      fromJson: (data) =>
          VipCustomersResponse.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(response.message ?? 'Không thể tải dữ liệu khách hàng VIP');
  }

  @override
  Future<WeeklyTrendsResponse> getWeeklyTrends({DateTime? endDate}) async {
    final queryParams = <String, dynamic>{};
    if (endDate != null) queryParams['endDate'] = _formatDate(endDate);

    final response = await _apiClient.get<WeeklyTrendsResponse>(
      ReportApi.weeklyTrends,
      queryParameters: queryParams,
      fromJson: (data) =>
          WeeklyTrendsResponse.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(
      response.message ?? 'Không thể tải dữ liệu xu hướng 7 ngày',
    );
  }

  /// ✅ Top Sản phẩm bán chạy theo doanh thu (từ Dashboard API)
  Future<TopProductsData> getTopProducts({int limit = 10}) async {
    final response = await _apiClient.get<TopProductsData>(
      '/api/dashboard/top-products',
      queryParameters: {'limit': limit},
      fromJson: (data) =>
          TopProductsData.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(response.message ?? 'Không thể tải top sản phẩm');
  }

  /// ✅ Top Nhà cung cấp theo doanh thu (từ Dashboard API)
  Future<TopSuppliersData> getTopSuppliers({int limit = 10}) async {
    final response = await _apiClient.get<TopSuppliersData>(
      '/api/dashboard/top-suppliers',
      queryParameters: {'limit': limit},
      fromJson: (data) =>
          TopSuppliersData.fromJson(data as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      return response.data!;
    }

    throw Exception(response.message ?? 'Không thể tải top nhà cung cấp');
  }

  /// ✅ Top Danh mục theo doanh thu (từ Dashboard API)
  Future<TopCategoriesData> getTopCategories({int limit = 10}) async {
    final response = await _apiClient.get<TopCategoriesData>(
      '/api/dashboard/top-categories',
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
  Future<ReportData> getAllReportData({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // Gọi song song tất cả các API (10 endpoints)
    final results = await Future.wait([
      getMonthlyRevenueComparison().catchError(
        (_) => MonthlyRevenueComparisonResponse(
          year: DateTime.now().year,
          compareYear: DateTime.now().year - 1,
          data: [],
        ),
      ),
      getCustomersByRegion(startDate: startDate, endDate: endDate).catchError(
        (_) => CustomersByRegionResponse(totalCustomers: 0, regions: []),
      ),
      getCustomerRetention(startDate: startDate, endDate: endDate).catchError(
        (_) => CustomerRetentionResponse(
          retentionRate: 0,
          newCustomerRate: 0,
          totalCustomers: 0,
          returningCustomers: 0,
          newCustomers: 0,
        ),
      ),
      getBusinessTargets().catchError(
        (_) => BusinessTargetsResponse(period: '', targets: []),
      ),
      getOrdersHeatmap(startDate: startDate, endDate: endDate).catchError(
        (_) => OrdersHeatmapResponse(
          days: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'],
          hours: List.generate(24, (i) => i),
          maxOrders: 0,
          heatmapData: [],
        ),
      ),
      getVipCustomers(startDate: startDate, endDate: endDate).catchError(
        (_) => VipCustomersResponse(totalVipCustomers: 0, customers: []),
      ),
      getWeeklyTrends().catchError(
        (_) => WeeklyTrendsResponse(
          period: '',
          orderTrend: [],
          revenueTrend: [],
          newCustomerTrend: [],
          ratingTrend: [],
          labels: [],
        ),
      ),
      // ✅ Thêm 3 API mới cho Tab Sản phẩm
      getTopProducts(
        limit: 10,
      ).catchError((_) => const TopProductsData(products: [])),
      getTopSuppliers(
        limit: 10,
      ).catchError((_) => const TopSuppliersData(suppliers: [])),
      getTopCategories(
        limit: 10,
      ).catchError((_) => const TopCategoriesData(categories: [])),
    ]);

    return ReportData(
      monthlyRevenue: results[0] as MonthlyRevenueComparisonResponse,
      customersByRegion: results[1] as CustomersByRegionResponse,
      customerRetention: results[2] as CustomerRetentionResponse,
      businessTargets: results[3] as BusinessTargetsResponse,
      ordersHeatmap: results[4] as OrdersHeatmapResponse,
      vipCustomers: results[5] as VipCustomersResponse,
      weeklyTrends: results[6] as WeeklyTrendsResponse,
      topProducts: results[7] as TopProductsData, // ✅
      topSuppliers: results[8] as TopSuppliersData, // ✅
      topCategories: results[9] as TopCategoriesData, // ✅
      lastUpdated: DateTime.now(),
    );
  }

  // ==================== ANALYTICAL REPORT WITH SWR ====================

  /// 🔄 SWR Cache Keys - Cache riêng cho từng tab
  String _getCacheKey(
    TabType tab,
    TimePreset preset,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    final tabName = tab.name.toUpperCase();
    final presetName = preset.value;
    final dateRange = startDate != null && endDate != null
        ? '${_formatDate(startDate)}_${_formatDate(endDate)}'
        : '';
    return 'analytical_report_${tabName}_${presetName}_$dateRange';
  }

  /// 📥 Lấy data từ cache
  Future<AnalyticalReportResponse?> _getCachedAnalyticalReport(
    String cacheKey,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(cacheKey);

      if (cachedJson != null) {
        final data = jsonDecode(cachedJson);
        return AnalyticalReportResponse.fromJson(data as Map<String, dynamic>);
      }
    } catch (e) {
      print('⚠️ [SWR] Error reading cache for $cacheKey: $e');
    }
    return null;
  }

  /// 💾 Lưu data vào cache
  Future<void> _saveAnalyticalReportToCache(
    String cacheKey,
    AnalyticalReportResponse response,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(response.toJson());
      await prefs.setString(cacheKey, jsonStr);
      print('✅ [SWR] Cached $cacheKey');
    } catch (e) {
      print('⚠️ [SWR] Error saving cache for $cacheKey: $e');
    }
  }

  @override
  Future<AnalyticalReportResponse> getAnalyticalReport({
    required TabType tab,
    required TimePreset preset,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // 1️⃣ Tạo cache key riêng cho tab này
    final cacheKey = _getCacheKey(tab, preset, startDate, endDate);

    // 2️⃣ Thử lấy từ cache trước (Stale)
    final cachedData = await _getCachedAnalyticalReport(cacheKey);

    // 3️⃣ Build query parameters
    final queryParams = <String, dynamic>{
      'tab': tab.name.toUpperCase(),
      'preset': preset.value,
    };

    if (preset == TimePreset.custom && startDate != null && endDate != null) {
      queryParams['startDate'] = _formatDate(startDate);
      queryParams['endDate'] = _formatDate(endDate);
    }

    // 4️⃣ Gọi API server (Revalidate)
    try {
      final response = await _apiClient.get<AnalyticalReportResponse>(
        ReportApi.analytical,
        queryParameters: queryParams,
        fromJson: (data) =>
            AnalyticalReportResponse.fromJson(data as Map<String, dynamic>),
      );

      if (response.success && response.data != null) {
        final freshData = response.data!;

        // 5️⃣ Lưu vào cache
        await _saveAnalyticalReportToCache(cacheKey, freshData);

        print('✅ [SWR] Fresh data from server for tab: ${tab.name}');
        return freshData;
      } else {
        throw Exception(response.message ?? 'Không thể tải báo cáo');
      }
    } catch (e) {
      print('❌ [SWR] API error for ${tab.name}: $e');

      // 6️⃣ Nếu API lỗi và có cache, trả về cache
      if (cachedData != null) {
        print('⚠️ [SWR] Returning cached data for ${tab.name}');
        return cachedData;
      }

      // 7️⃣ Nếu không có cache, throw error
      throw Exception('Không thể tải báo cáo: $e');
    }
  }
}
