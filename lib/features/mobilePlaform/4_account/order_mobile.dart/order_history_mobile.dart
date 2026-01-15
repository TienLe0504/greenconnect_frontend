// lib/features/mobilePlaform/4_account/order_mobile.dart/order_history_mobile.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_cubit.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_state.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderCard.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderCardSkeleton.dart';

/// Lịch sử đơn hàng (Tất cả đơn hàng) cho Mobile Platform
class OrderHistoryMobile extends StatefulWidget {
  final Function(String) onOrderSelected;
  final ScrollController scrollController;
  final VoidCallback onClose;

  const OrderHistoryMobile({
    super.key,
    required this.onOrderSelected,
    required this.scrollController,
    required this.onClose,
  });

  @override
  State<OrderHistoryMobile> createState() => _OrderHistoryMobileState();
}

class _OrderHistoryMobileState extends State<OrderHistoryMobile> {
  @override
  void initState() {
    super.initState();
    // Load tất cả đơn hàng ban đầu (statusFilter = 'all')
    context.read<FormOrderCubit>().loadOrders(
      dateFilter: 'all',
      statusFilter: 'all',
      page: 0,
    );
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
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1951D2)),
          onPressed: widget.onClose,
        ),
        title: const Text(
          'Lịch sử đơn hàng',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1951D2),
            fontFamily: 'Montserrat',
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Header với số lượng đơn hàng
          _buildHeader(),

          // Nội dung danh sách (scrollable)
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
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
        ],
      ),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<FormOrderCubit, FormOrderState>(
      builder: (context, state) {
        if (state is FormOrderLoading) {
          // Skeleton loading - hiển thị 5 skeleton cards
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(
              5,
              (index) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: const OrderCardSkeleton(),
              ),
            ),
          );
        }

        // Khi loading more: hiển thị danh sách hiện tại + skeleton ở dưới
        if (state is FormOrderLoadingMore) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hiển thị tất cả orders hiện tại
              ...state.currentOrders.map(
                (order) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: OrderCard(
                    orderData: order,
                    onTap: () {
                      widget.onOrderSelected(order['id']);
                    },
                  ),
                ),
              ),
              // Skeleton ở dưới khi load more
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: const OrderCardSkeleton(),
              ),
            ],
          );
        }

        if (state is FormOrderLoaded) {
          if (state.orders.isEmpty) {
            return _buildEmptyState();
          }

          // Hiển thị danh sách orders
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...state.orders.map(
                (order) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: OrderCard(
                    orderData: order,
                    onTap: () {
                      widget.onOrderSelected(order['id']);
                    },
                  ),
                ),
              ),
            ],
          );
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
          'Không có đơn hàng',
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
            // Navigate to shopping page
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
