// lib/features/16_CheckOut/Widget/CheckOutCombination.dart
import 'package:flutter/material.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutSection.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

class CheckOutCombination extends StatefulWidget {
  // ✅ Nhận tất cả state và handlers từ CheckOutScreen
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

  const CheckOutCombination({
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
  State<CheckOutCombination> createState() => _CheckOutCombinationState();
}

class _CheckOutCombinationState extends State<CheckOutCombination> {
  @override
  Widget build(BuildContext context) {
    // ✅ Không cần Row với sidebar như ProfileCombination
    // Chỉ cần truyền props xuống CheckOutSection
    return CheckOutSection(
      cartItems: widget.cartItems,
      selectAll: widget.selectAll,
      onSelectAll: widget.onSelectAll,
      onToggleItem: widget.onToggleItem,
      onUpdateQuantity: widget.onUpdateQuantity,
      onDeleteItem: widget.onDeleteItem,
      onDeleteAllSelected: widget.onDeleteAllSelected,
      onCheckout: widget.onCheckout,
      listScrollController: widget.listScrollController,
      selectedItemsTotal: widget.selectedItemsTotal,
      selectedItemsOriginalTotal: widget.selectedItemsOriginalTotal,
      selectedItemsDiscount: widget.selectedItemsDiscount,
      selectedItemsCount: widget.selectedItemsCount,
      wishlistedProductIds: widget.wishlistedProductIds,
      onToggleSuggestedProductWishlist: widget.onToggleSuggestedProductWishlist,
      suggestedProductsScrollController:
          widget.suggestedProductsScrollController,
      // ✅ Suggested products props
      suggestedProducts: widget.suggestedProducts,
      isSuggestedLoading: widget.isSuggestedLoading,
      isSuggestedLoadingMore: widget.isSuggestedLoadingMore,
      suggestedHasMoreData: widget.suggestedHasMoreData,
      onLoadMoreSuggested: widget.onLoadMoreSuggested,
      suggestedTitle: widget.suggestedTitle,
    );
  }
}
