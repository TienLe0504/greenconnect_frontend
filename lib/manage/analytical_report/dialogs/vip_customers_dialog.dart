// 👑 VIP Customers Dialog - Full list với Pagination & Date Filters

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/vip_customers/vip_customers_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/vip_customers/vip_customers_state.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/vip_customer_models.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:intl/intl.dart';

class VipCustomersDialog extends StatefulWidget {
  final DateRangePreset initialPreset;
  final String? initialStartDate;
  final String? initialEndDate;

  const VipCustomersDialog({
    Key? key,
    this.initialPreset = DateRangePreset.thirtyDays,
    this.initialStartDate,
    this.initialEndDate,
  }) : super(key: key);

  @override
  State<VipCustomersDialog> createState() => _VipCustomersDialogState();
}

class _VipCustomersDialogState extends State<VipCustomersDialog> {
  late DateRangePreset _selectedPreset;
  String? _startDate;
  String? _endDate;
  int _currentPage = 0;
  static const int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    _selectedPreset = widget.initialPreset;
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;

    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    context.read<VipCustomersCubit>().loadVipCustomersWithSWR(
      preset: _selectedPreset,
      startDate: _startDate,
      endDate: _endDate,
      page: _currentPage,
      size: _pageSize,
    );
  }

  void _handlePresetChange(DateRangePreset? newPreset) {
    if (newPreset == null || newPreset == _selectedPreset) return;

    // Nếu chọn CUSTOM, mở date picker ngay
    if (newPreset == DateRangePreset.custom) {
      _handleCustomDateRange();
      return;
    }

    setState(() {
      _selectedPreset = newPreset;
      _currentPage = 0; // Reset về trang 1
      _startDate = null;
      _endDate = null;
    });

    _loadData();
  }

  void _handlePageChange(int newPage) {
    setState(() {
      _currentPage = newPage;
    });
    _loadData();
  }

  Future<void> _handleCustomDateRange() async {
    final now = DateTime.now();
    final initialRange = DateTimeRange(
      start: _startDate != null
          ? DateTime.parse(_startDate!)
          : now.subtract(const Duration(days: 30)),
      end: _endDate != null ? DateTime.parse(_endDate!) : now,
    );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: initialRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AdminColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedPreset = DateRangePreset.custom;
        _startDate = DateFormat('yyyy-MM-dd').format(picked.start);
        _endDate = DateFormat('yyyy-MM-dd').format(picked.end);
        _currentPage = 0;
      });
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bộ lọc bên trái (fixed width)
                  SizedBox(width: 280, child: _buildDateFilters()),
                  const SizedBox(width: 24),
                  // Bảng dữ liệu bên phải (expanded)
                  Expanded(child: _buildContent()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AdminColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.workspace_premium,
            color: AdminColors.primary,
            size: 28,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Danh sách Khách hàng VIP',
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AdminColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Khách hàng có giá trị cao nhất (sắp xếp theo tổng chi tiêu)',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  color: AdminColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
          tooltip: 'Đóng',
        ),
      ],
    );
  }

  Widget _buildDateFilters() {
    return Container(
      height: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.filter_list, color: AdminColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Bộ lọc',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AdminColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Khoảng thời gian',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ...DateRangePreset.values.map((preset) {
            final isActive = _selectedPreset == preset;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => _handlePresetChange(preset),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AdminColors.primary.withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isActive
                          ? AdminColors.primary
                          : AdminColors.border,
                      width: isActive ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isActive
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: isActive
                            ? AdminColors.primary
                            : AdminColors.textSecondary,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          preset.label,
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isActive
                                ? AdminColors.primary
                                : AdminColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (_selectedPreset == DateRangePreset.custom) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AdminColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AdminColors.info.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Khoảng tùy chỉnh:',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.info,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_startDate',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'đến',
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_endDate',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _handleCustomDateRange,
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: const Text('Đổi khoảng'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AdminColors.primary,
                        side: BorderSide(color: AdminColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<VipCustomersCubit, VipCustomersState>(
      builder: (context, state) {
        if (state is VipCustomersLoading && state is! VipCustomersLoaded) {
          return _buildLoadingSkeleton();
        }

        if (state is VipCustomersError) {
          return _buildErrorState(state.message);
        }

        if (state is VipCustomersLoaded) {
          return Column(
            children: [
              _buildSummaryBar(state),
              const SizedBox(height: 16),
              Expanded(child: _buildCustomersList(state)),
              const SizedBox(height: 16),
              _buildPagination(state),
            ],
          );
        }

        return _buildEmptyState();
      },
    );
  }

  Widget _buildSummaryBar(VipCustomersLoaded state) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminColors.info.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.info.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: AdminColors.info, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Tổng số: ${NumberFormat('#,###').format(state.totalElements)} khách hàng VIP • '
              'Trang ${state.currentPage + 1}/${state.totalPages}',
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AdminColors.info,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomersList(VipCustomersLoaded state) {
    if (state.customers.isEmpty) {
      return _buildEmptyState();
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: ListView.separated(
        itemCount: state.customers.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: AdminColors.border),
        itemBuilder: (context, index) {
          final customer = state.customers[index];
          final rank = (state.currentPage * state.pageSize) + index + 1;

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            leading: _buildRankBadge(rank),
            title: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: GoogleFonts.montserrat(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AdminColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        customer.email,
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  _buildStatChip(
                    icon: Icons.monetization_on_outlined,
                    label: 'Tổng chi tiêu',
                    value: currencyFormat.format(customer.totalSpent),
                    color: AdminColors.success,
                  ),
                  const SizedBox(width: 12),
                  _buildStatChip(
                    icon: Icons.shopping_cart_outlined,
                    label: 'Đơn hàng',
                    value: '${customer.orderCount}',
                    color: AdminColors.primary,
                  ),
                  const SizedBox(width: 12),
                  _buildStatChip(
                    icon: Icons.star_outline,
                    label: 'Đánh giá',
                    value: customer.averageRating.toStringAsFixed(1),
                    color: AdminColors.warning,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRankBadge(int rank) {
    Color color;
    IconData icon;

    if (rank == 1) {
      color = const Color(0xFFFFD700); // Gold
      icon = Icons.workspace_premium;
    } else if (rank == 2) {
      color = const Color(0xFFC0C0C0); // Silver
      icon = Icons.workspace_premium;
    } else if (rank == 3) {
      color = const Color(0xFFCD7F32); // Bronze
      icon = Icons.workspace_premium;
    } else {
      color = AdminColors.primary;
      icon = Icons.person;
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          Text(
            '#$rank',
            style: GoogleFonts.montserrat(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(VipCustomersLoaded state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Hiển thị ${(state.currentPage * state.pageSize) + 1}-'
            '${(state.currentPage * state.pageSize) + state.customers.length} '
            'trong tổng số ${state.totalElements}',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: AdminColors.textSecondary,
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: state.hasPreviousPage
                    ? () => _handlePageChange(state.currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Trang trước',
              ),
              ...List.generate(state.totalPages > 5 ? 5 : state.totalPages, (
                index,
              ) {
                int pageNumber;
                if (state.totalPages <= 5) {
                  pageNumber = index;
                } else if (state.currentPage < 3) {
                  pageNumber = index;
                } else if (state.currentPage >= state.totalPages - 3) {
                  pageNumber = state.totalPages - 5 + index;
                } else {
                  pageNumber = state.currentPage - 2 + index;
                }

                final isActive = pageNumber == state.currentPage;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    onTap: () => _handlePageChange(pageNumber),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AdminColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isActive
                              ? AdminColors.primary
                              : AdminColors.border,
                        ),
                      ),
                      child: Text(
                        '${pageNumber + 1}',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: isActive
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isActive
                              ? Colors.white
                              : AdminColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              IconButton(
                onPressed: state.hasNextPage
                    ? () => _handlePageChange(state.currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Trang sau',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Column(
      children: [
        // Summary bar skeleton
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AdminColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AdminColors.border),
          ),
          child: Row(
            children: [
              _buildShimmerBox(width: 20, height: 20, radius: 4),
              const SizedBox(width: 12),
              Expanded(
                child: _buildShimmerBox(
                  width: double.infinity,
                  height: 16,
                  radius: 4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Customers list skeleton
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AdminColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AdminColors.border),
            ),
            child: ListView.separated(
              itemCount: 10,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: AdminColors.border),
              itemBuilder: (context, index) {
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  leading: _buildShimmerBox(width: 48, height: 48, radius: 12),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildShimmerBox(width: 150, height: 14, radius: 4),
                      const SizedBox(height: 8),
                      _buildShimmerBox(width: 200, height: 12, radius: 4),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        _buildShimmerBox(width: 80, height: 20, radius: 6),
                        const SizedBox(width: 12),
                        _buildShimmerBox(width: 60, height: 20, radius: 6),
                        const SizedBox(width: 12),
                        _buildShimmerBox(width: 50, height: 20, radius: 6),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Pagination skeleton
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AdminColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AdminColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildShimmerBox(width: 150, height: 14, radius: 4),
              Row(
                children: List.generate(
                  7,
                  (index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _buildShimmerBox(width: 36, height: 36, radius: 8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AdminColors.border.withOpacity(0.3),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: AdminColors.error.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Lỗi tải dữ liệu',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AdminColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: GoogleFonts.montserrat(
              fontSize: 14,
              color: AdminColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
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
            size: 64,
            color: AdminColors.border.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có khách hàng VIP',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Thử thay đổi bộ lọc thời gian',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              color: AdminColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
