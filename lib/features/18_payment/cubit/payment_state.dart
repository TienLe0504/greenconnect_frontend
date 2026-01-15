// lib/features/18_payment/cubit/payment_state.dart
import 'package:green_connect/features/13_account/Profile/models/address_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';
import '../models/payment_model.dart';
import '../models/cart_item.dart';

abstract class PaymentState {}

class PaymentInitial extends PaymentState {}

class PaymentLoading extends PaymentState {}

class PaymentLoaded extends PaymentState {
  final Address? deliveryAddress;
  final PaymentMethod selectedPaymentMethod;
  final DeliveryTimeSlot selectedTimeSlot;
  final List<DeliveryTimeSlot> availableTimeSlots;
  final PricingBreakdown pricing;
  final int availablePoints;
  final double appliedPointValue; // Điểm được áp dụng
  final String? promoCode;
  final double promoDiscount;
  final List<VoucherWithUsageResponse>
  appliedVouchers; // ✅ Danh sách vouchers được áp dụng (từ API)
  final MembershipDiscount? membershipTier;
  final int cartItemCount;
  final double itemsTotal;
  final List<CartItem> cartItems; // ✅ Danh sách sản phẩm từ checkout
  final String?
  preferredPaymentMethod; // ✅ Payment method từ user profile (COD, VNPAY)
  final DateTime? estimatedDeliveryDate; // ✅ Ngày giao dự kiến từ API
  final String customerNote; // ✅ Ghi chú của khách hàng

  PaymentLoaded({
    this.deliveryAddress,
    required this.selectedPaymentMethod,
    required this.selectedTimeSlot,
    required this.availableTimeSlots,
    required this.pricing,
    this.availablePoints = 0,
    this.appliedPointValue = 0,
    this.promoCode,
    this.promoDiscount = 0,
    this.appliedVouchers = const [],
    this.membershipTier,
    this.cartItemCount = 0,
    this.itemsTotal = 0,
    this.cartItems = const [], // ✅ Default empty list
    this.preferredPaymentMethod, // ✅ Payment method từ user profile
    this.estimatedDeliveryDate, // ✅ Ngày giao dự kiến
    this.customerNote = '', // ✅ Default empty
  });

  PaymentLoaded copyWith({
    Address? deliveryAddress,
    PaymentMethod? selectedPaymentMethod,
    DeliveryTimeSlot? selectedTimeSlot,
    List<DeliveryTimeSlot>? availableTimeSlots,
    PricingBreakdown? pricing,
    int? availablePoints,
    double? appliedPointValue,
    String? promoCode,
    double? promoDiscount,
    List<VoucherWithUsageResponse>? appliedVouchers,
    MembershipDiscount? membershipTier,
    int? cartItemCount,
    double? itemsTotal,
    List<CartItem>? cartItems,
    String? preferredPaymentMethod,
    DateTime? estimatedDeliveryDate,
    String? customerNote,
  }) {
    return PaymentLoaded(
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      selectedPaymentMethod:
          selectedPaymentMethod ?? this.selectedPaymentMethod,
      selectedTimeSlot: selectedTimeSlot ?? this.selectedTimeSlot,
      availableTimeSlots: availableTimeSlots ?? this.availableTimeSlots,
      pricing: pricing ?? this.pricing,
      availablePoints: availablePoints ?? this.availablePoints,
      appliedPointValue: appliedPointValue ?? this.appliedPointValue,
      promoCode: promoCode ?? this.promoCode,
      promoDiscount: promoDiscount ?? this.promoDiscount,
      appliedVouchers: appliedVouchers ?? this.appliedVouchers,
      membershipTier: membershipTier ?? this.membershipTier,
      cartItemCount: cartItemCount ?? this.cartItemCount,
      itemsTotal: itemsTotal ?? this.itemsTotal,
      cartItems: cartItems ?? this.cartItems,
      preferredPaymentMethod:
          preferredPaymentMethod ?? this.preferredPaymentMethod,
      estimatedDeliveryDate:
          estimatedDeliveryDate ?? this.estimatedDeliveryDate,
      customerNote: customerNote ?? this.customerNote,
    );
  }
}

class PaymentError extends PaymentState {
  final String message;

  PaymentError(this.message);
}

class PaymentProcessing extends PaymentState {}

class PaymentSuccess extends PaymentState {
  final String orderId;

  PaymentSuccess(this.orderId);
}
