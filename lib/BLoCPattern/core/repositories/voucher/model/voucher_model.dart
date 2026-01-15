import 'package:equatable/equatable.dart';

/// 🎟️ Voucher Model - Domain Model cho Voucher
///
/// Ánh xạ từ Voucher Entity (Java)
class VoucherModel extends Equatable {
  final String id;
  final String voucherCode;
  final String? description;
  final String voucherType; // 'FIXED_AMOUNT' hoặc 'PERCENTAGE'
  final double discountValue;
  final double? maxDiscountAmount;
  final double minOrderValue;
  final int maxUsageCount;
  final int usedCount;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final int usageLimitPerUser;
  final DateTime? createdDate;

  // Calculated fields
  final bool? isExpired;
  final bool? isAvailable;
  final int? remainingUsage;

  const VoucherModel({
    required this.id,
    required this.voucherCode,
    this.description,
    required this.voucherType,
    required this.discountValue,
    this.maxDiscountAmount,
    required this.minOrderValue,
    required this.maxUsageCount,
    required this.usedCount,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.usageLimitPerUser,
    this.createdDate,
    this.isExpired,
    this.isAvailable,
    this.remainingUsage,
  });

  /// Factory from JSON (API Response)
  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    return VoucherModel(
      id: json['id'] as String,
      voucherCode: json['voucherCode'] as String,
      description: json['description'] as String?,
      voucherType: json['voucherType'] as String,
      discountValue: (json['discountValue'] as num).toDouble(),
      maxDiscountAmount: json['maxDiscountAmount'] != null
          ? (json['maxDiscountAmount'] as num).toDouble()
          : null,
      minOrderValue: (json['minOrderValue'] as num).toDouble(),
      maxUsageCount: json['maxUsageCount'] as int,
      usedCount: json['usedCount'] as int? ?? 0,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      isActive: json['isActive'] as bool? ?? true,
      usageLimitPerUser: json['usageLimitPerUser'] as int? ?? 1,
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'] as String)
          : null,
      isExpired: json['isExpired'] as bool?,
      isAvailable: json['isAvailable'] as bool?,
      remainingUsage: json['remainingUsage'] as int?,
    );
  }

  /// Convert to JSON (for caching)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'voucherCode': voucherCode,
      'description': description,
      'voucherType': voucherType,
      'discountValue': discountValue,
      'maxDiscountAmount': maxDiscountAmount,
      'minOrderValue': minOrderValue,
      'maxUsageCount': maxUsageCount,
      'usedCount': usedCount,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
      'usageLimitPerUser': usageLimitPerUser,
      'createdDate': createdDate?.toIso8601String(),
      'isExpired': isExpired,
      'isAvailable': isAvailable,
      'remainingUsage': remainingUsage,
    };
  }

  /// Copy with
  VoucherModel copyWith({
    String? id,
    String? voucherCode,
    String? description,
    String? voucherType,
    double? discountValue,
    double? maxDiscountAmount,
    double? minOrderValue,
    int? maxUsageCount,
    int? usedCount,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    int? usageLimitPerUser,
    DateTime? createdDate,
    bool? isExpired,
    bool? isAvailable,
    int? remainingUsage,
  }) {
    return VoucherModel(
      id: id ?? this.id,
      voucherCode: voucherCode ?? this.voucherCode,
      description: description ?? this.description,
      voucherType: voucherType ?? this.voucherType,
      discountValue: discountValue ?? this.discountValue,
      maxDiscountAmount: maxDiscountAmount ?? this.maxDiscountAmount,
      minOrderValue: minOrderValue ?? this.minOrderValue,
      maxUsageCount: maxUsageCount ?? this.maxUsageCount,
      usedCount: usedCount ?? this.usedCount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      usageLimitPerUser: usageLimitPerUser ?? this.usageLimitPerUser,
      createdDate: createdDate ?? this.createdDate,
      isExpired: isExpired ?? this.isExpired,
      isAvailable: isAvailable ?? this.isAvailable,
      remainingUsage: remainingUsage ?? this.remainingUsage,
    );
  }

  @override
  List<Object?> get props => [
    id,
    voucherCode,
    description,
    voucherType,
    discountValue,
    maxDiscountAmount,
    minOrderValue,
    maxUsageCount,
    usedCount,
    startDate,
    endDate,
    isActive,
    usageLimitPerUser,
    createdDate,
    isExpired,
    isAvailable,
    remainingUsage,
  ];

  @override
  String toString() =>
      'VoucherModel(id: $id, code: $voucherCode, type: $voucherType)';
}

/// 🎟️ Voucher With Usage Response - Voucher kèm trạng thái sử dụng của user
///
/// Ánh xạ từ VoucherWithUsageResponse (Java)
class VoucherWithUsageResponse extends Equatable {
  final String id;
  final String voucherCode;
  final String? description;
  final String voucherType; // 'FIXED_AMOUNT' hoặc 'PERCENTAGE'
  final double discountValue;
  final double? maxDiscountAmount;
  final double minOrderValue;
  final int maxUsageCount;
  final int usedCount;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final int usageLimitPerUser;
  final DateTime? createdDate;

  // User-specific fields
  final int userUsedCount; // Số lần user đã dùng voucher này
  final bool isFullyUsedByUser; // User đã dùng hết quota chưa?
  final bool isAvailable; // Voucher còn khả dụng cho user không?

  const VoucherWithUsageResponse({
    required this.id,
    required this.voucherCode,
    this.description,
    required this.voucherType,
    required this.discountValue,
    this.maxDiscountAmount,
    required this.minOrderValue,
    required this.maxUsageCount,
    required this.usedCount,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.usageLimitPerUser,
    this.createdDate,
    required this.userUsedCount,
    required this.isFullyUsedByUser,
    required this.isAvailable,
  });

  /// Factory from JSON (API Response)
  factory VoucherWithUsageResponse.fromJson(Map<String, dynamic> json) {
    return VoucherWithUsageResponse(
      id: json['id'] as String,
      voucherCode: json['voucher_code'] as String,
      description: json['description'] as String?,
      voucherType: json['voucher_type'] as String,
      discountValue: (json['discount_value'] as num).toDouble(),
      maxDiscountAmount: json['max_discount_amount'] != null
          ? (json['max_discount_amount'] as num).toDouble()
          : null,
      minOrderValue: (json['min_order_value'] as num).toDouble(),
      maxUsageCount: json['max_usage_count'] as int,
      usedCount: json['used_count'] as int? ?? 0,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      isActive: json['is_active'] as bool? ?? true,
      usageLimitPerUser: json['usage_limit_per_user'] as int? ?? 1,
      createdDate: json['created_date'] != null
          ? DateTime.parse(json['created_date'] as String)
          : null,
      userUsedCount: json['user_used_count'] as int? ?? 0,
      isFullyUsedByUser: json['is_fully_used_by_user'] as bool? ?? false,
      isAvailable: json['is_available'] as bool? ?? true,
    );
  }

  /// Convert to JSON (for caching)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'voucher_code': voucherCode,
      'description': description,
      'voucher_type': voucherType,
      'discount_value': discountValue,
      'max_discount_amount': maxDiscountAmount,
      'min_order_value': minOrderValue,
      'max_usage_count': maxUsageCount,
      'used_count': usedCount,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'is_active': isActive,
      'usage_limit_per_user': usageLimitPerUser,
      'created_date': createdDate?.toIso8601String(),
      'user_used_count': userUsedCount,
      'is_fully_used_by_user': isFullyUsedByUser,
      'is_available': isAvailable,
    };
  }

  /// Convert to VoucherModel (for compatibility)
  VoucherModel toModel() {
    return VoucherModel(
      id: id,
      voucherCode: voucherCode,
      description: description,
      voucherType: voucherType,
      discountValue: discountValue,
      maxDiscountAmount: maxDiscountAmount,
      minOrderValue: minOrderValue,
      maxUsageCount: maxUsageCount,
      usedCount: usedCount,
      startDate: startDate,
      endDate: endDate,
      isActive: isActive,
      usageLimitPerUser: usageLimitPerUser,
      createdDate: createdDate,
      isAvailable: isAvailable,
      remainingUsage: usageLimitPerUser - userUsedCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    voucherCode,
    description,
    voucherType,
    discountValue,
    maxDiscountAmount,
    minOrderValue,
    maxUsageCount,
    usedCount,
    startDate,
    endDate,
    isActive,
    usageLimitPerUser,
    createdDate,
    userUsedCount,
    isFullyUsedByUser,
    isAvailable,
  ];

  @override
  String toString() =>
      'VoucherWithUsageResponse(id: $id, code: $voucherCode, userUsed: $userUsedCount/$usageLimitPerUser, available: $isAvailable)';
}
