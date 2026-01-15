// lib/core/utils/currency_formatter.dart

import 'package:intl/intl.dart';

/// Utility class để format tiền tệ Việt Nam
///
/// Định dạng chuẩn: 100.000.000 đ (dấu chấm phân cách hàng nghìn, không có khoảng trắng thừa)
class CurrencyFormatter {
  // Private constructor để prevent instantiation
  CurrencyFormatter._();

  /// Format số thành định dạng tiền Việt Nam đầy đủ
  ///
  /// Example:
  /// ```dart
  /// formatFullVietnameseCurrency(100000000) // "100.000.000 đ"
  /// formatFullVietnameseCurrency(12300000) // "12.300.000 đ"
  /// formatFullVietnameseCurrency(1490) // "1.490 đ"
  /// ```
  static String formatFullVietnameseCurrency(double amount) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    final formattedAmount = formatter.format(amount);
    // Thay dấu phẩy thành dấu chấm (theo chuẩn Việt Nam)
    final vietnameseFormat = formattedAmount.replaceAll(',', '.');
    return '$vietnameseFormat đ';
  }

  /// Format số thành định dạng tiền Việt Nam rút gọn (cho số lớn)
  ///
  /// Example:
  /// ```dart
  /// formatCompactVietnameseCurrency(100000000) // "100 triệu"
  /// formatCompactVietnameseCurrency(1500000) // "1,5 triệu"
  /// formatCompactVietnameseCurrency(25000) // "25 nghìn"
  /// ```
  static String formatCompactVietnameseCurrency(double amount) {
    if (amount >= 1000000000) {
      // Tỷ
      final billions = amount / 1000000000;
      return '${_formatDecimal(billions)} tỷ';
    } else if (amount >= 1000000) {
      // Triệu
      final millions = amount / 1000000;
      return '${_formatDecimal(millions)} triệu';
    } else if (amount >= 1000) {
      // Nghìn
      final thousands = amount / 1000;
      return '${_formatDecimal(thousands)} nghìn';
    } else {
      // Dưới 1000 - hiển thị đầy đủ
      return '${amount.toStringAsFixed(0)} đ';
    }
  }

  /// Format số thập phân, loại bỏ .0 nếu là số nguyên
  static String _formatDecimal(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }

  /// Format giá gốc và giá giảm (cho display product)
  ///
  /// Returns: Map với 'current' và 'original' (nếu có discount)
  static Map<String, String> formatProductPrice({
    required double originalPrice,
    double? discountPrice,
  }) {
    final hasDiscount = discountPrice != null && discountPrice < originalPrice;

    if (hasDiscount) {
      return {
        'current': formatFullVietnameseCurrency(discountPrice),
        'original': formatFullVietnameseCurrency(originalPrice),
      };
    } else {
      return {'current': formatFullVietnameseCurrency(originalPrice)};
    }
  }

  /// Format tổng tiền giỏ hàng với highlight
  ///
  /// Example:
  /// ```dart
  /// formatCartTotal(150000000) // "150.000.000 đ"
  /// ```
  static String formatCartTotal(double total) {
    return formatFullVietnameseCurrency(total);
  }

  /// Parse string tiền Việt Nam về double
  ///
  /// Example:
  /// ```dart
  /// parseVietnameseCurrency("100.000.000 đ") // 100000000.0
  /// parseVietnameseCurrency("12.300.000") // 12300000.0
  /// ```
  static double parseVietnameseCurrency(String currencyString) {
    // Remove "đ" và khoảng trắng
    String cleanString = currencyString.replaceAll('đ', '').trim();
    // Remove dấu chấm
    cleanString = cleanString.replaceAll('.', '');
    // Parse to double
    return double.tryParse(cleanString) ?? 0.0;
  }

  /// Format discount percentage
  ///
  /// Example:
  /// ```dart
  /// formatDiscountPercentage(100000, 80000) // "-20%"
  /// ```
  static String formatDiscountPercentage(
    double originalPrice,
    double discountPrice,
  ) {
    if (discountPrice >= originalPrice) return '';
    final percentage = ((originalPrice - discountPrice) / originalPrice * 100)
        .round();
    return '-$percentage%';
  }

  /// Format savings (số tiền tiết kiệm được)
  ///
  /// Example:
  /// ```dart
  /// formatSavings(100000, 80000) // "Tiết kiệm 20.000 đ"
  /// ```
  static String formatSavings(double originalPrice, double discountPrice) {
    if (discountPrice >= originalPrice) return '';
    final savings = originalPrice - discountPrice;
    return 'Tiết kiệm ${formatFullVietnameseCurrency(savings)}';
  }
}
