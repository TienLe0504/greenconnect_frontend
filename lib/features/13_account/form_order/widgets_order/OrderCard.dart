// lib/features/13_account/Profile/form_order/widgets/order_card.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/BLoCPattern/blocs/orders/orders_cubit.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart'; // ✅ Import CartItem
import 'package:green_connect/features/mobilePlaform/4_account/support/create_support_request_screen_mobile.dart';
import 'order_card_widgets/OrderCardHeader.dart';
import 'order_card_widgets/OrderCardProductItem.dart';
import 'order_card_widgets/OrderCardFooter.dart';
import 'order_card_widgets/ReviewProductDialog.dart';
import 'order_card_widgets/CancelOrderDialog.dart';

class OrderCard extends StatefulWidget {
  final Map<String, dynamic> orderData;
  final VoidCallback onTap;
  final String? currentTab; // ⭐ Add currentTab parameter
  final VoidCallback? onCancelSuccess; // 🆕 Callback khi hủy đơn thành công
  final VoidCallback?
  onConfirmReceivedSuccess; // 🆕 Callback khi xác nhận nhận hàng thành công

  const OrderCard({
    Key? key,
    required this.orderData,
    required this.onTap,
    this.currentTab,
    this.onCancelSuccess,
    this.onConfirmReceivedSuccess,
  }) : super(key: key);

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _isExpanded = false;
  bool _isHovering = false;
  bool? _cachedIsNarrow;
  double? _cachedWidth;

  // Helper method to get review status from orderData
  String? _getReviewStatus() {
    try {
      final orderStatus = widget.orderData['orderStatus'] as String?;
      final orderItems = widget.orderData['orderItems'] as List<dynamic>? ?? [];

      // Check if order is delivered
      if (orderStatus == 'DA_GIAO') {
        if (orderItems.isEmpty) return null;

        // ✅ Check if ALL products have been reviewed
        int totalProducts = orderItems.length;
        int reviewedProducts = 0;

        for (var item in orderItems) {
          if (item is Map<String, dynamic>) {
            // ✅ Tính hasReviewed từ reviews array
            final reviews = item['reviews'] as List<dynamic>? ?? [];

            // Empty array = chưa đánh giá, có phần tử = đã đánh giá
            if (reviews.isNotEmpty) {
              reviewedProducts++;
            }
          }
        }

        // If ALL products reviewed → DA_DANH_GIA
        // If at least 1 product NOT reviewed → CHUA_DANH_GIA
        return reviewedProducts == totalProducts
            ? 'DA_DANH_GIA'
            : 'CHUA_DANH_GIA';
      }
    } catch (e) {
      print('Error getting review status: $e');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> products = widget.orderData['orderItems'] ?? [];
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }
    final totalAmount = widget.orderData['totalPayment']?.toDouble() ?? 0.0;
    final reviewStatus = _getReviewStatus();

    // ✅ Tính số sản phẩm thực sự hiển thị ở tab "Đã đánh giá"
    final visibleProducts = widget.currentTab == 'DA_DANH_GIA'
        ? products.where((p) {
            final reviews =
                (p as Map<String, dynamic>)['reviews'] as List<dynamic>? ?? [];
            return reviews.isNotEmpty; // Chễ đếm sản phẩm đã đánh giá
          }).toList()
        : products; // Tab khác: hiển thị tất cả

    final visibleProductCount = visibleProducts.length;

    // ⭐ Đặc biệt cho tab CHƯA ĐÁNH GIÁ: Chỉ hiện sản phẩm chưa đánh giá
    if (widget.currentTab == 'CHUA_DANH_GIA') {
      final unreviewedProducts = products.where((p) {
        final reviews =
            (p as Map<String, dynamic>)['reviews'] as List<dynamic>? ?? [];
        return reviews.isEmpty; // Chỉ lấy sản phẩm chưa đánh giá
      }).toList();

      if (unreviewedProducts.isEmpty) {
        return const SizedBox.shrink();
      }

      // Hiển tất cả sản phẩm chưa đánh giá theo dạng flat list
      return Column(
        children: unreviewedProducts.map((product) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: OrderCardProductItem(
              product: product,
              orderId: widget.orderData['id'] as String?,
              currentTab: widget.currentTab,
              onReviewSuccess: () {
                // Sau khi đánh giá xong, rebuild để ẩn sản phẩm
                if (mounted) {
                  setState(() {});
                }
              },
            ),
          );
        }).toList(),
      );
    }

    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _isHovering = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovering = false;
        });
      },
      child: InkWell(
        onTap:
            (widget.currentTab == 'CHUA_DANH_GIA' ||
                widget.currentTab == 'DA_DANH_GIA')
            ? null
            : widget
                  .onTap, // ✅ Vô hiệu hóa click ở tab chưa đánh giá và đã đánh giá
        borderRadius: BorderRadius.circular(8),
        hoverColor: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.only(bottom: 0),
          decoration: const BoxDecoration(),
          child: Column(
            children: [
              // Header - Ẩn ở tab CHUA_DANH_GIA và DA_DANH_GIA
              if (widget.currentTab != 'CHUA_DANH_GIA' &&
                  widget.currentTab != 'DA_DANH_GIA')
                OrderCardHeader(
                  orderData: widget.orderData,
                  currentTab: widget.currentTab,
                ),

              if (widget.currentTab != 'CHUA_DANH_GIA' &&
                  widget.currentTab != 'DA_DANH_GIA')
                const SizedBox(height: 20),
              // Products + Footer
              LayoutBuilder(
                builder: (context, constraints) {
                  // Cache isNarrow với threshold 20px để tránh rebuild liên tục
                  final currentWidth = constraints.maxWidth;
                  if (_cachedWidth == null ||
                      (currentWidth - _cachedWidth!).abs() > 20) {
                    _cachedWidth = currentWidth;
                    _cachedIsNarrow = currentWidth < 600;
                  }
                  final isNarrow = _cachedIsNarrow ?? (currentWidth < 600);

                  // Widget danh sách sản phẩm
                  final productsWidget = RepaintBoundary(
                    child: Column(
                      children: [
                        // Sản phẩm đầu tiên
                        OrderCardProductItem(
                          product: products.first,
                          orderId: widget.orderData['id'] as String?,
                          currentTab: widget.currentTab,
                        ),

                        // Các sản phẩm còn lại (Animated)
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          child:
                              (_isExpanded ||
                                  widget.currentTab == 'DA_DANH_GIA')
                              ? Column(
                                  children: products
                                      .sublist(1)
                                      .map(
                                        (p) => Padding(
                                          padding: const EdgeInsets.only(
                                            top: 18.0, // Tăng từ 16 -> 18
                                          ),
                                          child: OrderCardProductItem(
                                            product: p,
                                            orderId:
                                                widget.orderData['id']
                                                    as String?,
                                            currentTab: widget.currentTab,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                )
                              : const SizedBox.shrink(),
                        ),

                        // Nút Xem thêm / Thu gọn - bỏ hiệu ứng hover
                        // ✅ Chỉ hiện nếu số sản phẩm hiển thị > 1 VÀ không phải tab CHUA_DANH_GIA hoặc DA_DANH_GIA
                        if (visibleProductCount > 1 &&
                            widget.currentTab != 'CHUA_DANH_GIA' &&
                            widget.currentTab != 'DA_DANH_GIA')
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    _isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    size: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _isExpanded
                                        ? 'Thu gọn'
                                        : 'Xem thêm ${visibleProductCount - 1} sản phẩm',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'Montserrat',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  );

                  // Widget footer - pass isHovering and currentTab
                  // ✅ Ẩn footer ở tab DA_DANH_GIA
                  final footerWidget = widget.currentTab == 'DA_DANH_GIA'
                      ? const SizedBox.shrink()
                      : RepaintBoundary(
                          child: OrderCardFooter(
                            totalItems: products.length,
                            totalAmount: totalAmount,
                            isHovering: _isHovering,
                            reviewStatus: reviewStatus,
                            orderStatus:
                                widget.orderData['orderStatus']
                                    as String?, // 🆕
                            paymentMethod:
                                widget.orderData['paymentMethod']
                                    as String?, // 🆕
                            currentTab: widget.currentTab,
                            orderCode:
                                widget.orderData['orderCode']
                                    as String?, // 🆕 Mã đơn hàng
                            actualDeliveryDate:
                                widget.orderData['actualDeliveryDate'] != null
                                ? DateTime.parse(
                                    widget.orderData['actualDeliveryDate']
                                        as String,
                                  )
                                : null, // 🆕 Ngày giao hàng thực tế
                            onRepurchase: () {
                              // 🆕 Transform orderItems to CartItem instances
                              final orderItems =
                                  widget.orderData['orderItems']
                                      as List<dynamic>? ??
                                  [];

                              print(
                                '🔄 [Repurchase] Transforming ${orderItems.length} items to CartItem',
                              );
                              print(
                                '📦 [Repurchase] Raw orderData keys: ${widget.orderData.keys.toList()}',
                              );

                              final paymentItems = orderItems.map((item) {
                                final itemMap = item as Map<String, dynamic>;

                                // 🔍 Debug: Log raw item structure
                                print(
                                  '\n--- Item ${orderItems.indexOf(item) + 1} ---',
                                );
                                print('   Keys: ${itemMap.keys.toList()}');
                                print(
                                  '   variantId: ${itemMap['variantId']} (${itemMap['variantId']?.runtimeType})',
                                );

                                final variantId = itemMap['variantId'];
                                final productVariant =
                                    itemMap['productVariant']
                                        as Map<String, dynamic>?;
                                final product =
                                    productVariant?['product']
                                        as Map<String, dynamic>?;
                                final medias =
                                    product?['medias'] as List<dynamic>? ?? [];

                                // 🔍 Debug: Log nested data
                                print(
                                  '   productVariant keys: ${productVariant?.keys.toList()}',
                                );
                                print(
                                  '   product keys: ${product?.keys.toList()}',
                                );
                                print('   medias count: ${medias.length}');
                                if (medias.isNotEmpty) {
                                  print('   first media: ${medias.first}');
                                }

                                // Tên sản phẩm = Tên product + Tên variant
                                final productName =
                                    product?['name'] ?? 'Unknown Product';
                                final variantName =
                                    productVariant?['name'] ?? '';
                                final fullName = variantName.isNotEmpty
                                    ? '$productName - $variantName'
                                    : productName;

                                // Giá từ đơn hàng cũ
                                final price = (itemMap['price'] is num)
                                    ? (itemMap['price'] as num).toDouble()
                                    : 0.0;
                                final quantity = (itemMap['quantity'] is int)
                                    ? itemMap['quantity'] as int
                                    : 1;

                                print('   📝 Parsed data:');
                                print('      name: $fullName');
                                print('      price: $price');
                                print('      quantity: $quantity');
                                print('      unit: ${productVariant?['unit']}');

                                // ⭐ Lấy stock quantity từ productVariant
                                final stockQuantity =
                                    (productVariant?['stockQuantity'] is int)
                                    ? productVariant!['stockQuantity'] as int
                                    : 0; // Default 0 nếu không có

                                // ✅ Tạo CartItem instance giống CheckOut
                                final cartItem = CartItem(
                                  id: 'repurchase-$variantId-${DateTime.now().millisecondsSinceEpoch}',
                                  variantId: variantId
                                      ?.toString(), // ⭐ Convert to String
                                  name: fullName,
                                  imageUrl: medias.isNotEmpty
                                      ? medias.first['mediaUrl']?.toString() ??
                                            ''
                                      : '',
                                  originalPrice: price,
                                  discountPrice: price,
                                  unit:
                                      productVariant?['unit']?.toString() ?? '',
                                  quantity: quantity,
                                  isSelected:
                                      true, // Auto-selected for repurchase
                                  stockQuantity:
                                      stockQuantity, // ⭐ Stock từ productVariant
                                );

                                print('   ✅ CartItem created:');
                                print('      id: ${cartItem.id}');
                                print('      variantId: ${cartItem.variantId}');
                                print('      name: ${cartItem.name}');
                                print('      imageUrl: ${cartItem.imageUrl}');
                                print(
                                  '      originalPrice: ${cartItem.originalPrice}',
                                );
                                print(
                                  '      discountPrice: ${cartItem.discountPrice}',
                                );
                                print(
                                  '      finalPrice: ${cartItem.finalPrice}',
                                );
                                print('      unit: ${cartItem.unit}');
                                print('      quantity: ${cartItem.quantity}');

                                return cartItem;
                              }).toList();

                              print(
                                '\n🛍️ [Repurchase] Navigating to payment with ${paymentItems.length} items',
                              );
                              context.goNamed('payment', extra: paymentItems);
                            },
                            onConfirmReceivedTap: () async {
                              // 🆕 Xác nhận đã nhận hàng
                              final orderId =
                                  widget.orderData['id'] as String? ?? '';
                              if (orderId.isEmpty) return;

                              // Hiển thị dialog xác nhận
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Xác nhận nhận hàng'),
                                  content: const Text(
                                    'Bạn xác nhận đã nhận được đơn hàng này?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text('Hủy'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                      ),
                                      child: const Text('Đã nhận hàng'),
                                    ),
                                  ],
                                ),
                              );

                              if (confirmed == true && context.mounted) {
                                try {
                                  await context
                                      .read<OrdersCubit>()
                                      .confirmOrderReceived(orderId: orderId);

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          '✅ Xác nhận nhận hàng thành công!',
                                        ),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                    widget.onConfirmReceivedSuccess?.call();
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '❌ Xác nhận thất bại: $e',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              }
                            },
                            onReturnRequestTap: () {
                              // 🆕 Chuyển đến trang yêu cầu hỗ trợ với mã đơn hàng điền sẵn
                              final orderCode =
                                  widget.orderData['orderCode'] as String? ??
                                  '';
                              final paymentMethod =
                                  widget.orderData['paymentMethod'] as String?;

                              // ✅ Check platform: Web dùng go_router, Mobile dùng Navigator
                              if (kIsWeb) {
                                // Web: Navigate với query params để điền sẵn form
                                final queryParams =
                                    'orderCode=$orderCode&requestType=HOAN_TIEN' +
                                    (paymentMethod != null
                                        ? '&paymentMethod=$paymentMethod'
                                        : '');
                                context.go(
                                  '/profile/support/form_request?$queryParams',
                                );
                              } else {
                                // Mobile: Navigate với MaterialPageRoute và truyền params
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        CreateSupportRequestScreenMobile(
                                          initialOrderCode: orderCode,
                                          initialRequestType: 'HOAN_TIEN',
                                          hideRefundOption:
                                              false, // ✅ Không ẩn (nhưng showOnly sẽ override)
                                          showOnlyRefund:
                                              true, // 🔹 CHỈ hiện "Hoàn tiền"
                                          paymentMethod: paymentMethod,
                                        ),
                                  ),
                                );
                              }
                            },
                            onCancelTap: () {
                              // 🆕 Hiển thị dialog hủy đơn hàng
                              showDialog(
                                context: context,
                                builder: (context) => CancelOrderDialog(
                                  orderId:
                                      widget.orderData['id'] as String? ?? '',
                                  paymentMethod:
                                      widget.orderData['paymentMethod']
                                          as String?,
                                  onCancelSuccess: () {
                                    widget.onCancelSuccess?.call();
                                    if (mounted) {
                                      setState(() {});
                                    }
                                  },
                                ),
                              );
                            },
                            onReviewTap: () {
                              // ✅ Check if there are any unreviewed products
                              final unreviewedProducts = products.where((
                                product,
                              ) {
                                final reviews =
                                    product['reviews'] as List<dynamic>? ?? [];

                                // ✅ Empty reviews array = chưa đánh giá
                                return reviews.isEmpty;
                              }).toList();

                              if (unreviewedProducts.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Tất cả sản phẩm đã được đánh giá',
                                    ),
                                  ),
                                );
                                return;
                              }

                              // ⭐ Show popup dialog instead of inline form
                              showDialog(
                                context: context,
                                builder: (context) => ReviewProductDialog(
                                  orderId:
                                      widget.orderData['id'] as String? ?? '',
                                  products: products
                                      .cast<Map<String, dynamic>>(),
                                  onSubmitSuccess: () {
                                    // ✅ Force rebuild entire OrderCard to recalculate reviewStatus
                                    if (mounted) {
                                      setState(() {
                                        // Trigger rebuild - reviewStatus will be recalculated
                                      });
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                        );

                  // Dùng AnimatedSwitcher cho transition mượt
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: isNarrow
                        ? Column(
                            key: const ValueKey('narrow'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              productsWidget,
                              const SizedBox(height: 8),
                              footerWidget,
                            ],
                          )
                        : Row(
                            key: const ValueKey('wide'),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: productsWidget),
                              const SizedBox(width: 8),
                              SizedBox(width: 200, child: footerWidget),
                            ],
                          ),
                  );
                },
              ),

              // Đường viền cách vào bắt đầu từ ảnh - ở dưới footer
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 96),
                child: Container(
                  height: 1,
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Color.fromARGB(255, 230, 230, 230),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
