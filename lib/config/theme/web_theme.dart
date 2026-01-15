// Theme cho Web Platform
// Giữ nguyên theme gốc ban đầu
import 'package:flutter/material.dart';
import 'app_theme.dart';

class WebTheme {
  WebTheme._();

  static ThemeData get lightTheme {
    // ✅ Giữ nguyên theme gốc, không thay đổi màu sắc
    return AppTheme.lightTheme;
  }

  static ThemeData get darkTheme {
    return AppTheme.darkTheme;
  }
}
