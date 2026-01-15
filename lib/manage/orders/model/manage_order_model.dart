// lib/manage/orders/models/order_models.dart

// Dựa trên bảng: history_order_status
class HistoryOrderStatus {
  final String id;
  final String orderId;
  final String status;
  final String? note;
  final DateTime updatedTime;

  HistoryOrderStatus({
    required this.id,
    required this.orderId,
    required this.status,
    this.note,
    required this.updatedTime,
  });
}

// Dựa trên bảng: order_details
class OrderDetail {
  final String id;
  final String orderId;
  final String productVariantId;
  final int quantity;
  final String? productName;
  final String? productImageUrl;
  final String? unit;
  final double sellingPricePerUnit;

  OrderDetail({
    required this.id,
    required this.orderId,
    required this.productVariantId,
    required this.quantity,
    this.productName,
    this.productImageUrl,
    this.unit,
    required this.sellingPricePerUnit,
  });
}

// Dựa trên bảng: orders
class Order {
  final String id;
  final String userId; // ID khách hàng
  final String orderCode; // Mã đơn hàng (DH2025...)
  final String? recipientName; // Tên người nhận
  final String? recipientPhone;
  final String? deliveryAddressSnapshot; // Địa chỉ (lưu trữ lúc đặt)
  final double totalProductAmount; // Tổng tiền sản phẩm
  final double shippingFee;
  final double discountAmount;
  final double totalPayment; // Tổng tiền cuối
  final String paymentMethod; // ENUM: COD, VNPAY
  final String paymentStatus; // ENUM: CHUA_THANH_TOAN, DA_THANH_TOAN, THAT_BAI
  final String
  orderStatus; // ENUM: DANG_CHO, DA_XAC_NHAN, DANG_GIAO, DA_GIAO, DA_HUY...
  final DateTime orderDate;

  // Dữ liệu chi tiết (sẽ dùng ở trang detail)
  final List<OrderDetail> details;
  final List<HistoryOrderStatus> history;

  Order({
    required this.id,
    required this.userId,
    required this.orderCode,
    this.recipientName,
    this.recipientPhone,
    this.deliveryAddressSnapshot,
    required this.totalProductAmount,
    required this.shippingFee,
    required this.discountAmount,
    required this.totalPayment,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    required this.orderDate,
    this.details = const [],
    this.history = const [],
  });
}
