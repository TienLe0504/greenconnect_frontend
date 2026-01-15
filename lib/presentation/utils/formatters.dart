// Formatters utility

import 'package:intl/intl.dart';

/// Formats a number as Vietnamese currency
/// Example: 1000000 → "1.000.000đ"
String formatVietnameseCurrency(double price) {
  final formatter = NumberFormat('#,###', 'vi_VN');
  final formatted = formatter.format(price.round());
  return '${formatted}đ';
}

/// Formats a date to Vietnamese format
/// Example: 2025-01-10 → "10/01/2025"
String formatVietnameseDate(DateTime date) {
  return DateFormat('dd/MM/yyyy').format(date);
}

/// Formats a date with time to Vietnamese format
/// Example: 2025-01-10 14:30 → "10/01/2025 14:30"
String formatVietnameseDateTime(DateTime date) {
  return DateFormat('dd/MM/yyyy HH:mm').format(date);
}
