class VoucherModel {
  final String voucherCode;
  final String description;
  final String voucherType; // PERCENTAGE, FIXED_AMOUNT
  final double discountValue;
  final double? maxDiscountAmount;
  final double minOrderValue;
  final int maxUsageCount;
  final DateTime startDate;
  final DateTime endDate;
  final int usageLimitPerUser;
  final bool isActive;
  final int? currentUsageCount;
  final int? userUsageCount;

  VoucherModel({
    required this.voucherCode,
    required this.description,
    required this.voucherType,
    required this.discountValue,
    this.maxDiscountAmount,
    required this.minOrderValue,
    required this.maxUsageCount,
    required this.startDate,
    required this.endDate,
    required this.usageLimitPerUser,
    required this.isActive,
    this.currentUsageCount,
    this.userUsageCount,
  });

  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    return VoucherModel(
      voucherCode: json['voucherCode'] ?? '',
      description: json['description'] ?? '',
      voucherType: json['voucherType'] ?? 'PERCENTAGE',
      discountValue: (json['discountValue'] ?? 0).toDouble(),
      maxDiscountAmount: json['maxDiscountAmount'] != null
          ? (json['maxDiscountAmount']).toDouble()
          : null,
      minOrderValue: (json['minOrderValue'] ?? 0).toDouble(),
      maxUsageCount: json['maxUsageCount'] ?? 0,
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      usageLimitPerUser: json['usageLimitPerUser'] ?? 1,
      isActive: json['isActive'] ?? true,
      currentUsageCount: json['currentUsageCount'],
      userUsageCount: json['userUsageCount'],
    );
  }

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
      'currentUsageCount': currentUsageCount,
      'userUsageCount': userUsageCount,
    };
  }

  // Check if voucher is expired
  bool get isExpired {
    return DateTime.now().isAfter(endDate);
  }

  // Check if voucher is not started yet
  bool get isNotStarted {
    return DateTime.now().isBefore(startDate);
  }

  // Check if voucher is fully used
  bool get isFullyUsed {
    if (currentUsageCount != null) {
      return currentUsageCount! >= maxUsageCount;
    }
    return false;
  }

  // Check if user has used all their quota
  bool get isUserQuotaExhausted {
    if (userUsageCount != null) {
      return userUsageCount! >= usageLimitPerUser;
    }
    return false;
  }

  // Get voucher status for UI
  String get status {
    if (isExpired) return 'expired';
    if (isUserQuotaExhausted) return 'used';
    if (!isActive || isFullyUsed) return 'expired';
    if (isNotStarted) return 'available';
    return 'available';
  }

  // Format discount text
  String get discountText {
    if (voucherType == 'PERCENTAGE') {
      return '${discountValue.toInt()}%';
    } else {
      return '₫${(discountValue / 1000).toStringAsFixed(0)}K';
    }
  }

  // Format min order value
  String get minOrderText {
    return '₫${(minOrderValue / 1000).toStringAsFixed(0)}K';
  }
}
