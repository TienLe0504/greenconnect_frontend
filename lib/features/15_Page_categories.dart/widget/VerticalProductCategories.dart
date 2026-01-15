// lib/features/15_Page_categories.dart/widget/VerticalProductCategories.dart

import 'package:flutter/material.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/14_Find/widget/ProductCardFind.dart';
import 'package:green_connect/features/2_products/widgets/LoadingProductCard.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';

/// Helper: Convert ProductResponse to Product entity
Product _toProductEntity(ProductResponse response) {
  // Lấy default variant (variant đầu tiên hoặc variant có isDefault = true)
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

/// Vertical product grid với infinite scroll
/// Responsive: Desktop (4 cols), Tablet (3 cols), Mobile (2 cols)
class VerticalProductCategories extends StatefulWidget {
  final List<ProductResponse> products;
  final bool isLoadingMore;
  final Set<String> wishlistedProductIds;
  final ScrollController? scrollController;

  // Callbacks
  final Function(String)? onProductTap;
  final Function(String)? onWishlistTap;
  final VoidCallback? onLoadMore;

  const VerticalProductCategories({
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
  State<VerticalProductCategories> createState() =>
      _VerticalProductCategoriesState();
}

class _VerticalProductCategoriesState extends State<VerticalProductCategories> {
  // ✅ FIX: KHÔNG cần listener ở đây vì GridView dùng NeverScrollableScrollPhysics
  // Listener sẽ được đặt ở CategoriesScreen nơi quản lý SingleChildScrollView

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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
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

    // ✅ Size cho LoadingProductCard
    final loadingCardSize = _toLoadingCardSize(cardSize);

    // ✅ Tính số skeleton khi load more
    final totalItems =
        widget.products.length + (widget.isLoadingMore ? crossAxisCount : 0);

    if (widget.isLoadingMore) {
      print(
        '⏳ [VerticalProductCategories] Loading more: showing $crossAxisCount skeletons at bottom',
      );
    }

    return GridView.builder(
      key: const PageStorageKey<String>(
        'vertical_product_category_grid',
      ), // ✅ Key để lưu scroll position
      padding: const EdgeInsets.all(0),
      shrinkWrap: true, // ✅ FIX: Cho phép GridView tự tính chiều cao
      physics:
          const NeverScrollableScrollPhysics(), // ✅ FIX: Vô hiệu hóa scroll của GridView, dùng scroll của parent
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
        childAspectRatio: dynamicAspectRatio, // ✅ Sử dụng aspect ratio động
      ),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        // Hiển thị loading skeleton ở cuối
        if (index >= widget.products.length) {
          return LoadingProductCard(
            size: loadingCardSize,
          ); // ✅ Dùng loadingCardSize
        }

        final product = widget.products[index];
        final isWishlisted = widget.wishlistedProductIds.contains(product.id);

        // ✅ Convert ProductResponse to Product entity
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
