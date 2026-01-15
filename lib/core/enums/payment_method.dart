/// 💳 Payment Method Enum
///
/// Các phương thức thanh toán được hỗ trợ:
/// - COD: Cash on Delivery (Tiền mặt khi nhận hàng)
/// - VNPAY: Thanh toán online qua VNPAY
enum PaymentMethod {
  cod(
    'COD',
    'Tiền mặt khi nhận hàng',
    'Thanh toán bằng tiền mặt khi nhận hàng',
  ),
  vnpay('VNPAY', 'Thanh toán VNPAY', 'Thanh toán online qua cổng VNPAY');

  const PaymentMethod(this.value, this.displayName, this.description);

  /// Giá trị backend (COD, VNPAY)
  final String value;

  /// Tên hiển thị UI
  final String displayName;

  /// Mô tả chi tiết
  final String description;

  /// Chuyển từ string sang enum
  static PaymentMethod fromString(String value) {
    switch (value.toUpperCase()) {
      case 'COD':
        return PaymentMethod.cod;
      case 'VNPAY':
        return PaymentMethod.vnpay;
      default:
        return PaymentMethod.cod; // Default
    }
  }

  /// Chuyển từ enum sang string
  String toBackendValue() => value;

  /// Lấy icon tương ứng
  String get icon {
    switch (this) {
      case PaymentMethod.cod:
        return '💵'; // Cash icon
      case PaymentMethod.vnpay:
        return '💳'; // Card icon
    }
  }
}
