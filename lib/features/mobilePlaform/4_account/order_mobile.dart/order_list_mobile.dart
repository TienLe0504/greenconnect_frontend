// lib/features/mobilePlaform/4_account/order_mobile.dart/order_list_mobile.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_cubit.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_state.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderCard.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderCardSkeleton.dart';
import 'package:green_connect/features/mobilePlaform/1_home/screens/home_screen_mobile.dart';
import 'order_history_mobile.dart';

/// Danh sách đơn hàng cho Mobile Platform
class OrderListMobile extends StatefulWidget {
  final Function(String) onOrderSelected;
  final ScrollController scrollController;

  const OrderListMobile({
    super.key,
    required this.onOrderSelected,
    required this.scrollController,
  });

  @override
  State<OrderListMobile> createState() => _OrderListMobileState();
}

class _OrderListMobileState extends State<OrderListMobile> {
  late String _selectedTab = 'all'; // Mặc định là "Tất cả"
  late Map<String, dynamic> _selectedFilter;

  final List<Map<String, dynamic>> _dayFilters = [
    {'value': 'all', 'label': 'Tất cả thời gian'},
  ];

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
    _selectedFilter = _dayFilters.last; // Mặc định "Tất cả thời gian"

    // 🔄 Load đơn hàng ban đầu - kiểm tra review status như web
    final cubit = context.read<FormOrderCubit>();
    if (_selectedTab == 'CHUA_DANH_GIA' || _selectedTab == 'DA_DANH_GIA') {
      // ✅ Review tab - gọi endpoint riêng
      cubit.loadOrdersByReviewStatus(
        reviewStatus: _selectedTab,
        dateFilter: _selectedFilter['value'],
        page: 0,
      );
    } else {
      // ✅ Regular tab - gọi endpoint bình thường
      cubit.loadOrders(
        dateFilter: _selectedFilter['value'],
        statusFilter: _selectedTab,
        page: 0,
      );
    }

    // Lắng nghe scroll để load more
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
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
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header với history icon
        _buildHeader(),

        // Tabs (cuộn ngang)
        _buildTabs(),

        // Nội dung danh sách (scrollable)
        Expanded(
          child: SingleChildScrollView(
            controller: widget.scrollController,
            child: _buildContent(),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          BlocBuilder<FormOrderCubit, FormOrderState>(
            builder: (context, state) {
              if (state is FormOrderLoaded) {
                return Text(
                  '${state.totalOrders} đơn hàng',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                    fontFamily: 'Montserrat',
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          // ✅ Đã ẩn nút lịch sử (history icon)
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _tabs.map((tab) {
            final isSelected = _selectedTab == tab['id'];
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTab = tab['id'];
                  });
                  // Switch tab - sẽ tự động detect review status và gọi đúng API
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
        // 📝 Xử lý Detail states - hiển thị list state trước đó (giống web)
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
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Text(
                'Đang xem chi tiết đơn hàng',
                style: TextStyle(fontFamily: 'Montserrat'),
              ),
            ),
          );
        }

        if (state is FormOrderLoading) {
          // Skeleton loading - hiển thị 5 skeleton cards
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(5, (index) => const OrderCardSkeleton()),
            ),
          );
        }

        // Khi loading more: hiển thị danh sách hiện tại + skeleton ở dưới
        if (state is FormOrderLoadingMore) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hiển thị tất cả orders hiện tại
                ...state.currentOrders.map(
                  (order) => OrderCard(
                    orderData: order,
                    currentTab: _selectedTab, // ⭐ Pass currentTab for mobile
                    onTap: () {
                      widget.onOrderSelected(order['id']);
                    },
                  ),
                ),
                // Skeleton ở dưới khi load more
                const OrderCardSkeleton(),
              ],
            ),
          );
        }

        if (state is FormOrderLoaded) {
          return _buildLoadedList(state);
        }

        if (state is FormOrderError) {
          return Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              children: [
                const Icon(Icons.error_outline, size: 80, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                    fontFamily: 'Montserrat',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  /// 📋 Build loaded list widget (extracted for reuse)
  Widget _buildLoadedList(FormOrderLoaded state) {
    if (state.orders.isEmpty) {
      return _buildEmptyState();
    }

    // Hiển thị danh sách orders
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...state.orders.map(
            (order) => OrderCard(
              orderData: order,
              currentTab: _selectedTab, // ⭐ Pass currentTab for mobile
              onTap: () {
                widget.onOrderSelected(order['id']);
              },
            ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          5, // Hiển thị 5 skeleton cards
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
            // ✅ Navigate về trang home (mobile)
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreenMobile()),
            );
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
