import 'package:equatable/equatable.dart';

/// 📝 Voucher Create Request - DTO cho tạo voucher mới
class VoucherCreateRequest extends Equatable {
  final String voucherCode;
  final String? description;
  final String voucherType; // 'FIXED_AMOUNT' hoặc 'PERCENTAGE'
  final double discountValue;
  final double? maxDiscountAmount;
  final double minOrderValue;
  final int maxUsageCount;
  final DateTime startDate;
  final DateTime endDate;
  final int usageLimitPerUser;
  final bool isActive;

  const VoucherCreateRequest({
    required this.voucherCode,
    this.description,
    required this.voucherType,
    required this.discountValue,
    this.maxDiscountAmount,
    this.minOrderValue = 0,
    required this.maxUsageCount,
    required this.startDate,
    required this.endDate,
    this.usageLimitPerUser = 1,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'voucherCode': voucherCode,
      'description': description,
      'voucherType': voucherType,
      'discountValue': discountValue,
      'maxDiscountAmount': maxDiscountAmount,
      'minOrderValue': minOrderValue,
      'maxUsageCount': maxUsageCount,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'usageLimitPerUser': usageLimitPerUser,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [
    voucherCode,
    description,
    voucherType,
    discountValue,
    maxDiscountAmount,
    minOrderValue,
    maxUsageCount,
    startDate,
    endDate,
    usageLimitPerUser,
    isActive,
  ];
}
