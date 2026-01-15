// lib/features/mobilePlaform/4_account/order_mobile.dart/order_detail_mobile.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_cubit.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_state.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/order_detail_widgets/OrderDetailHeader.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/order_detail_widgets/OrderAddressSection.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/order_detail_widgets/OrderTimeline.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/order_detail_widgets/OrderPaymentSection.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/order_detail_widgets/OrderProductsSection.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/order_detail_widgets/OrderActionButtons.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/order_detail_widgets/OrderDetailSkeleton.dart';

/// Chi tiết đơn hàng cho Mobile Platform
/// Trang độc lập với header và body riêng
class OrderDetailMobile extends StatefulWidget {
  final String orderId;
  final VoidCallback onClose;
  final ScrollController scrollController;

  const OrderDetailMobile({
    super.key,
    required this.orderId,
    required this.onClose,
    required this.scrollController,
  });

  @override
  State<OrderDetailMobile> createState() => _OrderDetailMobileState();
}

class _OrderDetailMobileState extends State<OrderDetailMobile> {
  bool _showBorder = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
    // Load chi tiết đơn hàng
    _loadOrderDetail();
  }

  void _loadOrderDetail() {
    if (widget.orderId.isEmpty) return;
    print('🔍 [OrderDetailMobile] Loading order: ${widget.orderId}');
    context.read<FormOrderCubit>().loadOrderDetail(widget.orderId);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (widget.scrollController.offset > 0 && !_showBorder) {
      setState(() => _showBorder = true);
    } else if (widget.scrollController.offset <= 0 && _showBorder) {
      setState(() => _showBorder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        elevation: _showBorder ? 1 : 0,
        backgroundColor: Colors.white,
        leading: const SizedBox.shrink(), // Không có leading icon
        title: BlocBuilder<FormOrderCubit, FormOrderState>(
          builder: (context, state) {
            String orderCode = widget.orderId;
            if (state is FormOrderDetailLoaded) {
              orderCode = state.order['orderCode'] ?? widget.orderId;
            }
            return Text(
              'Mã đơn hàng: $orderCode',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color.fromARGB(255, 137, 137, 137),
                fontFamily: 'Montserrat',
              ),
            );
          },
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF1951D2)),
            onPressed: () {
              // 🔙 Restore list state khi đóng detail (giống web)
              context.read<FormOrderCubit>().restoreListState();
              widget.onClose();
            },
          ),
        ],
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<FormOrderCubit, FormOrderState>(
      builder: (context, state) {
        // 🔄 Loading state - Hiển thị skeleton loading (SWR pattern)
        if (state is FormOrderDetailLoading) {
          return const OrderDetailSkeleton(); // ✅ Skeleton loading thay vì circle
        }

        // ❌ Error state
        if (state is FormOrderError) {
          return _buildErrorWidget(state.message);
        }

        // ✅ Loaded state
        if (state is FormOrderDetailLoaded) {
          final orderData = state.order;

          // 📝 Transform API response to widget-friendly structure
          print('🔍 [OrderDetailMobile] Order data keys: ${orderData.keys}');
          print(
            '🔍 [OrderDetailMobile] statusHistory: ${orderData['statusHistory']}',
          );

          final order = {
            ...orderData,
            // Timeline from statusHistory
            'timeline': orderData['statusHistory'] ?? [],
            // Address info
            'addressInfo': {
              'recipientName': orderData['recipientName'] ?? '',
              'recipientPhone': orderData['recipientPhone'] ?? '',
              'deliveryAddress': orderData['deliveryAddress'] ?? '',
            },
            // Payment info
            'paymentInfo': {
              'totalPayment': orderData['totalPayment'] ?? 0,
              'shippingFee': orderData['shippingFee'] ?? 0,
              'voucherDiscount': orderData['voucherDiscount'] ?? 0,
              'paymentMethod': orderData['paymentMethod'] ?? 'COD',
              'paymentStatus': orderData['paymentStatus'] ?? 'CHUA_THANH_TOAN',
            },
            // Shop name for products section
            'shopName': orderData['shopName'] ?? 'Green Connect',
          };

          return SingleChildScrollView(
            controller: widget.scrollController,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Address Section
                  OrderAddressSection(addressInfo: order['addressInfo']),
                  const SizedBox(height: 16),

                  // Timeline
                  OrderTimeline(timeline: order['timeline']),
                  const SizedBox(height: 16),

                  // Products Section
                  OrderProductsSection(order: order),
                  const SizedBox(height: 16),

                  // Payment Section
                  OrderPaymentSection(paymentInfo: order['paymentInfo']),
                  const SizedBox(height: 16),

                  // Action Buttons
                  const OrderActionButtons(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        }

        // ⚠️ Default state (initial or no detail loaded)
        return _buildErrorWidget('Không thể tải thông tin đơn hàng');
      },
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.red,
              fontFamily: 'Montserrat',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: widget.onClose,
            child: const Text(
              'Đóng',
              style: TextStyle(fontSize: 14, fontFamily: 'Montserrat'),
            ),
          ),
        ],
      ),
    );
  }
}
