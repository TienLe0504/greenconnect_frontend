// lib/features/13_account/Profile/form_save_product/widgets/vertical_saved_products.dart

import 'package:flutter/material.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/14_Find/widget/ProductCardFind.dart';
import 'package:green_connect/features/2_products/widgets/LoadingProductCard.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';

/// Widget hiển thị danh sách sản phẩm đã lưu theo chiều dọc
/// Tái sử dụng logic từ VerticalProductFind
/// Responsive: Desktop (4 cols), Tablet (3 cols), Mobile (2 cols)
class VerticalSavedProducts extends StatefulWidget {
  final List<Product> products;
  final bool isLoadingMore;
  final ScrollController? scrollController;
  final bool showSkeletonOnly; // Show skeleton cards for initial loading
  final int skeletonCount; // Number of skeleton cards to show

  // Callbacks
  final Function(Product)? onProductTap;

  const VerticalSavedProducts({
    super.key,
    required this.products,
    this.isLoadingMore = false,
    this.scrollController,
    this.showSkeletonOnly = false,
    this.skeletonCount = 10,
    this.onProductTap,
  });

  @override
  State<VerticalSavedProducts> createState() => _VerticalSavedProductsState();
}

class _VerticalSavedProductsState extends State<VerticalSavedProducts> {
  /// ✅ Tính số cột dựa vào breakpoint chi tiết (giống VerticalProductFind)
  int _getCrossAxisCount(double screenWidth) {
    if (screenWidth >= 1535) return 5;
    if (screenWidth >= 1450) return 5;
    if (screenWidth >= 1000) return 4;
    if (screenWidth >= 880) return 3;
    if (screenWidth >= 700) return 2;
    if (screenWidth >= 571) return 3;
    return 2;
  }

  /// ✅ Tính spacing dựa vào screen width
  double _getSpacing(double screenWidth) {
    if (screenWidth >= 1200) return 16.0;
    if (screenWidth >= 768) return 12.0;
    return 8.0;
  }

  static double getCardHeight({required double screenWidth}) {
    if (screenWidth >= 1535) return 420;
    if (screenWidth >= 1450) return 420;
    if (screenWidth >= 1000) return 420;
    if (screenWidth >= 880) return 450;
    if (screenWidth >= 700) return 500;
    if (screenWidth >= 571) return 320;
    return 320;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = _getCrossAxisCount(screenWidth);
    final spacing = _getSpacing(screenWidth);

    final desiredCardHeight = getCardHeight(screenWidth: screenWidth);

    // ✅ Fix padding overflow: tính available width chính xác
    final availableWidth = screenWidth - (spacing * (crossAxisCount - 1)) - 24;
    final itemWidth = availableWidth / crossAxisCount;
    final dynamicAspectRatio = itemWidth / desiredCardHeight;

    return GridView.builder(
      key: const PageStorageKey<String>('vertical_saved_products_grid'),
      padding: const EdgeInsets.all(0),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
        childAspectRatio: dynamicAspectRatio,
      ),
      itemCount: widget.showSkeletonOnly
          ? widget.skeletonCount
          : widget.products.length +
                (widget.isLoadingMore ? crossAxisCount : 0),
      itemBuilder: (context, index) {
        // 💀 Show skeleton cards during initial loading
        if (widget.showSkeletonOnly) {
          return LoadingProductCard(size: ProductCardSize.medium);
        }

        // Hiển thị loading skeleton ở cuối khi load more
        if (index >= widget.products.length) {
          return LoadingProductCard(size: ProductCardSize.medium);
        }

        final product = widget.products[index];

        return ProductCardFind(
          product: product,
          size: ProductCardFindSize.medium,
          isWishlisted: true, // Luôn được đánh dấu là đã lưu
          onTap: () => widget.onProductTap?.call(product),
          onWishlistTap: () {
            // ✅ Bỏ yêu cầu xóa khi tap wishlist button
            // Người dùng chỉ cần tap card để xem chi tiết
          },
        );
      },
    );
  }
}
