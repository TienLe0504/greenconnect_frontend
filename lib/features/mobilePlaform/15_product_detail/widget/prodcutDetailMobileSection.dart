import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/15_ProductDetail/ReviewProductDetail.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/cubit/mobile_review_cubit.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/cubit/mobile_review_state.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/productDetailImageMobile.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/productDetialNameMobile.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/productDetailReviewMobile.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/review_shimmer_loading.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/features/mobilePlaform/1_home/wigdet/product/ProductVerticalMobile.dart';

/// Section chính cho Product Detail Mobile
/// Gọi: Image, Name, Review, Related Products, Chi tiết SP, Đề xuất (infinite scroll)
/// Favorites được quản lý tự động bởi FavoritesCubit trong ProductCartMobile
class ProductDetailMobileSection extends StatelessWidget {
  final Map<String, dynamic> productData;
  final int selectedImageIndex;
  final int selectedVariantIndex;
  final int quantity;
  final GlobalKey actionButtonsKey; // ✅ Key đánh dấu vị trí 2 nút
  final GlobalKey imageKey; // ✅ Key đánh dấu vị trí ảnh
  final ScrollController scrollController;
  final String suggestedTitle; // ✅ Tiêu đề động (Gợi ý / Bán chạy)
  final Function(int) onImageTap;
  final Function(int) onVariantSelected;
  final Function(int) onQuantityChanged;
  final Function(Product)? onAddToCart;
  final VoidCallback onAddToCartButton;
  final VoidCallback onBuyNow;
  final VoidCallback onViewAllReviews;

  const ProductDetailMobileSection({
    super.key,
    required this.productData,
    required this.selectedImageIndex,
    required this.selectedVariantIndex,
    required this.quantity,
    required this.actionButtonsKey,
    required this.imageKey,
    required this.scrollController,
    required this.suggestedTitle,
    required this.onImageTap,
    required this.onVariantSelected,
    required this.onQuantityChanged,
    this.onAddToCart,
    required this.onAddToCartButton,
    required this.onBuyNow,
    required this.onViewAllReviews,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ SizedBox để đẩy content xuống dưới navbar
          SizedBox(height: MediaQuery.of(context).padding.top + kToolbarHeight),

          // ✅ 1. Image slider với key
          Container(
            key: imageKey,
            child: ProductDetailImageMobile(
              images: List<String>.from(productData['images']),
              initialIndex: selectedImageIndex,
              onImageTap: onImageTap,
            ),
          ),

          const SizedBox(height: 8),

          // ✅ 2. Product name, price, rating, variants, buttons
          ProductDetailNameMobile(
            productName: productData['name'],
            brand: productData['brand'],
            rating: (productData['rating'] as num).toDouble(),
            reviewCount: productData['reviewCount'] as int,
            price: (productData['price'] as num).toDouble(),
            originalPrice: productData['originalPrice'] != null
                ? (productData['originalPrice'] as num).toDouble()
                : null,
            discountPercentage: productData['discountPercentage'] != null
                ? (productData['discountPercentage'] as num).toDouble()
                : null,
            variants: List<Map<String, dynamic>>.from(productData['variants']),
            selectedVariantIndex: selectedVariantIndex,
            quantity: quantity,
            soldCount: productData['soldCount'] as int,
            stockQuantity:
                productData['stockQuantity'] as int, // ✅ Thêm stockQuantity
            isNew: productData['createdAt'] != null
                ? DateTime.now()
                          .difference(
                            productData['createdAt'] is String
                                ? DateTime.parse(productData['createdAt'])
                                : productData['createdAt'] as DateTime,
                          )
                          .inDays <=
                      30
                : false,
            hasDiscount:
                productData['discountPercentage'] != null &&
                (productData['discountPercentage'] as num) > 0,
            isFeatured: productData['isFeatured'] as bool? ?? false,
            onVariantSelected: onVariantSelected,
            onQuantityChanged: onQuantityChanged,
            onAddToCart: onAddToCartButton,
            onBuyNow: onBuyNow,
            actionButtonsKey: actionButtonsKey, // ✅ Key để đánh dấu
          ),

          // ✅ Spacing với nền trắng
          Container(color: Colors.white, height: 16),

          // ✅ Divider
          Container(height: 8, color: const Color(0xFFF5F6F7)),

          // ✅ Spacing với nền trắng
          Container(color: Colors.white, height: 16),

          // ✅ 3. Reviews (tối đa 3) - Sử dụng MobileReviewCubit với SWR
          BlocBuilder<MobileReviewCubit, MobileReviewState>(
            builder: (context, state) {
              // ✅ SWR Pattern: Hiển thị data ngay lập tức (cache hoặc fresh)
              if (state is MobileReviewLoaded) {
                return ProductDetailReviewMobile(
                  productId: productData['id'] as String, // ✅ Truyền productId
                  averageRating: (productData['rating'] as num)
                      .toDouble(), // ✅ Dùng rating từ Product Entity (thống nhất)
                  totalReviews:
                      productData['reviewCount']
                          as int, // ✅ Dùng reviewCount từ Product Entity
                  reviews: state.reviews,
                  onViewAllPressed: onViewAllReviews,
                );
              }
              // Loading (chỉ khi không có cache) - hiển thị shimmer skeleton
              if (state is MobileReviewLoading) {
                return const ReviewShimmerLoading();
              }
              // Error - hiển thị placeholder
              return Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: const Center(
                  child: Text(
                    'Không thể tải đánh giá',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ),
              );
            },
          ),

          // ✅ Spacing với nền trắng
          Container(color: Colors.white, height: 16),

          // ✅ Divider
          Container(height: 8, color: const Color(0xFFF5F6F7)),

          // ✅ Spacing với nền trắng
          Container(color: Colors.white, height: 16),

          // ✅ 4. Chi tiết sản phẩm (Nhà cung cấp, Đơn vị, Mô tả) - Nền trắng
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ReviewProductDetail(
              description: productData['description'] as String,
              supplier: productData['supplier'] as String,
              unit: productData['unit'] as String,
              productOf: productData['productOf'] as String,
            ),
          ),

          // ✅ Spacing với nền trắng
          Container(color: Colors.white, height: 24),

          // ✅ Divider
          Container(height: 8, color: const Color(0xFFF5F6F7)),

          // ✅ Spacing với nền trắng trước section gợi ý
          Container(color: Colors.white, height: 16),

          // ✅ 5. Gợi ý / Bán chạy (infinite scroll với SWR) - TOÀN BỘ nền trắng
          Container(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ Tiêu đề với padding
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    suggestedTitle, // ✅ Tiêu đề động
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // ✅ BlocBuilder với CustomerProductsCubit (không có Padding ngoài)
                BlocBuilder<CustomerProductsCubit, CustomerProductsState>(
                  builder: (context, state) {
                    // ✅ SWR: Hiển thị data ngay (cache hoặc fresh)
                    if (state is CustomerProductsLoaded) {
                      return Column(
                        children: [
                          _buildProductGrid(state.products),
                          // ✅ Loading indicator khi đang load more (có hasNextPage)
                          if (state.hasNextPage)
                            Container(
                              // color: Colors.white,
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
                        ],
                      );
                    }
                    // ✅ Loading chỉ khi chưa có cache
                    if (state is CustomerProductsLoading) {
                      return _buildLoadingSkeleton();
                    }
                    // ✅ Error state
                    if (state is CustomerProductsError) {
                      return Center(
                        child: Text(
                          'Không thể tải sản phẩm',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),

          // ✅ Bottom padding để tránh bị che bởi bottom buttons khi scroll
          // Chiều cao = 72 (bottom buttons) + 24 (extra space) + padding.bottom
          SizedBox(height: 96 + MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  // ✅ Build product grid - Sử dụng ProductVerticalMobile có sẵn
  Widget _buildProductGrid(List<ProductResponse> products) {
    // ✅ Convert ProductResponse sang Product entity
    final productEntities = products
        .map((response) => _convertToProductEntity(response))
        .toList();

    // ✅ Gọi ProductVerticalMobile widget có sẵn
    return ProductVerticalMobile(
      products: productEntities,
      onAddToCart: onAddToCart,
    );
  }

  // ✅ Convert ProductResponse sang Product entity
  Product _convertToProductEntity(ProductResponse response) {
    final defaultVariant = response.variants.isNotEmpty
        ? response.variants.first
        : null;

    if (defaultVariant == null) {
      throw Exception('Product must have at least one variant');
    }

    return Product(
      id: response.id,
      name: response.name,
      variantId: defaultVariant.id,
      variantName: defaultVariant.name,
      slug: response.slug,
      description: response.description ?? '',
      categoryId: response.category?.id ?? '',
      categoryName: response.category?.name ?? 'Chưa phân loại',
      supplierId: response.supplier?.id ?? '',
      supplierName: response.supplier?.name ?? '',
      price: defaultVariant.price,
      discountPercentage: defaultVariant.discountPercentage,
      unit: defaultVariant.unit,
      stockQuantity: defaultVariant.stockQuantity,
      averageRating: response.averageRating,
      reviewCount: response.reviewCount,
      isFeatured: response.isFeatured,
      sellNumber: response.sellNumber, // ✅ Số lượng đã bán
      mainImageUrl: response.mainImageUrl, // ✅ Ảnh chính (cached từ backend)
      imageUrls: response.images
          .map((img) => img.mediaUrl)
          .toList(), // ✅ List ảnh
      createdAt: response.createdAt ?? DateTime.now(),
      updatedAt: response.updatedAt ?? DateTime.now(),
    );
  }

  // ✅ Skeleton loading - Giữ layout giống ProductVerticalMobile
  Widget _buildLoadingSkeleton() {
    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, Color.fromARGB(255, 244, 245, 252)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.19],
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cột trái (3 items)
              Expanded(
                child: Column(
                  children: List.generate(
                    3,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12, right: 6),
                      child: Container(
                        height: 280,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Cột phải (3 items)
              Expanded(
                child: Column(
                  children: List.generate(
                    3,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12, left: 6),
                      child: Container(
                        height: 280,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // ✅ Loading indicator với animation
        Container(
          color: Colors.white,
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
      ],
    );
  }

  // ✅ Animated loading dot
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
                color: Color(0xFF2196F3).withOpacity(value),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      },
    );
  }
}
