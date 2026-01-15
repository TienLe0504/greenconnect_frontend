// lib/features/14_Campaigns&DetailProduct/widget/VerticalProductCampaign.dart
// ✅ Clone from VerticalProductCategories.dart

import 'package:flutter/material.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/14_Find/widget/ProductCardFind.dart';
import 'package:green_connect/features/2_products/widgets/LoadingProductCard.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';

/// Helper: Convert ProductResponse to Product entity
Product _toProductEntity(ProductResponse response) {
  final defaultVariant = response.variants.firstWhere(
    (v) => v.isDefault,
    orElse: () => response.variants.isNotEmpty
        ? response.variants.first
        : ProductVariantInfo(
            id: '',
            name: 'Default',
            price: 0,
            stockQuantity: 0,
            unit: 'piece',
          ),
  );

  return Product(
    id: response.id,
    name: response.name,
    description: response.description ?? '',
    slug: response.slug,
    categoryId: response.category?.id ?? '',
    categoryName: response.category?.name ?? '',
    supplierId: response.supplier?.id ?? '',
    supplierName: response.supplier?.name ?? '',
    isActive: response.isActive,
    isFeatured: response.isFeatured,
    averageRating: response.averageRating,
    reviewCount: response.reviewCount,
    sellNumber: response.sellNumber, // ⚡ Map sellNumber từ ProductResponse
    mainImageUrl: response.mainImageUrl,
    createdAt: response.createdAt ?? DateTime.now(),
    updatedAt: response.updatedAt ?? DateTime.now(),
    variantId: defaultVariant.id,
    variantName: defaultVariant.name,
    sku: defaultVariant.sku,
    price: defaultVariant.price,
    discountPercentage: defaultVariant.discountPercentage,
    stockQuantity: defaultVariant.stockQuantity,
    unit: defaultVariant.unit,
    variantIsActive: defaultVariant.isActive,
    imageUrls: response.images.map((img) => img.mediaUrl).toList(),
  );
}

class VerticalProductCampaign extends StatefulWidget {
  final List<ProductResponse> products;
  final bool isLoadingMore;
  final Set<String> wishlistedProductIds;
  final ScrollController? scrollController;

  final Function(String)? onProductTap;
  final Function(String)? onWishlistTap;
  final VoidCallback? onLoadMore;

  const VerticalProductCampaign({
    super.key,
    required this.products,
    this.isLoadingMore = false,
    this.wishlistedProductIds = const {},
    this.scrollController,
    this.onProductTap,
    this.onWishlistTap,
    this.onLoadMore,
  });

  @override
  State<VerticalProductCampaign> createState() =>
      _VerticalProductCampaignState();
}

class _VerticalProductCampaignState extends State<VerticalProductCampaign> {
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

  @override
  Widget build(BuildContext context) {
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

    final loadingCardSize = _toLoadingCardSize(cardSize);

    final totalItems =
        widget.products.length + (widget.isLoadingMore ? crossAxisCount : 0);

    if (widget.isLoadingMore) {
      print(
        '⏳ [VerticalProductCampaign] Loading more: showing $crossAxisCount skeletons at bottom',
      );
    }

    return GridView.builder(
      key: const PageStorageKey<String>('vertical_product_campaign_grid'),
      padding: const EdgeInsets.all(0),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
        childAspectRatio: dynamicAspectRatio,
      ),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        if (index >= widget.products.length) {
          return LoadingProductCard(size: loadingCardSize);
        }

        final product = widget.products[index];
        final isWishlisted = widget.wishlistedProductIds.contains(product.id);

        final productEntity = _toProductEntity(product);

        return ProductCardFind(
          product: productEntity,
          size: cardSize,
          isWishlisted: isWishlisted,
          onTap: () => widget.onProductTap?.call(product.id),
          onWishlistTap: () => widget.onWishlistTap?.call(product.id),
        );
      },
    );
  }
}
