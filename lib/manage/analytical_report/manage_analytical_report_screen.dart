// 📊 Màn hình Báo cáo Phân tích Tài chính - Version mới với SWR & Smart Mock
// Thiết kế theo chuẩn Management Dashboard - Module hóa với Tab riêng biệt

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/core/reports/report_cubit.dart';
import 'package:green_connect/BLoCPattern/core/reports/report_state.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/report_models.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/analytical_report_models.dart';
import 'package:green_connect/manage/manage_report/services/report_excel_export_service.dart';
import 'package:green_connect/manage/analytical_report/services/analytical_report_excel_service.dart';
import 'package:intl/intl.dart';

// Import các tab riêng biệt để tránh file quá dài
import 'tabs/overview_tab.dart' as overview;
import 'tabs/product_tab.dart' as product;
import 'tabs/customer_tab.dart' as customer;

class ManageAnalyticalReportScreen extends StatefulWidget {
  const ManageAnalyticalReportScreen({Key? key}) : super(key: key);

  @override
  State<ManageAnalyticalReportScreen> createState() =>
      _ManageAnalyticalReportScreenState();
}

class _ManageAnalyticalReportScreenState
    extends State<ManageAnalyticalReportScreen>
    with SingleTickerProviderStateMixin {
  // ==================== STATE VARIABLES ====================
  late TabController _tabController;

  // ✅ Mặc định 7 ngày
  TimePreset _selectedPreset = TimePreset.sevenDays;
  DateTimeRange _customDateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 7)),
    end: DateTime.now(),
  );

  // Loading state cho nút xuất Excel
  bool _isExportingExcel = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // ✅ Load tab Overview mặc định khi init với preset 7 ngày
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAnalyticalReport(TabType.overview);
    });

    // Listen to tab changes
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      // Load data cho tab mới nếu chưa có
      final tab = _getCurrentTab();
      final cubit = context.read<ReportCubit>();

      if (!_hasDataForCurrentTab(cubit.state, tab)) {
        _loadAnalyticalReport(tab);
      }
    }
  }

  TabType _getCurrentTab() {
    switch (_tabController.index) {
      case 0:
        return TabType.overview;
      case 1:
        return TabType.product;
      case 2:
        return TabType.customer;
      default:
        return TabType.overview;
    }
  }

  bool _hasDataForCurrentTab(ReportState state, TabType tab) {
    switch (tab) {
      case TabType.overview:
        return state.hasOverviewData;
      case TabType.product:
        return state.hasProductData;
      case TabType.customer:
        return state.hasCustomerData;
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  // ==================== DATE RANGE LOGIC ====================

  DateTimeRange get _effectiveDateRange {
    final now = DateTime.now();
    switch (_selectedPreset) {
      case TimePreset.sevenDays:
        return DateTimeRange(
          start: now.subtract(const Duration(days: 7)),
          end: now,
        );
      case TimePreset.thirtyDays:
        return DateTimeRange(
          start: now.subtract(const Duration(days: 30)),
          end: now,
        );
      case TimePreset.ninetyDays:
        return DateTimeRange(
          start: now.subtract(const Duration(days: 90)),
          end: now,
        );
      case TimePreset.thisYear:
        return DateTimeRange(start: DateTime(now.year, 1, 1), end: now);
      case TimePreset.custom:
        return _customDateRange;
    }
  }

  String _getDateRangeLabel() {
    final formatter = DateFormat('dd/MM/yyyy');
    final range = _effectiveDateRange;
    return '${formatter.format(range.start)} - ${formatter.format(range.end)}';
  }

  // ==================== DATA LOADING ====================

  /// 🔄 Load analytical report cho tab cụ thể
  void _loadAnalyticalReport(TabType tab) {
    final range = _effectiveDateRange;
    // ✅ Luôn truyền startDate và endDate để đảm bảo đồng bộ thời gian
    context.read<ReportCubit>().loadAnalyticalReport(
      tab: tab,
      preset: _selectedPreset,
      startDate: range.start,
      endDate: range.end,
    );
  }

  /// ♻️ Refresh analytical report cho tab hiện tại
  void _refreshAnalyticalReport() {
    final tab = _getCurrentTab();
    final range = _effectiveDateRange;
    // ✅ Luôn truyền startDate và endDate để đảm bảo đồng bộ thời gian
    context.read<ReportCubit>().refreshAnalyticalReport(
      tab: tab,
      preset: _selectedPreset,
      startDate: range.start,
      endDate: range.end,
    );
  }

  // ==================== UI ACTIONS ====================

  /// 📅 Hiển thị popup chọn ngày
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
        _selectedPreset = TimePreset.custom;
      });
      // ✅ Reset data của TẤT CẢ tab khi thay đổi thời gian custom
      context.read<ReportCubit>().resetAnalyticalData(
        startDate: result.start,
        endDate: result.end,
      );
      _loadAnalyticalReport(_getCurrentTab());
    }
  }

  /// 📥 Xuất Excel báo cáo phân tích
  /// ✅ Tải đầy đủ cả 3 tab (Overview, Product, Customer) trước khi xuất
  Future<void> _handleExportExcel(BuildContext context) async {
    setState(() {
      _isExportingExcel = true;
    });

    try {
      print('[AnalyticalReport] 📊 Bắt đầu xuất Excel...');

      final cubit = context.read<ReportCubit>();
      final range = _effectiveDateRange;
      // ✅ Luôn truyền startDate và endDate
      final startDate = range.start;
      final endDate = range.end;

      // ========== BƯỚC 1: Kiểm tra & Tải dữ liệu thiếu ==========
      final currentState = cubit.state;
      final List<Future<void>> loadTasks = [];

      // Nếu thiếu Overview Data → tải
      if (!currentState.hasOverviewData) {
        print('[AnalyticalReport] 📥 Đang tải dữ liệu TỔNG QUAN...');
        loadTasks.add(
          cubit.loadAnalyticalReport(
            tab: TabType.overview,
            preset: _selectedPreset,
            startDate: startDate,
            endDate: endDate,
          ),
        );
      }

      // Nếu thiếu Product Data → tải
      if (!currentState.hasProductData) {
        print('[AnalyticalReport] 📥 Đang tải dữ liệu SẢN PHẨM...');
        loadTasks.add(
          cubit.loadAnalyticalReport(
            tab: TabType.product,
            preset: _selectedPreset,
            startDate: startDate,
            endDate: endDate,
          ),
        );
      }

      // Nếu thiếu Customer Data → tải
      if (!currentState.hasCustomerData) {
        print('[AnalyticalReport] 📥 Đang tải dữ liệu KHÁCH HÀNG...');
        loadTasks.add(
          cubit.loadAnalyticalReport(
            tab: TabType.customer,
            preset: _selectedPreset,
            startDate: startDate,
            endDate: endDate,
          ),
        );
      }

      // Chờ tất cả các tab còn thiếu được tải xong (song song)
      if (loadTasks.isNotEmpty) {
        await Future.wait(loadTasks);
        print('[AnalyticalReport] ✅ Đã tải đủ dữ liệu cả 3 tab');
      }

      // ========== BƯỚC 2: Lấy state mới sau khi tải xong ==========
      final finalState = cubit.state;

      // Kiểm tra lần cuối: Phải có ít nhất 1 tab có dữ liệu
      if (!finalState.hasOverviewData &&
          !finalState.hasProductData &&
          !finalState.hasCustomerData) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Không có dữ liệu để xuất báo cáo'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      // ========== BƯỚC 3: Xuất Excel với đầy đủ dữ liệu ==========
      final excelService = AnalyticalReportExcelService();
      final success = await excelService.exportAnalyticalReport(
        overviewData: finalState.overviewData,
        productData: finalState.productData,
        customerData: finalState.customerData,
        dateRangeLabel: _getDateRangeLabel(),
        startDate: startDate,
        endDate: endDate,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '✅ Xuất báo cáo Excel thành công! (Đầy đủ 3 sheets)',
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Xuất báo cáo thất bại'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      print('[AnalyticalReport] ❌ Lỗi xuất Excel: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExportingExcel = false;
        });
      }
    }
  }

  // ==================== BUILD METHOD ====================

  @override
  Widget build(BuildContext context) {
    // ✅ Sử dụng global ReportCubit từ BLoCProvidersWrapper
    return AdminLayout(
      pageTitle: 'Báo cáo Phân tích (Mới)',
      currentRoute: '/manage/reports/new',
      child: BlocBuilder<ReportCubit, ReportState>(
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==================== HEADER ====================
                _buildHeader(context, state),
                const SizedBox(height: 24),

                // ⚠️ SWR Loading Indicator - Hiển thị nhỏ gọn khi refresh
                if (state.isRefreshing && state.hasData)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AdminColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AdminColors.info.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AdminColors.info,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Đang cập nhật dữ liệu mới...',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            color: AdminColors.info,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                // ==================== TAB BAR ====================
                Container(
                  decoration: BoxDecoration(
                    color: AdminColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminColors.border),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AdminColors.primary,
                    unselectedLabelColor: AdminColors.textSecondary,
                    indicatorColor: AdminColors.primary,
                    indicatorWeight: 3,
                    labelStyle: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: const [
                      Tab(
                        icon: Icon(Icons.dashboard_outlined, size: 20),
                        text: 'Tổng quan',
                      ),
                      Tab(
                        icon: Icon(Icons.inventory_2_outlined, size: 20),
                        text: 'Sản phẩm',
                      ),
                      Tab(
                        icon: Icon(Icons.people_outline, size: 20),
                        text: 'Khách hàng',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ==================== TAB VIEW ====================
                SizedBox(
                  height: 1000, // Đủ cao để chứa nội dung
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Tab 1: Tổng quan Tài chính
                      overview.OverviewTab(
                        overviewData: state.overviewData,
                        isLoading:
                            state.status == ReportStatus.loading &&
                            !state.hasOverviewData,
                        dateRangeLabel: _getDateRangeLabel(),
                      ),

                      // Tab 2: Sản phẩm
                      product.ProductTab(
                        productData: state.productData,
                        isLoading:
                            state.status == ReportStatus.loading &&
                            !state.hasProductData,
                        dateRangeLabel: _getDateRangeLabel(),
                      ),

                      // Tab 3: Khách hàng
                      customer.CustomerTab(
                        customerData: state.customerData,
                        isLoading:
                            state.status == ReportStatus.loading &&
                            !state.hasCustomerData,
                        dateRangeLabel: _getDateRangeLabel(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ==================== HEADER WIDGET ====================

  Widget _buildHeader(BuildContext context, ReportState state) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    final isLoading = state.isLoading;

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
                  Row(
                    children: [
                      const Icon(
                        Icons.analytics_rounded,
                        color: AdminColors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Báo cáo Phân tích Tài chính',
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AdminColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AdminColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'NEW',
                          style: GoogleFonts.montserrat(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AdminColors.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Báo cáo quản trị với Smart Mock cho dữ liệu tài chính',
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
                  OutlinedButton.icon(
                    onPressed: isLoading ? null : _refreshAnalyticalReport,
                    icon: isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AdminColors.primary,
                              ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Nút Xuất Excel
                  ElevatedButton.icon(
                    onPressed: isLoading || _isExportingExcel
                        ? null
                        : () => _handleExportExcel(context),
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
              _buildPresetButton('7 ngày', TimePreset.sevenDays),
              _buildPresetButton('30 ngày', TimePreset.thirtyDays),
              _buildPresetButton('90 ngày', TimePreset.ninetyDays),
              _buildPresetButton('Năm nay', TimePreset.thisYear),
              OutlinedButton.icon(
                onPressed: () => _showDateRangePickerDialog(context),
                icon: const Icon(Icons.calendar_month_outlined, size: 16),
                label: Text(
                  _selectedPreset == TimePreset.custom
                      ? '${formatter.format(_customDateRange.start)} - ${formatter.format(_customDateRange.end)}'
                      : 'Tùy chọn',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _selectedPreset == TimePreset.custom
                      ? AdminColors.primary
                      : AdminColors.textSecondary,
                  side: BorderSide(
                    color: _selectedPreset == TimePreset.custom
                        ? AdminColors.primary
                        : AdminColors.border,
                    width: _selectedPreset == TimePreset.custom ? 2 : 1,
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

  Widget _buildPresetButton(String label, TimePreset value) {
    final isSelected = _selectedPreset == value;
    return OutlinedButton(
      onPressed: () {
        setState(() {
          _selectedPreset = value;
        });
        // ✅ Reset data của TẤT CẢ tab khi thay đổi thời gian
        // Để khi chuyển tab, nó sẽ tự động load lại với thời gian mới
        final range = _effectiveDateRange;
        context.read<ReportCubit>().resetAnalyticalData(
          startDate: range.start,
          endDate: range.end,
        );
        // Load lại tab hiện tại với thời gian mới
        _loadAnalyticalReport(_getCurrentTab());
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
}
