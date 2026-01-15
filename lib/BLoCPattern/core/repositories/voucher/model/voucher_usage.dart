import 'package:equatable/equatable.dart';

/// 📊 Voucher Usage Model - Lịch sử sử dụng voucher
class VoucherUsage extends Equatable {
  final String id;
  final String userId;
  final String voucherId;
  final String orderId;
  final DateTime usageTime;

  const VoucherUsage({
    required this.id,
    required this.userId,
    required this.voucherId,
    required this.orderId,
    required this.usageTime,
  });

  factory VoucherUsage.fromJson(Map<String, dynamic> json) {
    return VoucherUsage(
      id: json['id'] as String,
      userId: json['userId'] as String,
      voucherId: json['voucherId'] as String,
      orderId: json['orderId'] as String,
      usageTime: DateTime.parse(json['usageTime'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'voucherId': voucherId,
      'orderId': orderId,
      'usageTime': usageTime.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, userId, voucherId, orderId, usageTime];
}
