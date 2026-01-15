// lib/manage/reports/screens/manage_report_screen.dart

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/dashboard_cubit.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/dashboard_state.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/dashboard_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/models/dashboard_models.dart';
import 'package:green_connect/BLoCPattern/core/reports/report_cubit.dart';
import 'package:green_connect/BLoCPattern/core/reports/report_state.dart';
import 'package:green_connect/BLoCPattern/core/reports/report_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/report_models.dart';
import 'package:green_connect/manage/dashboard/widgets/chart_builders.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:green_connect/manage/manage_report/services/report_excel_export_service.dart';

// ==================== MOCK DATA MODELS ====================
class MockReportData {
  // Doanh thu theo tháng (so sánh năm nay vs năm trước)
  static List<MonthlyRevenueComparison> get monthlyRevenueComparison => [
    MonthlyRevenueComparison('T1', 45000000, 38000000),
    MonthlyRevenueComparison('T2', 52000000, 42000000),
    MonthlyRevenueComparison('T3', 48000000, 45000000),
    MonthlyRevenueComparison('T4', 61000000, 48000000),
    MonthlyRevenueComparison('T5', 55000000, 51000000),
    MonthlyRevenueComparison('T6', 67000000, 54000000),
    MonthlyRevenueComparison('T7', 72000000, 58000000),
    MonthlyRevenueComparison('T8', 68000000, 62000000),
    MonthlyRevenueComparison('T9', 75000000, 65000000),
    MonthlyRevenueComparison('T10', 82000000, 70000000),
    MonthlyRevenueComparison('T11', 88000000, 75000000),
    MonthlyRevenueComparison('T12', 95000000, 80000000),
  ];

  // Đơn hàng theo giờ trong tuần (Heatmap data)
  static List<List<int>> get ordersByHourAndDay => [
    // Thứ 2 -> CN, 24 giờ
    [
      2,
      1,
      0,
      0,
      0,
      1,
      3,
      8,
      15,
      22,
      25,
      28,
      35,
      30,
      25,
      22,
      20,
      25,
      30,
      28,
      22,
      15,
      8,
      4,
    ], // T2
    [
      1,
      0,
      0,
      0,
      0,
      2,
      4,
      10,
      18,
      25,
      28,
      32,
      38,
      35,
      28,
      25,
      22,
      28,
      32,
      30,
      25,
      18,
      10,
      5,
    ], // T3
    [
      2,
      1,
      0,
      0,
      0,
      1,
      5,
      12,
      20,
      28,
      32,
      35,
      40,
      38,
      32,
      28,
      25,
      30,
      35,
      32,
      28,
      20,
      12,
      6,
    ], // T4
    [
      1,
      0,
      0,
      0,
      0,
      2,
      4,
      10,
      18,
      25,
      30,
      33,
      38,
      35,
      30,
      26,
      23,
      28,
      33,
      30,
      25,
      18,
      10,
      5,
    ], // T5
    [
      3,
      2,
      1,
      0,
      0,
      2,
      5,
      12,
      22,
      30,
      35,
      40,
      45,
      42,
      38,
      32,
      28,
      35,
      40,
      38,
      32,
      22,
      15,
      8,
    ], // T6
    [
      5,
      3,
      2,
      1,
      0,
      2,
      6,
      15,
      28,
      38,
      45,
      52,
      58,
      55,
      48,
      42,
      38,
      45,
      52,
      48,
      42,
      30,
      20,
      12,
    ], // T7
    [
      4,
      2,
      1,
      0,
      0,
      1,
      5,
      12,
      22,
      32,
      40,
      48,
      52,
      50,
      45,
      40,
      35,
      42,
      48,
      45,
      38,
      28,
      18,
      10,
    ], // CN
  ];

  // Phân bổ khách hàng theo khu vực
  static List<CustomerRegion> get customersByRegion => [
    CustomerRegion('TP.HCM', 3500, 45.5),
    CustomerRegion('Hà Nội', 2200, 28.6),
    CustomerRegion('Đà Nẵng', 800, 10.4),
    CustomerRegion('Cần Thơ', 450, 5.8),
    CustomerRegion('Khác', 750, 9.7),
  ];

  // Mục tiêu kinh doanh
  static List<BusinessTarget> get businessTargets => [
    BusinessTarget('Doanh thu', 808000000, 1000000000, AdminColors.primary),
    BusinessTarget('Đơn hàng', 1250, 1500, AdminColors.success),
    BusinessTarget('Khách mới', 320, 500, AdminColors.info),
    BusinessTarget('Đánh giá 5⭐', 85, 100, AdminColors.warning),
  ];

  // Top khách hàng VIP
  static List<VipCustomer> get vipCustomers => [
    VipCustomer('Nguyễn Văn A', 'nguyenvana@email.com', 15200000, 28, 4.9),
    VipCustomer('Trần Thị B', 'tranthib@email.com', 12800000, 24, 4.8),
    VipCustomer('Lê Văn C', 'levanc@email.com', 10500000, 20, 4.7),
    VipCustomer('Phạm Thị D', 'phamthid@email.com', 9200000, 18, 4.9),
    VipCustomer('Hoàng Văn E', 'hoangvane@email.com', 8100000, 15, 4.6),
  ];

  // Xu hướng đơn hàng 7 ngày
  static List<double> get orderTrend7Days => [45, 52, 48, 61, 55, 72, 68];
  static List<double> get revenueTrend7Days => [
    15.2,
    18.5,
    16.8,
    22.1,
    19.5,
    25.8,
    24.2,
  ];

  // Tỷ lệ khách quay lại
  static double get customerRetentionRate => 68.5;
  static double get newVsReturning => 0.32; // 32% khách mới
}

class MonthlyRevenueComparison {
  final String month;
  final double thisYear;
  final double lastYear;

  MonthlyRevenueComparison(this.month, this.thisYear, this.lastYear);
}

class CustomerRegion {
  final String region;
  final int count;
  final double percentage;

  CustomerRegion(this.region, this.count, this.percentage);
}

class BusinessTarget {
  final String name;
  final double current;
  final double target;
  final Color color;

  BusinessTarget(this.name, this.current, this.target, this.color);

  double get percentage => (current / target * 100).clamp(0, 100);
}

class VipCustomer {
  final String name;
  final String email;
  final double totalSpent;
  final int orderCount;
  final double rating;

  VipCustomer(
    this.name,
    this.email,
    this.totalSpent,
    this.orderCount,
    this.rating,
  );
}

class ManageReportScreen extends StatefulWidget {
  const ManageReportScreen({Key? key}) : super(key: key);

  @override
  State<ManageReportScreen> createState() => _ManageReportScreenState();
}

class _ManageReportScreenState extends State<ManageReportScreen> {
  // Preset time ranges
  String _selectedPreset =
      '30days'; // 7days, 30days, 90days, thisMonth, lastMonth, custom
  DateTimeRange _customDateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );

  // Loading state cho nút xuất Excel
  bool _isExportingExcel = false;

  // Service xuất Excel
  final ReportExcelExportService _excelExportService =
      ReportExcelExportService();

  // ✅ Cubit instances - giữ reference để không bị tạo lại
  late final DashboardCubit _dashboardCubit;
  late final ReportCubit _reportCubit;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Khởi tạo Cubit một lần duy nhất
    _dashboardCubit = DashboardCubit(repository: DashboardRepositoryImpl());
    _reportCubit = ReportCubit(repository: ReportRepositoryImpl());
  }

  @override
  void dispose() {
    _dashboardCubit.close();
    _reportCubit.close();
    super.dispose();
  }

  /// Load dữ liệu ban đầu với thời gian mặc định
  void _initializeData() {
    if (_isInitialized) return;
    _isInitialized = true;

    final dateRange = _effectiveDateRange;
    final days = dateRange.end.difference(dateRange.start).inDays;

    // Load Dashboard data với thời gian mặc định
    _dashboardCubit.refreshDataWithDateRange(
      revenueDays: days,
      startDate: dateRange.start,
      endDate: dateRange.end,
    );

    // Load Report data với thời gian mặc định
    _reportCubit.loadAllData(
      startDate: dateRange.start,
      endDate: dateRange.end,
    );
  }

  DateTimeRange get _effectiveDateRange {
    final now = DateTime.now();
    switch (_selectedPreset) {
      case '7days':
        return DateTimeRange(
          start: now.subtract(const Duration(days: 7)),
          end: now,
        );
      case '30days':
        return DateTimeRange(
          start: now.subtract(const Duration(days: 30)),
          end: now,
        );
      case '90days':
        return DateTimeRange(
          start: now.subtract(const Duration(days: 90)),
          end: now,
        );
      case 'thisMonth':
        return DateTimeRange(start: DateTime(now.year, now.month, 1), end: now);
      case 'lastMonth':
        final lastMonth = DateTime(now.year, now.month - 1, 1);
        final lastDayOfLastMonth = DateTime(now.year, now.month, 0);
        return DateTimeRange(start: lastMonth, end: lastDayOfLastMonth);
      case 'thisYear':
        return DateTimeRange(start: DateTime(now.year, 1, 1), end: now);
      case 'custom':
      default:
        return _customDateRange;
    }
  }

  // Hiển thị popup chọn ngày đơn giản
  Future<void> _showDateRangePickerDialog(BuildContext context) async {
    final result = await showDateRangePicker(
      context: context,
      initialDateRange: _customDateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('vi', 'VN'),
      helpText: 'Chọn khoảng thời gian',
      cancelText: 'Hủy',
      confirmText: 'Áp dụng',
      saveText: 'Lưu',
      errorFormatText: 'Định dạng không hợp lệ',
      errorInvalidText: 'Ngày không hợp lệ',
      errorInvalidRangeText: 'Khoảng thời gian không hợp lệ',
      fieldStartHintText: 'Từ ngày',
      fieldEndHintText: 'Đến ngày',
      fieldStartLabelText: 'Ngày bắt đầu',
      fieldEndLabelText: 'Ngày kết thúc',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AdminColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AdminColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (result != null) {
      setState(() {
        _customDateRange = result;
        _selectedPreset = 'custom';
      });
      // Reload data with new custom date range
      _reloadDataWithDateRange(context);
    }
  }

  // Reload data when date range changes
  void _reloadDataWithDateRange(BuildContext context) {
    final dateRange = _effectiveDateRange;
    final days = dateRange.end.difference(dateRange.start).inDays;

    print(
      '[ManageReportScreen] 🔄 Reloading data with $days days: ${dateRange.start} - ${dateRange.end}',
    );

    // Reload Dashboard data với tham số thời gian - sử dụng instance trực tiếp
    _dashboardCubit.refreshDataWithDateRange(
      revenueDays: days,
      startDate: dateRange.start,
      endDate: dateRange.end,
    );

    // Reload Report data với tham số thời gian - sử dụng instance trực tiếp
    _reportCubit.refreshData(
      startDate: dateRange.start,
      endDate: dateRange.end,
    );
  }

  // Xuất Excel - sử dụng service mới
  Future<void> _handleExportExcel(
    DashboardData? dashboardData,
    ReportData? reportData,
  ) async {
    if (dashboardData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Không có dữ liệu để xuất báo cáo'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Hiển thị loading
    setState(() {
      _isExportingExcel = true;
    });

    try {
      final success = await _excelExportService.exportFullReport(
        dashboardData: dashboardData,
        reportData: reportData,
        dateRange: _effectiveDateRange,
      );

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Xuất báo cáo Excel thành công!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Có lỗi khi xuất báo cáo Excel'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('[ManageReportScreen] ❌ Lỗi xuất Excel: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      // Tắt loading
      if (mounted) {
        setState(() {
          _isExportingExcel = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Initialize data lần đầu tiên
    _initializeData();

    return MultiBlocProvider(
      providers: [
        BlocProvider<DashboardCubit>.value(value: _dashboardCubit),
        BlocProvider<ReportCubit>.value(value: _reportCubit),
      ],
      child: AdminLayout(
        pageTitle: 'Báo cáo & Thống kê',
        currentRoute: '/manage/reports',
        child: BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, dashboardState) {
            return BlocBuilder<ReportCubit, ReportState>(
              builder: (context, reportState) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header với Date Filter và Actions
                      _buildHeader(context, dashboardState, reportState),
                      const SizedBox(height: 24),

                      // KPI Cards
                      _buildKpiSection(dashboardState),
                      const SizedBox(height: 24),

                      // Charts Grid
                      _buildChartsSection(dashboardState),
                      const SizedBox(height: 24),

                      // NEW: Advanced Charts Section
                      _buildAdvancedChartsSection(reportState),
                      const SizedBox(height: 24),

                      // NEW: Customer Analytics Section
                      _buildCustomerAnalyticsSection(reportState),
                      const SizedBox(height: 24),

                      // NEW: Business Targets Section
                      _buildBusinessTargetsSection(reportState),
                      const SizedBox(height: 24),

                      // NEW: Heatmap Section
                      _buildHeatmapSection(reportState),
                      const SizedBox(height: 24),

                      // NEW: VIP Customers Section
                      _buildVipCustomersSection(reportState),
                      const SizedBox(height: 24),

                      // Data Tables
                      _buildDataTablesSection(dashboardState),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ==================== HEADER ====================
  Widget _buildHeader(
    BuildContext context,
    DashboardState state,
    ReportState reportState,
  ) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    final isLoading = state.isLoading || reportState.isLoading;

    return Container(
      padding: const EdgeInsets.all(20),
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
          // Title Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Báo cáo & Thống kê',
                    style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tổng quan hiệu suất kinh doanh của hệ thống',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ],
              ),
              // Action Buttons
              Row(
                children: [
                  // Nút Tải lại
                  _buildRefreshButton(context, isLoading),
                  const SizedBox(width: 12),
                  // Nút Xuất Excel
                  ElevatedButton.icon(
                    onPressed: isLoading || _isExportingExcel
                        ? null
                        : () =>
                              _handleExportExcel(state.data, reportState.data),
                    icon: _isExportingExcel
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Icon(Icons.download_rounded, size: 18),
                    label: Text(
                      _isExportingExcel ? 'Đang xử lý...' : 'Xuất Excel',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminColors.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: AdminColors.border),
          const SizedBox(height: 16),

          // Date Filter Section
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Khoảng thời gian:',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textPrimary,
                ),
              ),
              // Preset buttons
              _buildPresetButton('7 ngày', '7days'),
              _buildPresetButton('30 ngày', '30days'),
              _buildPresetButton('90 ngày', '90days'),
              _buildPresetButton('Tháng này', 'thisMonth'),
              _buildPresetButton('Tháng trước', 'lastMonth'),
              _buildPresetButton('Năm nay', 'thisYear'),
              // Custom date picker
              OutlinedButton.icon(
                onPressed: () => _showDateRangePickerDialog(context),
                icon: const Icon(Icons.calendar_month_outlined, size: 16),
                label: Text(
                  _selectedPreset == 'custom'
                      ? '${formatter.format(_customDateRange.start)} - ${formatter.format(_customDateRange.end)}'
                      : 'Tùy chọn',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _selectedPreset == 'custom'
                      ? AdminColors.primary
                      : AdminColors.textSecondary,
                  side: BorderSide(
                    color: _selectedPreset == 'custom'
                        ? AdminColors.primary
                        : AdminColors.border,
                    width: _selectedPreset == 'custom' ? 2 : 1,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPresetButton(String label, String value) {
    final isSelected = _selectedPreset == value;
    return OutlinedButton(
      onPressed: () {
        setState(() {
          _selectedPreset = value;
        });
        // Reload data with new date range
        _reloadDataWithDateRange(context);
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? AdminColors.primary : Colors.transparent,
        foregroundColor: isSelected ? Colors.white : AdminColors.textSecondary,
        side: BorderSide(
          color: isSelected ? AdminColors.primary : AdminColors.border,
          width: isSelected ? 2 : 1,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        label,
        style: GoogleFonts.montserrat(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildRefreshButton(BuildContext context, bool isLoading) {
    return OutlinedButton.icon(
      onPressed: isLoading
          ? null
          : () {
              // Refresh both Dashboard and Report data với thời gian hiện tại
              _reloadDataWithDateRange(context);
            },
      icon: isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AdminColors.primary),
              ),
            )
          : const Icon(Icons.refresh_rounded, size: 18),
      label: Text(
        isLoading ? 'Đang tải...' : 'Tải lại',
        style: GoogleFonts.montserrat(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AdminColors.primary,
        side: const BorderSide(color: AdminColors.primary),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // ==================== KPI SECTION ====================
  Widget _buildKpiSection(DashboardState state) {
    if (state.status == DashboardStatus.initial ||
        (state.status == DashboardStatus.loading && state.data == null)) {
      return _buildKpiSkeleton();
    }

    final stats = state.data?.comparisonStats;
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildKpiCardEnhanced(
          title: 'Tổng doanh thu',
          value: stats != null
              ? currencyFormat.format(stats.currentRevenue)
              : '0đ',
          trend: stats?.revenueTrend ?? 0,
          icon: Icons.monetization_on_outlined,
          color: AdminColors.primary,
          sparklineData: MockReportData.revenueTrend7Days,
        ),
        _buildKpiCardEnhanced(
          title: 'Tổng đơn hàng',
          value: stats != null
              ? NumberFormat('#,###').format(stats.currentOrders)
              : '0',
          trend: stats?.ordersTrend ?? 0,
          icon: Icons.shopping_cart_outlined,
          color: AdminColors.success,
          sparklineData: MockReportData.orderTrend7Days,
        ),
        _buildKpiCardEnhanced(
          title: 'Khách hàng mới',
          value: stats != null
              ? NumberFormat('#,###').format(stats.currentNewCustomers)
              : '0',
          trend: stats?.newCustomersTrend ?? 0,
          icon: Icons.person_add_alt_outlined,
          color: AdminColors.info,
          sparklineData: [28, 32, 25, 38, 42, 35, 45],
        ),
        _buildKpiCardEnhanced(
          title: 'Đánh giá TB',
          value: stats != null
              ? '${stats.currentAverageRating.toStringAsFixed(1)} ⭐'
              : '0.0 ⭐',
          trend: stats?.ratingTrend ?? 0,
          icon: Icons.star_outline_rounded,
          color: AdminColors.warning,
          sparklineData: [4.5, 4.6, 4.4, 4.7, 4.8, 4.6, 4.9],
        ),
      ],
    );
  }

  Widget _buildKpiCardEnhanced({
    required String title,
    required String value,
    required double trend,
    required IconData icon,
    required Color color,
    required List<double> sparklineData,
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
          const SizedBox(height: 8),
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
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
          const Spacer(),
          // Sparkline
          SizedBox(height: 30, child: _buildSparkline(sparklineData, color)),
        ],
      ),
    );
  }

  Widget _buildSparkline(List<double> data, Color color) {
    if (data.isEmpty) return const SizedBox.shrink();

    final minVal = data.reduce(math.min);
    final maxVal = data.reduce(math.max);
    final range = maxVal - minVal;

    return CustomPaint(
      size: const Size(double.infinity, 30),
      painter: _SparklinePainter(
        data: data,
        minVal: minVal,
        range: range > 0 ? range : 1,
        color: color,
      ),
    );
  }

  Widget _buildKpiSkeleton() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.8,
      children: List.generate(4, (_) => _buildSkeletonCard()),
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

  // ==================== CHARTS SECTION ====================
  Widget _buildChartsSection(DashboardState state) {
    if (state.status == DashboardStatus.initial ||
        (state.status == DashboardStatus.loading && state.data == null)) {
      return _buildChartsSkeleton();
    }

    return Column(
      children: [
        // Row 1: Revenue Chart (full width)
        _buildReportCard(
          title: 'Biểu đồ doanh thu theo ngày',
          subtitle: _getDateRangeLabel(),
          child: SizedBox(
            height: 300,
            child: buildRevenueChart(data: state.data?.revenueChart),
          ),
        ),
        const SizedBox(height: 20),

        // Row 2: Order Status + Top Products
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildReportCard(
                title: 'Trạng thái đơn hàng',
                subtitle:
                    'Tổng: ${state.data?.orderStatusChart?.totalOrders ?? 0} đơn',
                child: SizedBox(
                  height: 220,
                  child: buildOrderStatusChart(
                    data: state.data?.orderStatusChart,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: _buildReportCard(
                title: 'Top 5 sản phẩm bán chạy',
                subtitle: 'Theo số lượng đã bán',
                child: SizedBox(
                  height: 220,
                  child: buildTopProductsChart(data: state.data?.topProducts),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Row 3: Top Categories + Top Suppliers
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildReportCard(
                title: 'Top danh mục nổi bật',
                subtitle: 'Theo số lượng bán',
                child: SizedBox(
                  height: 220,
                  child: buildTopCategoriesChart(
                    data: state.data?.topCategories,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: _buildReportCard(
                title: 'Top nhà cung cấp',
                subtitle: 'Theo doanh thu',
                child: SizedBox(
                  height: 220,
                  child: buildTopSuppliersChart(data: state.data?.topSuppliers),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Row 4: Revenue Summary Cards
        _buildRevenueSummarySection(state),
        const SizedBox(height: 20),

        // Row 5: Order Analytics
        _buildOrderAnalyticsSection(state),
      ],
    );
  }

  // ==================== REVENUE SUMMARY ====================
  Widget _buildRevenueSummarySection(DashboardState state) {
    final revenueData = state.data?.revenueChart;
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    return _buildReportCard(
      title: 'Tổng quan doanh thu',
      subtitle: _getDateRangeLabel(),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryItem(
              icon: Icons.account_balance_wallet_outlined,
              color: AdminColors.primary,
              label: 'Tổng doanh thu',
              value: currencyFormat.format(revenueData?.totalRevenue ?? 0),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSummaryItem(
              icon: Icons.trending_up_rounded,
              color: AdminColors.success,
              label: 'Doanh thu cao nhất',
              value: currencyFormat.format(revenueData?.maxRevenue ?? 0),
              subValue: revenueData?.maxRevenueDate != null
                  ? 'Ngày ${revenueData!.maxRevenueDate}'
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSummaryItem(
              icon: Icons.analytics_outlined,
              color: AdminColors.info,
              label: 'Doanh thu trung bình/ngày',
              value: currencyFormat.format(revenueData?.averageRevenue ?? 0),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSummaryItem(
              icon: Icons.calendar_today_outlined,
              color: AdminColors.warning,
              label: 'Số ngày thống kê',
              value: '${revenueData?.dailyRevenues.length ?? 0} ngày',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
    String? subValue,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: AdminColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AdminColors.textPrimary,
            ),
          ),
          if (subValue != null) ...[
            const SizedBox(height: 4),
            Text(
              subValue,
              style: GoogleFonts.montserrat(
                fontSize: 11,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==================== ORDER ANALYTICS ====================
  Widget _buildOrderAnalyticsSection(DashboardState state) {
    final orderData = state.data?.orderStatusChart;
    final stats = state.data?.comparisonStats;

    // Tính toán các chỉ số
    final totalOrders = orderData?.totalOrders ?? 0;
    final completedOrders =
        orderData?.statusCounts
            .where(
              (s) =>
                  s.status.toLowerCase().contains('complet') ||
                  s.status.toLowerCase().contains('deliver') ||
                  s.statusLabel.contains('Hoàn thành') ||
                  s.statusLabel.contains('Đã giao'),
            )
            .fold<int>(0, (sum, s) => sum + s.count) ??
        0;
    final cancelledOrders =
        orderData?.statusCounts
            .where(
              (s) =>
                  s.status.toLowerCase().contains('cancel') ||
                  s.statusLabel.contains('Hủy'),
            )
            .fold<int>(0, (sum, s) => sum + s.count) ??
        0;

    final completionRate = totalOrders > 0
        ? (completedOrders / totalOrders * 100)
        : 0.0;
    final cancellationRate = totalOrders > 0
        ? (cancelledOrders / totalOrders * 100)
        : 0.0;

    return _buildReportCard(
      title: 'Phân tích đơn hàng',
      subtitle: 'Hiệu suất xử lý đơn hàng',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildAnalyticsCard(
                  title: 'Tổng đơn hàng',
                  value: NumberFormat('#,###').format(totalOrders),
                  icon: Icons.shopping_bag_outlined,
                  color: AdminColors.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildAnalyticsCard(
                  title: 'Đơn hoàn thành',
                  value: NumberFormat('#,###').format(completedOrders),
                  icon: Icons.check_circle_outline,
                  color: AdminColors.success,
                  subtitle: '${completionRate.toStringAsFixed(1)}% tổng đơn',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildAnalyticsCard(
                  title: 'Đơn bị hủy',
                  value: NumberFormat('#,###').format(cancelledOrders),
                  icon: Icons.cancel_outlined,
                  color: AdminColors.error,
                  subtitle: '${cancellationRate.toStringAsFixed(1)}% tổng đơn',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildAnalyticsCard(
                  title: 'Đơn hàng TB/tuần',
                  value: stats != null
                      ? NumberFormat('#,###').format(stats.currentOrders)
                      : '0',
                  icon: Icons.date_range_outlined,
                  color: AdminColors.info,
                  subtitle: 'Tuần hiện tại',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bars
          _buildProgressSection(orderData),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  color: AdminColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.montserrat(
                fontSize: 11,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressSection(OrderStatusChartData? orderData) {
    if (orderData == null || orderData.statusCounts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Phân bổ trạng thái đơn hàng',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...orderData.statusCounts.map((status) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _parseColor(status.color),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            status.statusLabel,
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${status.count} đơn (${status.percentage.toStringAsFixed(1)}%)',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: status.percentage / 100,
                      backgroundColor: AdminColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _parseColor(status.color),
                      ),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _parseColor(String colorString) {
    try {
      if (colorString.startsWith('#')) {
        return Color(
          int.parse(colorString.substring(1), radix: 16) + 0xFF000000,
        );
      }
      return AdminColors.primary;
    } catch (_) {
      return AdminColors.primary;
    }
  }

  String _getDateRangeLabel() {
    final formatter = DateFormat('dd/MM/yyyy');
    final range = _effectiveDateRange;
    return '${formatter.format(range.start)} - ${formatter.format(range.end)}';
  }

  Widget _buildChartsSkeleton() {
    return Column(
      children: [
        _buildSkeletonChartCard(height: 300),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _buildSkeletonChartCard(height: 260)),
            const SizedBox(width: 20),
            Expanded(child: _buildSkeletonChartCard(height: 260)),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _buildSkeletonChartCard(height: 260)),
            const SizedBox(width: 20),
            Expanded(child: _buildSkeletonChartCard(height: 260)),
          ],
        ),
      ],
    );
  }

  Widget _buildSkeletonChartCard({required double height}) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 150,
            height: 16,
            decoration: BoxDecoration(
              color: AdminColors.border.withOpacity(0.5),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 100,
            height: 12,
            decoration: BoxDecoration(
              color: AdminColors.border.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const Spacer(),
          Center(
            child: Icon(
              Icons.bar_chart_rounded,
              size: 60,
              color: AdminColors.border.withOpacity(0.3),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  // ==================== ADVANCED SKELETON LOADERS ====================
  Widget _buildAdvancedChartsSkeleton() {
    return _buildReportCard(
      title: '📊 So sánh doanh thu theo tháng',
      subtitle: 'Đang tải dữ liệu...',
      child: SizedBox(
        height: 320,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AdminColors.primary.withOpacity(0.6),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Đang tải biểu đồ so sánh...',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  color: AdminColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerAnalyticsSkeleton() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: _buildReportCard(
            title: '🗺️ Phân bổ khách hàng theo khu vực',
            subtitle: 'Đang tải...',
            child: SizedBox(
              height: 280,
              child: _buildLoadingPlaceholder('Đang tải phân bổ khu vực...'),
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          flex: 2,
          child: _buildReportCard(
            title: '🔄 Tỷ lệ khách hàng',
            subtitle: 'Đang tải...',
            child: SizedBox(
              height: 280,
              child: _buildLoadingPlaceholder('Đang tải tỷ lệ...'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBusinessTargetsSkeleton() {
    return _buildReportCard(
      title: '🎯 Mục tiêu kinh doanh',
      subtitle: 'Đang tải tiến độ...',
      child: Column(
        children: List.generate(
          4,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AdminColors.border.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 100,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AdminColors.border.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 150,
                            height: 10,
                            decoration: BoxDecoration(
                              color: AdminColors.border.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: AdminColors.border.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeatmapSkeleton() {
    return _buildReportCard(
      title: '🔥 Biểu đồ nhiệt đơn hàng',
      subtitle: 'Đang tải dữ liệu...',
      child: SizedBox(
        height: 280,
        child: Column(
          children: [
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 24,
                  crossAxisSpacing: 2,
                  mainAxisSpacing: 2,
                ),
                itemCount: 24 * 7,
                itemBuilder: (context, index) => Container(
                  decoration: BoxDecoration(
                    color: AdminColors.border.withOpacity(
                      0.2 + (index % 5) * 0.1,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Đang tải biểu đồ nhiệt...',
              style: GoogleFonts.montserrat(
                fontSize: 11,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVipCustomersSkeleton() {
    return _buildReportCard(
      title: '👑 Khách hàng VIP',
      subtitle: 'Đang tải danh sách...',
      child: Column(
        children: List.generate(
          5,
          (index) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AdminColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AdminColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AdminColors.border.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 120,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AdminColors.border.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 180,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AdminColors.border.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 80,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AdminColors.border.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(
                AdminColors.primary.withOpacity(0.6),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: AdminColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== DATA TABLES SECTION ====================
  Widget _buildDataTablesSection(DashboardState state) {
    if (state.status == DashboardStatus.initial ||
        (state.status == DashboardStatus.loading && state.data == null)) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        // Chi tiết Top Sản phẩm
        _buildReportCard(
          title: 'Chi tiết sản phẩm bán chạy',
          subtitle: 'Top 5 sản phẩm có doanh số cao nhất',
          trailing: _buildExportTableButton('products'),
          child: _buildTopProductsTable(state.data?.topProducts),
        ),
        const SizedBox(height: 20),

        // Chi tiết Top Danh mục
        _buildReportCard(
          title: 'Chi tiết danh mục nổi bật',
          subtitle: 'Hiệu suất theo từng danh mục',
          trailing: _buildExportTableButton('categories'),
          child: _buildTopCategoriesTable(state.data?.topCategories),
        ),
        const SizedBox(height: 20),

        // Chi tiết Top Nhà cung cấp
        _buildReportCard(
          title: 'Chi tiết nhà cung cấp',
          subtitle: 'Doanh thu và sản phẩm theo nhà cung cấp',
          trailing: _buildExportTableButton('suppliers'),
          child: _buildTopSuppliersTable(state.data?.topSuppliers),
        ),
      ],
    );
  }

  Widget _buildExportTableButton(String type) {
    return TextButton.icon(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đang xuất bảng $type...'),
            backgroundColor: AdminColors.info,
            duration: const Duration(seconds: 2),
          ),
        );
      },
      icon: const Icon(Icons.file_download_outlined, size: 16),
      label: Text(
        'Xuất',
        style: GoogleFonts.montserrat(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: TextButton.styleFrom(foregroundColor: AdminColors.primary),
    );
  }

  Widget _buildTopProductsTable(TopProductsData? data) {
    if (data == null || data.products.isEmpty) {
      return _buildEmptyTable('Chưa có dữ liệu sản phẩm');
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    return DataTable(
      headingRowColor: WidgetStateProperty.all(AdminColors.background),
      columnSpacing: 24,
      columns: [
        _buildDataColumn('#'),
        _buildDataColumn('Tên sản phẩm', flex: 2),
        _buildDataColumn('Danh mục'),
        _buildDataColumn('Đã bán', numeric: true),
        _buildDataColumn('Doanh thu', numeric: true),
        _buildDataColumn('Đánh giá', numeric: true),
      ],
      rows: data.products.asMap().entries.map((entry) {
        final index = entry.key;
        final product = entry.value;
        return DataRow(
          cells: [
            DataCell(Text('${index + 1}')),
            DataCell(
              Row(
                children: [
                  if (product.productImage != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        product.productImage!,
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 32,
                          height: 32,
                          color: AdminColors.border,
                          child: const Icon(
                            Icons.image_outlined,
                            size: 16,
                            color: AdminColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AdminColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        size: 16,
                        color: AdminColors.textSecondary,
                      ),
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      product.productName,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            DataCell(Text(product.categoryName)),
            DataCell(
              Text(
                NumberFormat('#,###').format(product.quantitySold),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            DataCell(
              Text(
                currencyFormat.format(product.revenue),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AdminColors.success,
                ),
              ),
            ),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, size: 14, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(product.averageRating.toStringAsFixed(1)),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildTopCategoriesTable(TopCategoriesData? data) {
    if (data == null || data.categories.isEmpty) {
      return _buildEmptyTable('Chưa có dữ liệu danh mục');
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    return DataTable(
      headingRowColor: WidgetStateProperty.all(AdminColors.background),
      columnSpacing: 24,
      columns: [
        _buildDataColumn('#'),
        _buildDataColumn('Danh mục', flex: 2),
        _buildDataColumn('Số SP'),
        _buildDataColumn('Đã bán', numeric: true),
        _buildDataColumn('Doanh thu', numeric: true),
      ],
      rows: data.categories.asMap().entries.map((entry) {
        final index = entry.key;
        final category = entry.value;
        return DataRow(
          cells: [
            DataCell(Text('${index + 1}')),
            DataCell(
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(index).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      Icons.category_outlined,
                      size: 16,
                      color: _getCategoryColor(index),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      category.categoryName,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            DataCell(Text('${category.productCount}')),
            DataCell(
              Text(
                NumberFormat('#,###').format(category.quantitySold),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            DataCell(
              Text(
                currencyFormat.format(category.revenue),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AdminColors.success,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildTopSuppliersTable(TopSuppliersData? data) {
    if (data == null || data.suppliers.isEmpty) {
      return _buildEmptyTable('Chưa có dữ liệu nhà cung cấp');
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    return DataTable(
      headingRowColor: WidgetStateProperty.all(AdminColors.background),
      columnSpacing: 24,
      columns: [
        _buildDataColumn('#'),
        _buildDataColumn('Nhà cung cấp', flex: 2),
        _buildDataColumn('Số SP'),
        _buildDataColumn('Đã bán', numeric: true),
        _buildDataColumn('Doanh thu', numeric: true),
      ],
      rows: data.suppliers.asMap().entries.map((entry) {
        final index = entry.key;
        final supplier = entry.value;
        return DataRow(
          cells: [
            DataCell(Text('${index + 1}')),
            DataCell(
              Row(
                children: [
                  if (supplier.supplierLogo != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        supplier.supplierLogo!,
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildSupplierIcon(index),
                      ),
                    )
                  else
                    _buildSupplierIcon(index),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      supplier.supplierName,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            DataCell(Text('${supplier.productCount}')),
            DataCell(
              Text(
                NumberFormat('#,###').format(supplier.quantitySold),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            DataCell(
              Text(
                currencyFormat.format(supplier.revenue),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AdminColors.success,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildSupplierIcon(int index) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: _getSupplierColor(index).withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(
        Icons.store_outlined,
        size: 16,
        color: _getSupplierColor(index),
      ),
    );
  }

  DataColumn _buildDataColumn(
    String label, {
    bool numeric = false,
    int flex = 1,
  }) {
    return DataColumn(
      numeric: numeric,
      label: Text(
        label,
        style: GoogleFonts.montserrat(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AdminColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildEmptyTable(String message) {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 48,
              color: AdminColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(int index) {
    const colors = [
      Color(0xFF4CAF50),
      Color(0xFFFF9800),
      Color(0xFFF44336),
      Color(0xFF2196F3),
      Color(0xFF9C27B0),
    ];
    return colors[index % colors.length];
  }

  Color _getSupplierColor(int index) {
    const colors = [
      Color(0xFF1976D2),
      Color(0xFF388E3C),
      Color(0xFFF57C00),
      Color(0xFF7B1FA2),
      Color(0xFF0097A7),
    ];
    return colors[index % colors.length];
  }

  // ==================== ADVANCED CHARTS SECTION ====================
  Widget _buildAdvancedChartsSection(ReportState reportState) {
    // Show skeleton if loading
    if (reportState.isLoading && reportState.data?.monthlyRevenue == null) {
      return _buildAdvancedChartsSkeleton();
    }

    final comparisonData = reportState.data?.monthlyRevenue;
    if (comparisonData == null || comparisonData.data.isEmpty) {
      return _buildNoDataCard(
        '📊 So sánh doanh thu theo tháng',
        'Không có dữ liệu',
      );
    }

    return Column(
      children: [
        // So sánh doanh thu năm nay vs năm trước
        _buildReportCard(
          title: '📊 So sánh doanh thu theo tháng',
          subtitle:
              'Năm ${comparisonData.year} vs Năm ${comparisonData.compareYear}',
          trailing: _buildChartTypeToggle(),
          child: SizedBox(
            height: 320,
            child: _buildRevenueComparisonChartFromApi(comparisonData.data),
          ),
        ),
      ],
    );
  }

  Widget _buildNoDataCard(String title, String message) {
    return _buildReportCard(
      title: title,
      subtitle: message,
      child: SizedBox(
        height: 200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.info_outline,
                size: 48,
                color: AdminColors.textSecondary.withOpacity(0.5),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  color: AdminColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartTypeToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.area_chart, size: 16, color: AdminColors.primary),
          const SizedBox(width: 6),
          Text(
            'Area Chart',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AdminColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueComparisonChart() {
    final data = MockReportData.monthlyRevenueComparison;
    final maxY = data
        .map((e) => math.max(e.thisYear, e.lastYear))
        .reduce(math.max);

    return Padding(
      padding: const EdgeInsets.only(top: 16, right: 16),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 5,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AdminColors.border.withOpacity(0.5),
              strokeWidth: 1,
              dashArray: [5, 5],
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${(value / 1000000).toStringAsFixed(0)}M',
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      color: AdminColors.textSecondary,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < data.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        data[value.toInt()].month,
                        style: GoogleFonts.montserrat(
                          fontSize: 10,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: data.length.toDouble() - 1,
          minY: 0,
          maxY: maxY * 1.1,
          lineBarsData: [
            // Năm nay - Area
            LineChartBarData(
              spots: data
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.thisYear))
                  .toList(),
              isCurved: true,
              curveSmoothness: 0.3,
              color: AdminColors.primary,
              barWidth: 3,
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AdminColors.primary.withOpacity(0.3),
                    AdminColors.primary.withOpacity(0.05),
                  ],
                ),
              ),
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) =>
                    FlDotCirclePainter(
                      radius: 4,
                      color: AdminColors.white,
                      strokeWidth: 2,
                      strokeColor: AdminColors.primary,
                    ),
              ),
            ),
            // Năm trước - Line
            LineChartBarData(
              spots: data
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.lastYear))
                  .toList(),
              isCurved: true,
              curveSmoothness: 0.3,
              color: AdminColors.textSecondary.withOpacity(0.5),
              barWidth: 2,
              dashArray: [5, 5],
              dotData: const FlDotData(show: false),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final isThisYear = spot.barIndex == 0;
                  return LineTooltipItem(
                    '${isThisYear ? "2024" : "2023"}: ${NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0).format(spot.y)}',
                    GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Revenue comparison chart từ API data
  Widget _buildRevenueComparisonChartFromApi(List<MonthlyRevenueData> data) {
    if (data.isEmpty) {
      return _buildLoadingPlaceholder('Không có dữ liệu');
    }

    final maxY = data
        .map((e) => math.max(e.thisYear, e.lastYear))
        .reduce(math.max);

    return Padding(
      padding: const EdgeInsets.only(top: 16, right: 16),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 5,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AdminColors.border.withOpacity(0.5),
              strokeWidth: 1,
              dashArray: [5, 5],
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${(value / 1000000).toStringAsFixed(0)}M',
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      color: AdminColors.textSecondary,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < data.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        data[value.toInt()].month,
                        style: GoogleFonts.montserrat(
                          fontSize: 10,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: data.length.toDouble() - 1,
          minY: 0,
          maxY: maxY * 1.1,
          lineBarsData: [
            // Năm nay - Area
            LineChartBarData(
              spots: data
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.thisYear))
                  .toList(),
              isCurved: true,
              curveSmoothness: 0.3,
              color: AdminColors.primary,
              barWidth: 3,
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AdminColors.primary.withOpacity(0.3),
                    AdminColors.primary.withOpacity(0.05),
                  ],
                ),
              ),
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) =>
                    FlDotCirclePainter(
                      radius: 4,
                      color: AdminColors.white,
                      strokeWidth: 2,
                      strokeColor: AdminColors.primary,
                    ),
              ),
            ),
            // Năm trước - Line
            LineChartBarData(
              spots: data
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.lastYear))
                  .toList(),
              isCurved: true,
              curveSmoothness: 0.3,
              color: AdminColors.textSecondary.withOpacity(0.5),
              barWidth: 2,
              dashArray: [5, 5],
              dotData: const FlDotData(show: false),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final isThisYear = spot.barIndex == 0;
                  return LineTooltipItem(
                    '${isThisYear ? "Năm nay" : "Năm trước"}: ${NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0).format(spot.y)}',
                    GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  // ==================== CUSTOMER ANALYTICS ====================
  Widget _buildCustomerAnalyticsSection(ReportState reportState) {
    // Show skeleton if loading
    if (reportState.isLoading &&
        reportState.data?.customersByRegion == null &&
        reportState.data?.customerRetention == null) {
      return _buildCustomerAnalyticsSkeleton();
    }

    final regionData = reportState.data?.customersByRegion;
    final retentionData = reportState.data?.customerRetention;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Phân bổ khách hàng theo khu vực
        Expanded(
          flex: 3,
          child: _buildReportCard(
            title: '🗺️ Phân bổ khách hàng theo khu vực',
            subtitle: regionData != null
                ? 'Tổng: ${NumberFormat('#,###').format(regionData.totalCustomers)} khách hàng'
                : 'Đang tải...',
            child: SizedBox(
              height: 280,
              child: regionData != null && regionData.regions.isNotEmpty
                  ? _buildCustomerRegionChartFromApi(regionData.regions)
                  : _buildLoadingPlaceholder('Không có dữ liệu'),
            ),
          ),
        ),
        const SizedBox(width: 20),
        // Tỷ lệ khách quay lại
        Expanded(
          flex: 2,
          child: _buildReportCard(
            title: '🔄 Tỷ lệ khách hàng',
            subtitle: 'Khách mới vs Khách quay lại',
            child: SizedBox(
              height: 280,
              child: retentionData != null
                  ? _buildCustomerRetentionChartFromApi(retentionData)
                  : _buildLoadingPlaceholder('Đang tải...'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerRegionChartFromApi(List<CustomerRegionData> data) {
    final colors = [
      AdminColors.primary,
      const Color(0xFF66BB6A),
      const Color(0xFFFFB74D),
      const Color(0xFF42A5F5),
      const Color(0xFFAB47BC),
    ];

    return Row(
      children: [
        // Pie Chart
        Expanded(
          flex: 3,
          child: PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 50,
              sections: data.asMap().entries.map((entry) {
                final index = entry.key;
                final region = entry.value;
                return PieChartSectionData(
                  value: region.percentage,
                  color: colors[index % colors.length],
                  radius: 80,
                  title: '${region.percentage.toStringAsFixed(1)}%',
                  titleStyle: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        // Legend
        Expanded(
          flex: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: data.asMap().entries.map((entry) {
              final index = entry.key;
              final region = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            region.region,
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${NumberFormat('#,###').format(region.count)} KH',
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
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerRetentionChartFromApi(CustomerRetentionResponse data) {
    final returningRate = data.retentionRate;
    final newCustomerRate = data.newCustomerRate;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Donut chart
        SizedBox(
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 55,
                  startDegreeOffset: -90,
                  sections: [
                    PieChartSectionData(
                      value: returningRate,
                      color: AdminColors.success,
                      radius: 35,
                      title: '',
                    ),
                    PieChartSectionData(
                      value: newCustomerRate,
                      color: AdminColors.info,
                      radius: 35,
                      title: '',
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${returningRate.toStringAsFixed(0)}%',
                    style: GoogleFonts.montserrat(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AdminColors.success,
                    ),
                  ),
                  Text(
                    'Quay lại',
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
        const SizedBox(height: 16),
        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildRetentionLegendItem(
              'Khách quay lại',
              AdminColors.success,
              '${returningRate.toStringAsFixed(0)}%',
            ),
            const SizedBox(width: 24),
            _buildRetentionLegendItem(
              'Khách mới',
              AdminColors.info,
              '${newCustomerRate.toStringAsFixed(0)}%',
            ),
          ],
        ),
      ],
    );
  }

  // Old chart methods (kept for reference, now replaced by *FromApi versions)
  Widget _buildCustomerRegionChart() {
    // Deprecated: Use _buildCustomerRegionChartFromApi instead
    return const SizedBox.shrink();
  }

  Widget _buildCustomerRetentionChart() {
    // Deprecated: Use _buildCustomerRetentionChartFromApi instead
    return const SizedBox.shrink();
  }

  Widget _buildRetentionLegendItem(String label, Color color, String value) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $value',
          style: GoogleFonts.montserrat(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AdminColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ==================== BUSINESS TARGETS ====================
  Widget _buildBusinessTargetsSection(ReportState reportState) {
    // Show skeleton if loading
    if (reportState.isLoading && reportState.data?.businessTargets == null) {
      return _buildBusinessTargetsSkeleton();
    }

    final targetsData = reportState.data?.businessTargets;
    if (targetsData == null || targetsData.targets.isEmpty) {
      return _buildNoDataCard('🎯 Mục tiêu kinh doanh', 'Không có dữ liệu');
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    return _buildReportCard(
      title: '🎯 Mục tiêu kinh doanh',
      subtitle: 'Tiến độ đạt mục tiêu: ${targetsData.period}',
      child: Column(
        children: targetsData.targets.map((target) {
          final isCurrency =
              target.unit.contains('VND') || target.name == 'Doanh thu';
          final currentStr = isCurrency
              ? currencyFormat.format(target.current)
              : NumberFormat('#,###').format(target.current.toInt());
          final targetStr = isCurrency
              ? currencyFormat.format(target.target)
              : NumberFormat('#,###').format(target.target.toInt());

          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: target.colorValue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _getTargetIcon(target.name),
                            size: 18,
                            color: target.colorValue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              target.name,
                              style: GoogleFonts.montserrat(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '$currentStr / $targetStr',
                              style: GoogleFonts.montserrat(
                                fontSize: 11,
                                color: AdminColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getPercentageColor(
                          target.percentage,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${target.percentage.toStringAsFixed(1)}%',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _getPercentageColor(target.percentage),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Stack(
                  children: [
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: AdminColors.border.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: (target.percentage / 100).clamp(0.0, 1.0),
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              target.colorValue,
                              target.colorValue.withOpacity(0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: target.colorValue.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _getTargetIcon(String name) {
    switch (name) {
      case 'Doanh thu':
        return Icons.monetization_on_outlined;
      case 'Đơn hàng':
        return Icons.shopping_cart_outlined;
      case 'Khách mới':
        return Icons.person_add_alt_outlined;
      case 'Đánh giá 5⭐':
        return Icons.star_outline_rounded;
      default:
        return Icons.flag_outlined;
    }
  }

  Color _getPercentageColor(double percentage) {
    if (percentage >= 90) return AdminColors.success;
    if (percentage >= 70) return AdminColors.info;
    if (percentage >= 50) return AdminColors.warning;
    return AdminColors.error;
  }

  // ==================== HEATMAP SECTION ====================
  Widget _buildHeatmapSection(ReportState reportState) {
    // Show skeleton if loading
    if (reportState.isLoading && reportState.data?.ordersHeatmap == null) {
      return _buildHeatmapSkeleton();
    }

    final heatmapData = reportState.data?.ordersHeatmap;
    if (heatmapData == null || heatmapData.heatmapData.isEmpty) {
      return _buildNoDataCard('🔥 Biểu đồ nhiệt đơn hàng', 'Không có dữ liệu');
    }

    return _buildReportCard(
      title: '🔥 Biểu đồ nhiệt đơn hàng',
      subtitle: 'Số đơn hàng theo giờ trong tuần',
      child: SizedBox(
        height: 280,
        child: _buildOrdersHeatmapFromApi(heatmapData),
      ),
    );
  }

  Widget _buildOrdersHeatmapFromApi(OrdersHeatmapResponse heatmapData) {
    final data = heatmapData.dataMatrix;
    final days = heatmapData.days;
    final maxOrders = heatmapData.maxOrders > 0 ? heatmapData.maxOrders : 1;

    return Column(
      children: [
        // Hour labels
        Padding(
          padding: const EdgeInsets.only(left: 40),
          child: Row(
            children: [
              for (int h = 0; h < 24; h += 3)
                Expanded(
                  flex: 3,
                  child: Text(
                    '${h}h',
                    style: GoogleFonts.montserrat(
                      fontSize: 9,
                      color: AdminColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Heatmap grid
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Day labels
              SizedBox(
                width: 32,
                child: Column(
                  children: days
                      .map(
                        (day) => Expanded(
                          child: Center(
                            child: Text(
                              day,
                              style: GoogleFonts.montserrat(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AdminColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(width: 8),
              // Grid
              Expanded(
                child: Column(
                  children: data.asMap().entries.map((dayEntry) {
                    final dayIndex = dayEntry.key;
                    final hourData = dayEntry.value;
                    return Expanded(
                      child: Row(
                        children: hourData.asMap().entries.map((hourEntry) {
                          final hourIndex = hourEntry.key;
                          final count = hourEntry.value;
                          final intensity = count / maxOrders;

                          return Expanded(
                            child: Tooltip(
                              message:
                                  '${days[dayIndex]} ${hourIndex}h: $count đơn',
                              child: Container(
                                margin: const EdgeInsets.all(1),
                                decoration: BoxDecoration(
                                  color: _getHeatmapColor(intensity),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Ít đơn',
              style: GoogleFonts.montserrat(
                fontSize: 10,
                color: AdminColors.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            ...List.generate(
              5,
              (i) => Container(
                width: 24,
                height: 12,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: _getHeatmapColor(i / 4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Nhiều đơn',
              style: GoogleFonts.montserrat(
                fontSize: 10,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Old heatmap method (deprecated)
  Widget _buildOrdersHeatmap() {
    return const SizedBox.shrink();
  }

  Color _getHeatmapColor(double intensity) {
    if (intensity <= 0) return AdminColors.border.withOpacity(0.3);
    if (intensity < 0.25) return const Color(0xFFB2DFDB);
    if (intensity < 0.5) return const Color(0xFF4DB6AC);
    if (intensity < 0.75) return const Color(0xFF009688);
    return const Color(0xFF00695C);
  }

  // ==================== VIP CUSTOMERS ====================
  Widget _buildVipCustomersSection(ReportState reportState) {
    // Show skeleton if loading
    if (reportState.isLoading && reportState.data?.vipCustomers == null) {
      return _buildVipCustomersSkeleton();
    }

    final vipData = reportState.data?.vipCustomers;
    if (vipData == null || vipData.customers.isEmpty) {
      return _buildNoDataCard('👑 Khách hàng VIP', 'Không có dữ liệu');
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    return _buildReportCard(
      title: '👑 Khách hàng VIP',
      subtitle:
          'Top ${vipData.customers.length} khách hàng có giá trị đơn hàng cao nhất',
      trailing: _buildExportTableButton('vip_customers'),
      child: Column(
        children: vipData.customers.asMap().entries.map((entry) {
          final index = entry.key;
          final customer = entry.value;
          final rankColors = [
            const Color(0xFFFFD700), // Gold
            const Color(0xFFC0C0C0), // Silver
            const Color(0xFFCD7F32), // Bronze
            AdminColors.primary,
            AdminColors.primary,
          ];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: index < 3
                  ? rankColors[index % rankColors.length].withOpacity(0.05)
                  : AdminColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: index < 3
                    ? rankColors[index % rankColors.length].withOpacity(0.3)
                    : AdminColors.border,
              ),
            ),
            child: Row(
              children: [
                // Rank badge
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: rankColors[index % rankColors.length].withOpacity(
                      0.2,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: index < 3
                        ? Icon(
                            Icons.emoji_events,
                            size: 20,
                            color: rankColors[index % rankColors.length],
                          )
                        : Text(
                            '#${index + 1}',
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AdminColors.textSecondary,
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
                        ),
                      ),
                      Text(
                        customer.email,
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          color: AdminColors.textSecondary,
                        ),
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
                      Text(
                        '${customer.orderCount} đơn hàng',
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Rating
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AdminColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        customer.averageRating.toStringAsFixed(1),
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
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

  // ==================== COMMON WIDGETS ====================
  Widget _buildReportCard({
    required String title,
    String? subtitle,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.montserrat(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: AdminColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

// ==================== SPARKLINE PAINTER ====================
class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final double minVal;
  final double range;
  final Color color;

  _SparklinePainter({
    required this.data,
    required this.minVal,
    required this.range,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withOpacity(0.3), color.withOpacity(0.05)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();
    final stepX = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final normalizedY = (data[i] - minVal) / range;
      final y =
          size.height - (normalizedY * size.height * 0.8) - size.height * 0.1;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    // Draw end dot
    final lastX = (data.length - 1) * stepX;
    final lastY =
        size.height -
        ((data.last - minVal) / range * size.height * 0.8) -
        size.height * 0.1;
    canvas.drawCircle(Offset(lastX, lastY), 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
