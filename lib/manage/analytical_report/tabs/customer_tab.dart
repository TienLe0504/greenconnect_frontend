// 👥 Customer Tab - Phân tích Khách hàng
// Tab 3: Khu vực + VIP Customers + Retention từ API

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/analytical_report_models.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/vip_customer_models.dart';
import 'package:green_connect/BLoCPattern/blocs/vip_customers/vip_customers_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/vip_customers/vip_customers_repository.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

import '../widgets/report_card_widget.dart';
import '../dialogs/vip_customers_dialog.dart';

class CustomerTab extends StatelessWidget {
  final CustomerResponse? customerData;
  final bool isLoading;
  final String dateRangeLabel;

  const CustomerTab({
    Key? key,
    required this.customerData,
    required this.isLoading,
    required this.dateRangeLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingSkeleton();
    }

    if (customerData == null) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ==================== ROW 1: PIE CHART + NEW CUSTOMER RATE ====================
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _buildCustomersByRegion()),
              const SizedBox(width: 20),
              Expanded(flex: 2, child: _buildNewCustomerRate()),
            ],
          ),
          const SizedBox(height: 24),

          // ==================== VIP CUSTOMERS ====================
          _buildVipCustomers(),
        ],
      ),
    );
  }

  // ==================== CUSTOMERS BY REGION ====================

  Widget _buildCustomersByRegion() {
    final regions = customerData?.customersByRegion ?? [];

    if (regions.isEmpty) {
      return ReportCardWidget(
        title: '🗺️ Phân bổ Khách hàng theo Khu vực',
        subtitle: dateRangeLabel,
        child: const SizedBox(
          height: 280,
          child: Center(child: Text('Chưa có dữ liệu')),
        ),
      );
    }

    final totalCustomers = regions.fold<int>(0, (sum, r) => sum + r.count);

    return ReportCardWidget(
      title: '🗺️ Phân bổ Khách hàng theo Khu vực',
      subtitle:
          'Tổng: ${NumberFormat('#,###').format(totalCustomers)} khách mua hàng thời gian này',
      child: SizedBox(
        height: 280,
        child: Row(
          children: [
            // Pie Chart
            Expanded(
              flex: 3,
              child: PieChart(
                PieChartData(
                  sections: regions.map((region) {
                    return PieChartSectionData(
                      value: region.count.toDouble(),
                      title: '${region.percentage.toStringAsFixed(1)}%',
                      color: _getRegionColor(region.province),
                      radius: 80,
                      titleStyle: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),

            // Legend
            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: regions.map((region) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _getRegionColor(region.province),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            region.province,
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          NumberFormat('#,###').format(region.count),
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRegionColor(String region) {
    // Danh sách màu sắc đa dạng cho pie chart
    final colorPalette = [
      const Color(0xFF4CAF50), // Green
      const Color(0xFF2196F3), // Blue
      const Color(0xFFFF9800), // Orange
      const Color(0xFF9C27B0), // Purple
      const Color(0xFFE91E63), // Pink
      const Color(0xFF00BCD4), // Cyan
      const Color(0xFFFF5722), // Deep Orange
      const Color(0xFF607D8B), // Blue Grey
      const Color(0xFF8BC34A), // Light Green
      const Color(0xFFFFC107), // Amber
    ];

    // Map cố định cho các tỉnh thành chính
    final predefinedColors = {
      'TP.HCM': colorPalette[0],
      'TP. HCM': colorPalette[0],
      'Hồ Chí Minh': colorPalette[0],
      'Hà Nội': colorPalette[1],
      'Đà Nẵng': colorPalette[2],
      'Cần Thơ': colorPalette[3],
      'Hải Phòng': colorPalette[4],
      'Đồng Nai': colorPalette[5],
      'Bình Dương': colorPalette[6],
      'Khác': colorPalette[7],
    };

    // Nếu có trong map cố định, dùng màu đó
    if (predefinedColors.containsKey(region)) {
      return predefinedColors[region]!;
    }

    // Nếu không, tạo màu dựa trên hash của tên tỉnh để đảm bảo consistent
    final hash = region.hashCode;
    return colorPalette[hash.abs() % colorPalette.length];
  }

  // ==================== CUSTOMER RETENTION ====================

  Widget _buildNewCustomerRate() {
    if (customerData == null) {
      return ReportCardWidget(
        title: '👤 Khách hàng mới',
        subtitle: dateRangeLabel,
        child: const SizedBox(
          height: 280,
          child: Center(child: Text('Chưa có dữ liệu')),
        ),
      );
    }

    return ReportCardWidget(
      title: '👤 Khách hàng mới',
      subtitle: 'Tỷ lệ & Số lượng',
      child: SizedBox(
        height: 280,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // New Customer Rate Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AdminColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminColors.info.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AdminColors.info,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person_add_alt_outlined,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${customerData!.newCustomerRate.toStringAsFixed(1)}%',
                    style: GoogleFonts.montserrat(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: AdminColors.info,
                    ),
                  ),
                  Text(
                    'Tỷ lệ Khách mới',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                  Text(
                    '(So với tổng khách trong hệ thống)',
                    style: GoogleFonts.montserrat(
                      fontSize: 9,
                      color: AdminColors.textHint,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${NumberFormat('#,###').format(customerData!.newCustomerCount)} khách hàng',
                    style: GoogleFonts.montserrat(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Đăng ký mới trong kỳ này',
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== VIP CUSTOMERS ====================

  Widget _buildVipCustomers() {
    final vipCustomers = customerData?.vipCustomers ?? [];

    if (vipCustomers.isEmpty) {
      return ReportCardWidget(
        title: '👑 Top Khách hàng VIP',
        subtitle: 'Theo tổng chi tiêu',
        trailing: Builder(builder: (context) => _buildViewAllButton(context)),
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

    return ReportCardWidget(
      title: '👑 Top ${vipCustomers.length} Khách hàng VIP',
      subtitle: 'Khách hàng có giá trị cao',
      trailing: Builder(builder: (context) => _buildViewAllButton(context)),
      child: Column(
        children: vipCustomers.asMap().entries.map((entry) {
          final index = entry.key;
          final customer = entry.value;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AdminColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AdminColors.border),
            ),
            child: Row(
              children: [
                // Ranking
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _getRankingColor(index),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Customer info
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AdminColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.email_outlined,
                            size: 12,
                            color: AdminColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              customer.email,
                              style: GoogleFonts.montserrat(
                                fontSize: 11,
                                color: AdminColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Stats
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        currencyFormat.format(customer.totalSpent),
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AdminColors.success,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 12,
                            color: AdminColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${customer.orderCount} đơn',
                            style: GoogleFonts.montserrat(
                              fontSize: 11,
                              color: AdminColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.star, size: 12, color: Colors.amber),
                          Text(
                            customer.averageRating.toStringAsFixed(1),
                            style: GoogleFonts.montserrat(
                              fontSize: 11,
                              color: AdminColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getRankingColor(int index) {
    switch (index) {
      case 0:
        return const Color(0xFFFFD700); // Gold
      case 1:
        return const Color(0xFFC0C0C0); // Silver
      case 2:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return AdminColors.primary;
    }
  }

  // ==================== VIEW ALL BUTTON ====================

  Widget _buildViewAllButton(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _showVipCustomersDialog(context),
      icon: const Icon(Icons.open_in_full, size: 16),
      label: Text(
        'Xem tất cả',
        style: GoogleFonts.montserrat(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: TextButton.styleFrom(
        foregroundColor: AdminColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  void _showVipCustomersDialog(BuildContext context) {
    // Parse dateRangeLabel to determine preset
    // Example: "7 ngày gần nhất", "30 ngày gần nhất", "Tùy chỉnh: 2024-01-01 đến 2024-12-31"
    DateRangePreset preset = DateRangePreset.thirtyDays;
    String? startDate;
    String? endDate;

    if (dateRangeLabel.contains('7 ngày')) {
      preset = DateRangePreset.sevenDays;
    } else if (dateRangeLabel.contains('30 ngày')) {
      preset = DateRangePreset.thirtyDays;
    } else if (dateRangeLabel.contains('90 ngày')) {
      preset = DateRangePreset.ninetyDays;
    } else if (dateRangeLabel.contains('Năm nay')) {
      preset = DateRangePreset.thisYear;
    } else if (dateRangeLabel.contains('Tùy chỉnh')) {
      preset = DateRangePreset.custom;
      // Try to parse dates from label if available
      // This is optional - dialog will show date picker anyway
    }

    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider(
        create: (_) =>
            VipCustomersCubit(repository: VipCustomersRepositoryImpl()),
        child: VipCustomersDialog(
          initialPreset: preset,
          initialStartDate: startDate,
          initialEndDate: endDate,
        ),
      ),
    );
  }

  // ==================== LOADING & EMPTY STATE ====================

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildSkeletonCard(height: 280)),
              const SizedBox(width: 20),
              Expanded(child: _buildSkeletonCard(height: 280)),
            ],
          ),
          const SizedBox(height: 24),
          _buildSkeletonCard(height: 300),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard({required double height}) {
    return Container(
      height: height,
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
            Icons.people_outline,
            size: 80,
            color: AdminColors.border.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có dữ liệu khách hàng',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
