// 📊 Report State

import 'package:equatable/equatable.dart';
import 'models/report_models.dart';
import 'models/analytical_report_models.dart';

enum ReportStatus { initial, loading, loaded, error }

class ReportState extends Equatable {
  final ReportStatus status;
  final ReportData? data;
  final String? errorMessage;
  final bool isRefreshing;

  // ✅ Lưu trữ khoảng thời gian đã chọn để đồng bộ giữa các tab
  final DateTime? startDate;
  final DateTime? endDate;

  // ✅ Analytical Report State (MỚI) - Cache riêng cho từng tab
  final OverviewResponse? overviewData;
  final ProductResponse? productData;
  final CustomerResponse? customerData;
  final CacheInfo? cacheInfo;

  const ReportState({
    this.status = ReportStatus.initial,
    this.data,
    this.errorMessage,
    this.isRefreshing = false,
    this.startDate,
    this.endDate,
    this.overviewData,
    this.productData,
    this.customerData,
    this.cacheInfo,
  });

  bool get isLoading => status == ReportStatus.loading || isRefreshing;
  bool get hasData => data != null;
  bool get hasError => status == ReportStatus.error;

  // ✅ Helper getters cho analytical data
  bool get hasOverviewData => overviewData != null;
  bool get hasProductData => productData != null;
  bool get hasCustomerData => customerData != null;

  ReportState copyWith({
    ReportStatus? status,
    ReportData? data,
    String? errorMessage,
    bool? isRefreshing,
    DateTime? startDate,
    DateTime? endDate,
    OverviewResponse? overviewData,
    ProductResponse? productData,
    CustomerResponse? customerData,
    CacheInfo? cacheInfo,
  }) {
    return ReportState(
      status: status ?? this.status,
      data: data ?? this.data,
      errorMessage: errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      overviewData: overviewData ?? this.overviewData,
      productData: productData ?? this.productData,
      customerData: customerData ?? this.customerData,
      cacheInfo: cacheInfo ?? this.cacheInfo,
    );
  }

  @override
  List<Object?> get props => [
    status,
    data,
    errorMessage,
    isRefreshing,
    startDate,
    endDate,
    overviewData,
    productData,
    customerData,
    cacheInfo,
  ];
}
