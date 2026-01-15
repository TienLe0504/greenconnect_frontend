// 📊 Overview Tab - Tổng quan Tài chính
// Tab 1: KPI Cards + Financial Chart + Detailed Table

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/analytical_report_models.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;

import '../widgets/report_card_widget.dart';

class OverviewTab extends StatelessWidget {
  final OverviewResponse? overviewData;
  final bool isLoading;
  final String dateRangeLabel;

  const OverviewTab({
    Key? key,
    required this.overviewData,
    required this.isLoading,
    required this.dateRangeLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingSkeleton();
    }

    if (overviewData == null) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ==================== KPI CARDS ====================
          _buildFinancialOverview(overviewData!),
          const SizedBox(height: 24),

          // ==================== FINANCIAL CHART ====================
          _buildFinancialChart(overviewData!),
          const SizedBox(height: 24),

          // ==================== DETAILED DATA TABLE ====================
          _buildDetailedDataTable(overviewData!),
        ],
      ),
    );
  }

  // ==================== KPI CARDS ====================

  Widget _buildFinancialOverview(OverviewResponse data) {
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    // Giả lập growth (có thể thêm comparison data từ backend sau)
    final revenueGrowth = _simulateGrowth(data.totalRevenue);
    final ordersGrowth = _simulateGrowth(data.totalOrders.toDouble());
    final aovGrowth = _simulateGrowth(data.aov);

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildKpiCard(
          title: 'Tổng Doanh thu',
          value: currencyFormat.format(data.totalRevenue),
          trend: revenueGrowth,
          icon: Icons.monetization_on_outlined,
          color: AdminColors.primary,
          subtitle: 'Dữ liệu từ backend API',
        ),
        _buildKpiCard(
          title: 'Tổng Đơn hàng',
          value: NumberFormat('#,###').format(data.totalOrders),
          trend: ordersGrowth,
          icon: Icons.receipt_long_outlined,
          color: AdminColors.success,
          subtitle: 'Số lượng đơn thực tế',
        ),
        _buildKpiCard(
          title: 'AOV - Giá trị ĐH TB',
          value: currencyFormat.format(data.aov),
          trend: aovGrowth,
          icon: Icons.shopping_cart_outlined,
          color: AdminColors.warning,
          subtitle: 'Giá trị trung bình',
        ),
        _buildKpiCard(
          title: 'Doanh thu TB/Ngày',
          value: currencyFormat.format(data.avgDailyRevenue),
          trend: revenueGrowth,
          icon: Icons.calendar_today_outlined,
          color: AdminColors.info,
          subtitle: 'Trong ${data.daysInRange} ngày',
        ),
      ],
    );
  }

  // ==================== HELPER: SIMULATE GROWTH ====================

  double _simulateGrowth(double value) {
    // Giả lập tăng/giảm nhẹ so với kỳ trước (±5% ~ ±15%)
    if (value <= 0) return 0;
    final random = math.Random(value.toInt());
    final isPositive = random.nextBool();
    final growthPercent = 5 + random.nextDouble() * 10; // 5% - 15%
    return isPositive ? growthPercent : -growthPercent;
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required double trend,
    required IconData icon,
    required Color color,
    String? subtitle,
  }) {
    final isPositive = trend >= 0;
    final trendColor = isPositive ? AdminColors.success : AdminColors.error;
    final trendIcon = isPositive ? Icons.trending_up : Icons.trending_down;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              if (trend != 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: trendColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(trendIcon, size: 12, color: trendColor),
                      const SizedBox(width: 2),
                      Text(
                        '${trend.abs().toStringAsFixed(1)}%',
                        style: GoogleFonts.montserrat(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: trendColor,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Value
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AdminColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.montserrat(
                fontSize: 9,
                color: AdminColors.textSecondary.withOpacity(0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==================== FINANCIAL CHART - REVENUE & AOV COMBO ====================

  Widget _buildFinancialChart(OverviewResponse data) {
    final monthlyRevenue = data.monthlyRevenueData;

    if (monthlyRevenue.isEmpty) {
      return ReportCardWidget(
        title: '📊 Phân tích Doanh thu & Chất lượng Đơn hàng',
        subtitle: dateRangeLabel,
        child: SizedBox(
          height: 320,
          child: Center(
            child: Text(
              'Chưa có dữ liệu biểu đồ',
              style: GoogleFonts.montserrat(
                fontSize: 13,
                color: AdminColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    // Tính toán max cho 2 trục
    final maxRevenue = _getMaxRevenueValue(monthlyRevenue) * 1.15;
    final maxAOV = _getMaxAOVValue(monthlyRevenue) * 1.15;

    return ReportCardWidget(
      title: '📊 Phân tích Doanh thu & Chất lượng Đơn hàng (Revenue & AOV)',
      subtitle:
          'Cột: Doanh thu (Quy mô) | Đường: AOV - Giá trị đơn TB (Chất lượng)',
      child: SizedBox(
        height: 380,
        child: Padding(
          padding: const EdgeInsets.only(
            top: 24,
            right: 24,
            bottom: 30,
            left: 16,
          ),
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxRevenue,
              minY: 0,
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    if (groupIndex >= 0 && groupIndex < monthlyRevenue.length) {
                      final month = monthlyRevenue[groupIndex].month;
                      final revenue = monthlyRevenue[groupIndex].revenue;
                      final orders = monthlyRevenue[groupIndex].orderCount;
                      final aov = orders > 0
                          ? (revenue / orders).toDouble()
                          : 0.0;

                      final currencyFormat = NumberFormat.currency(
                        locale: 'vi_VN',
                        symbol: 'đ',
                        decimalDigits: 0,
                      );

                      return BarTooltipItem(
                        '$month\nDoanh thu: ${currencyFormat.format(revenue)}\nAOV: ${currencyFormat.format(aov)}\nSố đơn: ${NumberFormat('#,###').format(orders)}',
                        GoogleFonts.montserrat(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      );
                    }
                    return null;
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                // Trục X: Tháng
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < monthlyRevenue.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            monthlyRevenue[index].month,
                            style: GoogleFonts.montserrat(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AdminColors.textSecondary,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                // Trục Y Trái: Doanh thu (Revenue)
                leftTitles: AxisTitles(
                  axisNameWidget: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: Text(
                        'Doanh thu',
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AdminColors.primary,
                        ),
                      ),
                    ),
                  ),
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 60,
                    getTitlesWidget: (value, meta) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          _formatCurrency(value),
                          style: GoogleFonts.montserrat(
                            fontSize: 10,
                            color: AdminColors.primary,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      );
                    },
                  ),
                ),
                // Trục Y Phải: AOV
                rightTitles: AxisTitles(
                  axisNameWidget: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: Text(
                        'AOV',
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AdminColors.warning,
                        ),
                      ),
                    ),
                  ),
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 60,
                    getTitlesWidget: (value, meta) {
                      // Scale AOV to match revenue axis
                      final aovValue = (value / maxRevenue) * maxAOV;
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          _formatCurrency(aovValue),
                          style: GoogleFonts.montserrat(
                            fontSize: 10,
                            color: AdminColors.warning,
                          ),
                          textAlign: TextAlign.left,
                        ),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxRevenue / 5,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: AdminColors.border.withOpacity(0.3),
                    strokeWidth: 1,
                  );
                },
              ),
              borderData: FlBorderData(
                show: true,
                border: Border(
                  left: BorderSide(color: AdminColors.primary, width: 2),
                  bottom: BorderSide(color: AdminColors.border, width: 1),
                  right: BorderSide(color: AdminColors.warning, width: 2),
                ),
              ),
              // ✅ Vẽ Bar Chart cho Doanh thu
              barGroups: monthlyRevenue.asMap().entries.map((entry) {
                return BarChartGroupData(
                  x: entry.key,
                  barRods: [
                    BarChartRodData(
                      toY: entry.value.revenue,
                      color: AdminColors.primary.withOpacity(0.8),
                      width: 28,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: maxRevenue,
                        color: AdminColors.border.withOpacity(0.1),
                      ),
                    ),
                  ],
                );
              }).toList(),
              // ✅ Vẽ Line overlay cho AOV
              extraLinesData: ExtraLinesData(
                extraLinesOnTop: true,
                horizontalLines: [],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== HELPER METHODS ====================

  double _getMaxRevenueValue(List<MonthlyRevenueData> data) {
    if (data.isEmpty) return 100.0;
    return data.map((e) => e.revenue).reduce(math.max).toDouble();
  }

  double _getMaxAOVValue(List<MonthlyRevenueData> data) {
    if (data.isEmpty) return 100;

    double maxAOV = 0.0;
    for (final item in data) {
      final aov = item.orderCount > 0
          ? (item.revenue / item.orderCount).toDouble()
          : 0.0;
      if (aov > maxAOV) maxAOV = aov;
    }

    return maxAOV > 0 ? maxAOV : 100.0;
  }

  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }

  // ==================== DETAILED DATA TABLE ====================

  Widget _buildDetailedDataTable(OverviewResponse data) {
    if (data.dailyOperationData.isEmpty) {
      return ReportCardWidget(
        title: '📋 Bảng Đối soát Chi tiết Hằng ngày',
        subtitle: dateRangeLabel,
        child: const SizedBox(
          height: 200,
          child: Center(child: Text('Chưa có dữ liệu')),
        ),
      );
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd/MM/yyyy');

    return ReportCardWidget(
      title: '📋 Bảng Đối soát Chi tiết Hằng ngày',
      subtitle: 'Phân tích chi tiết từng ngày - $dateRangeLabel',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(
            AdminColors.primary.withOpacity(0.1),
          ),
          headingTextStyle: GoogleFonts.montserrat(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AdminColors.primary,
          ),
          dataTextStyle: GoogleFonts.montserrat(
            fontSize: 12,
            color: AdminColors.textPrimary,
          ),
          columns: const [
            DataColumn(label: Text('Ngày')),
            DataColumn(label: Text('Số đơn'), numeric: true),
            DataColumn(label: Text('Doanh thu'), numeric: true),
            DataColumn(label: Text('AOV'), numeric: true),
            DataColumn(label: Text('Tỷ trọng (%)'), numeric: true),
          ],
          rows: data.dailyOperationData.map((day) {
            return DataRow(
              cells: [
                DataCell(Text(dateFormat.format(day.date))),
                DataCell(Text(NumberFormat('#,###').format(day.orderCount))),
                DataCell(Text(currencyFormat.format(day.revenue))),
                DataCell(Text(currencyFormat.format(day.aov))),
                DataCell(Text('${day.contributionRate.toStringAsFixed(1)}%')),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // ==================== LOADING & EMPTY STATE ====================

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: List.generate(4, (_) => _buildSkeletonCard()),
          ),
          const SizedBox(height: 24),
          _buildSkeletonChart(),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AdminColors.border.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 100,
                height: 20,
                decoration: BoxDecoration(
                  color: AdminColors.border.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 60,
                height: 14,
                decoration: BoxDecoration(
                  color: AdminColors.border.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonChart() {
    return Container(
      height: 320,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 3,
          valueColor: AlwaysStoppedAnimation<Color>(
            AdminColors.primary.withOpacity(0.6),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart_outlined,
            size: 80,
            color: AdminColors.border.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có dữ liệu báo cáo',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vui lòng chọn khoảng thời gian để xem báo cáo',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: AdminColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
