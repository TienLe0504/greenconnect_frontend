import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/core/utils/responsive_breakpoints.dart';
import 'package:green_connect/features/11_footer/Footer.dart';
import 'package:green_connect/features/15_ProductDetail/ImageProductDetail.dart';
import 'package:green_connect/features/15_ProductDetail/ListReviewProduct.dart';
import 'package:green_connect/features/15_ProductDetail/NameButtonProductDetail.dart';
import 'package:green_connect/features/15_ProductDetail/RelatedProducts.dart';
import 'package:green_connect/features/15_ProductDetail/ReviewProductDetail.dart';

class ProductDetailSection extends StatelessWidget {
  final Map<String, dynamic> productData;
  final int selectedImageIndex;
  final int selectedVariantIndex;
  final int quantity;
  final bool isWishlisted;
  final Set<String> wishlistedProductIds;
  final ScrollController relatedProductsScrollController;
  final ScrollController? thumbnailScrollController;
  final GlobalKey reviewTitleKey; // ✅ Nhận key từ parent
  final Function(int) onImageSelected;
  final Function(int) onVariantSelected;
  final Function(int) onQuantityChanged;
  final VoidCallback onToggleWishlist;
  final Function(String) onToggleRelatedProductWishlist;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const ProductDetailSection({
    Key? key,
    required this.productData,
    required this.selectedImageIndex,
    required this.selectedVariantIndex,
    required this.quantity,
    required this.isWishlisted,
    required this.wishlistedProductIds,
    required this.relatedProductsScrollController,
    this.thumbnailScrollController,
    required this.reviewTitleKey, // ✅ Required key
    required this.onImageSelected,
    required this.onVariantSelected,
    required this.onQuantityChanged,
    required this.onToggleWishlist,
    required this.onToggleRelatedProductWishlist,
    required this.onAddToCart,
    required this.onBuyNow,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.isMobile(context);
    final isTablet = ResponsiveBreakpoints.isTablet(context);
    final isDesktop = ResponsiveBreakpoints.isDesktop(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ Phần chi tiết sản phẩm (ảnh + thông tin)
        _buildProductDetailLayout(context, isMobile, isTablet, isDesktop),

        const SizedBox(height: 24),

        // ✅ Phần mô tả sản phẩm (có divider ở đầu)
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 20.0 : (isTablet ? 24.0 : 16.0),
          ),
          child: ReviewProductDetail(
            description: productData['description'] as String,
            supplier: productData['supplier'] as String,
            unit: productData['unit'] as String,
            productOf: productData['productOf'] as String,
          ),
        ),

        // const SizedBox(height: 40),

        // ✅ Divider trước phần đánh giá
        // Container(
        //   width: double.infinity,
        //   height: 1.5,
        //   color: const Color(0xFFDDE2E8),
        // ),
        const SizedBox(height: 5),

        // ✅ Phần đánh giá sản phẩm
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 20.0 : (isTablet ? 24.0 : 16.0),
          ),
          child: ListReviewProduct(
            reviewTitleKey: reviewTitleKey, // ✅ Truyền key xuống
            productAverageRating: (productData['rating'] as num)
                .toDouble(), // ✅ Từ Product Entity (đồng bộ)
            productTotalReviews:
                productData['reviewCount']
                    as int, // ✅ Từ Product Entity (đồng bộ)
          ),
        ),

        const SizedBox(height: 20),

        const SizedBox(height: 24),

        // ✅ Sản phẩm liên quan
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 20.0 : (isTablet ? 24.0 : 16.0),
          ),
          child: RelatedProducts(
            wishlistedProductIds: wishlistedProductIds,
            onWishlistTap: onToggleRelatedProductWishlist,
          ),
        ),

        const SizedBox(height: 30),

        // ✅ Footer - Tự động load data từ API
        const Footer(),
      ],
    );
  }

  Widget _buildProductDetailLayout(
    BuildContext context,
    bool isMobile,
    bool isTablet,
    bool isDesktop,
  ) {
    if (isDesktop) {
      // ✅ Desktop layout: Ảnh bên trái, thông tin bên phải
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Nút Trở về
            _buildBackButton(context),
            const SizedBox(height: 16),

            // ✅ Row chứa ảnh và thông tin
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ Phần ảnh sản phẩm (chiếm 45% width)
                Expanded(
                  flex: 45,
                  child: ImageProductDetail(
                    images: List<String>.from(productData['images']),
                    selectedIndex: selectedImageIndex,
                    onImageSelected: onImageSelected,
                    isMobile: isMobile,
                    isTablet: isTablet,
                    isDesktop: isDesktop,
                    thumbnailScrollController: thumbnailScrollController,
                  ),
                ),

                const SizedBox(width: 40),

                // ✅ Phần thông tin sản phẩm (chiếm 55% width)
                Expanded(
                  flex: 55,
                  child: NameButtonProductDetail(
                    productId: productData['id'] as String, // 💖 Thêm productId
                    productName: productData['name'] as String,
                    brand: productData['brand'] as String,
                    rating: productData['rating'] as double,
                    reviewCount: productData['reviewCount'] as int,
                    price: productData['price'] as double,
                    originalPrice: productData['originalPrice'] as double?,
                    discountPercentage:
                        productData['discountPercentage'] as double?,
                    variants: List<Map<String, dynamic>>.from(
                      productData['variants'],
                    ),
                    selectedVariantIndex: selectedVariantIndex,
                    quantity: quantity,
                    stockQuantity: productData['stockQuantity'] as int,
                    soldCount: productData['soldCount'] as int,
                    onVariantSelected: onVariantSelected,
                    onQuantityChanged: onQuantityChanged,
                    onToggleWishlist: onToggleWishlist,
                    onAddToCart: onAddToCart,
                    onBuyNow: onBuyNow,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else if (isTablet) {
      // ✅ Tablet layout: Ngang hàng, ảnh và thông tin cân bằng (750-945px)
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Nút Trở về
            _buildBackButton(context),
            const SizedBox(height: 16),

            // ✅ Row chứa ảnh và thông tin
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ Ảnh sản phẩm (chiếm 50% width - cân bằng)
                Expanded(
                  flex: 50,
                  child: ImageProductDetail(
                    images: List<String>.from(productData['images']),
                    selectedIndex: selectedImageIndex,
                    onImageSelected: onImageSelected,
                    isMobile: isMobile,
                    isTablet: isTablet,
                    isDesktop: isDesktop,
                    thumbnailScrollController: thumbnailScrollController,
                  ),
                ),

                const SizedBox(width: 24),

                // ✅ Thông tin sản phẩm (chiếm 50% width - cân bằng)
                Expanded(
                  flex: 50,
                  child: NameButtonProductDetail(
                    productId: productData['id'] as String, // 💖 Thêm productId
                    productName: productData['name'] as String,
                    brand: productData['brand'] as String,
                    rating: productData['rating'] as double,
                    reviewCount: productData['reviewCount'] as int,
                    price: productData['price'] as double,
                    originalPrice: productData['originalPrice'] as double?,
                    discountPercentage:
                        productData['discountPercentage'] as double?,
                    variants: List<Map<String, dynamic>>.from(
                      productData['variants'],
                    ),
                    selectedVariantIndex: selectedVariantIndex,
                    quantity: quantity,
                    stockQuantity: productData['stockQuantity'] as int,
                    soldCount: productData['soldCount'] as int,
                    onVariantSelected: onVariantSelected,
                    onQuantityChanged: onQuantityChanged,
                    onToggleWishlist: onToggleWishlist,
                    onAddToCart: onAddToCart,
                    onBuyNow: onBuyNow,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      // ✅ Mobile layout: Xếp dọc
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Nút Trở về
            _buildBackButton(context),
            const SizedBox(height: 16),

            // ✅ Ảnh sản phẩm
            ImageProductDetail(
              images: List<String>.from(productData['images']),
              selectedIndex: selectedImageIndex,
              onImageSelected: onImageSelected,
              isMobile: isMobile,
              isTablet: isTablet,
              isDesktop: isDesktop,
              thumbnailScrollController: thumbnailScrollController,
            ),

            const SizedBox(height: 24),

            // ✅ Thông tin sản phẩm
            NameButtonProductDetail(
              productId: productData['id'] as String, // 💖 Thêm productId
              productName: productData['name'] as String,
              brand: productData['brand'] as String,
              rating: productData['rating'] as double,
              reviewCount: productData['reviewCount'] as int,
              price: productData['price'] as double,
              originalPrice: productData['originalPrice'] as double?,
              discountPercentage: productData['discountPercentage'] as double?,
              variants: List<Map<String, dynamic>>.from(
                productData['variants'],
              ),
              selectedVariantIndex: selectedVariantIndex,
              quantity: quantity,
              stockQuantity: productData['stockQuantity'] as int,
              soldCount: productData['soldCount'] as int,
              onVariantSelected: onVariantSelected,
              onQuantityChanged: onQuantityChanged,
              onToggleWishlist: onToggleWishlist,
              onAddToCart: onAddToCart,
              onBuyNow: onBuyNow,
            ),
          ],
        ),
      );
    }
  }

  /// ✅ Widget nút Trở về
  Widget _buildBackButton(BuildContext context) {
    return InkWell(
      onTap: () {
        // ✅ Kiểm tra xem có thể pop không, nếu không thì navigate về home
        if (context.canPop()) {
          context.pop();
        } else {
          // Nếu không có route nào để pop về, navigate về trang chủ
          context.go('/');
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.arrow_back, size: 20, color: Color(0xFF424242)),
            const SizedBox(width: 8),
            Text(
              'Trở về',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF424242),
                fontFamily: 'Montserrat',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
