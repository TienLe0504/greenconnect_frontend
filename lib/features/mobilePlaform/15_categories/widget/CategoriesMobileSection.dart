import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_cubit.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_state.dart';
import 'package:green_connect/features/mobilePlaform/1_home/wigdet/product/ProductVerticalMobile.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_state.dart';
import 'package:green_connect/features/mobilePlaform/15_categories/screens/categories_screen_mobile.dart';
import 'package:shimmer/shimmer.dart';

/// Section cho Categories Mobile
/// ✅ Hỗ trợ 2 luồng: ProductCategoryCubit (regular) và CustomerProductsCubit (special/banner)
/// Hiển thị products grid, loading skeleton, error states
/// Favorites được quản lý tự động bởi FavoritesCubit trong ProductCartMobile
class CategoriesMobileSection extends StatelessWidget {
  final ScrollController scrollController;
  final Function(Product)? onAddToCart;
  final CategoryItem?
  selectedCategory; // ✅ Biết đang ở danh mục nào để chọn cubit
  final Future<void> Function()? onRefresh; // ✅ Pull-to-refresh callback

  const CategoriesMobileSection({
    Key? key,
    required this.scrollController,
    this.onAddToCart,
    this.selectedCategory,
    this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✅ Chọn cubit dựa vào loại danh mục
    if (selectedCategory?.type == CategoryType.regular) {
      // LUỒNG 2: Danh mục gốc - Listen ProductCategoryCubit
      return BlocBuilder<ProductCategoryCubit, ProductCategoryState>(
        builder: (context, state) => _buildContent(context, state),
      );
    } else {
      // LUỒNG 1: Special/Banner - Listen CustomerProductsCubit
      return BlocBuilder<CustomerProductsCubit, CustomerProductsState>(
        builder: (context, state) =>
            _buildContentFromCustomerCubit(context, state),
      );
    }
  }

  // ✅ Build content cho LUỒNG 2 (ProductCategoryCubit)
  Widget _buildContent(BuildContext context, ProductCategoryState state) {
    // ✅ CHỈ hiện skeleton khi loading VÀ chưa có data (không có cache)
    if (state is ProductCategoryLoading) {
      return _buildLoadingSkeleton();
    }

    if (state is ProductCategoryError) {
      // Error state
      return _buildErrorState(state.message);
    }

    if (state is ProductCategoryLoaded) {
      final products = state.products;

      if (products.isEmpty) {
        return _buildEmptyState();
      }

      // ✅ Convert products sang List<Product>
      final productList = products.map((p) {
        final firstVariant = p.variants.isNotEmpty ? p.variants.first : null;
        return Product(
          id: p.id,
          name: p.name,
          description: p.description ?? '',
          slug: p.slug,
          categoryId: p.category?.id ?? '',
          categoryName: p.category?.name ?? '',
          supplierId: p.supplier?.id ?? '',
          supplierName: p.supplier?.name ?? '',
          isActive: p.isActive,
          isFeatured: p.isFeatured,
          averageRating: p.averageRating,
          reviewCount: p.reviewCount,
          sellNumber: p.sellNumber, // ⚡ Map sellNumber từ ProductResponse
          mainImageUrl: p.mainImageUrl,
          createdAt: p.createdAt ?? DateTime.now(),
          updatedAt: p.updatedAt ?? DateTime.now(),
          variantId: firstVariant?.id ?? '',
          variantName: firstVariant?.name ?? 'Default',
          sku: firstVariant?.sku,
          price: firstVariant?.price ?? p.minValue ?? 0,
          discountPercentage: firstVariant?.discountPercentage,
          stockQuantity: firstVariant?.stockQuantity ?? 0,
          unit: firstVariant?.unit ?? 'piece',
          variantIsActive: firstVariant?.isActive ?? true,
          imageUrls: p.images.map((img) => img.mediaUrl).toList(),
          topReview: p.topReview != null
              ? TopReviewInfo(
                  id: p.topReview!.id,
                  rating: p.topReview!.rating,
                  comment: p.topReview!.comment,
                  createdAt: p.topReview!.createdAt,
                  user: ReviewUserInfo(
                    id: p.topReview!.user.id,
                    fullName: p.topReview!.user.fullName,
                    avatarUrl: p.topReview!.user.avatarUrl,
                    role: p.topReview!.user.role,
                  ),
                  reviewMedias: p.topReview!.reviewMedias,
                )
              : null,
        );
      }).toList();

      // ✅ Wrap trong RefreshIndicator để hỗ trợ Pull-to-Refresh
      return RefreshIndicator(
        onRefresh: onRefresh ?? () async {}, // ✅ Pull-to-refresh callback
        backgroundColor: Colors.white, // ✅ Nền tròn màu trắng
        color: const Color(0xFF263283), // ✅ Vòng tròn loading màu xanh dương
        strokeWidth: 3.0, // ✅ Độ dày vòng tròn
        child: SingleChildScrollView(
          controller: scrollController,
          physics:
              const AlwaysScrollableScrollPhysics(), // ✅ Cho phép scroll ngay cả khi nội dung ngắn
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ✅ Spacing để tránh navbar che
              const SizedBox(height: 16),

              // ✅ Sử dụng ProductVerticalMobile giống home
              ProductVerticalMobile(
                products: productList,
                onAddToCart: onAddToCart,
              ),

              // Loading more indicator
              if (state.isLoadingMore)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLoadingDot(delay: 0),
                      const SizedBox(width: 8),
                      _buildLoadingDot(delay: 200),
                    ],
                  ),
                ),

              // Thông báo hết sản phẩm
              if (!state.hasNextPage && products.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'Đã hiển thị tất cả sản phẩm',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ),

              // Bottom padding để tránh bị che và đảm bảo scroll trigger
              SizedBox(height: 120 + MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  // ✅ Build content cho LUỒNG 1 (CustomerProductsCubit)
  Widget _buildContentFromCustomerCubit(
    BuildContext context,
    CustomerProductsState state,
  ) {
    if (state is CustomerProductsLoading) {
      return _buildLoadingSkeleton();
    }

    if (state is CustomerProductsError) {
      return _buildErrorState(state.message);
    }

    if (state is CustomerProductsLoaded) {
      final products = state.products;

      if (products.isEmpty) {
        return _buildEmptyState();
      }

      // ✅ Convert ProductResponse → Product entity
      final productList = products.map((p) {
        final response = p; // Already ProductResponse type
        final firstVariant = response.variants.isNotEmpty
            ? response.variants.first
            : null;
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
          sellNumber:
              response.sellNumber, // ⚡ Map sellNumber từ ProductResponse
          mainImageUrl: response.mainImageUrl,
          createdAt: response.createdAt ?? DateTime.now(),
          updatedAt: response.updatedAt ?? DateTime.now(),
          variantId: firstVariant?.id ?? '',
          variantName: firstVariant?.name ?? 'Default',
          sku: firstVariant?.sku,
          price: firstVariant?.price ?? response.minValue ?? 0,
          discountPercentage: firstVariant?.discountPercentage,
          stockQuantity: firstVariant?.stockQuantity ?? 0,
          unit: firstVariant?.unit ?? 'piece',
          variantIsActive: firstVariant?.isActive ?? true,
          imageUrls: response.images.map((img) => img.mediaUrl).toList(),
          topReview: response.topReview != null
              ? TopReviewInfo(
                  id: response.topReview!.id,
                  rating: response.topReview!.rating,
                  comment: response.topReview!.comment,
                  createdAt: response.topReview!.createdAt,
                  user: ReviewUserInfo(
                    id: response.topReview!.user.id,
                    fullName: response.topReview!.user.fullName,
                    avatarUrl: response.topReview!.user.avatarUrl,
                    role: response.topReview!.user.role,
                  ),
                  reviewMedias: response.topReview!.reviewMedias,
                )
              : null,
        );
      }).toList();

      // ✅ Wrap trong RefreshIndicator để hỗ trợ Pull-to-Refresh
      return RefreshIndicator(
        onRefresh: onRefresh ?? () async {}, // ✅ Pull-to-refresh callback
        backgroundColor: Colors.white, // ✅ Nền tròn màu trắng
        color: const Color(0xFF263283), // ✅ Vòng tròn loading màu xanh dương
        strokeWidth: 3.0, // ✅ Độ dày vòng tròn
        child: SingleChildScrollView(
          controller: scrollController,
          physics:
              const AlwaysScrollableScrollPhysics(), // ✅ Cho phép scroll ngay cả khi nội dung ngắn
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ✅ Spacing để tránh navbar che
              const SizedBox(height: 16),

              // ✅ Sử dụng ProductVerticalMobile giống home
              ProductVerticalMobile(
                products: productList,
                onAddToCart: onAddToCart,
              ),

              // ✅ Loading more indicator (plot dots)
              if (state.isLoadingMore)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLoadingDot(delay: 0),
                      const SizedBox(width: 8),
                      _buildLoadingDot(delay: 200),
                    ],
                  ),
                ),

              // Thông báo hết sản phẩm
              if (!state.hasNextPage && products.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'Đã hiển thị tất cả sản phẩm',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ),

              // Bottom padding để tránh bị che và đảm bảo scroll trigger
              SizedBox(height: 120 + MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildLoadingDot({required int delay}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return FutureBuilder(
          future: Future.delayed(Duration(milliseconds: delay)),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF2196F3),
                  shape: BoxShape.circle,
                ),
              );
            }
            return AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(value),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLoadingSkeleton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        8,
        16,
        0,
      ), // ✅ Giảm top padding từ 16 xuống 8
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Đã xảy ra lỗi',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Không tìm thấy sản phẩm',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Thử thay đổi bộ lọc để xem thêm sản phẩm',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
