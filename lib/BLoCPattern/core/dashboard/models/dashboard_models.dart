// 📊 Dashboard Models - Data models cho Dashboard API

import 'package:equatable/equatable.dart';

/// 1️⃣ Comparison Stats - So sánh tuần này vs tuần trước
class ComparisonStats extends Equatable {
  final double currentRevenue;
  final double previousRevenue;
  final double revenueTrend;
  final int currentOrders;
  final int previousOrders;
  final double ordersTrend;
  final int currentNewCustomers;
  final int previousNewCustomers;
  final double newCustomersTrend;
  final double currentAverageRating;
  final double previousAverageRating;
  final double ratingTrend;

  const ComparisonStats({
    required this.currentRevenue,
    required this.previousRevenue,
    required this.revenueTrend,
    required this.currentOrders,
    required this.previousOrders,
    required this.ordersTrend,
    required this.currentNewCustomers,
    required this.previousNewCustomers,
    required this.newCustomersTrend,
    required this.currentAverageRating,
    required this.previousAverageRating,
    required this.ratingTrend,
  });

  factory ComparisonStats.fromJson(Map<String, dynamic> json) {
    return ComparisonStats(
      currentRevenue: (json['currentRevenue'] ?? 0).toDouble(),
      previousRevenue: (json['previousRevenue'] ?? 0).toDouble(),
      revenueTrend: (json['revenueTrend'] ?? 0).toDouble(),
      currentOrders: (json['currentOrders'] ?? 0).toInt(),
      previousOrders: (json['previousOrders'] ?? 0).toInt(),
      ordersTrend: (json['ordersTrend'] ?? 0).toDouble(),
      currentNewCustomers: (json['currentNewCustomers'] ?? 0).toInt(),
      previousNewCustomers: (json['previousNewCustomers'] ?? 0).toInt(),
      newCustomersTrend: (json['newCustomersTrend'] ?? 0).toDouble(),
      currentAverageRating: (json['currentAverageRating'] ?? 0).toDouble(),
      previousAverageRating: (json['previousAverageRating'] ?? 0).toDouble(),
      ratingTrend: (json['ratingTrend'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'currentRevenue': currentRevenue,
    'previousRevenue': previousRevenue,
    'revenueTrend': revenueTrend,
    'currentOrders': currentOrders,
    'previousOrders': previousOrders,
    'ordersTrend': ordersTrend,
    'currentNewCustomers': currentNewCustomers,
    'previousNewCustomers': previousNewCustomers,
    'newCustomersTrend': newCustomersTrend,
    'currentAverageRating': currentAverageRating,
    'previousAverageRating': previousAverageRating,
    'ratingTrend': ratingTrend,
  };

  @override
  List<Object?> get props => [
    currentRevenue,
    previousRevenue,
    revenueTrend,
    currentOrders,
    previousOrders,
    ordersTrend,
    currentNewCustomers,
    previousNewCustomers,
    newCustomersTrend,
    currentAverageRating,
    previousAverageRating,
    ratingTrend,
  ];
}

/// 2️⃣ Daily Revenue - Doanh thu theo ngày
class DailyRevenue extends Equatable {
  final String date;
  final double revenue;
  final int orderCount;

  const DailyRevenue({
    required this.date,
    required this.revenue,
    required this.orderCount,
  });

  factory DailyRevenue.fromJson(Map<String, dynamic> json) {
    return DailyRevenue(
      date: json['date'] ?? '',
      revenue: (json['revenue'] ?? 0).toDouble(),
      orderCount: (json['orderCount'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'date': date,
    'revenue': revenue,
    'orderCount': orderCount,
  };

  @override
  List<Object?> get props => [date, revenue, orderCount];
}

/// Revenue Chart Response
class RevenueChartData extends Equatable {
  final List<DailyRevenue> dailyRevenues;
  final double totalRevenue;
  final double averageRevenue;
  final double maxRevenue;
  final String? maxRevenueDate;

  const RevenueChartData({
    required this.dailyRevenues,
    required this.totalRevenue,
    required this.averageRevenue,
    required this.maxRevenue,
    this.maxRevenueDate,
  });

  factory RevenueChartData.fromJson(Map<String, dynamic> json) {
    return RevenueChartData(
      dailyRevenues:
          (json['dailyRevenues'] as List<dynamic>?)
              ?.map((e) => DailyRevenue.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      averageRevenue: (json['averageRevenue'] ?? 0).toDouble(),
      maxRevenue: (json['maxRevenue'] ?? 0).toDouble(),
      maxRevenueDate: json['maxRevenueDate'],
    );
  }

  Map<String, dynamic> toJson() => {
    'dailyRevenues': dailyRevenues.map((e) => e.toJson()).toList(),
    'totalRevenue': totalRevenue,
    'averageRevenue': averageRevenue,
    'maxRevenue': maxRevenue,
    'maxRevenueDate': maxRevenueDate,
  };

  @override
  List<Object?> get props => [
    dailyRevenues,
    totalRevenue,
    averageRevenue,
    maxRevenue,
    maxRevenueDate,
  ];
}

/// 3️⃣ Top Product
class TopProduct extends Equatable {
  final String productId;
  final String productName;
  final String? productImage;
  final String categoryName;
  final int quantitySold;
  final double revenue;
  final double averageRating;

  const TopProduct({
    required this.productId,
    required this.productName,
    this.productImage,
    required this.categoryName,
    required this.quantitySold,
    required this.revenue,
    required this.averageRating,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
    return TopProduct(
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      productImage: json['productImage'],
      categoryName: json['categoryName'] ?? '',
      quantitySold: (json['quantitySold'] ?? 0).toInt(),
      revenue: (json['revenue'] ?? 0).toDouble(),
      averageRating: (json['averageRating'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'productImage': productImage,
    'categoryName': categoryName,
    'quantitySold': quantitySold,
    'revenue': revenue,
    'averageRating': averageRating,
  };

  @override
  List<Object?> get props => [
    productId,
    productName,
    productImage,
    categoryName,
    quantitySold,
    revenue,
    averageRating,
  ];
}

/// Top Products Response
class TopProductsData extends Equatable {
  final List<TopProduct> products;

  const TopProductsData({required this.products});

  factory TopProductsData.fromJson(Map<String, dynamic> json) {
    return TopProductsData(
      products:
          (json['products'] as List<dynamic>?)
              ?.map((e) => TopProduct.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'products': products.map((e) => e.toJson()).toList(),
  };

  @override
  List<Object?> get props => [products];
}

/// 4️⃣ Order Status Count
class OrderStatusCount extends Equatable {
  final String status;
  final String statusLabel;
  final int count;
  final double percentage;
  final String color;

  const OrderStatusCount({
    required this.status,
    required this.statusLabel,
    required this.count,
    required this.percentage,
    required this.color,
  });

  factory OrderStatusCount.fromJson(Map<String, dynamic> json) {
    return OrderStatusCount(
      status: json['status'] ?? '',
      statusLabel: json['statusLabel'] ?? '',
      count: (json['count'] ?? 0).toInt(),
      percentage: (json['percentage'] ?? 0).toDouble(),
      color: json['color'] ?? '#9E9E9E',
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'statusLabel': statusLabel,
    'count': count,
    'percentage': percentage,
    'color': color,
  };

  @override
  List<Object?> get props => [status, statusLabel, count, percentage, color];
}

/// Order Status Chart Response
class OrderStatusChartData extends Equatable {
  final List<OrderStatusCount> statusCounts;
  final int totalOrders;

  const OrderStatusChartData({
    required this.statusCounts,
    required this.totalOrders,
  });

  factory OrderStatusChartData.fromJson(Map<String, dynamic> json) {
    return OrderStatusChartData(
      statusCounts:
          (json['statusCounts'] as List<dynamic>?)
              ?.map((e) => OrderStatusCount.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalOrders: (json['totalOrders'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'statusCounts': statusCounts.map((e) => e.toJson()).toList(),
    'totalOrders': totalOrders,
  };

  @override
  List<Object?> get props => [statusCounts, totalOrders];
}

/// 5️⃣ Top Category
class TopCategory extends Equatable {
  final String categoryId;
  final String categoryName;
  final String? categoryImage;
  final int productCount;
  final int quantitySold;
  final double revenue;

  const TopCategory({
    required this.categoryId,
    required this.categoryName,
    this.categoryImage,
    required this.productCount,
    required this.quantitySold,
    required this.revenue,
  });

  factory TopCategory.fromJson(Map<String, dynamic> json) {
    return TopCategory(
      categoryId: json['categoryId'] ?? '',
      categoryName: json['categoryName'] ?? '',
      categoryImage: json['categoryImage'],
      productCount: (json['productCount'] ?? 0).toInt(),
      quantitySold: (json['quantitySold'] ?? 0).toInt(),
      revenue: (json['revenue'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'categoryId': categoryId,
    'categoryName': categoryName,
    'categoryImage': categoryImage,
    'productCount': productCount,
    'quantitySold': quantitySold,
    'revenue': revenue,
  };

  @override
  List<Object?> get props => [
    categoryId,
    categoryName,
    categoryImage,
    productCount,
    quantitySold,
    revenue,
  ];
}

/// Top Categories Response
class TopCategoriesData extends Equatable {
  final List<TopCategory> categories;

  const TopCategoriesData({required this.categories});

  factory TopCategoriesData.fromJson(Map<String, dynamic> json) {
    return TopCategoriesData(
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => TopCategory.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'categories': categories.map((e) => e.toJson()).toList(),
  };

  @override
  List<Object?> get props => [categories];
}

/// 6️⃣ Top Supplier
class TopSupplier extends Equatable {
  final String supplierId;
  final String supplierName;
  final String? supplierLogo;
  final int productCount;
  final int quantitySold;
  final double revenue;

  const TopSupplier({
    required this.supplierId,
    required this.supplierName,
    this.supplierLogo,
    required this.productCount,
    required this.quantitySold,
    required this.revenue,
  });

  factory TopSupplier.fromJson(Map<String, dynamic> json) {
    return TopSupplier(
      supplierId: json['supplierId'] ?? '',
      supplierName: json['supplierName'] ?? '',
      supplierLogo: json['supplierLogo'],
      productCount: (json['productCount'] ?? 0).toInt(),
      quantitySold: (json['quantitySold'] ?? 0).toInt(),
      revenue: (json['revenue'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'supplierId': supplierId,
    'supplierName': supplierName,
    'supplierLogo': supplierLogo,
    'productCount': productCount,
    'quantitySold': quantitySold,
    'revenue': revenue,
  };

  @override
  List<Object?> get props => [
    supplierId,
    supplierName,
    supplierLogo,
    productCount,
    quantitySold,
    revenue,
  ];
}

/// Top Suppliers Response
class TopSuppliersData extends Equatable {
  final List<TopSupplier> suppliers;

  const TopSuppliersData({required this.suppliers});

  factory TopSuppliersData.fromJson(Map<String, dynamic> json) {
    return TopSuppliersData(
      suppliers:
          (json['suppliers'] as List<dynamic>?)
              ?.map((e) => TopSupplier.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'suppliers': suppliers.map((e) => e.toJson()).toList(),
  };

  @override
  List<Object?> get props => [suppliers];
}

/// 📦 Dashboard Data - Tổng hợp tất cả dữ liệu dashboard
class DashboardData extends Equatable {
  final ComparisonStats? comparisonStats;
  final RevenueChartData? revenueChart;
  final TopProductsData? topProducts;
  final OrderStatusChartData? orderStatusChart;
  final TopCategoriesData? topCategories;
  final TopSuppliersData? topSuppliers;
  final DateTime? lastUpdated;

  const DashboardData({
    this.comparisonStats,
    this.revenueChart,
    this.topProducts,
    this.orderStatusChart,
    this.topCategories,
    this.topSuppliers,
    this.lastUpdated,
  });

  DashboardData copyWith({
    ComparisonStats? comparisonStats,
    RevenueChartData? revenueChart,
    TopProductsData? topProducts,
    OrderStatusChartData? orderStatusChart,
    TopCategoriesData? topCategories,
    TopSuppliersData? topSuppliers,
    DateTime? lastUpdated,
  }) {
    return DashboardData(
      comparisonStats: comparisonStats ?? this.comparisonStats,
      revenueChart: revenueChart ?? this.revenueChart,
      topProducts: topProducts ?? this.topProducts,
      orderStatusChart: orderStatusChart ?? this.orderStatusChart,
      topCategories: topCategories ?? this.topCategories,
      topSuppliers: topSuppliers ?? this.topSuppliers,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() => {
    'comparisonStats': comparisonStats?.toJson(),
    'revenueChart': revenueChart?.toJson(),
    'topProducts': topProducts?.toJson(),
    'orderStatusChart': orderStatusChart?.toJson(),
    'topCategories': topCategories?.toJson(),
    'topSuppliers': topSuppliers?.toJson(),
    'lastUpdated': lastUpdated?.toIso8601String(),
  };

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      comparisonStats: json['comparisonStats'] != null
          ? ComparisonStats.fromJson(json['comparisonStats'])
          : null,
      revenueChart: json['revenueChart'] != null
          ? RevenueChartData.fromJson(json['revenueChart'])
          : null,
      topProducts: json['topProducts'] != null
          ? TopProductsData.fromJson(json['topProducts'])
          : null,
      orderStatusChart: json['orderStatusChart'] != null
          ? OrderStatusChartData.fromJson(json['orderStatusChart'])
          : null,
      topCategories: json['topCategories'] != null
          ? TopCategoriesData.fromJson(json['topCategories'])
          : null,
      topSuppliers: json['topSuppliers'] != null
          ? TopSuppliersData.fromJson(json['topSuppliers'])
          : null,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : null,
    );
  }

  @override
  List<Object?> get props => [
    comparisonStats,
    revenueChart,
    topProducts,
    orderStatusChart,
    topCategories,
    topSuppliers,
    lastUpdated,
  ];
}
