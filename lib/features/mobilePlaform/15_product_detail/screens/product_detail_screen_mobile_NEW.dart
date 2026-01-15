// ✅ FILE NÀY ĐÃ ĐƯỢC SỬ DỤNG ĐỂ CẬP NHẬT product_detail_screen_mobile.dart
// ✅ GIỮ LẠI ĐỂ THAM KHẢO - KHÔNG SỬ DỤNG TRỰC TIẾP

/*
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/productDetail/productDetail_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/productDetail/productDetail_state.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';
import 'package:green_connect/features/15_ProductDetail/cubit/review_cubit.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/ProductDetailNavbarMobile.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/DetailImage.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/prodcutDetailMobileSection.dart';
import 'package:green_connect/presentation/product_section/cubit/product_section_cubit.dart';

/// Product Detail Screen cho Mobile Platform
class ProductDetailScreenMobile extends StatefulWidget {
  final String productId;

  const ProductDetailScreenMobile({super.key, required this.productId});

  @override
  State<ProductDetailScreenMobile> createState() =>
      _ProductDetailScreenMobileState();
}

class _ProductDetailScreenMobileState extends State<ProductDetailScreenMobile> {
  // ✅ ScrollController để giữ vị trí scroll
  final ScrollController _mainScrollController = ScrollController();

  // ✅ GlobalKeys để đánh dấu vị trí
  final GlobalKey _actionButtonsKey = GlobalKey();
  final GlobalKey _imageKey = GlobalKey();

  // ✅ State quản lý ảnh đang chọn
  int _selectedImageIndex = 0;
  final Set<String> _wishlistedIds = {};

  // ✅ Logic ẩn/hiện icon save trong navbar
  bool _showNavbarSaveButton = false;
  bool _showBottomButtons = false;

  // ✅ Cubits
  late final ProductSectionCubit _suggestedProductsCubit;
  late final ReviewCubit _reviewCubit;

  @override
  void initState() {
    super.initState();

    // ✅ Load product detail từ ProductDetailCubit
    context.read<ProductDetailCubit>().loadProductDetail(widget.productId);

    // ✅ Khởi tạo cubits
    _suggestedProductsCubit = ProductSectionCubit(
      pageSize: 14,
      loadMorePageSize: 8,
      supportsPagination: true,
    )..loadProducts();

    _reviewCubit = ReviewCubit(productId: widget.productId, pageSize: 6)
      ..loadReviews();

    // ✅ Lắng nghe scroll để ẩn/hiện buttons
    _mainScrollController.addListener(_onScroll);
  }

  void _onImageSelected(int index) {
    setState(() {
      _selectedImageIndex = index;
    });
  }

  // ✅ Xử lý thêm vào giỏ hàng
  Future<void> _handleAddToCart(String variantId) async {
    final cartCubit = context.read<CartCubit>();
    final detailState = context.read<ProductDetailCubit>().state;
    
    if (detailState is ProductDetailLoaded) {
      final quantity = detailState.selectedQuantity;
      try {
        await cartCubit.addToCart(
          productVariantId: variantId,
          quantity: quantity,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã thêm vào giỏ hàng'),
              duration: Duration(seconds: 2),
              backgroundColor: Color(0xFF4CAF50),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${e.toString()}'),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  // ✅ Toggle wishlist
  Future<void> _handleToggleWishlist() async {
    final favoritesCubit = context.read<FavoritesCubit>();
    try {
      await favoritesCubit.toggleFavorite(widget.productId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _onScroll() {
    final RenderBox? actionButtonsBox =
        _actionButtonsKey.currentContext?.findRenderObject() as RenderBox?;

    if (actionButtonsBox != null) {
      final position = actionButtonsBox.localToGlobal(Offset.zero);
      final navbarHeight = 56.0 + MediaQuery.of(context).padding.top;

      setState(() {
        if (position.dy < navbarHeight) {
          _showNavbarSaveButton = true;
          _showBottomButtons = true;
        } else {
          _showNavbarSaveButton = false;
          _showBottomButtons = false;
        }
      });
    }
  }

  void _scrollToImage() {
    final RenderBox? imageBox =
        _imageKey.currentContext?.findRenderObject() as RenderBox?;

    if (imageBox != null) {
      final position = imageBox.localToGlobal(Offset.zero);
      _mainScrollController.animateTo(
        position.dy,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _openFullscreenImage(int index, List<String> images) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DetailImage(
          images: images,
          initialIndex: index,
          onClose: () => Navigator.of(context).pop(),
          onCartPressed: () {
            // TODO: Navigate to cart
          },
          onSearchPressed: () {
            // TODO: Navigate to search
          },
        ),
      ),
    );
  }

  // ✅ Convert ProductResponse sang format Map cho UI
  Map<String, dynamic> _convertProductToMap(ProductDetailLoaded state) {
    final product = state.product;
    final variant = state.selectedVariant;

    return {
      'id': product.id,
      'name': state.displayName,
      'brand': product.category?.name ?? 'Chưa phân loại',
      'rating': product.averageRating,
      'reviewCount': product.reviewCount,
      'price': state.discountedPrice,
      'originalPrice': variant.price,
      'discountPercentage': variant.discountPercentage,
      'unit': variant.unit,
      'description': product.description ?? 'Chưa có mô tả',
      'supplier': product.supplier?.name ?? 'Chưa có thông tin',
      'productOf': 'Việt Nam',
      'images': state.sortedImages.map((img) => img.mediaUrl).toList(),
      'variants': product.variants.map((v) => {
        'id': v.id,
        'name': v.name,
        'price': v.price,
        'unit': v.unit,
        'stock': v.stockQuantity,
        'discountPercentage': v.discountPercentage,
      }).toList(),
      'stockQuantity': variant.stockQuantity,
      'soldCount': product.sellNumber ?? 0, // ⚡ Sử dụng sellNumber từ backend
      'createdAt': product.createdAt,
      'isFeatured': product.isFeatured,
      'selectedVariantId': variant.id,
    };
  }

  @override
  void dispose() {
    _mainScrollController.dispose();
    _suggestedProductsCubit.close();
    _reviewCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailCubit, ProductDetailState>(
      builder: (context, state) {
        // ✅ Loading state
        if (state is ProductDetailLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFFF5F6F7),
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF263283),
                strokeWidth: 2.5,
              ),
            ),
          );
        }

        // ✅ Error state
        if (state is ProductDetailError) {
          return Scaffold(
            backgroundColor: const Color(0xFFF5F6F7),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Lỗi: ${state.message}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProductDetailCubit>().loadProductDetail(widget.productId);
                    },
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        }

        // ✅ Loaded state
        if (state is! ProductDetailLoaded) {
          return const SizedBox.shrink();
        }

        final productData = _convertProductToMap(state);
        final product = state.product;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6F7),
          body: Stack(
            children: [
              // ✅ Main content
              ProductDetailMobileSection(
                productData: productData,
                selectedImageIndex: _selectedImageIndex,
                selectedVariantIndex: product.variants.indexOf(state.selectedVariant),
                quantity: state.selectedQuantity,
                wishlistedProductIds: _wishlistedIds,
                actionButtonsKey: _actionButtonsKey,
                imageKey: _imageKey,
                scrollController: _mainScrollController,
                onImageTap: (index) => _openFullscreenImage(index, productData['images']),
                onVariantSelected: (index) {
                  final variantId = (productData['variants'] as List)[index]['id'];
                  context.read<ProductDetailCubit>().selectVariant(variantId);
                },
                onQuantityChanged: (newQuantity) {
                  context.read<ProductDetailCubit>().updateQuantity(newQuantity);
                },
                onWishlistTap: (product) async {
                  final favoritesCubit = context.read<FavoritesCubit>();
                  try {
                    await favoritesCubit.toggleFavorite(product.id);
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Lỗi: ${e.toString()}'),
                          duration: const Duration(seconds: 2),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                onAddToCart: (product) async {
                  await _handleAddToCart(productData['selectedVariantId']);
                },
                onAddToCartButton: () async {
                  await _handleAddToCart(productData['selectedVariantId']);
                },
                onBuyNow: () async {
                  await _handleAddToCart(productData['selectedVariantId']);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đang chuyển đến giỏ hàng...'),
                      duration: Duration(seconds: 2),
                      backgroundColor: Color(0xFF263283),
                    ),
                  );
                },
                onViewAllReviews: () {
                  // TODO: Navigate to all reviews
                },
              ),

              // ✅ Top navbar
              BlocBuilder<FavoritesCubit, FavoritesState>(
                builder: (context, favState) {
                  final isWishlisted = favState is FavoritesLoaded &&
                      favState.favoriteProductIds.contains(widget.productId);

                  return ProductDetailNavbarMobile(
                    onBackPressed: () => Navigator.of(context).pop(),
                    onSearchPressed: () {
                      // TODO: Navigate to search
                    },
                    onSupportPressed: () {
                      // TODO: Navigate to support
                    },
                    onCartPressed: () {
                      // TODO: Navigate to cart
                    },
                    onSavePressed: _handleToggleWishlist,
                    isWishlisted: isWishlisted,
                    showSaveInNavbar: _showNavbarSaveButton,
                    cartItemCount: 0, // TODO: Get from cart cubit
                  );
                },
              ),

              // ✅ Bottom buttons (Thêm vào giỏ + Mua ngay) - hiện khi scroll qua action buttons
              if (_showBottomButtons)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          offset: const Offset(0, -2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 12,
                      bottom: MediaQuery.of(context).padding.bottom + 12,
                    ),
                    child: Row(
                      children: [
                        // ✅ Nút Thêm vào giỏ
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              await _handleAddToCart(productData['selectedVariantId']);
                            },
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: const Color(0xFF263283),
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'Thêm vào giỏ',
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF263283),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // ✅ Nút Mua ngay
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              await _handleAddToCart(productData['selectedVariantId']);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Đang chuyển đến giỏ hàng...'),
                                  duration: Duration(seconds: 2),
                                  backgroundColor: Color(0xFF263283),
                                ),
                              );
                            },
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFF263283),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'Mua ngay',
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
*/
