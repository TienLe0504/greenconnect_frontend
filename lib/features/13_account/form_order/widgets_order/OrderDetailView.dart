// lib/features/13_account/Profile/form_order/widgets/order_detail_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/form_order_cubit.dart';
import '../cubit/form_order_state.dart';
import 'order_detail_widgets/OrderDetailHeader.dart';
import 'order_detail_widgets/OrderTimeline.dart';
import 'order_detail_widgets/OrderAddressSection.dart';
import 'order_detail_widgets/OrderProductsSection.dart';
import 'order_detail_widgets/OrderPaymentSection.dart';
import 'order_detail_widgets/OrderActionButtons.dart';
import 'order_detail_widgets/OrderDetailSkeleton.dart';

class OrderDetailView extends StatefulWidget {
  final String? orderId;
  final VoidCallback onBack;
  final String? breadcrumbTitle; // Title động cho breadcrumb

  const OrderDetailView({
    Key? key,
    required this.orderId,
    required this.onBack,
    this.breadcrumbTitle,
  }) : super(key: key);

  @override
  State<OrderDetailView> createState() => _OrderDetailViewState();
}

class _OrderDetailViewState extends State<OrderDetailView> {
  bool? _cachedIsNarrow;
  double? _cachedWidth;

  @override
  void initState() {
    super.initState();
    _loadOrderDetail();
  }

  /// 🔄 Load order detail via Cubit (with SWR cache)
  void _loadOrderDetail() {
    if (widget.orderId == null || widget.orderId!.isEmpty) {
      return;
    }
    print('🔍 [OrderDetailView] Loading order: ${widget.orderId}');
    context.read<FormOrderCubit>().loadOrderDetail(widget.orderId!);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FormOrderCubit, FormOrderState>(
      builder: (context, state) {
        // 🔄 Loading state
        if (state is FormOrderDetailLoading) {
          return const OrderDetailSkeleton();
        }

        // ❌ Error state
        if (state is FormOrderError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.red,
                    fontFamily: 'Montserrat',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _loadOrderDetail,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                ),
              ],
            ),
          );
        }

        // ✅ Loaded state
        if (state is FormOrderDetailLoaded) {
          final orderData = state.order;

          // 📝 Transform API response to widget-friendly structure
          print('🔍 [OrderDetailView] Order data keys: ${orderData.keys}');
          print(
            '🔍 [OrderDetailView] statusHistory: ${orderData['statusHistory']}',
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

          return ListView(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              OrderDetailHeader(
                orderId: orderData['orderCode'] as String? ?? widget.orderId,
                onBack: widget.onBack,
                breadcrumbTitle: widget.breadcrumbTitle ?? 'Đơn hàng của tôi',
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // Cache isNarrow với threshold 30px để tránh rebuild liên tục
                        final currentWidth = constraints.maxWidth;
                        if (_cachedWidth == null ||
                            (currentWidth - _cachedWidth!).abs() > 30) {
                          _cachedWidth = currentWidth;
                          _cachedIsNarrow = currentWidth < 700;
                        }
                        final isNarrow =
                            _cachedIsNarrow ?? (currentWidth < 700);

                        final timelineWidget = RepaintBoundary(
                          child: OrderTimeline(timeline: order['timeline']),
                        );

                        final addressWidget = RepaintBoundary(
                          child: OrderAddressSection(
                            addressInfo: order['addressInfo'],
                          ),
                        );

                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: isNarrow
                              ? Column(
                                  key: const ValueKey('narrow'),
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    timelineWidget,
                                    const SizedBox(height: 24),
                                    addressWidget,
                                  ],
                                )
                              : Row(
                                  key: const ValueKey('wide'),
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: timelineWidget),
                                    const SizedBox(width: 24),
                                    Expanded(child: addressWidget),
                                  ],
                                ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    OrderProductsSection(order: order),
                    const SizedBox(height: 24),
                    OrderPaymentSection(paymentInfo: order['paymentInfo']),
                    const SizedBox(height: 24),
                    const OrderActionButtons(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          );
        }

        // ⚠️ Default state (initial)
        return const Center(
          child: Text(
            "Không có dữ liệu chi tiết.",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontFamily: 'Montserrat',
            ),
          ),
        );
      },
    );
  }
}
