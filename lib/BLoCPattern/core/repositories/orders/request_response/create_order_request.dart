/// 📦 Create Order Request
///
/// Matches Java backend CreateOrderRequest
class CreateOrderRequest {
  final List<String>? voucherIds; // List<UUID>
  final String recipientName;
  final String recipientPhone;
  final String deliveryAddress;
  final String? customerNote;
  final String deliveryDate; // LocalDate format: YYYY-MM-DD
  final List<OrderItemRequest> orderItems;
  final double totalProductMoney; // BigDecimal
  final double shippingFee; // BigDecimal
  final double discountAmount; // BigDecimal
  final double tax; // BigDecimal
  final double totalPayment; // BigDecimal
  final String paymentMethod; // PaymentMethod enum: COD, VNPAY
  final double loyaltyPoints; // BigDecimal
  final double rankPoints; // BigDecimal

  const CreateOrderRequest({
    this.voucherIds,
    required this.recipientName,
    required this.recipientPhone,
    required this.deliveryAddress,
    this.customerNote,
    required this.deliveryDate,
    required this.orderItems,
    required this.totalProductMoney,
    required this.shippingFee,
    required this.discountAmount,
    required this.tax,
    required this.totalPayment,
    required this.paymentMethod,
    required this.loyaltyPoints,
    required this.rankPoints,
  });

  Map<String, dynamic> toJson() {
    return {
      'voucherIds': voucherIds,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'deliveryAddress': deliveryAddress,
      'customerNote': customerNote,
      'deliveryDate': deliveryDate,
      'orderItems': orderItems.map((item) => item.toJson()).toList(),
      'totalProductMoney': totalProductMoney,
      'shippingFee': shippingFee,
      'discountAmount': discountAmount,
      'tax': tax,
      'totalPayment': totalPayment,
      'paymentMethod': paymentMethod,
      'loyaltyPoints': loyaltyPoints,
      'rankPoints': rankPoints,
    };
  }
}

/// Order Item Request
class OrderItemRequest {
  final String productVariantId; // UUID
  final int quantity;
  final String? productName;
  final String? productImageUrl;
  final String? unit;
  final double? originalPricePerUnit;
  final double? sellingPricePerUnit;
  final double? discountPercentage;

  const OrderItemRequest({
    required this.productVariantId,
    required this.quantity,
    this.productName,
    this.productImageUrl,
    this.unit,
    this.originalPricePerUnit,
    this.sellingPricePerUnit,
    this.discountPercentage,
  });

  Map<String, dynamic> toJson() {
    return {
      'productVariantId': productVariantId,
      'quantity': quantity,
      'productName': productName,
      'productImageUrl': productImageUrl,
      'unit': unit,
      'originalPricePerUnit': originalPricePerUnit,
      'sellingPricePerUnit': sellingPricePerUnit,
      'discountPercentage': discountPercentage,
    };
  }
}
