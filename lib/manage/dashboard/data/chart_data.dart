import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Mock data for charts
class ChartData {
  // Revenue data for 30 days (Line Chart)
  static List<FlSpot> getRevenueData() {
    return [
      const FlSpot(1, 15.5),
      const FlSpot(2, 18.2),
      const FlSpot(3, 22.1),
      const FlSpot(4, 19.8),
      const FlSpot(5, 25.3),
      const FlSpot(6, 28.5),
      const FlSpot(7, 26.2),
      const FlSpot(8, 32.1),
      const FlSpot(9, 29.8),
      const FlSpot(10, 35.2),
      const FlSpot(11, 38.5),
      const FlSpot(12, 36.2),
      const FlSpot(13, 41.1),
      const FlSpot(14, 39.8),
      const FlSpot(15, 45.3),
      const FlSpot(16, 48.5),
      const FlSpot(17, 46.2),
      const FlSpot(18, 52.1),
      const FlSpot(19, 50.8),
      const FlSpot(20, 55.2),
      const FlSpot(21, 58.5),
      const FlSpot(22, 56.2),
      const FlSpot(23, 62.1),
      const FlSpot(24, 60.8),
      const FlSpot(25, 65.3),
      const FlSpot(26, 68.5),
      const FlSpot(27, 66.2),
      const FlSpot(28, 72.1),
      const FlSpot(29, 70.8),
      const FlSpot(30, 75.2),
    ];
  }

  // Top 5 products data (Bar Chart)
  static List<BarChartGroupData> getTopProductsData() {
    return [
      BarChartGroupData(
        x: 0,
        barRods: [
          BarChartRodData(toY: 85, color: const Color(0xFF27AE60), width: 16),
        ],
      ),
      BarChartGroupData(
        x: 1,
        barRods: [
          BarChartRodData(toY: 72, color: const Color(0xFF3B82F6), width: 16),
        ],
      ),
      BarChartGroupData(
        x: 2,
        barRods: [
          BarChartRodData(toY: 68, color: const Color(0xFF10B981), width: 16),
        ],
      ),
      BarChartGroupData(
        x: 3,
        barRods: [
          BarChartRodData(toY: 55, color: const Color(0xFFF59E0B), width: 16),
        ],
      ),
      BarChartGroupData(
        x: 4,
        barRods: [
          BarChartRodData(toY: 48, color: const Color(0xFFEF4444), width: 16),
        ],
      ),
    ];
  }

  // Top products names
  static const List<String> topProductNames = [
    'Rau cải xoăn',
    'Cà chua tươi',
    'Khoai tây',
    'Hành tây',
    'Cà rốt',
  ];

  // Order status data (Pie Chart)
  static List<PieChartSectionData> getOrderStatusData() {
    return [
      PieChartSectionData(
        color: const Color(0xFF27AE60),
        value: 45,
        title: 'Hoàn thành\n45%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: const Color(0xFF3B82F6),
        value: 25,
        title: 'Đang giao\n25%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: const Color(0xFFF59E0B),
        value: 20,
        title: 'Chờ duyệt\n20%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: const Color(0xFFEF4444),
        value: 10,
        title: 'Hủy\n10%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];
  }
}
