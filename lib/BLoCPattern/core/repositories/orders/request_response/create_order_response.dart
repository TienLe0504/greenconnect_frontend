/// 📦 Create Order Response
///
/// Matches Java backend OrderResponse
class CreateOrderResponse {
  final String id;
  final String orderCode;
  final String userId;
  final String userName;
  final List<VoucherInfo>? vouchers;
  final String recipientName;
  final String recipientPhone;
  final String deliveryAddress;
  final String? deliveryMethodName;
  final String deliveryDate;
  final String? customerNote;
  final double totalProductAmount;
  final double shippingFee;
  final double discountAmount;
  final double tax;
  final double totalPayment;
  final double loyaltyPoints;
  final double rankPoints;
  final String paymentMethod;
  final String paymentStatus;
  final String orderStatus;
  final String orderDate;
  final List<OrderItemResponse>? orderItems;
  final List<OrderStatusHistoryResponse>? statusHistory;
  final int? totalItems;
  final int? totalQuantity;

  const CreateOrderResponse({
    required this.id,
    required this.orderCode,
    required this.userId,
    required this.userName,
    this.vouchers,
    required this.recipientName,
    required this.recipientPhone,
    required this.deliveryAddress,
    this.deliveryMethodName,
    required this.deliveryDate,
    this.customerNote,
    required this.totalProductAmount,
    required this.shippingFee,
    required this.discountAmount,
    required this.tax,
    required this.totalPayment,
    required this.loyaltyPoints,
    required this.rankPoints,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    required this.orderDate,
    this.orderItems,
    this.statusHistory,
    this.totalItems,
    this.totalQuantity,
  });

  factory CreateOrderResponse.fromJson(Map<String, dynamic> json) {
    return CreateOrderResponse(
      id: json['id'] as String,
      orderCode: json['orderCode'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      vouchers: json['vouchers'] != null
          ? (json['vouchers'] as List)
                .map((v) => VoucherInfo.fromJson(v as Map<String, dynamic>))
                .toList()
          : null,
      recipientName: json['recipientName'] as String,
      recipientPhone: json['recipientPhone'] as String,
      deliveryAddress: json['deliveryAddress'] as String,
      deliveryMethodName: json['deliveryMethodName'] as String?,
      deliveryDate: json['deliveryDate'] as String,
      customerNote: json['customerNote'] as String?,
      totalProductAmount: (json['totalProductAmount'] as num).toDouble(),
      shippingFee: (json['shippingFee'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num).toDouble(),
      tax: (json['tax'] as num).toDouble(),
      totalPayment: (json['totalPayment'] as num).toDouble(),
      loyaltyPoints: (json['loyaltyPoints'] as num).toDouble(),
      rankPoints: (json['rankPoints'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] as String,
      paymentStatus: json['paymentStatus'] as String,
      orderStatus: json['orderStatus'] as String,
      orderDate: json['orderDate'] as String,
      orderItems: json['orderItems'] != null
          ? (json['orderItems'] as List)
                .map(
                  (item) =>
                      OrderItemResponse.fromJson(item as Map<String, dynamic>),
                )
                .toList()
          : null,
      statusHistory: json['statusHistory'] != null
          ? (json['statusHistory'] as List)
                .map(
                  (status) => OrderStatusHistoryResponse.fromJson(
                    status as Map<String, dynamic>,
                  ),
                )
                .toList()
          : null,
      totalItems: json['totalItems'] as int?,
      totalQuantity: json['totalQuantity'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderCode': orderCode,
      'userId': userId,
      'userName': userName,
      'vouchers': vouchers?.map((v) => v.toJson()).toList(),
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'deliveryAddress': deliveryAddress,
      'deliveryMethodName': deliveryMethodName,
      'deliveryDate': deliveryDate,
      'customerNote': customerNote,
      'totalProductAmount': totalProductAmount,
      'shippingFee': shippingFee,
      'discountAmount': discountAmount,
      'tax': tax,
      'totalPayment': totalPayment,
      'loyaltyPoints': loyaltyPoints,
      'rankPoints': rankPoints,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'orderStatus': orderStatus,
      'orderDate': orderDate,
      'orderItems': orderItems?.map((item) => item.toJson()).toList(),
      'statusHistory': statusHistory?.map((status) => status.toJson()).toList(),
      'totalItems': totalItems,
      'totalQuantity': totalQuantity,
    };
  }
}

class VoucherInfo {
  final String voucherId;
  final String voucherCode;
  final double discountApplied;
  final String appliedAt;

  const VoucherInfo({
    required this.voucherId,
    required this.voucherCode,
    required this.discountApplied,
    required this.appliedAt,
  });

  factory VoucherInfo.fromJson(Map<String, dynamic> json) {
    return VoucherInfo(
      voucherId: json['voucherId'] as String,
      voucherCode: json['voucherCode'] as String,
      discountApplied: (json['discountApplied'] as num).toDouble(),
      appliedAt: json['appliedAt'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'voucherId': voucherId,
      'voucherCode': voucherCode,
      'discountApplied': discountApplied,
      'appliedAt': appliedAt,
    };
  }
}

class OrderItemResponse {
  final String id;
  final String productVariantId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double subtotal;
  final String? unit;
  final String? imageUrl;

  const OrderItemResponse({
    required this.id,
    required this.productVariantId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    this.unit,
    this.imageUrl,
  });

  factory OrderItemResponse.fromJson(Map<String, dynamic> json) {
    return OrderItemResponse(
      id: json['id'] as String,
      productVariantId: json['productVariantId'] as String,
      productName: json['productName'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      subtotal: (json['subtotal'] as num).toDouble(),
      unit: json['unit'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productVariantId': productVariantId,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'subtotal': subtotal,
      'unit': unit,
      'imageUrl': imageUrl,
    };
  }
}

class OrderStatusHistoryResponse {
  final String id;
  final String status;
  final String changedAt;
  final String? changedBy;
  final String? note;

  const OrderStatusHistoryResponse({
    required this.id,
    required this.status,
    required this.changedAt,
    this.changedBy,
    this.note,
  });

  factory OrderStatusHistoryResponse.fromJson(Map<String, dynamic> json) {
    return OrderStatusHistoryResponse(
      id: json['id'] as String,
      status: json['status'] as String,
      changedAt: json['changedAt'] as String,
      changedBy: json['changedBy'] as String?,
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'changedAt': changedAt,
      'changedBy': changedBy,
      'note': note,
    };
  }
}
