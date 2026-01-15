// lib/features/16_CheckOut/Widget/SuggestedProducts.dart

import 'package:flutter/material.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/2_products/widgets/SectionHorizontalPaginated_Real.dart';

/// Widget hiển thị sản phẩm gợi ý trong checkout
/// ✅ Nhận trực tiếp props như home_screen.dart (KHÔNG dùng Cubit)
/// ✅ Sử dụng SectionHorizontalPaginated_Real để hỗ trợ cuộn vô tận
class SuggestedProducts extends StatelessWidget {
  final String title;
  final List<Product> products;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMoreData;
  final Set<String> wishlistedProductIds;
  final Function(String) onWishlistTap;
  final VoidCallback? onLoadMore;
  final ScrollController? scrollController;

  const SuggestedProducts({
    Key? key,
    this.title = "Sản Phẩm Gợi Ý",
    required this.products,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMoreData = false,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
    this.onLoadMore,
    this.scrollController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SectionHorizontalPaginated(
        title: title,
        products: products,
        isLoading: isLoading,
        isLoadingMore: isLoadingMore,
        hasMoreData: hasMoreData,
        wishlistedProductIds: wishlistedProductIds,
        onWishlistTap: (product) => onWishlistTap(product.id),
        onLoadMore: onLoadMore,
        scrollController: scrollController,
      ),
    );
  }
}
