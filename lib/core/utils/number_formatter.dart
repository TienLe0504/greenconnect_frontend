/// Format tiền Việt Nam theo chuẩn: 1.000.000đ
class NumberFormatter {
  /// Format số thành tiền Việt Nam
  /// Ví dụ: 1000000 → 1.000.000đ
  static String formatVND(num value) {
    final formatter = RegExp(r'(\d)(?=(\d{3})+(?!\d))');
    final numStr = value.toStringAsFixed(0);
    return numStr.replaceAllMapped(formatter, (Match m) => '${m[1]}.') + 'đ';
  }

  /// Format số với k (nghìn) hoặc M (triệu)
  /// Ví dụ: 1000000 → 1.0M đ (cho display nhỏ gọn)
  static String formatCompact(num value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M đ';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K đ';
    } else {
      return '${value.toStringAsFixed(0)} đ';
    }
  }

  /// Format số thường (có dấu phân cách)
  /// Ví dụ: 1000000 → 1.000.000
  static String formatNumber(num value) {
    final formatter = RegExp(r'(\d)(?=(\d{3})+(?!\d))');
    final numStr = value.toStringAsFixed(0);
    return numStr.replaceAllMapped(formatter, (Match m) => '${m[1]}.');
  }

  /// Format phần trăm
  /// Ví dụ: 12.5 → +12.5% hoặc -12.5%
  static String formatPercent(num value) {
    if (value > 0) {
      return '+${value.toStringAsFixed(1)}%';
    } else if (value < 0) {
      return '${value.toStringAsFixed(1)}%';
    } else {
      return '0%';
    }
  }
}
