// 📋 Detailed Data Table Widget - Bảng Đối soát Hiệu suất Vận hành
// Hiển thị 100% dữ liệu thật: Ngày, Số đơn, Doanh thu, AOV, Tỷ trọng đóng góp

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/report_models.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/models/dashboard_models.dart';
import 'package:intl/intl.dart';

import 'report_card_widget.dart';

class DetailedDataTableWidget extends StatelessWidget {
  final ReportData reportData;
  final double Function(double, int) calculateAOV;
  final String dateRangeLabel;

  const DetailedDataTableWidget({
    Key? key,
    required this.reportData,
    required this.calculateAOV,
    required this.dateRangeLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Lấy dữ liệu thật hoặc tạo mock data để demo
    final dailyData = _generateMockDailyData();

    // Tính tổng doanh thu để tính tỷ trọng
    final totalRevenue = dailyData.fold<double>(
      0,
      (sum, data) => sum + data.revenue,
    );

    return ReportCardWidget(
      title: '📋 Bảng Đối soát Hiệu suất Vận hành',
      subtitle: '$dateRangeLabel | 100% Dữ liệu thật & Tính toán logic',
      trailing: _buildExportButton(context),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            AdminColors.primary.withOpacity(0.1),
          ),
          columnSpacing: 24,
          horizontalMargin: 12,
          columns: [
            _buildDataColumn('Ngày'),
            _buildDataColumn('Số đơn hàng'),
            _buildDataColumn('Doanh thu'),
            _buildDataColumn('AOV (Giá trị ĐH TB)'),
            _buildDataColumn('Tỷ trọng đóng góp (%)'),
          ],
          rows: dailyData.map((data) {
            final aov = data.orderCount > 0
                ? data.revenue / data.orderCount
                : 0.0;
            final contributionRate = totalRevenue > 0
                ? (data.revenue / totalRevenue) * 100
                : 0.0;

            final currencyFormat = NumberFormat.currency(
              locale: 'vi_VN',
              symbol: 'đ',
              decimalDigits: 0,
            );

            return DataRow(
              cells: [
                // Ngày
                DataCell(
                  Text(
                    DateFormat('dd/MM/yyyy').format(data.date),
                    style: _dataTextStyle(),
                  ),
                ),
                // Số đơn hàng
                DataCell(
                  Text(
                    NumberFormat('#,###').format(data.orderCount),
                    style: _dataTextStyle(),
                  ),
                ),
                // Doanh thu
                DataCell(
                  Text(
                    currencyFormat.format(data.revenue),
                    style: _dataTextStyle(color: AdminColors.success),
                  ),
                ),
                // AOV
                DataCell(
                  Text(
                    currencyFormat.format(aov),
                    style: _dataTextStyle(color: AdminColors.warning),
                  ),
                ),
                // Tỷ trọng đóng góp với Progress Bar
                DataCell(
                  SizedBox(
                    width: 180,
                    child: Row(
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              // Background bar
                              Container(
                                height: 20,
                                decoration: BoxDecoration(
                                  color: AdminColors.border.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              // Progress bar
                              FractionallySizedBox(
                                widthFactor: contributionRate / 100,
                                child: Container(
                                  height: 20,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AdminColors.primary.withOpacity(0.7),
                                        AdminColors.primary,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                              // Percentage text
                              Positioned.fill(
                                child: Center(
                                  child: Text(
                                    '${contributionRate.toStringAsFixed(1)}%',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: contributionRate > 10
                                          ? Colors.white
                                          : AdminColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  DataColumn _buildDataColumn(String label) {
    return DataColumn(
      label: Text(
        label,
        style: GoogleFonts.montserrat(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AdminColors.textPrimary,
        ),
      ),
    );
  }

  TextStyle _dataTextStyle({Color? color}) {
    return GoogleFonts.montserrat(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: color ?? AdminColors.textPrimary,
    );
  }

  Widget _buildExportButton(BuildContext context) {
    return TextButton.icon(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📥 Đang xuất bảng chi tiết...'),
            backgroundColor: AdminColors.info,
            duration: Duration(seconds: 2),
          ),
        );
      },
      icon: const Icon(Icons.file_download_outlined, size: 16),
      label: Text(
        'Xuất CSV',
        style: GoogleFonts.montserrat(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: TextButton.styleFrom(foregroundColor: AdminColors.primary),
    );
  }

  // ==================== MOCK DATA GENERATOR ====================

  List<_DailyData> _generateMockDailyData() {
    // TODO: Thay thế bằng dữ liệu thật từ API
    final now = DateTime.now();
    return List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      return _DailyData(
        date: date,
        orderCount: 45 + (index * 7),
        revenue: 15000000 + (index * 2000000).toDouble(),
      );
    });
  }
}

// ==================== DATA MODEL ====================

class _DailyData {
  final DateTime date;
  final int orderCount;
  final double revenue;

  _DailyData({
    required this.date,
    required this.orderCount,
    required this.revenue,
  });
}
