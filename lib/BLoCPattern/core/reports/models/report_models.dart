// 📊 Report Models - Các model cho Report API

import 'package:flutter/material.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/models/dashboard_models.dart';

// ==================== MONTHLY REVENUE COMPARISON ====================
class MonthlyRevenueComparisonResponse {
  final int year;
  final int compareYear;
  final List<MonthlyRevenueData> data;

  MonthlyRevenueComparisonResponse({
    required this.year,
    required this.compareYear,
    required this.data,
  });

  factory MonthlyRevenueComparisonResponse.fromJson(Map<String, dynamic> json) {
    return MonthlyRevenueComparisonResponse(
      year: json['year'] as int? ?? DateTime.now().year,
      compareYear: json['compareYear'] as int? ?? DateTime.now().year - 1,
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (e) => MonthlyRevenueData.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'year': year,
    'compareYear': compareYear,
    'data': data.map((e) => e.toJson()).toList(),
  };
}

class MonthlyRevenueData {
  final String month;
  final int monthNumber;
  final double thisYear;
  final double lastYear;
  final double growthRate;

  MonthlyRevenueData({
    required this.month,
    required this.monthNumber,
    required this.thisYear,
    required this.lastYear,
    required this.growthRate,
  });

  factory MonthlyRevenueData.fromJson(Map<String, dynamic> json) {
    return MonthlyRevenueData(
      month: json['month'] as String? ?? '',
      monthNumber: json['monthNumber'] as int? ?? 0,
      thisYear: (json['thisYear'] as num?)?.toDouble() ?? 0,
      lastYear: (json['lastYear'] as num?)?.toDouble() ?? 0,
      growthRate: (json['growthRate'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'monthNumber': monthNumber,
    'thisYear': thisYear,
    'lastYear': lastYear,
    'growthRate': growthRate,
  };
}

// ==================== CUSTOMERS BY REGION ====================
class CustomersByRegionResponse {
  final int totalCustomers;
  final List<CustomerRegionData> regions;

  CustomersByRegionResponse({
    required this.totalCustomers,
    required this.regions,
  });

  factory CustomersByRegionResponse.fromJson(Map<String, dynamic> json) {
    return CustomersByRegionResponse(
      totalCustomers: json['totalCustomers'] as int? ?? 0,
      regions:
          (json['regions'] as List<dynamic>?)
              ?.map(
                (e) => CustomerRegionData.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'totalCustomers': totalCustomers,
    'regions': regions.map((e) => e.toJson()).toList(),
  };
}

class CustomerRegionData {
  final String region;
  final int count;
  final double percentage;

  CustomerRegionData({
    required this.region,
    required this.count,
    required this.percentage,
  });

  factory CustomerRegionData.fromJson(Map<String, dynamic> json) {
    return CustomerRegionData(
      region: json['region'] as String? ?? 'Khác',
      count: json['count'] as int? ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'region': region,
    'count': count,
    'percentage': percentage,
  };
}

// ==================== CUSTOMER RETENTION ====================
class CustomerRetentionResponse {
  final double retentionRate;
  final double newCustomerRate;
  final int totalCustomers;
  final int returningCustomers;
  final int newCustomers;

  CustomerRetentionResponse({
    required this.retentionRate,
    required this.newCustomerRate,
    required this.totalCustomers,
    required this.returningCustomers,
    required this.newCustomers,
  });

  factory CustomerRetentionResponse.fromJson(Map<String, dynamic> json) {
    return CustomerRetentionResponse(
      retentionRate: (json['retentionRate'] as num?)?.toDouble() ?? 0,
      newCustomerRate: (json['newCustomerRate'] as num?)?.toDouble() ?? 0,
      totalCustomers: json['totalCustomers'] as int? ?? 0,
      returningCustomers: json['returningCustomers'] as int? ?? 0,
      newCustomers: json['newCustomers'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'retentionRate': retentionRate,
    'newCustomerRate': newCustomerRate,
    'totalCustomers': totalCustomers,
    'returningCustomers': returningCustomers,
    'newCustomers': newCustomers,
  };
}

// ==================== BUSINESS TARGETS ====================
class BusinessTargetsResponse {
  final String period;
  final List<BusinessTargetData> targets;

  BusinessTargetsResponse({required this.period, required this.targets});

  factory BusinessTargetsResponse.fromJson(Map<String, dynamic> json) {
    return BusinessTargetsResponse(
      period: json['period'] as String? ?? '',
      targets:
          (json['targets'] as List<dynamic>?)
              ?.map(
                (e) => BusinessTargetData.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'period': period,
    'targets': targets.map((e) => e.toJson()).toList(),
  };
}

class BusinessTargetData {
  final String id;
  final String name;
  final double current;
  final double target;
  final String unit;
  final double percentage;
  final String color;

  BusinessTargetData({
    required this.id,
    required this.name,
    required this.current,
    required this.target,
    required this.unit,
    required this.percentage,
    required this.color,
  });

  factory BusinessTargetData.fromJson(Map<String, dynamic> json) {
    return BusinessTargetData(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      current: (json['current'] as num?)?.toDouble() ?? 0,
      target: (json['target'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? '',
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
      color: json['color'] as String? ?? '#4CAF50',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'current': current,
    'target': target,
    'unit': unit,
    'percentage': percentage,
    'color': color,
  };

  Color get colorValue {
    try {
      final hex = color.replaceFirst('#', '');
      return Color(int.parse(hex, radix: 16) + 0xFF000000);
    } catch (_) {
      return const Color(0xFF4CAF50);
    }
  }
}

// ==================== ORDERS HEATMAP ====================
class OrdersHeatmapResponse {
  final List<String> days;
  final List<int> hours;
  final int maxOrders;
  final List<HeatmapDayData> heatmapData;

  OrdersHeatmapResponse({
    required this.days,
    required this.hours,
    required this.maxOrders,
    required this.heatmapData,
  });

  factory OrdersHeatmapResponse.fromJson(Map<String, dynamic> json) {
    return OrdersHeatmapResponse(
      days:
          (json['days'] as List<dynamic>?)?.cast<String>() ??
          ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'],
      hours:
          (json['hours'] as List<dynamic>?)?.cast<int>() ??
          List.generate(24, (i) => i),
      maxOrders: json['maxOrders'] as int? ?? 0,
      heatmapData:
          (json['heatmapData'] as List<dynamic>?)
              ?.map((e) => HeatmapDayData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'days': days,
    'hours': hours,
    'maxOrders': maxOrders,
    'heatmapData': heatmapData.map((e) => e.toJson()).toList(),
  };

  /// Helper: Lấy dữ liệu dạng List<List<int>> cho chart
  List<List<int>> get dataMatrix =>
      heatmapData.map((d) => d.hourlyData).toList();
}

class HeatmapDayData {
  final int dayIndex;
  final String dayName;
  final List<int> hourlyData;

  HeatmapDayData({
    required this.dayIndex,
    required this.dayName,
    required this.hourlyData,
  });

  factory HeatmapDayData.fromJson(Map<String, dynamic> json) {
    return HeatmapDayData(
      dayIndex: json['dayIndex'] as int? ?? 0,
      dayName: json['dayName'] as String? ?? '',
      hourlyData:
          (json['hourlyData'] as List<dynamic>?)?.cast<int>() ??
          List.filled(24, 0),
    );
  }

  Map<String, dynamic> toJson() => {
    'dayIndex': dayIndex,
    'dayName': dayName,
    'hourlyData': hourlyData,
  };
}

// ==================== VIP CUSTOMERS ====================
class VipCustomersResponse {
  final int totalVipCustomers;
  final List<VipCustomerData> customers;

  VipCustomersResponse({
    required this.totalVipCustomers,
    required this.customers,
  });

  factory VipCustomersResponse.fromJson(Map<String, dynamic> json) {
    return VipCustomersResponse(
      totalVipCustomers: json['totalVipCustomers'] as int? ?? 0,
      customers:
          (json['customers'] as List<dynamic>?)
              ?.map((e) => VipCustomerData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'totalVipCustomers': totalVipCustomers,
    'customers': customers.map((e) => e.toJson()).toList(),
  };
}

class VipCustomerData {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final double totalSpent;
  final int orderCount;
  final double averageRating;
  final DateTime? lastOrderDate;
  final DateTime? memberSince;

  VipCustomerData({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    required this.totalSpent,
    required this.orderCount,
    required this.averageRating,
    this.lastOrderDate,
    this.memberSince,
  });

  factory VipCustomerData.fromJson(Map<String, dynamic> json) {
    return VipCustomerData(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
      totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0,
      orderCount: json['orderCount'] as int? ?? 0,
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0,
      lastOrderDate: json['lastOrderDate'] != null
          ? DateTime.tryParse(json['lastOrderDate'] as String)
          : null,
      memberSince: json['memberSince'] != null
          ? DateTime.tryParse(json['memberSince'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'avatar': avatar,
    'totalSpent': totalSpent,
    'orderCount': orderCount,
    'averageRating': averageRating,
    'lastOrderDate': lastOrderDate?.toIso8601String(),
    'memberSince': memberSince?.toIso8601String(),
  };

  double get averageOrderValue => orderCount > 0 ? totalSpent / orderCount : 0;
}

// ==================== WEEKLY TRENDS ====================
class WeeklyTrendsResponse {
  final String period;
  final List<double> orderTrend;
  final List<double> revenueTrend;
  final List<double> newCustomerTrend;
  final List<double> ratingTrend;
  final List<String> labels;

  WeeklyTrendsResponse({
    required this.period,
    required this.orderTrend,
    required this.revenueTrend,
    required this.newCustomerTrend,
    required this.ratingTrend,
    required this.labels,
  });

  factory WeeklyTrendsResponse.fromJson(Map<String, dynamic> json) {
    return WeeklyTrendsResponse(
      period: json['period'] as String? ?? '',
      orderTrend:
          (json['orderTrend'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
      revenueTrend:
          (json['revenueTrend'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
      newCustomerTrend:
          (json['newCustomerTrend'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
      ratingTrend:
          (json['ratingTrend'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
      labels: (json['labels'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
    'period': period,
    'orderTrend': orderTrend,
    'revenueTrend': revenueTrend,
    'newCustomerTrend': newCustomerTrend,
    'ratingTrend': ratingTrend,
    'labels': labels,
  };
}

// ==================== COMBINED REPORT DATA ====================
class ReportData {
  final MonthlyRevenueComparisonResponse? monthlyRevenue;
  final CustomersByRegionResponse? customersByRegion;
  final CustomerRetentionResponse? customerRetention;
  final BusinessTargetsResponse? businessTargets;
  final OrdersHeatmapResponse? ordersHeatmap;
  final VipCustomersResponse? vipCustomers;
  final WeeklyTrendsResponse? weeklyTrends;
  final TopProductsData? topProducts; // ✅ Sản phẩm bán chạy theo doanh thu
  final TopSuppliersData? topSuppliers; // ✅ Nhà cung cấp có doanh thu cao
  final TopCategoriesData?
  topCategories; // ✅ Danh mục có doanh thu/lợi nhuận cao
  final DateTime? lastUpdated;

  ReportData({
    this.monthlyRevenue,
    this.customersByRegion,
    this.customerRetention,
    this.businessTargets,
    this.ordersHeatmap,
    this.vipCustomers,
    this.weeklyTrends,
    this.topProducts,
    this.topSuppliers,
    this.topCategories,
    this.lastUpdated,
  });

  factory ReportData.fromJson(Map<String, dynamic> json) {
    return ReportData(
      monthlyRevenue: json['monthlyRevenue'] != null
          ? MonthlyRevenueComparisonResponse.fromJson(
              json['monthlyRevenue'] as Map<String, dynamic>,
            )
          : null,
      customersByRegion: json['customersByRegion'] != null
          ? CustomersByRegionResponse.fromJson(
              json['customersByRegion'] as Map<String, dynamic>,
            )
          : null,
      customerRetention: json['customerRetention'] != null
          ? CustomerRetentionResponse.fromJson(
              json['customerRetention'] as Map<String, dynamic>,
            )
          : null,
      businessTargets: json['businessTargets'] != null
          ? BusinessTargetsResponse.fromJson(
              json['businessTargets'] as Map<String, dynamic>,
            )
          : null,
      ordersHeatmap: json['ordersHeatmap'] != null
          ? OrdersHeatmapResponse.fromJson(
              json['ordersHeatmap'] as Map<String, dynamic>,
            )
          : null,
      vipCustomers: json['vipCustomers'] != null
          ? VipCustomersResponse.fromJson(
              json['vipCustomers'] as Map<String, dynamic>,
            )
          : null,
      weeklyTrends: json['weeklyTrends'] != null
          ? WeeklyTrendsResponse.fromJson(
              json['weeklyTrends'] as Map<String, dynamic>,
            )
          : null,
      topProducts: json['topProducts'] != null
          ? TopProductsData.fromJson(
              json['topProducts'] as Map<String, dynamic>,
            )
          : null,
      topSuppliers: json['topSuppliers'] != null
          ? TopSuppliersData.fromJson(
              json['topSuppliers'] as Map<String, dynamic>,
            )
          : null,
      topCategories: json['topCategories'] != null
          ? TopCategoriesData.fromJson(
              json['topCategories'] as Map<String, dynamic>,
            )
          : null,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.tryParse(json['lastUpdated'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'monthlyRevenue': monthlyRevenue?.toJson(),
    'customersByRegion': customersByRegion?.toJson(),
    'customerRetention': customerRetention?.toJson(),
    'businessTargets': businessTargets?.toJson(),
    'ordersHeatmap': ordersHeatmap?.toJson(),
    'vipCustomers': vipCustomers?.toJson(),
    'weeklyTrends': weeklyTrends?.toJson(),
    'topProducts': topProducts?.toJson(),
    'topSuppliers': topSuppliers?.toJson(),
    'topCategories': topCategories?.toJson(),
    'lastUpdated': lastUpdated?.toIso8601String(),
  };

  ReportData copyWith({
    MonthlyRevenueComparisonResponse? monthlyRevenue,
    CustomersByRegionResponse? customersByRegion,
    CustomerRetentionResponse? customerRetention,
    BusinessTargetsResponse? businessTargets,
    OrdersHeatmapResponse? ordersHeatmap,
    VipCustomersResponse? vipCustomers,
    WeeklyTrendsResponse? weeklyTrends,
    TopProductsData? topProducts,
    TopSuppliersData? topSuppliers,
    TopCategoriesData? topCategories,
    DateTime? lastUpdated,
  }) {
    return ReportData(
      monthlyRevenue: monthlyRevenue ?? this.monthlyRevenue,
      customersByRegion: customersByRegion ?? this.customersByRegion,
      customerRetention: customerRetention ?? this.customerRetention,
      businessTargets: businessTargets ?? this.businessTargets,
      ordersHeatmap: ordersHeatmap ?? this.ordersHeatmap,
      vipCustomers: vipCustomers ?? this.vipCustomers,
      weeklyTrends: weeklyTrends ?? this.weeklyTrends,
      topProducts: topProducts ?? this.topProducts,
      topSuppliers: topSuppliers ?? this.topSuppliers,
      topCategories: topCategories ?? this.topCategories,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
