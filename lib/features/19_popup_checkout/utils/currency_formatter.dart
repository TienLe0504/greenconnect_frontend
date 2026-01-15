/// Utility class để format tiền tệ Việt Nam
class CurrencyFormatter {
  /// Format số tiền theo định dạng Việt Nam (1.000.000 đ)
  ///
  /// Example:
  /// ```dart
  /// CurrencyFormatter.formatVND(1000000) // '1.000.000 đ'
  /// CurrencyFormatter.formatVND(1500000.5) // '1.500.000 đ' (rounded)
  /// ```
  static String formatVND(double amount) {
    // Round to nearest integer
    final roundedAmount = amount.round();

    // Convert to string and split by decimal point
    String amountStr = roundedAmount.toString();

    // Split into integer and decimal parts
    List<String> parts = amountStr.split('.');
    String integerPart = parts[0];

    // Add thousands separator (dấu chấm)
    String formatted = '';
    int count = 0;
    for (int i = integerPart.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        formatted = '.' + formatted;
      }
      formatted = integerPart[i] + formatted;
      count++;
    }

    return '$formatted đ';
  }

  /// Format số tiền với 2 chữ số thập phân (1.000.000,50 đ)
  static String formatVNDWithDecimals(double amount) {
    final roundedAmount = (amount * 100).round() / 100;

    // Split into integer and decimal
    String amountStr = roundedAmount.toStringAsFixed(2);
    List<String> parts = amountStr.split('.');
    String integerPart = parts[0];
    String decimalPart = parts[1];

    // Add thousands separator to integer part
    String formatted = '';
    int count = 0;
    for (int i = integerPart.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        formatted = '.' + formatted;
      }
      formatted = integerPart[i] + formatted;
      count++;
    }

    return '$formatted,$decimalPart đ';
  }

  /// Format số tiền ngắn gọn (1M, 1.5M, etc.)
  /// Dùng khi không gian hạn chế
  static String formatVNDShort(double amount) {
    if (amount >= 1000000) {
      final millions = amount / 1000000;
      return '${millions.toStringAsFixed(1)}M đ';
    } else if (amount >= 1000) {
      final thousands = amount / 1000;
      return '${thousands.toStringAsFixed(1)}K đ';
    } else {
      return '${amount.toStringAsFixed(0)} đ';
    }
  }

  /// Format tiền với dấu phân cách nhưng không có đồng (dùng trong text giải thích)
  /// Example: "Thêm 50.000 để được free shipping"
  static String formatNumberVN(double amount) {
    final roundedAmount = amount.round();
    String amountStr = roundedAmount.toString();

    String formatted = '';
    int count = 0;
    for (int i = amountStr.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        formatted = '.' + formatted;
      }
      formatted = amountStr[i] + formatted;
      count++;
    }

    return formatted;
  }
}
