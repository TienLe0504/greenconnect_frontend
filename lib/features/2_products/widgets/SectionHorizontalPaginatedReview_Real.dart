// lib/features/2_products/widgets/SectionHorizontalPaginatedReview.dart

import 'package:flutter/material.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/2_products/widgets/HorizontalOneRowPaginatedReview.dart';
import 'package:green_connect/features/2_products/widgets/LoadingProductCard.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';

/// Section for displaying highly-rated products with reviews
/// Desktop: 4 cards, Tablet: 2 cards, Mobile: 1 card
/// ✅ Real API data with SWR pattern from CustomerProductsCubit
class SectionHorizontalPaginatedReview extends StatelessWidget {
  final String title;
  final List<Product> products; // ✅ Direct props
  final bool isLoading; // ✅ Direct props
  final bool isLoadingMore; // ✅ Direct props
  final bool hasMoreData; // ✅ Direct props
  final Set<String> wishlistedProductIds;
  final Function(Product) onWishlistTap;
  final Function(Product)?
  onProductTap; // ✅ Thêm callback navigate product detail
  final VoidCallback? onSeeAllTap;
  final ScrollController? scrollController;
  final VoidCallback? onLoadMore; // ✅ Direct props

  const SectionHorizontalPaginatedReview({
    super.key,
    required this.title,
    required this.products,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMoreData,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
    this.onProductTap,
    this.onSeeAllTap,
    this.scrollController,
    this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Builder(
        builder: (context) {
          if (isLoading && products.isEmpty) {
            // ✅ Hiển thị loading skeleton
            return _buildLoadingSkeleton(context);
          }

          if (products.isEmpty) {
            return const SizedBox.shrink();
          }

          return _Section2ReviewContent(
            title: title,
            products: products,
            isLoadingMore: isLoadingMore,
            hasMoreData: hasMoreData,
            wishlistedProductIds: wishlistedProductIds,
            onWishlistTap: onWishlistTap,
            onProductTap: onProductTap,
            onSeeAllTap: onSeeAllTap,
            scrollController: scrollController,
            onLoadMore: onLoadMore,
          );
        },
      ),
    );
  }

  /// ✅ Widget hiển thị skeleton loading cho review section
  Widget _buildLoadingSkeleton(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    // Xác định số skeleton cards
    int skeletonCount;
    if (isMobile) {
      skeletonCount = 1; // Mobile: 1 card
    } else if (isTablet) {
      skeletonCount = 2; // Tablet: 2 cards
    } else {
      skeletonCount = 4; // Desktop: 4 cards
    }

    // Card size cho review section (lớn hơn vì có thêm review)
    final cardSize = ProductCardSize.large;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header với title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Skeleton title
              Container(
                width: 200,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              // Skeleton "Xem tất cả"
              Container(
                width: 100,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Danh sách skeleton cards - chiều cao lớn hơn vì có review
        SizedBox(
          height: 500,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            itemCount: skeletonCount,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(
                  right: index < skeletonCount - 1 ? 16 : 0,
                  top: 8,
                  bottom: 8,
                ),
                child: SizedBox(
                  width: isMobile
                      ? screenWidth - 32
                      : (isTablet
                            ? (screenWidth - 48) / 2
                            : (screenWidth - 80) / 4),
                  child: LoadingProductCard(size: cardSize),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Section2ReviewContent extends StatefulWidget {
  final String title;
  final List<Product> products;
  final bool isLoadingMore;
  final bool hasMoreData; // ✅ Add hasMoreData
  final Set<String> wishlistedProductIds;
  final Function(Product) onWishlistTap;
  final Function(Product)?
  onProductTap; // ✅ Thêm callback navigate product detail
  final VoidCallback? onSeeAllTap;
  final ScrollController? scrollController; // ✅ Add scrollController
  final VoidCallback? onLoadMore; // ✅ Add onLoadMore

  const _Section2ReviewContent({
    required this.title,
    required this.products,
    required this.isLoadingMore,
    required this.hasMoreData,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
    this.onProductTap,
    this.onSeeAllTap,
    this.scrollController,
    this.onLoadMore,
  });

  @override
  State<_Section2ReviewContent> createState() => _Section2ReviewContentState();
}

class _Section2ReviewContentState extends State<_Section2ReviewContent>
    with AutomaticKeepAliveClientMixin {
  late final ScrollController _scrollController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // ✅ Use provided scrollController or create new one
    _scrollController = widget.scrollController ?? ScrollController();
  }

  @override
  void dispose() {
    // ✅ Only dispose if we created it
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _loadMoreProducts() {
    // ✅ Call parent's onLoadMore callback
    widget.onLoadMore?.call();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return HorizontalOneRowPaginatedReview(
      title: widget.title,
      products: widget.products,
      scrollController: _scrollController,
      isLoadingMore: widget.isLoadingMore,
      onLoadMore: _loadMoreProducts,
      wishlistedProductIds: widget.wishlistedProductIds,
      onWishlistTap: widget.onWishlistTap,
      onProductTap: widget.onProductTap,
      onSeeAllTap: widget.onSeeAllTap,
    );
  }
}
