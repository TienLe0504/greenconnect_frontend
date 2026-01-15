// lib/features/18_payment/models/payment_model.dart

class PaymentMethod {
  final String id;
  final String name;
  final String description;
  final bool isSelected;

  const PaymentMethod({
    required this.id,
    required this.name,
    required this.description,
    this.isSelected = false,
  });

  PaymentMethod copyWith({bool? isSelected}) {
    return PaymentMethod(
      id: id,
      name: name,
      description: description,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

class DeliveryTimeSlot {
  final String id;
  final String timeRange; // e.g., "9h-12h"
  final String label;
  final bool isAvailable;
  final bool isSelected;

  const DeliveryTimeSlot({
    required this.id,
    required this.timeRange,
    required this.label,
    this.isAvailable = true,
    this.isSelected = false,
  });

  DeliveryTimeSlot copyWith({bool? isSelected, bool? isAvailable}) {
    return DeliveryTimeSlot(
      id: id,
      timeRange: timeRange,
      label: label,
      isAvailable: isAvailable ?? this.isAvailable,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

class PricingBreakdown {
  final double subtotal; // Tổng tiền sản phẩm
  final double shippingFee; // Phí giao hàng
  final double tax; // Thuế (10% đơn hàng)
  final double discount; // Giảm giá (voucher, member)
  final double pointDiscount; // Giảm từ điểm thưởng
  final double tip; // Tiền tip
  final double total; // Tổng thanh toán

  const PricingBreakdown({
    required this.subtotal,
    this.shippingFee = 0,
    this.tax = 0,
    this.discount = 0,
    this.pointDiscount = 0,
    this.tip = 0,
    required this.total,
  });

  PricingBreakdown copyWith({
    double? subtotal,
    double? shippingFee,
    double? tax,
    double? discount,
    double? pointDiscount,
    double? tip,
    double? total,
  }) {
    return PricingBreakdown(
      subtotal: subtotal ?? this.subtotal,
      shippingFee: shippingFee ?? this.shippingFee,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      pointDiscount: pointDiscount ?? this.pointDiscount,
      tip: tip ?? this.tip,
      total: total ?? this.total,
    );
  }
}

class MembershipDiscount {
  final String tier; // "Đồng", "Bạc", "Vàng"
  final int minPoints; // Điểm tối thiểu
  final double discountPercent; // % giảm giá
  final String description;

  const MembershipDiscount({
    required this.tier,
    required this.minPoints,
    required this.discountPercent,
    required this.description,
  });
}
