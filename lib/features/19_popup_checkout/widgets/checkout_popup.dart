import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/19_popup_checkout/models/cart_summary.dart';
import 'package:green_connect/features/19_popup_checkout/widgets/cart_item_card.dart';
import 'package:green_connect/presentation/utils/formatters.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/cart_item_response.dart';

/// Popup hiển thị giỏ hàng khi hover vào icon (tự động cập nhật từ CartCubit)
class CheckoutPopup extends StatefulWidget {
  /// Callback khi nhấn "Đi đến giỏ hàng"
  final VoidCallback onCheckoutPressed;

  /// Độ trễ trước khi ẩn popup (mặc định 2 giây)
  final Duration hoverDelay;

  const CheckoutPopup({
    Key? key,
    required this.onCheckoutPressed,
    this.hoverDelay = const Duration(seconds: 2),
  }) : super(key: key);

  @override
  State<CheckoutPopup> createState() => _CheckoutPopupState();
}

class _CheckoutPopupState extends State<CheckoutPopup> {
  /// Chuyển đổi CartItemResponse thành CartItemSummary
  List<CartItemSummary> _convertToSummary(List<CartItemResponse> cartItems) {
    return cartItems.map((item) {
      // ✅ Tên sản phẩm = Tên product + Tên variant
      final productName = item.productVariant.product.name;
      final variantName = item.productVariant.name;
      final fullName = '$productName - $variantName';

      return CartItemSummary(
        id: item.id,
        name: fullName,
        imageUrl: item.productVariant.mainImageUrl ?? '',
        price: item.productVariant.discountedPrice ?? item.productVariant.price,
        quantity: item.quantity,
        unit: item.productVariant.unit,
      );
    }).toList();
  }

  /// Tạo CheckoutSummary từ cart response
  CheckoutSummary _createCheckoutSummary(
    List<CartItemResponse> cartItems,
    double totalPrice,
  ) {
    final totalCount = cartItems.fold(0, (sum, item) => sum + item.quantity);
    return CheckoutSummary(
      items: _convertToSummary(cartItems),
      totalItems: totalCount,
      totalPrice: totalPrice,
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Wrap toàn bộ popup trong BlocBuilder để tự động cập nhật khi CartCubit thay đổi
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        // Lấy dữ liệu từ CartCubit
        List<CartItemResponse> cartItems = [];
        double totalPrice = 0.0;
        bool isLoading = state is CartLoading;
        CheckoutSummary? cartSummary;

        if (state is CartLoaded) {
          cartItems = state.cart.items;
          totalPrice = state.cart.totalAmount;
          cartSummary = _createCheckoutSummary(cartItems, totalPrice);
        }

        return Material(
          color: Colors.transparent,
          child: Container(
            width: 380,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Header với icon xe và thông tin
                _buildHeader(cartSummary, isLoading),

                /// Divider
                Divider(height: 1, color: Colors.grey.shade200),

                /// Danh sách sản phẩm
                _buildItemsList(cartSummary, isLoading),

                /// Divider
                Divider(height: 1, color: Colors.grey.shade200),

                /// Footer với tổng tiền và nút
                _buildFooter(cartSummary, isLoading),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Xây dựng header với icon xe, delivery info, và tổng số items
  Widget _buildHeader(CheckoutSummary? cartSummary, bool isLoading) {
    if (isLoading) {
      return _buildHeaderSkeleton();
    }

    final summary = cartSummary;
    if (summary == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Giỏ hàng trống',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Row 1: Icon xe + "Giao hàng tận nơi" + Tổng items
          Row(
            children: [
              /// Icon giao hàng (xe xanh)
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.local_shipping_outlined,
                  color: Colors.blue.shade600,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),

              /// Thông tin giao hàng
              Expanded(
                child: Text(
                  'Giao hàng tận nơi',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),

              /// Tổng số items
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.shade500,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${summary.totalQuantity}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Skeleton loader cho header
  Widget _buildHeaderSkeleton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 160,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 40,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 8,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  /// Danh sách sản phẩm với scroll nếu cần
  Widget _buildItemsList(CheckoutSummary? cartSummary, bool isLoading) {
    if (isLoading) {
      return _buildItemsListSkeleton();
    }

    final summary = cartSummary;
    if (summary == null || summary.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Không có sản phẩm trong giỏ',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 300, // Giới hạn chiều cao để scroll
      ),
      child: SingleChildScrollView(
        child: Column(
          children: summary.items
              .map((item) => CartItemCard(item: item))
              .toList(),
        ),
      ),
    );
  }

  /// Skeleton loader cho danh sách items
  Widget _buildItemsListSkeleton() {
    return SizedBox(
      height: 180,
      child: ListView.builder(
        itemCount: 3,
        itemBuilder: (context, index) {
          return CartItemCard(
            item: CartItemSummary(
              id: '',
              name: '',
              imageUrl: '',
              price: 0,
              quantity: 0,
              unit: '',
            ),
            isLoading: true,
          );
        },
      ),
    );
  }

  /// Footer với tổng tiền và nút "Đi đến giỏ hàng"
  Widget _buildFooter(CheckoutSummary? cartSummary, bool isLoading) {
    if (isLoading) {
      return _buildFooterSkeleton();
    }

    final summary = cartSummary;
    if (summary == null) {
      return SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          /// Tổng tiền
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tổng tiền:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                  fontFamily: 'Montserrat',
                ),
              ),
              Text(
                formatVietnameseCurrency(summary.totalPrice),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color.fromARGB(255, 39, 29, 146),
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          /// Nút "Đi đến giỏ hàng"
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onCheckoutPressed,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 39, 29, 146),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromARGB(
                        255,
                        39,
                        29,
                        146,
                      ).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Đi đến giỏ hàng',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Skeleton loader cho footer
  Widget _buildFooterSkeleton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 13,
                width: 60,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                height: 16,
                width: 80,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }
}
