import 'package:equatable/equatable.dart';

/// 👤 User Voucher Response - Voucher với thông tin user-specific
class UserVoucherResponse extends Equatable {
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
  final int usageLimitPerUser;
  final DateTime? createdDate;

  // User-specific fields
  final String? status; // 'AVAILABLE', 'USED', 'EXPIRED', 'NOT_STARTED'
  final bool? canUse;
  final String? statusMessage;
  final int? userUsedCount;
  final DateTime? lastUsedTime;
  final int? remainingUsage;

  // Calculated fields
  final int? daysUntilExpiry;
  final int? daysUntilStart;

  const UserVoucherResponse({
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
    required this.usageLimitPerUser,
    this.createdDate,
    this.status,
    this.canUse,
    this.statusMessage,
    this.userUsedCount,
    this.lastUsedTime,
    this.remainingUsage,
    this.daysUntilExpiry,
    this.daysUntilStart,
  });

  factory UserVoucherResponse.fromJson(Map<String, dynamic> json) {
    return UserVoucherResponse(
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
      usageLimitPerUser: json['usageLimitPerUser'] as int? ?? 1,
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'] as String)
          : null,
      status: json['status'] as String?,
      canUse: json['canUse'] as bool?,
      statusMessage: json['statusMessage'] as String?,
      userUsedCount: json['userUsedCount'] as int?,
      lastUsedTime: json['lastUsedTime'] != null
          ? DateTime.parse(json['lastUsedTime'] as String)
          : null,
      remainingUsage: json['remainingUsage'] as int?,
      daysUntilExpiry: json['daysUntilExpiry'] as int?,
      daysUntilStart: json['daysUntilStart'] as int?,
    );
  }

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
      'usageLimitPerUser': usageLimitPerUser,
      'createdDate': createdDate?.toIso8601String(),
      'status': status,
      'canUse': canUse,
      'statusMessage': statusMessage,
      'userUsedCount': userUsedCount,
      'lastUsedTime': lastUsedTime?.toIso8601String(),
      'remainingUsage': remainingUsage,
      'daysUntilExpiry': daysUntilExpiry,
      'daysUntilStart': daysUntilStart,
    };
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
    usageLimitPerUser,
    createdDate,
    status,
    canUse,
    statusMessage,
    userUsedCount,
    lastUsedTime,
    remainingUsage,
    daysUntilExpiry,
    daysUntilStart,
  ];
}
