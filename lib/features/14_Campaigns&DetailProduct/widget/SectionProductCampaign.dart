// lib/features/14_Campaigns&DetailProduct/widget/SectionProductCampaign.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/cubit/campaign_product_cubit.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/cubit/campaign_product_state.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/widget/VerticalProductCampaign.dart';
import 'package:green_connect/features/14_Find/widget/ProductCardFind.dart';
import 'package:green_connect/features/2_products/widgets/LoadingProductCard.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';

/// Section chứa danh sách sản phẩm campaigns dạng vertical grid
/// Quản lý state với BLoC pattern
class SectionProductCampaign extends StatelessWidget {
  final Set<String> wishlistedProductIds;
  final Function(String) onWishlistTap;
  final ScrollController? scrollController;
  final VoidCallback? onRetry; // ✅ Callback để retry từ UI cha

  const SectionProductCampaign({
    super.key,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
    this.scrollController,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CampaignProductCubit, CampaignProductState>(
      builder: (context, state) {
        if (state is CampaignProductLoading ||
            state is CampaignProductInitial) {
          // Hiển thị loading skeleton
          return _buildLoadingSkeleton(context);
        }

        if (state is CampaignProductError) {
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
                if (onRetry != null)
                  ElevatedButton(
                    onPressed: onRetry,
                    child: const Text('Thử lại'),
                  ),
              ],
            ),
          );
        }

        if (state is CampaignProductLoaded) {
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

  Widget _buildLoadingSkeleton(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final crossAxisCount = _getCrossAxisCount(screenWidth);
    final spacing = _getSpacing(screenWidth);
    final cardSize = _getCardSize(screenWidth);

    final desiredCardHeight = ProductCardFind.getCardHeight(
      screenWidth: screenWidth,
    );

    final availableWidth = screenWidth - (spacing * (crossAxisCount - 1));
    final itemWidth = availableWidth / crossAxisCount;
    final dynamicAspectRatio = itemWidth / desiredCardHeight;

    final skeletonCount = crossAxisCount * 2;

    final loadingCardSize = _toLoadingCardSize(cardSize);

    return GridView.builder(
      padding: const EdgeInsets.all(0),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
        childAspectRatio: dynamicAspectRatio,
      ),
      itemCount: skeletonCount,
      itemBuilder: (context, index) {
        return LoadingProductCard(size: loadingCardSize);
      },
    );
  }

  int _getCrossAxisCount(double screenWidth) {
    if (screenWidth >= 1535) return 5;
    if (screenWidth >= 1510) return 5;
    if (screenWidth >= 1310) return 4;
    if (screenWidth >= 1200) return 4;
    if (screenWidth >= 1100) return 4;
    if (screenWidth >= 1000) return 4;
    if (screenWidth >= 571) return 3;
    return 2;
  }

  double _getSpacing(double screenWidth) {
    if (screenWidth >= 1200) return 16.0;
    if (screenWidth >= 768) return 12.0;
    return 8.0;
  }

  ProductCardFindSize _getCardSize(double screenWidth) {
    if (screenWidth >= 1200) return ProductCardFindSize.large;
    if (screenWidth >= 768) return ProductCardFindSize.medium;
    return ProductCardFindSize.small;
  }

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
  bool get wantKeepAlive => true;

  void _loadMoreProducts() {
    // ✅ Load more is handled by parent CampaignsScreen via scroll listener
    // No need to call anything here
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return VerticalProductCampaign(
      products: widget.products,
      isLoadingMore: widget.isLoadingMore,
      wishlistedProductIds: widget.wishlistedProductIds,
      scrollController: widget.scrollController,
      onLoadMore: _loadMoreProducts,
      onWishlistTap: widget.onWishlistTap,
      onProductTap: (productId) {
        debugPrint('Product tapped: $productId');
      },
    );
  }
}
