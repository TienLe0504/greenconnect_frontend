import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/dashboard/widgets/dashboard_widgets.dart';
import 'package:green_connect/manage/dashboard/widgets/alert_widgets.dart';
import 'package:green_connect/manage/dashboard/widgets/chart_builders.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/core/utils/number_formatter.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/dashboard_cubit.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/dashboard_state.dart';
import 'package:green_connect/BLoCPattern/core/dashboard/models/dashboard_models.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late DashboardCubit _dashboardCubit;

  @override
  void initState() {
    super.initState();
    _dashboardCubit = DashboardCubit();
    // Load từ cache khi vào màn hình
    _dashboardCubit.loadFromCache();
  }

  @override
  void dispose() {
    _dashboardCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return BlocProvider.value(
      value: _dashboardCubit,
      child: AdminLayout(
        pageTitle: 'Dashboard',
        currentRoute: '/manage/dashboard',
        child: BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, state) {
            // Loading lần đầu (không có data) - hiển thị skeleton
            if (state.status == DashboardStatus.loading && !state.hasData) {
              return _buildSkeletonLoading(isMobile);
            }

            // Error và không có data
            if (state.status == DashboardStatus.error && !state.hasData) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AdminColors.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage ?? 'Có lỗi xảy ra',
                      style: const TextStyle(color: AdminColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _dashboardCubit.refreshData(),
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

            // Có data (có thể đang refresh)
            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header với nút refresh
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Hiển thị thời gian cập nhật cuối
                          if (state.data?.lastUpdated != null)
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: AdminColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Cập nhật: ${_formatLastUpdated(state.data!.lastUpdated!)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AdminColors.textSecondary,
                                  ),
                                ),
                              ],
                            )
                          else
                            const SizedBox(),
                          // Nút tải lại
                          _buildRefreshButton(state),
                        ],
                      ),
                      const SizedBox(height: 12),

                      _buildComparisonSection(isMobile, state.data),

                      const SizedBox(height: 28),

                      _buildChartsSection(isMobile, state.data),

                      const SizedBox(height: 28),
                    ],
                  ),
                ),

                // Overlay loading khi đang refresh
                if (state.isRefreshing)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: LinearProgressIndicator(
                      backgroundColor: AdminColors.primary.withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AdminColors.primary,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatLastUpdated(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) {
      return 'Vừa xong';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes} phút trước';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} giờ trước';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }

  // Nút refresh với trạng thái loading
  Widget _buildRefreshButton(DashboardState state) {
    return ElevatedButton.icon(
      onPressed: state.isLoading ? null : () => _dashboardCubit.refreshData(),
      icon: state.isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.refresh, size: 18),
      label: Text(state.isLoading ? 'Đang tải...' : 'Tải lại'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AdminColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // ✅ CHARTS SECTION - Tối ưu spacing, chart thực tế
  Widget _buildChartsSection(bool isMobile, DashboardData? data) {
    return Column(
      children: [
        // Row 1: Revenue Chart
        SizedBox(
          width: double.infinity,
          height: 400,
          child: ChartCard(
            title: 'Doanh thu 30 ngày',
            subtitle: data?.revenueChart != null
                ? 'Tổng: ${NumberFormatter.formatVND(data!.revenueChart!.totalRevenue)}'
                : 'Biểu đồ doanh thu theo ngày',
            chart: buildRevenueChart(data: data?.revenueChart),
            onViewAll: () {},
          ),
        ),

        const SizedBox(height: 20),

        // Row 2: Top Products & Order Status
        if (!isMobile)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Products
              Expanded(
                child: SizedBox(
                  height: 380,
                  child: ChartCard(
                    title: 'Top 5 sản phẩm',
                    subtitle: 'Sản phẩm bán chạy nhất',
                    chart: buildTopProductsChart(data: data?.topProducts),
                    onViewAll: () {
                      context.go('/manage/reports');
                    },
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // Order Status
              Expanded(
                child: SizedBox(
                  height: 380,
                  child: ChartCard(
                    title: 'Trạng thái đơn hàng',
                    subtitle: data?.orderStatusChart != null
                        ? 'Tổng: ${data!.orderStatusChart!.totalOrders} đơn'
                        : 'Phân bố trạng thái đơn',
                    chart: buildOrderStatusChart(data: data?.orderStatusChart),
                  ),
                ),
              ),
            ],
          )
        else
          Column(
            children: [
              SizedBox(
                height: 350,
                child: ChartCard(
                  title: 'Top 5 sản phẩm',
                  subtitle: 'Sản phẩm bán chạy nhất',
                  chart: buildTopProductsChart(data: data?.topProducts),
                  onViewAll: () {
                    context.go('/manage/reports');
                  },
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 350,
                child: ChartCard(
                  title: 'Trạng thái đơn hàng',
                  subtitle: data?.orderStatusChart != null
                      ? 'Tổng: ${data!.orderStatusChart!.totalOrders} đơn'
                      : 'Phân bố trạng thái đơn',
                  chart: buildOrderStatusChart(data: data?.orderStatusChart),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 350,
                child: ChartCard(
                  title: 'Top 5 danh mục nổi bật',
                  subtitle: 'Danh mục có doanh số cao nhất',
                  chart: buildTopCategoriesChart(data: data?.topCategories),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 350,
                child: ChartCard(
                  title: 'Top 5 nhà cung cấp',
                  subtitle: 'Nhà cung cấp có doanh số cao nhất',
                  chart: buildTopSuppliersChart(data: data?.topSuppliers),
                ),
              ),
            ],
          ),

        const SizedBox(height: 20),

        // Row 3: Top Categories & Top Suppliers
        if (!isMobile)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Categories
              Expanded(
                child: SizedBox(
                  height: 380,
                  child: ChartCard(
                    title: 'Top 5 danh mục nổi bật',
                    subtitle: 'Danh mục có doanh số cao nhất',
                    chart: buildTopCategoriesChart(data: data?.topCategories),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // Top Suppliers
              Expanded(
                child: SizedBox(
                  height: 380,
                  child: ChartCard(
                    title: 'Top 5 nhà cung cấp',
                    subtitle: 'Nhà cung cấp có doanh số cao nhất',
                    chart: buildTopSuppliersChart(data: data?.topSuppliers),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  // ✅ COMPARISON SECTION - So sánh tuần trước vs tuần này
  Widget _buildComparisonSection(bool isMobile, DashboardData? data) {
    final stats = data?.comparisonStats;

    // Format doanh thu
    String formatRevenue(double value) {
      if (value >= 1000000000) {
        return (value / 1000000000).toStringAsFixed(1);
      } else if (value >= 1000000) {
        return (value / 1000000).toStringAsFixed(1);
      }
      return value.toStringAsFixed(0);
    }

    String getRevenueUnit(double value) {
      if (value >= 1000000000) return 'Tỷ';
      if (value >= 1000000) return 'Triệu';
      return 'VNĐ';
    }

    // Dữ liệu hiển thị
    final currentRevenue = stats?.currentRevenue ?? 0;
    final previousRevenue = stats?.previousRevenue ?? 0;
    final revenueTrend = stats?.revenueTrend ?? 0;

    final currentOrders = stats?.currentOrders ?? 0;
    final previousOrders = stats?.previousOrders ?? 0;
    final ordersTrend = stats?.ordersTrend ?? 0;

    final currentCustomers = stats?.currentNewCustomers ?? 0;
    final previousCustomers = stats?.previousNewCustomers ?? 0;
    final customersTrend = stats?.newCustomersTrend ?? 0;

    final currentRating = stats?.currentAverageRating ?? 0;
    final previousRating = stats?.previousAverageRating ?? 0;
    final ratingTrend = stats?.ratingTrend ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            'So sánh hiệu suất (Tuần này vs Tuần trước)',
            style: TextStyle(
              color: AdminColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (isMobile)
          Column(
            children: [
              ComparisonCard(
                title: 'Doanh thu',
                currentValue: formatRevenue(currentRevenue),
                previousValue: formatRevenue(previousRevenue),
                unit: getRevenueUnit(currentRevenue),
                trend: revenueTrend,
                trendColor: revenueTrend >= 0
                    ? AdminColors.success
                    : AdminColors.error,
              ),
              const SizedBox(height: 12),
              ComparisonCard(
                title: 'Đơn hàng',
                currentValue: currentOrders.toString(),
                previousValue: previousOrders.toString(),
                unit: 'đơn',
                trend: ordersTrend,
                trendColor: ordersTrend >= 0
                    ? AdminColors.success
                    : AdminColors.error,
              ),
              const SizedBox(height: 12),
              ComparisonCard(
                title: 'Khách hàng mới',
                currentValue: currentCustomers.toString(),
                previousValue: previousCustomers.toString(),
                unit: 'người',
                trend: customersTrend,
                trendColor: customersTrend >= 0
                    ? AdminColors.success
                    : AdminColors.error,
              ),
              const SizedBox(height: 12),
              ComparisonCard(
                title: 'Đánh giá khách hàng',
                currentValue: currentRating.toStringAsFixed(1),
                previousValue: previousRating.toStringAsFixed(1),
                unit: '⭐',
                trend: ratingTrend,
                trendColor: ratingTrend >= 0
                    ? AdminColors.success
                    : AdminColors.error,
              ),
            ],
          )
        else
          GridView.count(
            crossAxisCount: 4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 0,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              ComparisonCard(
                title: 'Doanh thu',
                currentValue: formatRevenue(currentRevenue),
                previousValue: formatRevenue(previousRevenue),
                unit: getRevenueUnit(currentRevenue),
                trend: revenueTrend,
                trendColor: revenueTrend >= 0
                    ? AdminColors.success
                    : AdminColors.error,
              ),
              ComparisonCard(
                title: 'Đơn hàng',
                currentValue: currentOrders.toString(),
                previousValue: previousOrders.toString(),
                unit: 'đơn',
                trend: ordersTrend,
                trendColor: ordersTrend >= 0
                    ? AdminColors.success
                    : AdminColors.error,
              ),
              ComparisonCard(
                title: 'Khách hàng mới',
                currentValue: currentCustomers.toString(),
                previousValue: previousCustomers.toString(),
                unit: 'người',
                trend: customersTrend,
                trendColor: customersTrend >= 0
                    ? AdminColors.success
                    : AdminColors.error,
              ),
              ComparisonCard(
                title: 'Đánh giá khách hàng',
                currentValue: currentRating.toStringAsFixed(1),
                previousValue: previousRating.toStringAsFixed(1),
                unit: '⭐',
                trend: ratingTrend,
                trendColor: ratingTrend >= 0
                    ? AdminColors.success
                    : AdminColors.error,
              ),
            ],
          ),
      ],
    );
  }

  // ✅ SKELETON LOADING - Hiển thị khi đang tải dữ liệu
  Widget _buildSkeletonLoading(bool isMobile) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header skeleton
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSkeletonBox(width: 150, height: 14, radius: 4),
              _buildSkeletonBox(width: 100, height: 36, radius: 8),
            ],
          ),
          const SizedBox(height: 12),

          // Comparison section skeleton
          _buildSkeletonBox(width: 280, height: 16, radius: 4),
          const SizedBox(height: 12),
          _buildComparisonSkeleton(isMobile),

          const SizedBox(height: 28),

          // Charts skeleton
          _buildChartsSkeleton(isMobile),
        ],
      ),
    );
  }

  // Skeleton cho comparison cards
  Widget _buildComparisonSkeleton(bool isMobile) {
    if (isMobile) {
      return Column(
        children: List.generate(4, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildComparisonCardSkeleton(),
          );
        }),
      );
    } else {
      return Row(
        children: List.generate(4, (index) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index < 3 ? 12 : 0),
              child: _buildComparisonCardSkeleton(),
            ),
          );
        }),
      );
    }
  }

  Widget _buildComparisonCardSkeleton() {
    return Container(
      height: 140,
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
          _buildSkeletonBox(width: 80, height: 14, radius: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSkeletonBox(width: 60, height: 28, radius: 4),
                  const SizedBox(height: 4),
                  _buildSkeletonBox(width: 40, height: 12, radius: 4),
                ],
              ),
              _buildSkeletonBox(width: 50, height: 24, radius: 12),
            ],
          ),
          _buildSkeletonBox(width: 100, height: 12, radius: 4),
        ],
      ),
    );
  }

  // Skeleton cho charts section
  Widget _buildChartsSkeleton(bool isMobile) {
    return Column(
      children: [
        // Revenue chart skeleton
        _buildChartCardSkeleton(height: 400),
        const SizedBox(height: 20),

        // Row 2: Top Products & Order Status
        if (!isMobile)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildChartCardSkeleton(height: 380)),
              const SizedBox(width: 20),
              Expanded(child: _buildChartCardSkeleton(height: 380)),
            ],
          )
        else
          Column(
            children: [
              _buildChartCardSkeleton(height: 350),
              const SizedBox(height: 20),
              _buildChartCardSkeleton(height: 350),
            ],
          ),

        const SizedBox(height: 20),

        // Row 3: Top Categories & Top Suppliers
        if (!isMobile)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildChartCardSkeleton(height: 380)),
              const SizedBox(width: 20),
              Expanded(child: _buildChartCardSkeleton(height: 380)),
            ],
          )
        else
          Column(
            children: [
              _buildChartCardSkeleton(height: 350),
              const SizedBox(height: 20),
              _buildChartCardSkeleton(height: 350),
            ],
          ),
      ],
    );
  }

  Widget _buildChartCardSkeleton({required double height}) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSkeletonBox(width: 120, height: 18, radius: 4),
                  const SizedBox(height: 8),
                  _buildSkeletonBox(width: 180, height: 14, radius: 4),
                ],
              ),
              _buildSkeletonBox(width: 80, height: 32, radius: 6),
            ],
          ),
          const SizedBox(height: 24),
          // Chart area skeleton
          Expanded(child: _buildChartAreaSkeleton()),
        ],
      ),
    );
  }

  Widget _buildChartAreaSkeleton() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(7, (index) {
            // Random heights for skeleton bars
            final heights = [0.6, 0.8, 0.5, 0.9, 0.7, 0.4, 0.75];
            return Container(
              width: constraints.maxWidth / 10,
              height: constraints.maxHeight * heights[index % heights.length],
              decoration: BoxDecoration(
                color: AdminColors.background,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSkeletonBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
