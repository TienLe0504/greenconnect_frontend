import 'package:flutter/material.dart';

/// Admin Panel Color Scheme
class AdminColors {
  // ✅ Màu chính - Xanh lá (Brand color)
  static const Color primary = Color(0xFF27AE60);
  static const Color primaryDark = Color(0xFF1E8449);
  static const Color primaryLight = Color(0xFFD5F4E6);
  static const Color primaryVeryLight = Color(0xFFF0F8F5);

  // ✅ Màu phụ - Trắng/Xám (Neutral)
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF9FAFB); // Nền chính
  static const Color surface = Color(0xFFF3F4F6); // Surface nhẹ
  static const Color border = Color(0xFFE5E7EB); // Border/divider
  static const Color disabled = Color(0xFFD1D5DB); // Disabled state
  static const Color hover = Color(0xFFF5F5F5); // Hover state

  // ✅ Màu sidebar
  static const Color sidebarBg = Color(0xFF1F2937); // Xám đen
  static const Color sidebarText = Color(0xFFD1D5DB); // Xám nhạt
  static const Color sidebarTextActive = Color(0xFFFFFFFF); // Trắng
  static const Color sidebarItemHover = Color(0xFF374151); // Xám
  static const Color sidebarItemActive = Color(0xFF27AE60); // Xanh lá

  // ✅ Màu text
  static const Color textPrimary = Color(0xFF1F2937); // Text chính (xám đen)
  static const Color textSecondary = Color(0xFF6B7280); // Text phụ (xám)
  static const Color textHint = Color(0xFF9CA3AF); // Hint text (xám nhạt)
  static const Color textInverse = Color(0xFFFFFFFF); // Text inverse

  // ✅ Màu trạng thái
  static const Color success = Color(0xFF10B981); // Thành công (xanh)
  static const Color warning = Color(0xFFF59E0B); // Cảnh báo (cam)
  static const Color error = Color(0xFFEF4444); // Lỗi (đỏ)
  static const Color info = Color(0xFF3B82F6); // Thông tin (xanh dương)

  // ✅ Màu đặc biệt
  static const Color discount = Color(0xFFFF6B6B); // Giảm giá (đỏ)
  static const Color premium = Color(0xFFFFD700); // Premium (vàng)
  static const Color rating = Color(0xFFFFC107); // Rating (vàng)
  static const Color neutral = Color(0xFF9CA3AF); // Neutral (xám)

  // ✅ Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF27AE60), Color(0xFF1E8449)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFF9FAFB), Color(0xFFF3F4F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ✅ Shadow
  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x0F000000), blurRadius: 10, offset: Offset(0, 4)),
  ];

  static const List<BoxShadow> elevatedShadow = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 15, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> hoverShadow = [
    BoxShadow(color: Color(0x20000000), blurRadius: 20, offset: Offset(0, 10)),
  ];
}
