// 👑 VIP Customers State - SWR Pattern với Phân trang

import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/vip_customer_models.dart';

/// Base state cho VIP Customers
abstract class VipCustomersState extends Equatable {
  const VipCustomersState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Trạng thái khởi tạo
class VipCustomersInitial extends VipCustomersState {}

/// 🔄 Đang tải danh sách VIP customers
class VipCustomersLoading extends VipCustomersState {}

/// ✅ Đã tải danh sách VIP customers thành công
class VipCustomersLoaded extends VipCustomersState {
  final List<VipCustomerData> customers;
  final int currentPage; // 0-indexed
  final int totalPages;
  final int totalElements;
  final int pageSize;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isFromCache;
  final DateRangePreset preset;
  final String? startDate; // yyyy-MM-dd (for CUSTOM preset)
  final String? endDate; // yyyy-MM-dd (for CUSTOM preset)

  const VipCustomersLoaded({
    required this.customers,
    required this.currentPage,
    required this.totalPages,
    required this.totalElements,
    required this.pageSize,
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.isFromCache = false,
    required this.preset,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [
    customers,
    currentPage,
    totalPages,
    totalElements,
    pageSize,
    hasNextPage,
    hasPreviousPage,
    isFromCache,
    preset,
    startDate,
    endDate,
  ];

  VipCustomersLoaded copyWith({
    List<VipCustomerData>? customers,
    int? currentPage,
    int? totalPages,
    int? totalElements,
    int? pageSize,
    bool? hasNextPage,
    bool? hasPreviousPage,
    bool? isFromCache,
    DateRangePreset? preset,
    String? startDate,
    String? endDate,
  }) {
    return VipCustomersLoaded(
      customers: customers ?? this.customers,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalElements: totalElements ?? this.totalElements,
      pageSize: pageSize ?? this.pageSize,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
      isFromCache: isFromCache ?? this.isFromCache,
      preset: preset ?? this.preset,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}

/// ❌ Lỗi khi tải VIP customers
class VipCustomersError extends VipCustomersState {
  final String message;

  const VipCustomersError(this.message);

  @override
  List<Object?> get props => [message];
}
