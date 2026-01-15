// lib/features/15_Page_categories.dart/widget/SectionProductCategories.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_cubit.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_state.dart';
import 'package:green_connect/features/15_Page_categories.dart/widget/VerticalProductCategories.dart';
import 'package:green_connect/features/14_Find/widget/ProductCardFind.dart';
import 'package:green_connect/features/2_products/widgets/LoadingProductCard.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';

/// Section chứa danh sách sản phẩm dạng vertical grid
/// Quản lý state với BLoC pattern
class SectionProductCategories extends StatelessWidget {
  final Set<String> wishlistedProductIds;
  final Function(String) onWishlistTap;
  final ScrollController? scrollController;

  const SectionProductCategories({
    super.key,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductCategoryCubit, ProductCategoryState>(
      builder: (context, state) {
        if (state is ProductCategoryLoading ||
            state is ProductCategoryInitial) {
          // Hiển thị loading skeleton
          return _buildLoadingSkeleton(context);
        }

        if (state is ProductCategoryError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Lỗi: ${state.message}',
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Reload với filter hiện tại
                    context.read<ProductCategoryCubit>().fetchProducts();
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        }

        if (state is ProductCategoryLoaded) {
          if (state.products.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Không tìm thấy sản phẩm nào',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return _SectionContent(
            products: state.products,
            isLoadingMore: state.isLoadingMore,
            wishlistedProductIds: wishlistedProductIds,
            onWishlistTap: onWishlistTap,
            scrollController: scrollController,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  /// Widget hiển thị skeleton loading
  Widget _buildLoadingSkeleton(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // ✅ Tính toán số cột theo breakpoint chi tiết
    final crossAxisCount = _getCrossAxisCount(screenWidth);
    final spacing = _getSpacing(screenWidth);
    final cardSize = _getCardSize(screenWidth);

    // ✅ Lấy chiều cao chính xác từ ProductCardFind
    final desiredCardHeight = ProductCardFind.getCardHeight(
      screenWidth: screenWidth,
    );

    // ✅ Tính childAspectRatio động dựa trên chiều rộng thực tế
    final availableWidth = screenWidth - (spacing * (crossAxisCount - 1));
    final itemWidth = availableWidth / crossAxisCount;
    final dynamicAspectRatio = itemWidth / desiredCardHeight;

    // ✅ Số lượng skeleton dựa vào số cột
    final skeletonCount = crossAxisCount * 2; // Hiển thị 2 hàng skeleton

    // ✅ Convert sang ProductCardSize cho LoadingProductCard
    final loadingCardSize = _toLoadingCardSize(cardSize);

    return GridView.builder(
      padding: const EdgeInsets.all(0),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
        childAspectRatio: dynamicAspectRatio, // ✅ Sử dụng aspect ratio động
      ),
      itemCount: skeletonCount,
      itemBuilder: (context, index) {
        return LoadingProductCard(
          size: loadingCardSize,
        ); // ✅ Dùng loadingCardSize
      },
    );
  }

  /// ✅ Tính số cột dựa vào breakpoint chi tiết
  int _getCrossAxisCount(double screenWidth) {
    if (screenWidth >= 1535) return 5; // 1535+ → 5 items
    if (screenWidth >= 1510) return 5; // 1420-1535 → 5 items
    if (screenWidth >= 1310) return 4; // 1300-1420 → 4 items
    if (screenWidth >= 1200) return 4; // 1200-1300 → 3 items
    if (screenWidth >= 1100) return 4; // 1100-1200 → 4 items
    if (screenWidth >= 1000) return 4; // 878-1100 → 5 items
    if (screenWidth >= 571) return 3; // 560-670 → 3 items
    return 2; // <560 → 2 items
  }

  /// ✅ Tính spacing dựa vào screen width
  double _getSpacing(double screenWidth) {
    if (screenWidth >= 1200) return 16.0; // Desktop
    if (screenWidth >= 768) return 12.0; // Tablet
    return 8.0; // Mobile
  }

  /// ✅ Xác định card size dựa trên screen width
  ProductCardFindSize _getCardSize(double screenWidth) {
    if (screenWidth >= 1200) return ProductCardFindSize.large; // Desktop
    if (screenWidth >= 768) return ProductCardFindSize.medium; // Tablet
    return ProductCardFindSize.small; // Mobile
  }

  /// ✅ Convert ProductCardFindSize sang ProductCardSize cho LoadingProductCard
  ProductCardSize _toLoadingCardSize(ProductCardFindSize size) {
    switch (size) {
      case ProductCardFindSize.small:
        return ProductCardSize.small;
      case ProductCardFindSize.medium:
        return ProductCardSize.medium;
      case ProductCardFindSize.large:
        return ProductCardSize.large;
    }
  }
}

/// Content widget với state management
class _SectionContent extends StatefulWidget {
  final List<ProductResponse> products;
  final bool isLoadingMore;
  final Set<String> wishlistedProductIds;
  final Function(String) onWishlistTap;
  final ScrollController? scrollController;

  const _SectionContent({
    required this.products,
    required this.isLoadingMore,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
    this.scrollController,
  });

  @override
  State<_SectionContent> createState() => _SectionContentState();
}

class _SectionContentState extends State<_SectionContent>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true; // Giữ state khi rebuild

  void _loadMoreProducts() {
    context.read<ProductCategoryCubit>().fetchProducts(isLoadMore: true);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // BẮT BUỘC với AutomaticKeepAliveClientMixin

    return VerticalProductCategories(
      products: widget.products,
      isLoadingMore: widget.isLoadingMore,
      wishlistedProductIds: widget.wishlistedProductIds,
      scrollController: widget.scrollController,
      onLoadMore: _loadMoreProducts,
      onWishlistTap: widget.onWishlistTap,
      onProductTap: (productId) {
        // TODO: Navigate to product detail
        debugPrint('Product tapped: $productId');
      },
    );
  }
}
