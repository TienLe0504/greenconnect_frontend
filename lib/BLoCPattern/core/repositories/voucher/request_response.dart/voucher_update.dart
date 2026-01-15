import 'package:equatable/equatable.dart';

/// 📝 Voucher Update Request - DTO cho cập nhật voucher
class VoucherUpdateRequest extends Equatable {
  final String? voucherCode;
  final String? description;
  final String? voucherType; // 'FIXED_AMOUNT' hoặc 'PERCENTAGE'
  final double? discountValue;
  final double? maxDiscountAmount;
  final double? minOrderValue;
  final int? maxUsageCount;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? usageLimitPerUser;
  final bool? isActive;

  const VoucherUpdateRequest({
    this.voucherCode,
    this.description,
    this.voucherType,
    this.discountValue,
    this.maxDiscountAmount,
    this.minOrderValue,
    this.maxUsageCount,
    this.startDate,
    this.endDate,
    this.usageLimitPerUser,
    this.isActive,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (voucherCode != null) data['voucherCode'] = voucherCode;
    if (description != null) data['description'] = description;
    if (voucherType != null) data['voucherType'] = voucherType;
    if (discountValue != null) data['discountValue'] = discountValue;
    if (maxDiscountAmount != null)
      data['maxDiscountAmount'] = maxDiscountAmount;
    if (minOrderValue != null) data['minOrderValue'] = minOrderValue;
    if (maxUsageCount != null) data['maxUsageCount'] = maxUsageCount;
    if (startDate != null) data['startDate'] = startDate!.toIso8601String();
    if (endDate != null) data['endDate'] = endDate!.toIso8601String();
    if (usageLimitPerUser != null)
      data['usageLimitPerUser'] = usageLimitPerUser;
    if (isActive != null) data['isActive'] = isActive;

    return data;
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
