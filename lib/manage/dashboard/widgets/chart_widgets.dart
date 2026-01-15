import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/manage/dashboard/data/chart_data.dart';

/// Revenue Line Chart Widget
class RevenueLineChart extends StatelessWidget {
  const RevenueLineChart({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: AdminColors.border, strokeWidth: 1);
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 5,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(
                    color: AdminColors.textHint,
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}M',
                  style: const TextStyle(
                    color: AdminColors.textHint,
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            left: BorderSide(color: AdminColors.border, width: 1),
            bottom: BorderSide(color: AdminColors.border, width: 1),
          ),
        ),
        minX: 0,
        maxX: 30,
        minY: 0,
        maxY: 80,
        lineBarsData: [
          LineChartBarData(
            spots: ChartData.getRevenueData(),
            isCurved: true,
            gradient: const LinearGradient(
              colors: [AdminColors.primary, AdminColors.success],
            ),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: AdminColors.primary,
                  strokeWidth: 2,
                  strokeColor: AdminColors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AdminColors.primary.withOpacity(0.3),
                  AdminColors.primary.withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Top Products Bar Chart Widget
class TopProductsBarChart extends StatelessWidget {
  const TopProductsBarChart({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: 100,
              barTouchData: BarTouchData(enabled: true),
              titlesData: FlTitlesData(
                show: true,
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 35,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toInt().toString(),
                        style: const TextStyle(
                          color: AdminColors.textHint,
                          fontSize: 10,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < ChartData.topProductNames.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            ChartData.topProductNames[index],
                            style: const TextStyle(
                              color: AdminColors.textHint,
                              fontSize: 10,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawHorizontalLine: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) {
                  return FlLine(color: AdminColors.border, strokeWidth: 1);
                },
              ),
              borderData: FlBorderData(
                show: true,
                border: Border(
                  left: BorderSide(color: AdminColors.border, width: 1),
                  bottom: BorderSide(color: AdminColors.border, width: 1),
                ),
              ),
              barGroups: ChartData.getTopProductsData(),
            ),
          ),
        ),
      ],
    );
  }
}

/// Order Status Pie Chart Widget
class OrderStatusPieChart extends StatefulWidget {
  const OrderStatusPieChart({Key? key}) : super(key: key);

  @override
  State<OrderStatusPieChart> createState() => _OrderStatusPieChartState();
}

class _OrderStatusPieChartState extends State<OrderStatusPieChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return PieChart(
      PieChartData(
        pieTouchData: PieTouchData(
          touchCallback: (FlTouchEvent event, pieTouchResponse) {
            setState(() {
              if (pieTouchResponse == null ||
                  pieTouchResponse.touchedSection == null) {
                touchedIndex = -1;
                return;
              }
              touchedIndex =
                  pieTouchResponse.touchedSection!.touchedSectionIndex;
            });
          },
        ),
        sectionsSpace: 0,
        centerSpaceRadius: 40,
        sections: ChartData.getOrderStatusData().asMap().entries.map((entry) {
          final isTouched = entry.key == touchedIndex;
          final shadow = isTouched ? 8.0 : 2.0;

          return PieChartSectionData(
            color: entry.value.color,
            value: entry.value.value,
            title: entry.value.title,
            radius: 80 + shadow,
            titleStyle: entry.value.titleStyle,
          );
        }).toList(),
      ),
    );
  }
}
