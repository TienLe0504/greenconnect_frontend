// Theme chung cho cả Web và Mobile
// Giữ nguyên màu sắc ban đầu của dự án
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ✅ Giữ nguyên theme gốc từ main.dart ban đầu
  static ThemeData get lightTheme {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      useMaterial3: true,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    );
  }
}
