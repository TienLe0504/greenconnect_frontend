// lib/features/16_CheckOut/Widget/CheckOutSection.dart
import 'package:flutter/material.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckScreenSize.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

class CheckOutSection extends StatelessWidget {
  // ✅ Nhận tất cả dữ liệu từ CheckOutScreen
  final List<CartItem> cartItems;
  final bool selectAll;
  final Function(bool?) onSelectAll;
  final Function(String) onToggleItem;
  final Function(String, int) onUpdateQuantity;
  final Function(String) onDeleteItem;
  final VoidCallback onDeleteAllSelected;
  final VoidCallback onCheckout;
  final ScrollController listScrollController;

  // Calculations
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

  const CheckOutSection({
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
    // ✅ Gọi CheckScreenSize để quyết định layout
    return CheckScreenSize(
      // Truyền toàn bộ props xuống
      cartItems: cartItems,
      selectAll: selectAll,
      onSelectAll: onSelectAll,
      onToggleItem: onToggleItem,
      onUpdateQuantity: onUpdateQuantity,
      onDeleteItem: onDeleteItem,
      onDeleteAllSelected: onDeleteAllSelected,
      onCheckout: onCheckout,
      listScrollController: listScrollController,
      selectedItemsTotal: selectedItemsTotal,
      selectedItemsOriginalTotal: selectedItemsOriginalTotal,
      selectedItemsDiscount: selectedItemsDiscount,
      selectedItemsCount: selectedItemsCount,
      wishlistedProductIds: wishlistedProductIds,
      onToggleSuggestedProductWishlist: onToggleSuggestedProductWishlist,
      suggestedProductsScrollController: suggestedProductsScrollController,
      // ✅ Suggested products props
      suggestedProducts: suggestedProducts,
      isSuggestedLoading: isSuggestedLoading,
      isSuggestedLoadingMore: isSuggestedLoadingMore,
      suggestedHasMoreData: suggestedHasMoreData,
      onLoadMoreSuggested: onLoadMoreSuggested,
      suggestedTitle: suggestedTitle,
    );
  }
}
