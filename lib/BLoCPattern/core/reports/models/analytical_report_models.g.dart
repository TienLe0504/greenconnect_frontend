// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytical_report_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticalReportResponse _$AnalyticalReportResponseFromJson(
        Map<String, dynamic> json) =>
    AnalyticalReportResponse(
      success: json['success'] as bool,
      message: json['message'] as String?,
      tab: $enumDecode(_$TabTypeEnumMap, json['tab']),
      timestamp: DateTime.parse(json['timestamp'] as String),
      overview: json['overview'] == null
          ? null
          : OverviewResponse.fromJson(json['overview'] as Map<String, dynamic>),
      product: json['product'] == null
          ? null
          : ProductResponse.fromJson(json['product'] as Map<String, dynamic>),
      customer: json['customer'] == null
          ? null
          : CustomerResponse.fromJson(json['customer'] as Map<String, dynamic>),
      cacheInfo: json['cacheInfo'] == null
          ? null
          : CacheInfo.fromJson(json['cacheInfo'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AnalyticalReportResponseToJson(
        AnalyticalReportResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'tab': _$TabTypeEnumMap[instance.tab]!,
      'timestamp': instance.timestamp.toIso8601String(),
      'overview': instance.overview,
      'product': instance.product,
      'customer': instance.customer,
      'cacheInfo': instance.cacheInfo,
    };

const _$TabTypeEnumMap = {
  TabType.overview: 'OVERVIEW',
  TabType.product: 'PRODUCT',
  TabType.customer: 'CUSTOMER',
};

CacheInfo _$CacheInfoFromJson(Map<String, dynamic> json) => CacheInfo(
      fromCache: json['fromCache'] as bool,
      cachedAt: json['cachedAt'] == null
          ? null
          : DateTime.parse(json['cachedAt'] as String),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
      remainingSeconds: (json['remainingSeconds'] as num?)?.toInt(),
      rateLimitMessage: json['rateLimitMessage'] as String?,
    );

Map<String, dynamic> _$CacheInfoToJson(CacheInfo instance) => <String, dynamic>{
      'fromCache': instance.fromCache,
      'cachedAt': instance.cachedAt?.toIso8601String(),
      'expiresAt': instance.expiresAt?.toIso8601String(),
      'remainingSeconds': instance.remainingSeconds,
      'rateLimitMessage': instance.rateLimitMessage,
    };

OverviewResponse _$OverviewResponseFromJson(Map<String, dynamic> json) =>
    OverviewResponse(
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      totalOrders: (json['totalOrders'] as num).toInt(),
      aov: (json['aov'] as num).toDouble(),
      avgDailyRevenue: (json['avgDailyRevenue'] as num).toDouble(),
      daysInRange: (json['daysInRange'] as num).toInt(),
      monthlyRevenueData: (json['monthlyRevenueData'] as List<dynamic>)
          .map((e) => MonthlyRevenueData.fromJson(e as Map<String, dynamic>))
          .toList(),
      dailyOperationData: (json['dailyOperationData'] as List<dynamic>)
          .map((e) => DailyOperationData.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$OverviewResponseToJson(OverviewResponse instance) =>
    <String, dynamic>{
      'totalRevenue': instance.totalRevenue,
      'totalOrders': instance.totalOrders,
      'aov': instance.aov,
      'avgDailyRevenue': instance.avgDailyRevenue,
      'daysInRange': instance.daysInRange,
      'monthlyRevenueData': instance.monthlyRevenueData,
      'dailyOperationData': instance.dailyOperationData,
    };

MonthlyRevenueData _$MonthlyRevenueDataFromJson(Map<String, dynamic> json) =>
    MonthlyRevenueData(
      month: json['month'] as String,
      revenue: (json['revenue'] as num).toDouble(),
      orderCount: (json['orderCount'] as num).toInt(),
      aov: (json['aov'] as num).toDouble(),
    );

Map<String, dynamic> _$MonthlyRevenueDataToJson(MonthlyRevenueData instance) =>
    <String, dynamic>{
      'month': instance.month,
      'revenue': instance.revenue,
      'orderCount': instance.orderCount,
      'aov': instance.aov,
    };

DailyOperationData _$DailyOperationDataFromJson(Map<String, dynamic> json) =>
    DailyOperationData(
      date: DateTime.parse(json['date'] as String),
      orderCount: (json['orderCount'] as num).toInt(),
      revenue: (json['revenue'] as num).toDouble(),
      aov: (json['aov'] as num).toDouble(),
      contributionRate: (json['contributionRate'] as num).toDouble(),
    );

Map<String, dynamic> _$DailyOperationDataToJson(DailyOperationData instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'orderCount': instance.orderCount,
      'revenue': instance.revenue,
      'aov': instance.aov,
      'contributionRate': instance.contributionRate,
    };

ProductResponse _$ProductResponseFromJson(Map<String, dynamic> json) =>
    ProductResponse(
      topProducts: (json['topProducts'] as List<dynamic>)
          .map((e) => TopProductData.fromJson(e as Map<String, dynamic>))
          .toList(),
      returnedProducts: (json['returnedProducts'] as List<dynamic>)
          .map((e) => ReturnedProductData.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ProductResponseToJson(ProductResponse instance) =>
    <String, dynamic>{
      'topProducts': instance.topProducts,
      'returnedProducts': instance.returnedProducts,
    };

TopProductData _$TopProductDataFromJson(Map<String, dynamic> json) =>
    TopProductData(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      productImage: json['productImage'] as String?,
      categoryName: json['categoryName'] as String,
      revenue: (json['revenue'] as num).toDouble(),
      quantitySold: (json['quantitySold'] as num).toInt(),
      averageRating: (json['averageRating'] as num).toDouble(),
    );

Map<String, dynamic> _$TopProductDataToJson(TopProductData instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'productName': instance.productName,
      'productImage': instance.productImage,
      'categoryName': instance.categoryName,
      'revenue': instance.revenue,
      'quantitySold': instance.quantitySold,
      'averageRating': instance.averageRating,
    };

ReturnedProductData _$ReturnedProductDataFromJson(Map<String, dynamic> json) =>
    ReturnedProductData(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      productImage: json['productImage'] as String?,
      returnRate: (json['returnRate'] as num).toDouble(),
      returnCount: (json['returnCount'] as num).toInt(),
      topReturnReason: json['topReturnReason'] as String?,
      totalOrders: (json['totalOrders'] as num).toInt(),
    );

Map<String, dynamic> _$ReturnedProductDataToJson(
        ReturnedProductData instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'productName': instance.productName,
      'productImage': instance.productImage,
      'returnRate': instance.returnRate,
      'returnCount': instance.returnCount,
      'topReturnReason': instance.topReturnReason,
      'totalOrders': instance.totalOrders,
    };

CustomerResponse _$CustomerResponseFromJson(Map<String, dynamic> json) =>
    CustomerResponse(
      totalCustomers: (json['totalCustomers'] as num).toInt(),
      customersByRegion: (json['customersByRegion'] as List<dynamic>)
          .map((e) => CustomerByRegionData.fromJson(e as Map<String, dynamic>))
          .toList(),
      newCustomerCount: (json['newCustomerCount'] as num).toInt(),
      newCustomerRate: (json['newCustomerRate'] as num).toDouble(),
      vipCustomers: (json['vipCustomers'] as List<dynamic>)
          .map((e) => VipCustomerData.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CustomerResponseToJson(CustomerResponse instance) =>
    <String, dynamic>{
      'totalCustomers': instance.totalCustomers,
      'customersByRegion': instance.customersByRegion,
      'newCustomerCount': instance.newCustomerCount,
      'newCustomerRate': instance.newCustomerRate,
      'vipCustomers': instance.vipCustomers,
    };

CustomerByRegionData _$CustomerByRegionDataFromJson(
        Map<String, dynamic> json) =>
    CustomerByRegionData(
      province: json['province'] as String,
      count: (json['count'] as num).toInt(),
      percentage: (json['percentage'] as num).toDouble(),
    );

Map<String, dynamic> _$CustomerByRegionDataToJson(
        CustomerByRegionData instance) =>
    <String, dynamic>{
      'province': instance.province,
      'count': instance.count,
      'percentage': instance.percentage,
    };

VipCustomerData _$VipCustomerDataFromJson(Map<String, dynamic> json) =>
    VipCustomerData(
      customerId: json['customerId'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      totalSpent: (json['totalSpent'] as num).toDouble(),
      orderCount: (json['orderCount'] as num).toInt(),
      averageRating: (json['averageRating'] as num).toDouble(),
    );

Map<String, dynamic> _$VipCustomerDataToJson(VipCustomerData instance) =>
    <String, dynamic>{
      'customerId': instance.customerId,
      'name': instance.name,
      'email': instance.email,
      'totalSpent': instance.totalSpent,
      'orderCount': instance.orderCount,
      'averageRating': instance.averageRating,
    };
