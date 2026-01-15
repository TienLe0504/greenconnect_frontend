import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/productDetail/productDetail_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/productDetail/productDetail_state.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/cubit/mobile_review_cubit.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/ProductDetailNavbarMobile.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/DetailImage.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/prodcutDetailMobileSection.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository_impl.dart';
import 'package:green_connect/features/mobilePlaform/until/findpopup.dart';
import 'package:green_connect/features/mobilePlaform/0_auth/screens/screen_auth_mobile.dart';
import 'package:green_connect/features/mobilePlaform/4_account/support/chat_online_mobile.dart';
import 'package:green_connect/features/mobilePlaform/5_checkout/checkout_mobile.dart';
import 'package:green_connect/features/mobilePlaform/6_payment/payment_mobile.dart';
import 'package:shimmer/shimmer.dart'; // ✅ Import Shimmer cho skeleton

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

  // ✅ Logic ẩn/hiện icon save trong navbar
  bool _showNavbarSaveButton = false;
  bool _showBottomButtons = false;

  // ✅ Cubits
  late final CustomerProductsCubit _suggestedProductsCubit;
  late final MobileReviewCubit _mobileReviewCubit;
  String _suggestedTitle = 'Sản phẩm bán chạy'; // Default title

  @override
  void initState() {
    super.initState();

    // ✅ Load product detail từ ProductDetailCubit
    context.read<ProductDetailCubit>().loadProductDetail(widget.productId);

    // ✅ Khởi tạo CustomerProductsCubit với repository
    _suggestedProductsCubit = CustomerProductsCubit(
      repository: CustomerProductRepositoryImpl(),
    );

    // ✅ Load suggested products với logic check auth
    _loadSuggestedProducts();

    // ✅ Khởi tạo MobileReviewCubit với SWR pattern
    _mobileReviewCubit = MobileReviewCubit(productId: widget.productId)
      ..loadReviewsWithSWR();

    // ✅ Lắng nghe scroll để ẩn/hiện buttons và load more
    _mainScrollController.addListener(_onScroll);

    // ✅ Lắng nghe AuthCubit để reload data khi login thành công
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthCubit>().stream.listen((authState) {
        if (authState is AuthAuthenticated || authState is AuthLoginSuccess) {
          final userId = authState is AuthAuthenticated
              ? authState.user.id
              : (authState as AuthLoginSuccess).user.id;

          // ✅ Reload suggested products (từ bán chạy → gợi ý)
          _loadSuggestedProducts();

          // ✅ Reload cart
          context.read<CartCubit>().loadCart();

          // ✅ Reload favorites với userId
          context.read<FavoritesCubit>().loadFavorites(userId);
        }
      });
    });
  }

  // ✅ Load suggested products với check auth và fallback
  Future<void> _loadSuggestedProducts() async {
    final authState = context.read<AuthCubit>().state;
    final isAuthenticated =
        authState is AuthAuthenticated || authState is AuthLoginSuccess;

    if (isAuthenticated) {
      // ✅ SET TITLE TRƯỚC - tránh delay hiển thị
      setState(() {
        _suggestedTitle = 'Đề xuất cho bạn';
      });

      // ✅ Clear cache của best-selling để tránh hiển thị data cũ
      await _suggestedProductsCubit.clearCacheForType('best-selling');

      // ✅ Đã đăng nhập → thử load personal recommendations
      try {
        await _suggestedProductsCubit.loadPersonalRecommendations(
          page: 0,
          size: 10, // ✅ 10 sản phẩm/trang
        );

        // ✅ Kiểm tra nếu data null/empty → fallback sang best-selling
        await Future.delayed(
          const Duration(milliseconds: 500),
        ); // Wait for emit
        final currentState = _suggestedProductsCubit.state;

        if (currentState is CustomerProductsLoaded) {
          if (currentState.products.isEmpty) {
            // ✅ Gợi ý null → fallback sang best-selling
            print(
              '🔄 Personal recommendations empty, fallback to best-selling',
            );
            // ✅ Clear cache của personal-recommendations
            await _suggestedProductsCubit.clearCacheForType(
              'personal-recommendations',
            );
            setState(() {
              _suggestedTitle = 'Sản phẩm bán chạy';
            });
            await _suggestedProductsCubit.loadBestSellingProducts(
              page: 0,
              size: 10,
            );
          }
          // ✅ Nếu có gợi ý → title đã set ở trên rồi, không cần setState lại
        }
      } catch (e) {
        // ✅ Lỗi API gợi ý → fallback sang best-selling
        print('❌ Personal recommendations error: $e, fallback to best-selling');
        // ✅ Clear cache của personal-recommendations
        await _suggestedProductsCubit.clearCacheForType(
          'personal-recommendations',
        );
        setState(() {
          _suggestedTitle = 'Sản phẩm bán chạy';
        });
        await _suggestedProductsCubit.loadBestSellingProducts(
          page: 0,
          size: 14,
        );
      }
    } else {
      // ✅ SET TITLE TRƯỚC - tránh delay hiển thị
      setState(() {
        _suggestedTitle = 'Sản phẩm bán chạy';
      });

      // ✅ Clear cache của personal-recommendations để tránh hiển thị data cũ
      await _suggestedProductsCubit.clearCacheForType(
        'personal-recommendations',
      );

      // ✅ Chưa đăng nhập → load best-selling
      await _suggestedProductsCubit.loadBestSellingProducts(page: 0, size: 10);
    }
  }

  void _onImageSelected(int index) {
    setState(() {
      _selectedImageIndex = index;
    });
  }

  // ✅ Xử lý thêm vào giỏ hàng
  Future<void> _handleAddToCart(String variantId) async {
    // ✅ Kiểm tra authentication trước
    final authState = context.read<AuthCubit>().state;
    final isAuthenticated =
        authState is AuthAuthenticated || authState is AuthLoginSuccess;

    if (!isAuthenticated) {
      // ✅ Chưa đăng nhập - không hiển thị thông báo
      return;
    }

    // ✅ Đã đăng nhập - tiếp tục thêm vào giỏ hàng
    final cartCubit = context.read<CartCubit>();
    final detailState = context.read<ProductDetailCubit>().state;

    if (detailState is ProductDetailLoaded) {
      final quantity = detailState.selectedQuantity;
      try {
        await cartCubit.addToCart(
          productVariantId: variantId,
          quantity: quantity,
        );
        // ✅ Không hiển thị snackbar khi thêm giỏ hàng thành công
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
        final errorMessage = e.toString();
        // ✅ Kiểm tra lỗi giới hạn 20 sản phẩm
        if (errorMessage.contains('giới hạn') || errorMessage.contains('20')) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã đạt giới hạn 20 sản phẩm yêu thích'),
              backgroundColor: Color(0xFFFF6F00),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  void _onScroll() {
    // ✅ Handle navbar/bottom buttons visibility
    final RenderBox? actionButtonsBox =
        _actionButtonsKey.currentContext?.findRenderObject() as RenderBox?;

    if (actionButtonsBox != null) {
      final position = actionButtonsBox.localToGlobal(Offset.zero);
      final navbarHeight = MediaQuery.of(context).padding.top;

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

    // ✅ Handle load more suggested products
    if (_mainScrollController.position.pixels >=
        _mainScrollController.position.maxScrollExtent - 200) {
      _loadMoreSuggestedProducts();
    }
  }

  // ✅ Load more suggested products (giữ nguyên loại đang load)
  void _loadMoreSuggestedProducts() {
    final state = _suggestedProductsCubit.state;
    if (state is! CustomerProductsLoaded) return;
    if (!state.hasNextPage) return;

    final nextPage = state.currentPage + 1;
    final productType = state.productType;

    // ✅ Load more theo đúng product type hiện tại
    if (productType == 'personal-recommendations') {
      _suggestedProductsCubit.loadPersonalRecommendations(
        page: nextPage,
        size: 15,
      );
    } else if (productType == 'best-selling') {
      _suggestedProductsCubit.loadBestSellingProducts(page: nextPage, size: 10);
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
            // Comment: Không dùng cart trong fullscreen
          },
          onSearchPressed: () {
            // Comment: Không dùng search trong fullscreen
          },
        ),
      ),
    );
  }

  // ✅ Hiện popup tìm kiếm
  void _showSearchPopup() {
    // ✅ Dùng Navigator.push giống navbar_mobile_platform.dart để tránh màu đen SafeArea
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const FindPopup(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return child; // Animation đã được xử lý trong FindPopup
        },
        opaque: false, // Cho phép hiển thị trong suốt
        fullscreenDialog: true, // Hiển thị fullscreen
      ),
    );
  }

  // ✅ Xử lý khi bấm support - check auth trước
  void _handleSupportPressed() {
    final authState = context.read<AuthCubit>().state;
    final isAuthenticated =
        authState is AuthAuthenticated || authState is AuthLoginSuccess;

    if (!isAuthenticated) {
      // Chưa đăng nhập → hiển thị màn hình đăng nhập
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => const ScreenAuthMobile()));
    } else {
      // Đã đăng nhập → mở ChatOnlineMobile
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => const ChatOnlineMobile()));
    }
  }

  // ✅ Xử lý khi bấm cart - check auth trước
  void _handleCartPressed() {
    // ✅ Luôn chuyển đến giỏ hàng (không cần check auth)
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const CheckoutMobile()));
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
      'variants': product.variants
          .map(
            (v) => {
              'id': v.id,
              'name': v.name,
              'price': v.price,
              'unit': v.unit,
              'stock': v.stockQuantity,
              'discountPercentage': v.discountPercentage,
            },
          )
          .toList(),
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
    _mobileReviewCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailCubit, ProductDetailState>(
      builder: (context, state) {
        // ✅ Loading state - Hiện skeleton thay vì vòng loading
        if (state is ProductDetailLoading) {
          return Scaffold(
            backgroundColor: const Color(0xFFF5F6F7),
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // ✅ Navbar skeleton với nút back
                  Container(
                    height: 56,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        // ✅ Nút back để người dùng có thể thoát khi đang load
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            color: Color(0xFF263283),
                            size: 18,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        // const Expanded(
                        //   child: Center(
                        //     child: Text(
                        //       'Chi tiết sản phẩm',
                        //       style: TextStyle(
                        //         fontSize: 16,
                        //         fontWeight: FontWeight.w600,
                        //         color: Color(0xFF263283),
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        // ✅ Spacer để cân bằng với nút back (width tương đương)
                        const SizedBox(width: 56),
                      ],
                    ),
                  ),
                  // Content skeleton
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Image skeleton
                          Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(height: 300, color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          // Product info skeleton
                          Container(
                            color: Colors.white,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title skeleton
                                Shimmer.fromColors(
                                  baseColor: Colors.grey[300]!,
                                  highlightColor: Colors.grey[100]!,
                                  child: Container(
                                    height: 24,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[300],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Price skeleton
                                Shimmer.fromColors(
                                  baseColor: Colors.grey[300]!,
                                  highlightColor: Colors.grey[100]!,
                                  child: Container(
                                    height: 32,
                                    width: 150,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[300],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Rating skeleton
                                Shimmer.fromColors(
                                  baseColor: Colors.grey[300]!,
                                  highlightColor: Colors.grey[100]!,
                                  child: Container(
                                    height: 20,
                                    width: 120,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[300],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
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
                      context.read<ProductDetailCubit>().loadProductDetail(
                        widget.productId,
                      );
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
              // ✅ Main content - Wrap với MultiBlocProvider
              MultiBlocProvider(
                providers: [
                  BlocProvider<CustomerProductsCubit>.value(
                    value: _suggestedProductsCubit,
                  ),
                  BlocProvider<MobileReviewCubit>.value(
                    value: _mobileReviewCubit,
                  ),
                ],
                child: ProductDetailMobileSection(
                  productData: productData,
                  selectedImageIndex: _selectedImageIndex,
                  selectedVariantIndex: product.variants.indexOf(
                    state.selectedVariant,
                  ),
                  quantity: state.selectedQuantity,
                  actionButtonsKey: _actionButtonsKey,
                  imageKey: _imageKey,
                  scrollController: _mainScrollController,
                  suggestedTitle: _suggestedTitle, // ✅ Truyền title động
                  onImageTap: (index) =>
                      _openFullscreenImage(index, productData['images']),
                  onVariantSelected: (index) {
                    final variantId =
                        (productData['variants'] as List)[index]['id'];
                    context.read<ProductDetailCubit>().selectVariant(variantId);
                  },
                  onQuantityChanged: (newQuantity) {
                    context.read<ProductDetailCubit>().updateQuantity(
                      newQuantity,
                    );
                  },
                  onAddToCart: (product) async {
                    await _handleAddToCart(productData['selectedVariantId']);
                  },
                  onAddToCartButton: () async {
                    await _handleAddToCart(productData['selectedVariantId']);
                  },
                  onBuyNow: () async {
                    // ✅ Kiểm tra đăng nhập trước
                    final authState = context.read<AuthCubit>().state;
                    final isAuthenticated =
                        authState is AuthAuthenticated ||
                        authState is AuthLoginSuccess;

                    if (!isAuthenticated) {
                      // Chưa đăng nhập → hiển thị màn hình đăng nhập
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const ScreenAuthMobile(),
                        ),
                      );
                      return;
                    }

                    // ✅ Đã đăng nhập → Tạo CartItem và navigate đến PaymentMobile
                    final buyNowItem = CartItem(
                      id: 'buy-now-${state.selectedVariant.id}',
                      variantId: state.selectedVariant.id,
                      name: state.displayName,
                      imageUrl: state.sortedImages.isNotEmpty
                          ? state.sortedImages.first.mediaUrl
                          : '',
                      originalPrice: state.selectedVariant.price,
                      discountPrice: state.discountedPrice,
                      unit: state.selectedVariant.unit,
                      quantity: state.selectedQuantity,
                      isSelected: true,
                      stockQuantity: state
                          .selectedVariant
                          .stockQuantity, // ⭐ Stock từ backend
                    );

                    print('🛍️ [Buy Now Mobile] Navigating to payment:');
                    print('   name: ${buyNowItem.name}');
                    print('   variantId: ${buyNowItem.variantId}');
                    print('   quantity: ${buyNowItem.quantity}');

                    // Navigate đến PaymentMobile với 1 sản phẩm
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            PaymentMobile(cartItems: [buyNowItem]),
                      ),
                    );
                  },
                  onViewAllReviews: () {
                    // TODO: Navigate to all reviews
                  },
                ),
              ),

              // ✅ Top navbar
              ProductDetailNavbarMobile(
                onBackPressed: () => Navigator.of(context).pop(),
                onSearchPressed: _showSearchPopup,
                onSupportPressed: _handleSupportPressed,
                onCartPressed: _handleCartPressed,
                productId: widget.productId,
                showSaveInNavbar: _showNavbarSaveButton,
                cartItemCount: 0, // TODO: Get from cart cubit
              ),

              // ✅ Nút Save floating (góc phải dưới navbar) - hiện khi action buttons CHƯA bị che
              BlocBuilder<FavoritesCubit, FavoritesState>(
                builder: (context, favState) {
                  final isWishlisted =
                      favState is FavoritesLoaded &&
                      favState.favoriteProductIds.contains(widget.productId);

                  // ✅ Chỉ hiện khi action buttons CHƯA bị che (ngược với navbar save)
                  if (_showNavbarSaveButton) return const SizedBox.shrink();

                  final navbarHeight =
                      56.0 + MediaQuery.of(context).padding.top;

                  return Positioned(
                    top: navbarHeight + 8, // Dưới navbar một chút
                    right: 16, // Góc phải
                    child: GestureDetector(
                      onTap: _handleToggleWishlist,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color.fromARGB(255, 228, 232, 255),
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          isWishlisted ? Icons.bookmark : Icons.bookmark_border,
                          color: const Color(0xFF263283),
                          size: 24,
                        ),
                      ),
                    ),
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
                          child: Opacity(
                            opacity: productData['stockQuantity'] == 0
                                ? 0.5
                                : 1.0,
                            child: GestureDetector(
                              onTap: productData['stockQuantity'] == 0
                                  ? null
                                  : () async {
                                      await _handleAddToCart(
                                        productData['selectedVariantId'],
                                      );
                                    },
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: productData['stockQuantity'] == 0
                                        ? Colors.grey[300]!
                                        : const Color(0xFF263283),
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Thêm vào giỏ',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: productData['stockQuantity'] == 0
                                        ? Colors.grey[400]
                                        : const Color(0xFF263283),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // ✅ Nút Mua ngay
                        Expanded(
                          child: Opacity(
                            opacity: productData['stockQuantity'] == 0
                                ? 0.5
                                : 1.0,
                            child: GestureDetector(
                              onTap: productData['stockQuantity'] == 0
                                  ? null
                                  : () async {
                                      // ✅ Kiểm tra đăng nhập trước
                                      final authState = context
                                          .read<AuthCubit>()
                                          .state;
                                      final isAuthenticated =
                                          authState is AuthAuthenticated ||
                                          authState is AuthLoginSuccess;

                                      if (!isAuthenticated) {
                                        // Chưa đăng nhập
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const ScreenAuthMobile(),
                                          ),
                                        );
                                        return;
                                      }

                                      // ✅ Tạo CartItem và navigate đến PaymentMobile
                                      final buyNowItem = CartItem(
                                        id: 'buy-now-${productData['selectedVariantId']}',
                                        variantId:
                                            productData['selectedVariantId'],
                                        name: productData['name'],
                                        imageUrl:
                                            (productData['images'] as List)
                                                .isNotEmpty
                                            ? productData['images'][0]
                                            : '',
                                        originalPrice:
                                            productData['originalPrice'],
                                        discountPrice: productData['price'],
                                        unit: productData['unit'],
                                        quantity: productData['quantity'] ?? 1,
                                        isSelected: true,
                                        stockQuantity:
                                            productData['stockQuantity'] ??
                                            0, // ⭐ Stock từ productData
                                      );

                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => PaymentMobile(
                                            cartItems: [buyNowItem],
                                          ),
                                        ),
                                      );
                                    },
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: productData['stockQuantity'] == 0
                                      ? Colors.grey[300]
                                      : const Color(0xFF263283),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Mua ngay',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: productData['stockQuantity'] == 0
                                        ? Colors.grey[500]
                                        : Colors.white,
                                  ),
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
