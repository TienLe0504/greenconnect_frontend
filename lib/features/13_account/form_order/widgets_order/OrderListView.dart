// lib/features/13_account/Profile/form_order/widgets/order_list_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderCard.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderCardSkeleton.dart';
import 'package:green_connect/features/17_Product_hint/form_product_hint.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';
import '../cubit/form_order_cubit.dart';
import '../cubit/form_order_state.dart';

class OrderListView extends StatefulWidget {
  final Function(String) onOrderSelected;
  final ScrollController scrollController;

  const OrderListView({
    Key? key,
    required this.onOrderSelected,
    required this.scrollController,
  }) : super(key: key);

  @override
  State<OrderListView> createState() => _OrderListViewState();
}

class _OrderListViewState extends State<OrderListView> {
  late Map<String, dynamic> _selectedFilter;
  final List<Map<String, dynamic>> _dayFilters = [
    {'value': 'this_month', 'label': '30 ngày qua'},
    {'value': 'this_week', 'label': '7 ngày qua'},
    {'value': 'today', 'label': 'Hôm nay'},
    {'value': 'all', 'label': 'Tất cả thời gian'},
  ];
  late String _selectedTab = 'all';
  bool? _cachedHeaderIsNarrow;
  double? _cachedHeaderWidth;
  late int _lastResetTime = 0;
  final List<Map<String, dynamic>> _tabs = [
    {'id': 'all', 'label': 'Tất cả'},
    {'id': 'DANG_CHO', 'label': 'Đang chờ'},
    {'id': 'DA_XAC_NHAN', 'label': 'Đã xác nhận'},
    {'id': 'DANG_GIAO', 'label': 'Đang giao'},
    {'id': 'DA_GIAO', 'label': 'Đã giao'},
    {'id': 'DA_HUY', 'label': 'Đã hủy'},
    {'id': 'CHUA_DANH_GIA', 'label': 'Chưa đánh giá'},
    {'id': 'DA_DANH_GIA', 'label': 'Đã đánh giá'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedFilter = _dayFilters.first;
    context.read<FormOrderCubit>().loadOrders(
      dateFilter: _selectedFilter['value'],
      statusFilter: _selectedTab,
      page: 0,
    );

    // Listen signal reset tab
    scrollSignal.addListener(_onScrollResetSignal);

    // Lắng nghe scroll từ parent controller để load more
    widget.scrollController.addListener(_onScroll);
  }

  void _onScrollResetSignal() {
    // Reset tab về "Tất cả" khi signal phát
    if (scrollSignal.lastResetTime != _lastResetTime) {
      _lastResetTime = scrollSignal.lastResetTime;
      _resetTab();
    }
  }

  void _resetTab() {
    setState(() {
      _selectedTab = 'all';
      _selectedFilter = _dayFilters.first;
    });
    // Reload orders với filter mặc định
    context.read<FormOrderCubit>().loadOrders(
      dateFilter: _selectedFilter['value'],
      statusFilter: _selectedTab,
      page: 0,
    );
  }

  @override
  void dispose() {
    scrollSignal.removeListener(_onScrollResetSignal);
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<FormOrderCubit>().loadMoreOrders();
    }
  }

  bool get _isBottom {
    if (!widget.scrollController.hasClients) return false;
    final maxScroll = widget.scrollController.position.maxScrollExtent;
    final currentScroll = widget.scrollController.offset;
    return currentScroll >= (maxScroll * 0.9); // Load khi scroll 90%
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1160;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  const SizedBox(height: 16),
                  _buildHeader(),
                  const SizedBox(height: 16),
                  // Tabs
                  _buildTabs(),
                  const SizedBox(height: 14),
                  // Content
                  _buildContent(),
                ],
              ),
            ),
            if (isDesktop) const SizedBox(width: 60),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    // SỬA ĐỔI: Đã gỡ bỏ widget Padding(horizontal: 16) bọc bên ngoài
    return LayoutBuilder(
      builder: (context, constraints) {
        // Cache isNarrow với threshold 30px để tránh rebuild liên tục
        final currentWidth = constraints.maxWidth;
        if (_cachedHeaderWidth == null ||
            (currentWidth - _cachedHeaderWidth!).abs() > 30) {
          _cachedHeaderWidth = currentWidth;
          _cachedHeaderIsNarrow = currentWidth < 600;
        }
        final isNarrow = _cachedHeaderIsNarrow ?? (currentWidth < 600);

        if (isNarrow) {
          return RepaintBoundary(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Đơn hàng của tôi',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  const SizedBox(height: 12),
                  BlocBuilder<FormOrderCubit, FormOrderState>(
                    builder: (context, state) {
                      if (state is FormOrderLoaded) {
                        return Row(
                          children: [
                            Text(
                              '${state.totalOrders} đơn hàng',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                            const SizedBox(width: 16),
                            _buildDaysFilterDropdown(),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          );
        }

        // Layout ngang cho desktop
        return RepaintBoundary(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Đơn hàng của tôi',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ),
                BlocBuilder<FormOrderCubit, FormOrderState>(
                  builder: (context, state) {
                    if (state is FormOrderLoaded) {
                      // SỬA ĐỔI: Bọc Text và Dropdown trong Row
                      return Row(
                        children: [
                          Text(
                            '${state.totalOrders} đơn hàng',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: const Color.fromARGB(255, 0, 0, 0),
                              fontFamily: 'Montserrat',
                            ),
                          ),
                          // BỔ SUNG: Khoảng cách
                          const SizedBox(width: 16),
                          // BỔ SUNG: Bộ lọc
                          _buildDaysFilterDropdown(),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDaysFilterDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Map<String, dynamic>>(
          value: _selectedFilter,
          isDense: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.grey.shade700,
          ),
          selectedItemBuilder: (BuildContext context) {
            return _dayFilters.map<Widget>((Map<String, dynamic> filter) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  filter['label'],
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                    fontFamily: 'Montserrat',
                  ),
                ),
              );
            }).toList();
          },
          items: _dayFilters.map((filter) {
            return DropdownMenuItem<Map<String, dynamic>>(
              value: filter,
              child: Text(
                filter['label'],
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Montserrat',
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedFilter = value);
              context.read<FormOrderCubit>().changeDaysFilter(value['value']);
            }
          },
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Wrap(
          spacing: 8, // Khoảng cách giữa các tab ngang
          runSpacing: 8, // Khoảng cách giữa các dòng tab
          children: _tabs.map((tab) {
            final isSelected = _selectedTab == tab['id'];
            return GestureDetector(
              onTap: () {
                setState(() => _selectedTab = tab['id']);
                context.read<FormOrderCubit>().switchTab(tab['id']);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color.fromARGB(255, 14, 63, 177)
                      : const Color(0xFFECF0F9),
                  border: Border.all(
                    color: isSelected
                        ? const Color.fromARGB(255, 14, 63, 177)
                        : const Color(0xFFECF0F9),
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  tab['label'],
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey.shade800,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<FormOrderCubit, FormOrderState>(
      builder: (context, state) {
        // 📝 Xử lý Detail states - hiển thị list state trước đó
        if (state is FormOrderDetailLoading) {
          final prevState = state.previousListState;
          if (prevState != null) {
            // Hiển thị list từ state trước đó (không bị mất)
            return _buildLoadedList(prevState);
          }
          // Fallback: skeleton nếu không có previous state
          return _buildSkeletonList();
        }

        if (state is FormOrderDetailLoaded) {
          final prevState = state.previousListState;
          if (prevState != null) {
            // Hiển thị list từ state trước đó
            return _buildLoadedList(prevState);
          }
          // Fallback: empty nếu không có previous state
          return const Center(
            child: Text(
              'Đang xem chi tiết đơn hàng',
              style: TextStyle(fontFamily: 'Montserrat'),
            ),
          );
        }

        if (state is FormOrderLoading) {
          // Skeleton loading giống Shopee
          return _buildSkeletonList();
        }

        if (state is FormOrderLoadingMore) {
          // Đang load thêm: hiển thị danh sách hiện tại + skeleton ở dưới
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              // SỬA ĐỔI: Thêm crossAxisAlignment.start
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...state.currentOrders.map(
                  (order) => OrderCard(
                    orderData: order,
                    currentTab: _selectedTab, // ⭐ Pass currentTab
                    onTap: () => widget.onOrderSelected(order['id']),
                    onCancelSuccess: () {
                      context.read<FormOrderCubit>().loadOrders(
                        dateFilter: _selectedFilter['value'],
                        statusFilter: _selectedTab,
                        page: 0,
                      );
                    },
                    onConfirmReceivedSuccess: () {
                      context.read<FormOrderCubit>().loadOrders(
                        dateFilter: _selectedFilter['value'],
                        statusFilter: _selectedTab,
                        page: 0,
                      );
                    },
                  ),
                ),
                // Skeleton loading ở dưới khi load more
                const OrderCardSkeleton(),
              ],
            ),
          );
        }

        if (state is FormOrderLoaded) {
          return _buildLoadedList(state);
        }

        if (state is FormOrderError) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(
                color: Colors.red,
                fontFamily: 'Montserrat',
              ),
            ),
          );
        }
        return const Center(
          child: Text(
            'Chưa có dữ liệu',
            style: TextStyle(fontFamily: 'Montserrat'),
          ),
        );
      },
    );
  }

  /// 📋 Build loaded list widget
  Widget _buildLoadedList(FormOrderLoaded state) {
    if (state.orders.isEmpty) {
      // ✅ Khi không có sản phẩm, vẫn hiển thị Product Hint
      return Column(
        children: [
          _buildEmptyState(),
          const SizedBox(height: 20),
          const FormProductHint(),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        // SỬA ĐỔI: Thêm crossAxisAlignment.start
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...state.orders
              .map(
                (order) => RepaintBoundary(
                  child: OrderCard(
                    key: ValueKey(order['id']),
                    orderData: order,
                    currentTab: _selectedTab, // ⭐ Pass currentTab
                    onTap: () => widget.onOrderSelected(order['id']),
                    onCancelSuccess: () {
                      // 🔄 Reload danh sách sau khi hủy đơn thành công
                      context.read<FormOrderCubit>().loadOrders(
                        dateFilter: _selectedFilter['value'],
                        statusFilter: _selectedTab,
                        page: 0,
                      );
                    },
                    onConfirmReceivedSuccess: () {
                      // 🔄 Reload danh sách sau khi xác nhận nhận hàng
                      context.read<FormOrderCubit>().loadOrders(
                        dateFilter: _selectedFilter['value'],
                        statusFilter: _selectedTab,
                        page: 0,
                      );
                    },
                  ),
                ),
              )
              .toList(),

          // ✅ Hiện Product Hint khi không còn đơn hàng để load
          if (!state.hasMore)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: FormProductHint(),
            ),
        ],
      ),
    );
  }

  /// 💀 Build skeleton loading list
  Widget _buildSkeletonList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        // SỬA ĐỔI: Thêm crossAxisAlignment.start
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          3, // Hiển thị 3 skeleton cards
          (index) => const OrderCardSkeleton(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // Hình minh họa
        Image.asset(
          'lib/Image/cart0.png',
          width: 240,
          height: 240,
          errorBuilder: (context, error, stackTrace) {
            // Fallback nếu chưa có hình
            return Icon(
              Icons.shopping_cart_outlined,
              size: 100,
              color: Colors.blue.shade700,
            );
          },
        ),
        const SizedBox(height: 16),
        const Text(
          'Không có đơn hàng gần đây',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            // ✅ Navigate đến trang home
            context.go('/');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 25, 81, 210),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Bắt đầu Mua sắm',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'Montserrat',
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
