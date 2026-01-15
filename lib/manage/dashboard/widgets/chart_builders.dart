import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/models/dashboard_models.dart';

/// Chart Builders - Các hàm xây dựng biểu đồ với fl_chart

/// Hàm helper để truncate tên
String _truncateName(String name, int maxLength) {
  if (name.length <= maxLength) return name;
  return '${name.substring(0, maxLength)}...';
}

/// Hàm helper để parse color từ hex string
Color _parseColor(String hexColor) {
  hexColor = hexColor.replaceAll('#', '');
  if (hexColor.length == 6) {
    hexColor = 'FF$hexColor';
  }
  return Color(int.parse(hexColor, radix: 16));
}

// ✅ Line Chart - Doanh thu 30 ngày
Widget buildRevenueChart({RevenueChartData? data}) {
  // Tạo spots từ data API hoặc dùng mock data
  final List<FlSpot> spots;
  double maxY = 100;

  if (data != null && data.dailyRevenues.isNotEmpty) {
    // Chuyển đổi data API thành FlSpot
    spots = data.dailyRevenues.asMap().entries.map((entry) {
      final revenue = entry.value.revenue / 1000000; // Convert sang triệu
      return FlSpot(entry.key.toDouble(), revenue);
    }).toList();
    // Tính maxY từ dữ liệu thực
    maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.2;
    if (maxY < 1) maxY = 100; // Fallback nếu data quá nhỏ
  } else {
    // Mock data nếu không có data từ API
    spots = [
      FlSpot(0, 20),
      FlSpot(1, 25),
      FlSpot(2, 18),
      FlSpot(3, 35),
      FlSpot(4, 30),
      FlSpot(5, 42),
      FlSpot(6, 38),
      FlSpot(7, 45),
      FlSpot(8, 40),
      FlSpot(9, 50),
      FlSpot(10, 55),
      FlSpot(11, 52),
      FlSpot(12, 60),
      FlSpot(13, 58),
      FlSpot(14, 65),
      FlSpot(15, 62),
      FlSpot(16, 70),
      FlSpot(17, 68),
      FlSpot(18, 75),
      FlSpot(19, 72),
      FlSpot(20, 78),
      FlSpot(21, 80),
      FlSpot(22, 82),
      FlSpot(23, 85),
      FlSpot(24, 83),
      FlSpot(25, 88),
      FlSpot(26, 90),
      FlSpot(27, 92),
      FlSpot(28, 95),
      FlSpot(29, 98),
    ];
  }

  return LineChart(
    LineChartData(
      gridData: FlGridData(
        show: true,
        drawHorizontalLine: true,
        drawVerticalLine: false,
        horizontalInterval: maxY / 5,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: AdminColors.border.withOpacity(0.3),
            strokeWidth: 0.8,
          );
        },
      ),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 5,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: const TextStyle(
                  color: AdminColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: maxY / 5,
            getTitlesWidget: (value, meta) {
              return Text(
                '${value.toInt()}M',
                style: const TextStyle(
                  color: AdminColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border(
          bottom: BorderSide(color: AdminColors.border, width: 1),
          left: BorderSide(color: AdminColors.border, width: 1),
        ),
      ),
      minX: 0,
      maxX: spots.length > 1 ? (spots.length - 1).toDouble() : 29,
      minY: 0,
      maxY: maxY,
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: AdminColors.primary,
          barWidth: 2.5,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: AdminColors.primary.withOpacity(0.1),
          ),
        ),
      ],
    ),
  );
}

// ✅ Bar Chart - Top 5 sản phẩm
Widget buildTopProductsChart({TopProductsData? data}) {
  // Lấy danh sách sản phẩm từ API hoặc dùng mock
  final List<String> productNames;
  final List<double> quantities;
  double maxY = 120;

  if (data != null && data.products.isNotEmpty) {
    productNames = data.products
        .take(5)
        .map((p) => _truncateName(p.productName, 10))
        .toList();
    quantities = data.products
        .take(5)
        .map((p) => p.quantitySold.toDouble())
        .toList();
    maxY = quantities.reduce((a, b) => a > b ? a : b) * 1.2;
    if (maxY < 1) maxY = 120;
  } else {
    productNames = ['Rau cải', 'Cà chua', 'Dưa leo', 'Hành', 'Tỏi'];
    quantities = [95, 87, 72, 68, 52];
  }

  final colors = [
    AdminColors.primary,
    AdminColors.success,
    AdminColors.warning,
    AdminColors.info,
    AdminColors.error,
  ];

  return BarChart(
    BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxY,
      barTouchData: BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (group) => AdminColors.textPrimary,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          tooltipMargin: 8,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final name = groupIndex < productNames.length
                ? productNames[groupIndex]
                : '';
            return BarTooltipItem(
              '$name: ${rod.toY.toInt()} bán',
              const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            );
          },
        ),
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              final idx = value.toInt();
              if (idx >= 0 && idx < productNames.length) {
                return Transform.rotate(
                  angle: -0.5,
                  child: Text(
                    productNames[idx],
                    style: const TextStyle(
                      color: AdminColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 35,
            interval: maxY / 5,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: const TextStyle(
                  color: AdminColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border(
          bottom: BorderSide(color: AdminColors.border, width: 1),
          left: BorderSide(color: AdminColors.border, width: 1),
        ),
      ),
      barGroups: List.generate(quantities.length, (i) {
        return BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: quantities[i],
              color: colors[i % colors.length],
              width: 16,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ],
        );
      }),
    ),
  );
}

// ✅ Pie Chart - Trạng thái đơn hàng (với Legend bên ngoài)
Widget buildOrderStatusChart({OrderStatusChartData? data}) {
  // Prepare data for chart and legend
  final List<_LegendItem> legendItems;
  final List<PieChartSectionData> sections;

  if (data != null && data.statusCounts.isNotEmpty) {
    legendItems = data.statusCounts.map((status) {
      return _LegendItem(
        color: _parseColor(status.color),
        label: status.statusLabel,
        percentage: status.percentage,
      );
    }).toList();

    sections = data.statusCounts.map((status) {
      return PieChartSectionData(
        color: _parseColor(status.color),
        value: status.percentage,
        title: '${status.percentage.toStringAsFixed(0)}%',
        radius: 55,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  } else {
    // Mock data
    legendItems = [
      _LegendItem(
        color: AdminColors.success,
        label: 'Hoàn thành',
        percentage: 45,
      ),
      _LegendItem(
        color: AdminColors.primary,
        label: 'Đang xử lý',
        percentage: 30,
      ),
      _LegendItem(color: AdminColors.warning, label: 'Chờ gửi', percentage: 15),
      _LegendItem(color: AdminColors.error, label: 'Hủy', percentage: 10),
    ];

    sections = legendItems.map((item) {
      return PieChartSectionData(
        color: item.color,
        value: item.percentage,
        title: '${item.percentage.toStringAsFixed(0)}%',
        radius: 55,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  return Row(
    children: [
      // Pie Chart
      Expanded(
        flex: 3,
        child: PieChart(
          PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 40,
            sections: sections,
          ),
        ),
      ),
      const SizedBox(width: 16),
      // Legend
      Expanded(
        flex: 2,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: legendItems.map((item) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: item.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AdminColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${item.percentage.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    ],
  );
}

// Helper class for Legend items
class _LegendItem {
  final Color color;
  final String label;
  final double percentage;

  _LegendItem({
    required this.color,
    required this.label,
    required this.percentage,
  });
}

// ✅ Bar Chart - Top 5 danh mục nổi bật
Widget buildTopCategoriesChart({TopCategoriesData? data}) {
  final List<String> categoryNames;
  final List<double> values;
  double maxY = 100;

  if (data != null && data.categories.isNotEmpty) {
    categoryNames = data.categories
        .take(5)
        .map((c) => _truncateName(c.categoryName, 10))
        .toList();
    values = data.categories
        .take(5)
        .map((c) => c.quantitySold.toDouble())
        .toList();
    maxY = values.reduce((a, b) => a > b ? a : b) * 1.2;
    if (maxY < 1) maxY = 100;
  } else {
    categoryNames = ['Rau củ', 'Trái cây', 'Thịt', 'Hải sản', 'Gia vị'];
    values = [85, 72, 65, 58, 45];
  }

  final colors = [
    const Color(0xFF4CAF50),
    const Color(0xFFFF9800),
    const Color(0xFFF44336),
    const Color(0xFF2196F3),
    const Color(0xFF9C27B0),
  ];

  return BarChart(
    BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxY,
      barTouchData: BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (group) => AdminColors.white,
          tooltipRoundedRadius: 8,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final name = groupIndex < categoryNames.length
                ? categoryNames[groupIndex]
                : '';
            return BarTooltipItem(
              '$name: ${rod.toY.toInt()} sản phẩm',
              const TextStyle(
                color: AdminColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            );
          },
        ),
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              final idx = value.toInt();
              if (idx >= 0 && idx < categoryNames.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    categoryNames[idx],
                    style: const TextStyle(
                      color: AdminColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: maxY / 4,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: const TextStyle(
                  color: AdminColors.textSecondary,
                  fontSize: 11,
                ),
              );
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: maxY / 4,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: AdminColors.border.withOpacity(0.3),
            strokeWidth: 1,
          );
        },
      ),
      borderData: FlBorderData(show: false),
      barGroups: List.generate(values.length, (i) {
        return BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: values[i],
              color: colors[i % colors.length],
              width: 20,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ],
        );
      }),
    ),
  );
}

// ✅ Bar Chart - Top 5 nhà cung cấp
Widget buildTopSuppliersChart({TopSuppliersData? data}) {
  final List<String> supplierNames;
  final List<double> values;
  double maxY = 100;

  if (data != null && data.suppliers.isNotEmpty) {
    supplierNames = data.suppliers
        .take(5)
        .map((s) => _truncateName(s.supplierName, 10))
        .toList();
    values = data.suppliers
        .take(5)
        .map((s) => s.quantitySold.toDouble())
        .toList();
    maxY = values.reduce((a, b) => a > b ? a : b) * 1.2;
    if (maxY < 1) maxY = 100;
  } else {
    supplierNames = [
      'Đà Lạt\nFarm',
      'Vietgap',
      'Organic\nVN',
      'Fresh\nGarden',
      'Mekong\nDelta',
    ];
    values = [92, 78, 65, 54, 42];
  }

  final gradients = [
    const LinearGradient(
      colors: [Color(0xFF66BB6A), Color(0xFF43A047)],
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
    ),
    const LinearGradient(
      colors: [Color(0xFF42A5F5), Color(0xFF1E88E5)],
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
    ),
    const LinearGradient(
      colors: [Color(0xFFAB47BC), Color(0xFF8E24AA)],
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
    ),
    const LinearGradient(
      colors: [Color(0xFFFFB74D), Color(0xFFFFA726)],
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
    ),
    const LinearGradient(
      colors: [Color(0xFFEF5350), Color(0xFFE53935)],
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
    ),
  ];

  return BarChart(
    BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxY,
      barTouchData: BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (group) => AdminColors.white,
          tooltipRoundedRadius: 8,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final name = groupIndex < supplierNames.length
                ? supplierNames[groupIndex].replaceAll('\n', ' ')
                : '';
            return BarTooltipItem(
              '$name: ${rod.toY.toInt()} đơn',
              const TextStyle(
                color: AdminColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            );
          },
        ),
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 50,
            getTitlesWidget: (value, meta) {
              final idx = value.toInt();
              if (idx >= 0 && idx < supplierNames.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    supplierNames[idx],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AdminColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: maxY / 4,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: const TextStyle(
                  color: AdminColors.textSecondary,
                  fontSize: 11,
                ),
              );
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: maxY / 4,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: AdminColors.border.withOpacity(0.3),
            strokeWidth: 1,
          );
        },
      ),
      borderData: FlBorderData(show: false),
      barGroups: List.generate(values.length, (i) {
        return BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: values[i],
              gradient: gradients[i % gradients.length],
              width: 18,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ],
        );
      }),
    ),
  );
}
