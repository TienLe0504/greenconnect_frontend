// 📊 Analytical Report Models - Đồng bộ với Backend API
// Endpoint: GET /api/reports/analytical
//
// ✅ Backend Data Types (Java Spring Boot):
// - Tài chính (revenue, aov, totalSpent, etc.): Double ✅
// - Số đếm (orderCount, totalOrders, etc.): Integer → int
// - ID (UUID): String
// - Ngày tháng (LocalDate): DateTime
// - Phần trăm (percentage, returnRate, etc.): Double
//
// ✅ Type Conversion Strategy:
// - Sử dụng helper functions _toDouble() và _toInt() để xử lý an toàn
// - Custom fromJson() cho tất cả models thay vì dùng generated code
// - Null-safe với default values (0.0, 0, '')
//
// 📅 Caching: 30 phút per tab với SWR pattern
// 🔄 Tabs: OVERVIEW (KPI + Charts), PRODUCT (Top Products), CUSTOMER (Regions + VIP)

// ignore_for_file: invalid_annotation_target

import 'package:json_annotation/json_annotation.dart';

part 'analytical_report_models.g.dart';

// ==================== HELPER FUNCTIONS ====================

/// Helper: Safely convert num/int/double to double
/// ✅ Backend đã chuyển sang Double để tương thích tốt với Frontend Charts
/// Xử lý các trường hợp: null, int, double, num, String
double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

/// Helper: Safely convert to int
int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

// ==================== MAIN RESPONSE WRAPPER ====================

/// Response wrapper từ backend
@JsonSerializable()
class AnalyticalReportResponse {
  final bool success;
  final String? message;
  final TabType tab;
  final DateTime timestamp;

  // Data cho từng tab (chỉ 1 trong 3 sẽ có giá trị)
  final OverviewResponse? overview;
  final ProductResponse? product;
  final CustomerResponse? customer;

  // Cache & Rate Limiting Info
  final CacheInfo? cacheInfo;

  AnalyticalReportResponse({
    required this.success,
    this.message,
    required this.tab,
    required this.timestamp,
    this.overview,
    this.product,
    this.customer,
    this.cacheInfo,
  });

  factory AnalyticalReportResponse.fromJson(Map<String, dynamic> json) =>
      _$AnalyticalReportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticalReportResponseToJson(this);
}

/// Cache Info
@JsonSerializable()
class CacheInfo {
  final bool fromCache;
  final DateTime? cachedAt;
  final DateTime? expiresAt;
  final int? remainingSeconds;
  final String? rateLimitMessage;

  CacheInfo({
    required this.fromCache,
    this.cachedAt,
    this.expiresAt,
    this.remainingSeconds,
    this.rateLimitMessage,
  });

  factory CacheInfo.fromJson(Map<String, dynamic> json) =>
      _$CacheInfoFromJson(json);

  Map<String, dynamic> toJson() => _$CacheInfoToJson(this);
}

// ==================== TAB ENUM ====================

enum TabType {
  @JsonValue('OVERVIEW')
  overview,
  @JsonValue('PRODUCT')
  product,
  @JsonValue('CUSTOMER')
  customer,
}

// ==================== OVERVIEW TAB RESPONSE ====================

@JsonSerializable()
class OverviewResponse {
  // KPI Cards
  final double totalRevenue;
  final int totalOrders;
  final double aov;
  final double avgDailyRevenue;
  final int daysInRange;

  // Chart Data
  final List<MonthlyRevenueData> monthlyRevenueData;

  // Detailed Table
  final List<DailyOperationData> dailyOperationData;

  OverviewResponse({
    required this.totalRevenue,
    required this.totalOrders,
    required this.aov,
    required this.avgDailyRevenue,
    required this.daysInRange,
    required this.monthlyRevenueData,
    required this.dailyOperationData,
  });

  factory OverviewResponse.fromJson(Map<String, dynamic> json) {
    return OverviewResponse(
      totalRevenue: _toDouble(json['totalRevenue']),
      totalOrders: _toInt(json['totalOrders']),
      aov: _toDouble(json['aov']),
      avgDailyRevenue: _toDouble(json['avgDailyRevenue']),
      daysInRange: _toInt(json['daysInRange']),
      monthlyRevenueData:
          (json['monthlyRevenueData'] as List<dynamic>?)
              ?.map(
                (e) => MonthlyRevenueData.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      dailyOperationData:
          (json['dailyOperationData'] as List<dynamic>?)
              ?.map(
                (e) => DailyOperationData.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => _$OverviewResponseToJson(this);
}

/// Dữ liệu doanh thu theo tháng cho biểu đồ
@JsonSerializable()
class MonthlyRevenueData {
  final String month; // "T1", "T2", ... "T12"
  final double revenue;
  final int orderCount;
  final double aov;

  MonthlyRevenueData({
    required this.month,
    required this.revenue,
    required this.orderCount,
    required this.aov,
  });

  factory MonthlyRevenueData.fromJson(Map<String, dynamic> json) {
    return MonthlyRevenueData(
      month: json['month'] as String? ?? '',
      revenue: _toDouble(json['revenue']),
      orderCount: _toInt(json['orderCount']),
      aov: _toDouble(json['aov']),
    );
  }

  Map<String, dynamic> toJson() => _$MonthlyRevenueDataToJson(this);
}

/// Dữ liệu vận hành hằng ngày
@JsonSerializable()
class DailyOperationData {
  final DateTime date;
  final int orderCount;
  final double revenue;
  final double aov;
  final double contributionRate; // Tỷ trọng đóng góp (%)

  DailyOperationData({
    required this.date,
    required this.orderCount,
    required this.revenue,
    required this.aov,
    required this.contributionRate,
  });

  factory DailyOperationData.fromJson(Map<String, dynamic> json) {
    return DailyOperationData(
      date: DateTime.parse(json['date'] as String),
      orderCount: _toInt(json['orderCount']),
      revenue: _toDouble(json['revenue']),
      aov: _toDouble(json['aov']),
      contributionRate: _toDouble(json['contributionRate']),
    );
  }

  Map<String, dynamic> toJson() => _$DailyOperationDataToJson(this);
}

// ==================== PRODUCT TAB RESPONSE ====================

@JsonSerializable()
class ProductResponse {
  // Top sản phẩm bán chạy
  final List<TopProductData> topProducts;

  // Sản phẩm có tỷ lệ hoàn trả cao
  final List<ReturnedProductData> returnedProducts;

  ProductResponse({required this.topProducts, required this.returnedProducts});

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      topProducts:
          (json['topProducts'] as List<dynamic>?)
              ?.map((e) => TopProductData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      returnedProducts:
          (json['returnedProducts'] as List<dynamic>?)
              ?.map(
                (e) => ReturnedProductData.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => _$ProductResponseToJson(this);
}

/// Top sản phẩm bán chạy
@JsonSerializable()
class TopProductData {
  final String productId;
  final String productName;
  final String? productImage;
  final String categoryName;
  final double revenue;
  final int quantitySold;
  final double averageRating;

  TopProductData({
    required this.productId,
    required this.productName,
    this.productImage,
    required this.categoryName,
    required this.revenue,
    required this.quantitySold,
    required this.averageRating,
  });

  factory TopProductData.fromJson(Map<String, dynamic> json) {
    return TopProductData(
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      productImage: json['productImage'] as String?,
      categoryName: json['categoryName'] as String? ?? '',
      revenue: _toDouble(json['revenue']),
      quantitySold: _toInt(json['quantitySold']),
      averageRating: _toDouble(json['averageRating']),
    );
  }

  Map<String, dynamic> toJson() => _$TopProductDataToJson(this);
}

/// Sản phẩm có tỷ lệ hoàn trả cao
@JsonSerializable()
class ReturnedProductData {
  final String productId;
  final String productName;
  final String? productImage;
  final double returnRate;
  final int returnCount;
  final String? topReturnReason;
  final int totalOrders;

  ReturnedProductData({
    required this.productId,
    required this.productName,
    this.productImage,
    required this.returnRate,
    required this.returnCount,
    this.topReturnReason,
    required this.totalOrders,
  });

  factory ReturnedProductData.fromJson(Map<String, dynamic> json) {
    return ReturnedProductData(
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      productImage: json['productImage'] as String?,
      returnRate: _toDouble(json['returnRate']),
      returnCount: _toInt(json['returnCount']),
      topReturnReason: json['topReturnReason'] as String?,
      totalOrders: _toInt(json['totalOrders']),
    );
  }

  Map<String, dynamic> toJson() => _$ReturnedProductDataToJson(this);
}

// ==================== CUSTOMER TAB RESPONSE ====================

@JsonSerializable()
class CustomerResponse {
  // Phân bổ khách hàng theo khu vực
  final int totalCustomers;
  final List<CustomerByRegionData> customersByRegion;

  // Tỷ lệ khách hàng mới
  final int newCustomerCount;
  final double newCustomerRate;

  // Top khách hàng VIP
  final List<VipCustomerData> vipCustomers;

  CustomerResponse({
    required this.totalCustomers,
    required this.customersByRegion,
    required this.newCustomerCount,
    required this.newCustomerRate,
    required this.vipCustomers,
  });

  factory CustomerResponse.fromJson(Map<String, dynamic> json) {
    return CustomerResponse(
      totalCustomers: _toInt(json['totalCustomers']),
      newCustomerCount: _toInt(json['newCustomerCount']),
      newCustomerRate: _toDouble(json['newCustomerRate']),
      customersByRegion:
          (json['customersByRegion'] as List<dynamic>?)
              ?.map(
                (e) => CustomerByRegionData.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      vipCustomers:
          (json['vipCustomers'] as List<dynamic>?)
              ?.map((e) => VipCustomerData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => _$CustomerResponseToJson(this);
}

/// Khách hàng theo khu vực
@JsonSerializable()
class CustomerByRegionData {
  final String province;
  final int count;
  final double percentage;

  CustomerByRegionData({
    required this.province,
    required this.count,
    required this.percentage,
  });

  factory CustomerByRegionData.fromJson(Map<String, dynamic> json) {
    return CustomerByRegionData(
      province: json['province'] as String? ?? '',
      count: _toInt(json['count']),
      percentage: _toDouble(json['percentage']),
    );
  }

  Map<String, dynamic> toJson() => _$CustomerByRegionDataToJson(this);
}

/// Khách hàng VIP
@JsonSerializable()
class VipCustomerData {
  final String customerId;
  final String name;
  final String email;
  final double totalSpent;
  final int orderCount;
  final double averageRating;

  VipCustomerData({
    required this.customerId,
    required this.name,
    required this.email,
    required this.totalSpent,
    required this.orderCount,
    required this.averageRating,
  });

  factory VipCustomerData.fromJson(Map<String, dynamic> json) {
    return VipCustomerData(
      customerId: json['customerId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      totalSpent: _toDouble(json['totalSpent']),
      orderCount: _toInt(json['orderCount']),
      averageRating: _toDouble(json['averageRating']),
    );
  }

  Map<String, dynamic> toJson() => _$VipCustomerDataToJson(this);
}

// ==================== TIME PRESET ENUM ====================

enum TimePreset {
  @JsonValue('SEVEN_DAYS')
  sevenDays('SEVEN_DAYS'),
  @JsonValue('THIRTY_DAYS')
  thirtyDays('THIRTY_DAYS'),
  @JsonValue('NINETY_DAYS')
  ninetyDays('NINETY_DAYS'),
  @JsonValue('THIS_YEAR')
  thisYear('THIS_YEAR'),
  @JsonValue('CUSTOM')
  custom('CUSTOM');

  final String value;
  const TimePreset(this.value);
}
