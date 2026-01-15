import 'package:flutter/material.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/features/16_CheckOut/Widget/ListOrder.dart';
import 'package:green_connect/features/16_CheckOut/Widget/AreaBuy.dart';
import 'package:green_connect/features/16_CheckOut/Widget/SuggestedProducts.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutSkeleton.dart';
import 'package:green_connect/features/16_CheckOut/Widget/routeFindCheckOut.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/10_Banner/widgets/discountbanner/DiscountBanner.dart';
import 'package:green_connect/features/11_footer/Footer.dart';

/// Widget quản lý layout checkout với AreaBuy cố định bên phải
/// và ListOrder có thể scroll bên trái
class NavbarCheckOut extends StatelessWidget {
  final List<CartItem> cartItems;
  final bool selectAll;
  final Function(bool?) onSelectAll;
  final Function(String) onToggleItem;
  final Function(String, int) onUpdateQuantity;
  final Function(String) onDeleteItem;
  final VoidCallback onDeleteAllSelected;
  final VoidCallback onCheckout;
  final ScrollController listScrollController;
  final bool isLoading; // ✅ Thêm loading parameter

  final double selectedItemsTotal;
  final double selectedItemsOriginalTotal;
  final double selectedItemsDiscount;
  final int selectedItemsCount;
  final int totalItemsCount; // ✅ Tổng số sản phẩm

  // Wishlist for suggested products
  final Set<String> wishlistedProductIds;
  final Function(String) onToggleSuggestedProductWishlist;

  // Scroll controller cho suggested products (scroll ngang)
  final ScrollController suggestedProductsScrollController;

  // ✅ Suggested products data (truyền trực tiếp thay vì cubit)
  final List<Product> suggestedProducts;
  final bool isSuggestedLoading;
  final bool isSuggestedLoadingMore;
  final bool suggestedHasMoreData;

  // ✅ Callback load more suggested products
  final VoidCallback? onLoadMoreSuggested;

  // ✅ Title động cho suggested products
  final String suggestedTitle;

  // ✅ PageStorageKey duy nhất cho vertical scroll (dùng chung desktop + mobile)
  final PageStorageKey<String> verticalScrollKey;

  const NavbarCheckOut({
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
    this.isLoading = false, // ✅ Default false
    required this.selectedItemsTotal,
    required this.selectedItemsOriginalTotal,
    required this.selectedItemsDiscount,
    required this.selectedItemsCount,
    required this.totalItemsCount, // ✅ Required parameter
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
    required this.verticalScrollKey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // ✅ Desktop: > 1020px - AreaBuy cố định bên phải, ListOrder scroll bên trái
    if (screenWidth > 1020) {
      return _buildDesktopLayout(context, screenWidth);
    }

    // ✅ Tablet/Mobile: <= 1020px - Stack layout
    return _buildMobileTabletLayout(context);
  }

  /// ✅ [KIẾN TRÚC MỚI] Desktop Layout: Row 2 cột + Stack overlay riêng cho AreaBuy
  Widget _buildDesktopLayout(BuildContext context, double screenWidth) {
    // Logic tính margin responsive
    double horizontalMargin = 0.0;
    if (screenWidth > 1090) {
      final extraWidth = screenWidth - 1090;
      horizontalMargin = (extraWidth * 0.2).clamp(0.0, 120.0);
    }

    // Chiều rộng cố định cho AreaBuy
    const areaBuyWidth = 380.0;
    const gap = 20.0;

    // ✅ CẤU TRÚC MỚI: Stack ngoài cùng chứa Row (2 cột) + AreaBuy overlay
    return Stack(
      children: [
        // ✅ LỚP 1: ROW 2 CỘT (Cột 1: Content cuộn, Cột 2: Trống cho AreaBuy)
        Scrollbar(
          controller: listScrollController, // ✅ Scrollbar ở rìa phải màn hình
          thumbVisibility: true,
          thickness: 8.0,
          radius: const Radius.circular(4.0),
          child: SingleChildScrollView(
            key: verticalScrollKey, // ✅ Giữ vị trí scroll
            controller: listScrollController,
            physics: const ClampingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalMargin,
                vertical: 32,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ CỘT 1: ListOrder + Suggested Products (Chiếm 2/3)
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(right: gap),
                      child: isLoading
                          ? ListOrderSkeleton(isSmallScreen: false)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ✅ DiscountBanner
                                // const DiscountBanner(
                                //   padding: EdgeInsets.symmetric(vertical: 12.0),
                                //   margin: EdgeInsets.symmetric(horizontal: 0.0),
                                // ),
                                // const SizedBox(height: 16),
                                // ✅ ListOrder
                                // routeFindCheckOut(),
                                ListOrder(
                                  cartItems: cartItems,
                                  selectAll: selectAll,
                                  onSelectAll: onSelectAll,
                                  onToggleItem: onToggleItem,
                                  onUpdateQuantity: onUpdateQuantity,
                                  onDeleteItem: onDeleteItem,
                                ),
                                const SizedBox(height: 32),
                                // ✅ SuggestedProducts
                                SuggestedProducts(
                                  title: suggestedTitle,
                                  products: suggestedProducts,
                                  isLoading: isSuggestedLoading,
                                  isLoadingMore: isSuggestedLoadingMore,
                                  hasMoreData: suggestedHasMoreData,
                                  wishlistedProductIds: wishlistedProductIds,
                                  onWishlistTap:
                                      onToggleSuggestedProductWishlist,
                                  onLoadMore: onLoadMoreSuggested,
                                  scrollController:
                                      suggestedProductsScrollController,
                                ),
                                const SizedBox(height: 40),
                                // ✅ Footer
                                const Footer(),
                                const SizedBox(height: 40),
                              ],
                            ),
                    ),
                  ),

                  // ✅ CỘT 2: TRỐNG - Để chỗ cho AreaBuy overlay (Chiếm 1/3)
                  SizedBox(
                    width: areaBuyWidth,
                    // Không có child - chỉ giữ chỗ
                  ),
                ],
              ),
            ),
          ),
        ),

        // ✅ LỚP 2: AREABUY OVERLAY (Stack Positioned riêng biệt)
        Positioned(
          top: 32, // Cùng padding vertical với content
          right: horizontalMargin, // Cùng margin với content
          child: SizedBox(
            width: areaBuyWidth,
            child: isLoading
                ? const AreaBuySkeleton(isCompact: false)
                : AreaBuy(
                    selectAll: selectAll,
                    onSelectAll: onSelectAll,
                    onDeleteAllSelected: onDeleteAllSelected,
                    onCheckout: onCheckout,
                    selectedItemsTotal: selectedItemsTotal,
                    selectedItemsOriginalTotal: selectedItemsOriginalTotal,
                    selectedItemsDiscount: selectedItemsDiscount,
                    selectedItemsCount: selectedItemsCount,
                    totalItemsCount: totalItemsCount,
                    parentContext: context,
                  ),
          ),
        ),
      ],
    );
  }

  /// Mobile/Tablet Layout: Giữ nguyên
  Widget _buildMobileTabletLayout(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 790;

    return Column(
      children: [
        Expanded(
          child: isLoading
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: ListOrderSkeleton(isSmallScreen: isSmallScreen),
                )
              : SingleChildScrollView(
                  key: verticalScrollKey,
                  controller: listScrollController,
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      // ✅ DiscountBanner cho mobile/tablet
                      // const Padding(
                      //   padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                      //   child: DiscountBanner(
                      //     padding: EdgeInsets.symmetric(
                      //       horizontal: 16.0,
                      //       vertical: 12.0,
                      //     ),
                      //     margin: EdgeInsets.symmetric(horizontal: 0.0),
                      //   ),
                      // ),
                      const SizedBox(height: 16),
                      // ✅ ListOrder
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ListOrder(
                          cartItems: cartItems,
                          selectAll: selectAll,
                          onSelectAll: onSelectAll,
                          onToggleItem: onToggleItem,
                          onUpdateQuantity: onUpdateQuantity,
                          onDeleteItem: onDeleteItem,
                        ),
                      ),
                      const SizedBox(height: 32),
                      // ✅ SuggestedProducts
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
                      const SizedBox(
                        height: 100,
                      ), // Space for sticky bottom bar
                    ],
                  ),
                ),
        ),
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
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: isLoading
                  ? const AreaBuySkeleton(isCompact: true)
                  : AreaBuy(
                      selectAll: selectAll,
                      onSelectAll: onSelectAll,
                      onDeleteAllSelected: onDeleteAllSelected,
                      onCheckout: onCheckout,
                      selectedItemsTotal: selectedItemsTotal,
                      selectedItemsOriginalTotal: selectedItemsOriginalTotal,
                      selectedItemsDiscount: selectedItemsDiscount,
                      selectedItemsCount: selectedItemsCount,
                      totalItemsCount: totalItemsCount,
                      isCompact: true,
                      parentContext: context,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
