// lib/features/18_payment/screens/payment_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/Profile/models/address_model.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import '../cubit/payment_cubit.dart';
import '../cubit/payment_state.dart';
import '../widgets/payment_header.dart';
import '../widgets/payment_left_section.dart';
import '../widgets/payment_right_section.dart';

class PaymentScreen extends StatefulWidget {
  final List<dynamic> cartItems;
  final Address? defaultAddress;
  final int availablePoints;

  const PaymentScreen({
    Key? key,
    required this.cartItems,
    this.defaultAddress,
    this.availablePoints = 0,
  }) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late bool _usePoints;

  @override
  void initState() {
    super.initState();
    _usePoints = false;
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Tính tổng từ cartItems
    final cartTotal = _calculateTotal();

    return BlocProvider(
      create: (context) =>
          PaymentCubit(context.read<AuthCubit>())..initializePayment(
            subtotal: cartTotal,
            cartItems: widget.cartItems,
            defaultAddress: widget.defaultAddress,
            availablePoints: widget.availablePoints,
          ),
      child: Theme(
        data: Theme.of(context).copyWith(
          textTheme: Theme.of(
            context,
          ).textTheme.apply(fontFamily: 'Montserrat'),
        ),
        child: _PaymentScreenView(
          usePoints: _usePoints,
          onUsePointsChanged: (value) {
            setState(() => _usePoints = value);
          },
        ),
      ),
    );
  }

  // ✅ Tính tổng tiền từ danh sách sản phẩm
  // ✅ FIXED FOR WEB RELEASE: Ép kiểu an toàn cho JavaScript
  double _calculateTotal() {
    if (widget.cartItems.isEmpty) {
      debugPrint('💰 [PaymentScreen] _calculateTotal(): No items');
      return 0.0;
    }

    double total = 0.0; // ✅ Khởi tạo rõ ràng là double
    debugPrint(
      '💰 [PaymentScreen] _calculateTotal() - ${widget.cartItems.length} items',
    );

    for (final item in widget.cartItems) {
      try {
        double price = 0.0;
        int quantity = 1;
        String itemName = 'Unknown';

        // ✅ FIXED FOR WEB RELEASE: Không dùng runtimeType.toString() vì bị minify
        // Thay vào đó, check trực tiếp bằng cách thử truy cập properties

        // Hỗ trợ Map từ JSON (Buy Now, Repurchase) - check trước
        if (item is Map) {
          final rawOrigPrice = item['originalPrice'];
          final rawDiscPrice = item['discountPrice'] ?? item['finalPrice'];

          // ✅ FIXED: Ép kiểu an toàn cho Web Release
          if (rawDiscPrice != null && rawDiscPrice is num && rawDiscPrice > 0) {
            price = rawDiscPrice.toDouble();
          } else if (rawOrigPrice != null && rawOrigPrice is num) {
            price = rawOrigPrice.toDouble();
          }

          final rawQty = item['quantity'];
          if (rawQty is int) {
            quantity = rawQty;
          } else if (rawQty is num) {
            quantity = rawQty.toInt();
          } else if (rawQty != null) {
            quantity = int.tryParse(rawQty.toString()) ?? 1;
          }

          itemName = item['name']?.toString() ?? 'Unknown';
          debugPrint('  📦 [Map] $itemName: price=$price x qty=$quantity');
        }
        // Hỗ trợ CartItem từ CheckOut (class với properties) - KHÔNG dùng runtimeType
        else if (item != null) {
          try {
            // ✅ FIXED: Truy cập trực tiếp qua dynamic, KHÔNG check runtimeType
            final dynamic dynItem = item;

            // Lấy name
            itemName = dynItem.name?.toString() ?? 'Unknown';

            // ✅ QUAN TRỌNG: Trên Web, getter 'finalPrice' có thể không hoạt động
            // Thử lấy originalPrice và discountPrice trực tiếp trước
            final rawOrigPrice = dynItem.originalPrice;
            final rawDiscPrice = dynItem.discountPrice;

            debugPrint('  🔍 [CartItem] $itemName:');
            debugPrint(
              '      rawOrigPrice: $rawOrigPrice (${rawOrigPrice.runtimeType})',
            );
            debugPrint(
              '      rawDiscPrice: $rawDiscPrice (${rawDiscPrice.runtimeType})',
            );

            // Tính price từ discountPrice hoặc originalPrice
            if (rawDiscPrice != null &&
                rawDiscPrice is num &&
                rawDiscPrice > 0) {
              price = rawDiscPrice.toDouble();
              debugPrint('      → Using discountPrice: $price');
            } else if (rawOrigPrice != null && rawOrigPrice is num) {
              price = rawOrigPrice.toDouble();
              debugPrint('      → Using originalPrice: $price');
            } else {
              // Fallback: Thử getter finalPrice
              try {
                final rawFinalPrice = dynItem.finalPrice;
                debugPrint(
                  '      rawFinalPrice: $rawFinalPrice (${rawFinalPrice.runtimeType})',
                );
                if (rawFinalPrice is num) {
                  price = rawFinalPrice.toDouble();
                  debugPrint('      → Using finalPrice: $price');
                }
              } catch (e) {
                debugPrint('      ⚠️ Cannot access finalPrice: $e');
              }
            }

            // Lấy quantity - ép qua num trước
            final rawQty = dynItem.quantity;
            debugPrint('      rawQty: $rawQty (${rawQty.runtimeType})');
            if (rawQty is int) {
              quantity = rawQty;
            } else if (rawQty is num) {
              quantity = rawQty.toInt();
            } else if (rawQty != null) {
              quantity = int.tryParse(rawQty.toString()) ?? 1;
            }

            debugPrint('      → Final: price=$price, qty=$quantity');
          } catch (e) {
            debugPrint('  ❌ Error accessing CartItem properties: $e');
          }
        }

        final double itemTotal = price * quantity;
        total = total + itemTotal; // ✅ Tránh += với dynamic

        debugPrint('  💵 $itemName: price=$price x qty=$quantity = $itemTotal');
      } catch (e) {
        debugPrint('  ❌ Lỗi tính giá item: $e');
      }
    }

    debugPrint('💰 [PaymentScreen] Total calculated: $total');

    // ✅ Kiểm tra NaN (lỗi phổ biến trên Web Release)
    if (total.isNaN || total.isInfinite) {
      debugPrint('⚠️ [PaymentScreen] ERROR: Total is NaN or Infinite!');
      return 0.0;
    }

    // ✅ Chỉ cảnh báo nếu total = 0 nhưng có items
    if (total <= 0 && widget.cartItems.isNotEmpty) {
      debugPrint(
        '⚠️ [PaymentScreen] WARNING: Total is 0 but has items - check price data!',
      );
    }

    return total > 0 ? total : 0.0;
  }
}

class _PaymentScreenView extends StatelessWidget {
  final bool usePoints;
  final ValueChanged<bool> onUsePointsChanged;

  const _PaymentScreenView({
    required this.usePoints,
    required this.onUsePointsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PaymentCubit, PaymentState>(
      builder: (context, state) {
        if (state is PaymentLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is PaymentError) {
          return Scaffold(body: Center(child: Text('Lỗi: ${state.message}')));
        }

        if (state is PaymentSuccess) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, size: 80, color: Colors.green),
                  const SizedBox(height: 16),
                  Text('Đặt hàng thành công!'),
                  const SizedBox(height: 8),
                  Text('Mã đơn hàng: ${state.orderId}'),
                ],
              ),
            ),
          );
        }

        if (state is PaymentLoaded) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Header
                    const PaymentHeader(),

                    // Content (Left + Right)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 0),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final screenWidth = constraints.maxWidth;

                          // ✅ Breakpoints: 500px mobile, 800-1180px medium, 1245px large
                          if (screenWidth <= 500) {
                            // 📱 MOBILE (≤500px): Column layout - minimal padding
                            return Column(
                              children: [
                                // Left section
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: PaymentLeftSection(state: state),
                                ),
                                // Divider
                                Container(
                                  height: 2,
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  color: const Color.fromARGB(
                                    255,
                                    230,
                                    231,
                                    255,
                                  ),
                                ),
                                // Right section
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: PaymentRightSection(
                                    state: state,
                                    usePoints: usePoints,
                                    onUsePointsChanged: onUsePointsChanged,
                                    products:
                                        state.cartItems, // ✅ Truyền products
                                  ),
                                ),
                                const SizedBox(height: 20),
                              ],
                            );
                          } else if (screenWidth >= 800 &&
                              screenWidth <= 1180) {
                            // 📱 MEDIUM (800-1180px): Column layout - padding 110px each side
                            return SingleChildScrollView(
                              child: Column(
                                children: [
                                  // Left section - medium padding 110px
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 120,
                                    ),
                                    child: PaymentLeftSection(state: state),
                                  ),
                                  // Divider
                                  Container(
                                    height: 2,
                                    color: const Color.fromARGB(
                                      255,
                                      230,
                                      231,
                                      255,
                                    ),
                                  ),
                                  // Right section - medium padding 110px
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 110,
                                    ),
                                    child: PaymentRightSection(
                                      state: state,
                                      usePoints: usePoints,
                                      onUsePointsChanged: onUsePointsChanged,
                                      products:
                                          state.cartItems, // ✅ Truyền products
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            );
                          } else if (screenWidth > 500 && screenWidth < 800) {
                            // 📱 TABLET/MEDIUM (500-800px): Column layout - padding 30px each side
                            return SingleChildScrollView(
                              child: Column(
                                children: [
                                  // Left section - tablet padding 30px
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 30,
                                    ),
                                    child: PaymentLeftSection(state: state),
                                  ),
                                  // Divider
                                  Container(
                                    height: 2,
                                    color: const Color.fromARGB(
                                      255,
                                      230,
                                      231,
                                      255,
                                    ),
                                  ),
                                  // Right section - tablet padding 30px
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 30,
                                    ),
                                    child: PaymentRightSection(
                                      state: state,
                                      usePoints: usePoints,
                                      onUsePointsChanged: onUsePointsChanged,
                                      products:
                                          state.cartItems, // ✅ Truyền products
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            );
                          } else if (screenWidth > 1180 && screenWidth < 1245) {
                            // 📱 LARGE TABLET (1180-1245px): Column layout - padding 80px
                            return SingleChildScrollView(
                              child: Column(
                                children: [
                                  // Left section
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 80,
                                    ),
                                    child: PaymentLeftSection(state: state),
                                  ),
                                  // Divider
                                  Container(
                                    height: 2,
                                    color: const Color.fromARGB(
                                      255,
                                      230,
                                      231,
                                      255,
                                    ),
                                  ),
                                  // Right section - large tablet padding 80px
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 80,
                                    ),
                                    child: PaymentRightSection(
                                      state: state,
                                      usePoints: usePoints,
                                      onUsePointsChanged: onUsePointsChanged,
                                      products:
                                          state.cartItems, // ✅ Truyền products
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            );
                          } else {
                            // 🖥️ DESKTOP (>1245px): Row layout with divider
                            return SingleChildScrollView(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Left section
                                  Expanded(
                                    flex: 2,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        left: 150,
                                        right: 40,
                                      ),
                                      child: PaymentLeftSection(state: state),
                                    ),
                                  ),
                                  // Divider - tall vertical divider like original
                                  Container(
                                    width: 3,
                                    height: 1500,
                                    color: const Color.fromARGB(
                                      255,
                                      230,
                                      231,
                                      255,
                                    ),
                                  ),
                                  // Right section
                                  Expanded(
                                    flex: 1,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        left: 40,
                                        right: 120,
                                      ),
                                      child: PaymentRightSection(
                                        state: state,
                                        usePoints: usePoints,
                                        onUsePointsChanged: onUsePointsChanged,
                                        products: state
                                            .cartItems, // ✅ Truyền products
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        }

        return const Scaffold(body: SizedBox());
      },
    );
  }
}
