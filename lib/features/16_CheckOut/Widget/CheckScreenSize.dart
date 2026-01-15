// lib/features/16_CheckOut/Widget/CheckScreenSize.dart
import 'package:flutter/material.dart';
import 'package:green_connect/features/10_Banner/widgets/discountbanner/DiscountBanner.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/features/16_CheckOut/Widget/ListOrder.dart';
import 'package:green_connect/features/16_CheckOut/Widget/AreaBuy.dart';
import 'package:green_connect/features/16_CheckOut/Widget/SuggestedProducts.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/11_footer/Footer.dart';

class CheckScreenSize extends StatelessWidget {
  final List<CartItem> cartItems;
  final bool selectAll;
  final Function(bool?) onSelectAll;
  final Function(String) onToggleItem;
  final Function(String, int) onUpdateQuantity;
  final Function(String) onDeleteItem;
  final VoidCallback onDeleteAllSelected;
  final VoidCallback onCheckout;
  final ScrollController listScrollController;

  final double selectedItemsTotal;
  final double selectedItemsOriginalTotal;
  final double selectedItemsDiscount;
  final int selectedItemsCount;

  // Wishlist for suggested products
  final Set<String> wishlistedProductIds;
  final Function(String) onToggleSuggestedProductWishlist;

  // Scroll controller cho suggested products (scroll ngang)
  final ScrollController suggestedProductsScrollController;

  // ✅ Suggested products data (props-based thay vì cubit)
  final List<Product> suggestedProducts;
  final bool isSuggestedLoading;
  final bool isSuggestedLoadingMore;
  final bool suggestedHasMoreData;
  final VoidCallback? onLoadMoreSuggested;
  final String suggestedTitle;

  const CheckScreenSize({
    Key? key,
    required this.cartItems,
    required this.selectAll,
    required this.onSelectAll,
    required this.onToggleItem,
    required this.onUpdateQuantity,
    required this.onDeleteItem,
    required this.onDeleteAllSelected,
    required this.onCheckout,
    required this.listScrollController,
    required this.selectedItemsTotal,
    required this.selectedItemsOriginalTotal,
    required this.selectedItemsDiscount,
    required this.selectedItemsCount,
    required this.wishlistedProductIds,
    required this.onToggleSuggestedProductWishlist,
    required this.suggestedProductsScrollController,
    // ✅ Suggested products props
    required this.suggestedProducts,
    this.isSuggestedLoading = false,
    this.isSuggestedLoadingMore = false,
    this.suggestedHasMoreData = false,
    this.onLoadMoreSuggested,
    this.suggestedTitle = "Sản Phẩm Gợi Ý",
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // ✅ Desktop: > 1020px - ListOrder (2/3) và AreaBuy (1/3) cùng hàng
    if (screenWidth > 1020) {
      return _buildDesktopLayout(context, screenWidth);
    }

    // ✅ Tablet/Mobile: <= 1020px - Stack layout
    return _buildMobileTabletLayout(context);
  }

  // ✅ Desktop Layout: ListOrder bên trái (2/3) + AreaBuy bên phải (1/3)
  Widget _buildDesktopLayout(BuildContext context, double screenWidth) {
    // Margin động: giảm dần khi resize từ lớn về 1020px
    // Ví dụ: screenWidth 1400 -> margin 40, screenWidth 1020 -> margin 0
    final maxMargin = 40.0;
    final minScreenWidth = 1020.0;
    final maxScreenWidth = 1400.0;

    double horizontalMargin = 0.0;
    if (screenWidth > minScreenWidth) {
      final progress =
          ((screenWidth - minScreenWidth) / (maxScreenWidth - minScreenWidth))
              .clamp(0.0, 1.0);
      horizontalMargin = maxMargin * progress;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: horizontalMargin, vertical: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ ListOrder + SuggestedProducts - 2/3 width
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch, // ✅ Để DiscountBanner hiện đầy đủ
              children: [
                // DiscountBanner(
                //   padding: EdgeInsets.symmetric(
                //     // horizontal: horizontalPadding,
                //     vertical: 12.0,
                //   ),
                //   margin: const EdgeInsets.symmetric(horizontal: 0.0),
                // ),
                ListOrder(
                  cartItems: cartItems,
                  selectAll: selectAll,
                  onSelectAll: onSelectAll,
                  onToggleItem: onToggleItem,
                  onUpdateQuantity: onUpdateQuantity,
                  onDeleteItem: onDeleteItem,
                  scrollController: listScrollController, // Optional parameter
                ),
                const SizedBox(height: 80),
                // ✅ Suggested Products
                SuggestedProducts(
                  title: suggestedTitle,
                  products: suggestedProducts,
                  isLoading: isSuggestedLoading,
                  isLoadingMore: isSuggestedLoadingMore,
                  hasMoreData: suggestedHasMoreData,
                  wishlistedProductIds: wishlistedProductIds,
                  onWishlistTap: onToggleSuggestedProductWishlist,
                  onLoadMore: onLoadMoreSuggested,
                  scrollController: suggestedProductsScrollController,
                ),
                const SizedBox(height: 40),
                // ✅ Footer
                const Footer(),
                const SizedBox(height: 40),
              ],
            ),
          ),

          const SizedBox(width: 20),

          // ✅ AreaBuy - 1/3 width, fixed position không scroll
          Expanded(
            flex: 1,
            child: AreaBuy(
              selectAll: selectAll,
              onSelectAll: onSelectAll,
              onDeleteAllSelected: onDeleteAllSelected,
              onCheckout: onCheckout,
              selectedItemsTotal: selectedItemsTotal,
              selectedItemsOriginalTotal: selectedItemsOriginalTotal,
              selectedItemsDiscount: selectedItemsDiscount,
              selectedItemsCount: selectedItemsCount,
              totalItemsCount: cartItems.length, // ✅ Tổng số sản phẩm
              parentContext: context,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Mobile/Tablet Layout: ListOrder + SuggestedProducts trên + AreaBuy dưới (sticky bottom)
  Widget _buildMobileTabletLayout(BuildContext context) {
    return Column(
      children: [
        // ListOrder + SuggestedProducts không scroll riêng
        Column(
          children: [
            // ✅ DiscountBanner cho mobile/tablet
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: DiscountBanner(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                margin: EdgeInsets.symmetric(horizontal: 0.0),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListOrder(
                cartItems: cartItems,
                selectAll: selectAll,
                onSelectAll: onSelectAll,
                onToggleItem: onToggleItem,
                onUpdateQuantity: onUpdateQuantity,
                onDeleteItem: onDeleteItem,
                scrollController: listScrollController, // Optional parameter
              ),
            ),
            const SizedBox(height: 20),
            // ✅ Suggested Products
            SuggestedProducts(
              title: suggestedTitle,
              products: suggestedProducts,
              isLoading: isSuggestedLoading,
              isLoadingMore: isSuggestedLoadingMore,
              hasMoreData: suggestedHasMoreData,
              wishlistedProductIds: wishlistedProductIds,
              onWishlistTap: onToggleSuggestedProductWishlist,
              onLoadMore: onLoadMoreSuggested,
              scrollController: suggestedProductsScrollController,
            ),
            const SizedBox(height: 40),
            // ✅ Footer
            const Footer(),
            const SizedBox(height: 100), // Space for sticky bottom bar
          ],
        ),

        // AreaBuy sticky bottom với BoxDecoration
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: AreaBuy(
              selectAll: selectAll,
              onSelectAll: onSelectAll,
              onDeleteAllSelected: onDeleteAllSelected,
              onCheckout: onCheckout,
              selectedItemsTotal: selectedItemsTotal,
              selectedItemsOriginalTotal: selectedItemsOriginalTotal,
              selectedItemsDiscount: selectedItemsDiscount,
              selectedItemsCount: selectedItemsCount,
              totalItemsCount: cartItems.length, // ✅ Tổng số sản phẩm
              isCompact: true, // Mobile/Tablet dùng layout compact
              parentContext: context,
            ),
          ),
        ),
      ],
    );
  }
}
