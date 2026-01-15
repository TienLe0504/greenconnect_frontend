import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';

/// 📦 API Response wrapper cho Vouchers
///
/// Ánh xạ từ ResponseUtil.success<T> (Spring ResponseEntity)
/// Response format: { code: 1000/..., message: String, data: T }
class VouchersApiResponse<T> extends Equatable {
  final int code;
  final String message;
  final T? data;

  const VouchersApiResponse({
    required this.code,
    required this.message,
    this.data,
  });

  factory VouchersApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json) fromJsonT,
  ) {
    return VouchersApiResponse<T>(
      code: json['code'] as int? ?? 1000,
      message: json['message'] as String? ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) {
    return {
      'code': code,
      'message': message,
      'data': data != null ? toJsonT(data as T) : null,
    };
  }

  bool get isSuccess => code >= 1000 && code < 2000;

  @override
  List<Object?> get props => [code, message, data];

  @override
  String toString() => 'VouchersApiResponse(code: $code, message: $message)';
}

/// 📂 Voucher Response - Map từ VoucherResponse Java
///
/// Giống như VoucherModel, được trả về từ API
class VoucherResponse extends Equatable {
  final String id;
  final String voucherCode;
  final String? description;
  final String voucherType;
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
  final bool? isExpired;
  final bool? isAvailable;
  final int? remainingUsage;

  const VoucherResponse({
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

  /// Factory from JSON
  factory VoucherResponse.fromJson(Map<String, dynamic> json) {
    return VoucherResponse(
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

  /// Convert to JSON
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

  /// Convert to VoucherModel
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
      isExpired: isExpired,
      isAvailable: isAvailable,
      remainingUsage: remainingUsage,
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
  String toString() {
    return 'VoucherResponse(id: $id, code: $voucherCode)';
  }
}
