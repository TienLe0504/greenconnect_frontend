// Theme cho Mobile Platform
// Giữ nguyên theme gốc, chỉ thêm customization cho mobile
import 'package:flutter/material.dart';
import 'app_theme.dart';

class MobileTheme {
  MobileTheme._();

  static ThemeData get lightTheme {
    // ✅ Giữ nguyên theme gốc, không thay đổi màu sắc
    return AppTheme.lightTheme;
  }

  static ThemeData get darkTheme {
    return AppTheme.darkTheme;
  }
}
