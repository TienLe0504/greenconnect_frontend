import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/BLoCPattern/blocs/productDetail/productDetail_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/productDetail/productDetail_state.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/utils/error_message_extractor.dart';
import 'package:green_connect/features/12_main_layout/main_layout.dart';
import 'package:green_connect/features/15_ProductDetail/LoadingProductDetail.dart';
import 'package:green_connect/features/15_ProductDetail/ProductDetailSection.dart';
import 'package:green_connect/BLoCPattern/blocs/product_review/product_review_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/product_review_repository.dart';
import 'package:green_connect/presentation/product_section/cubit/product_section_cubit.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/features/0_auth/screens/layout/popup_auth.dart'; // ✅ Import PopupAuth

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({Key? key, required this.productId})
    : super(key: key);

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // ✅ ScrollController cho SingleChildScrollView để giữ vị trí scroll khi resize
  final ScrollController _mainScrollController = ScrollController();

  // ✅ ScrollController cho Related Products section (scroll ngang)
  final ScrollController _relatedProductsScrollController = ScrollController();

  // ✅ ScrollController cho Thumbnail images (scroll ngang)
  final ScrollController _thumbnailScrollController = ScrollController();

  // ✅ PageStorageBucket để lưu scroll positions
  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  // ✅ GlobalKey để scroll đến tiêu đề đánh giá
  final GlobalKey _reviewTitleKey = GlobalKey();

  // ✅ State quản lý ảnh đang chọn
  int _selectedImageIndex = 0;

  // ✅ State quản lý wishlist cho related products
  final Set<String> _wishlistedIds = {};

  // ✅ Cubit cho Related Products
  late final ProductSectionCubit _relatedProductsCubit;

  // ✅ Cubit cho Reviews
  late final ProductReviewCubit _reviewCubit;

  @override
  void initState() {
    super.initState();

    // ✅ Load product detail từ ProductDetailCubit
    context.read<ProductDetailCubit>().loadProductDetail(widget.productId);

    // ✅ Khởi tạo Related Products Cubit
    _relatedProductsCubit = ProductSectionCubit(
      pageSize: 10,
      supportsPagination: true,
    )..loadProducts();

    // ✅ Khởi tạo Product Review Cubit với repository từ context
    _reviewCubit = ProductReviewCubit(
      productId: widget.productId,
      repository: context.read<ProductReviewRepository>(),
      pageSize: 6,
    )..loadReviews();
  }

  void _onImageSelected(int index) {
    setState(() {
      _selectedImageIndex = index;
    });
  }

  // 💖 Toggle wishlist cho sản phẩm chính
  Future<void> _handleToggleWishlist() async {
    // ✅ Kiểm tra đăng nhập và role customer
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      // Chưa đăng nhập → không làm gì
      return;
    }

    // ✅ Kiểm tra role - chỉ CUSTOMER mới được thêm yêu thích
    if (authState.user.primaryRole != 'CUSTOMER') {
      // Không phải customer → không làm gì
      return;
    }

    final favoritesCubit = context.read<FavoritesCubit>();
    try {
      await favoritesCubit.toggleFavorite(widget.productId);
    } catch (e) {
      if (mounted) {
        final errorMessage = ErrorMessageExtractor.extractMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  // ✅ Toggle wishlist cho related products
  void _toggleRelatedProductWishlist(String productId) async {
    // ✅ Kiểm tra đăng nhập và role customer
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      // Chưa đăng nhập → không làm gì
      return;
    }

    // ✅ Kiểm tra role - chỉ CUSTOMER mới được thêm yêu thích
    if (authState.user.primaryRole != 'CUSTOMER') {
      // Không phải customer → không làm gì
      return;
    }

    final favoritesCubit = context.read<FavoritesCubit>();
    try {
      await favoritesCubit.toggleFavorite(productId);
    } catch (e) {
      if (mounted) {
        final errorMessage = ErrorMessageExtractor.extractMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: const Color.fromARGB(255, 54, 57, 244),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  // ✅ Convert ProductResponse sang format Map cho UI hiện tại
  Map<String, dynamic> _convertProductToMap(ProductDetailLoaded state) {
    final product = state.product;
    final variant = state.selectedVariant;

    return {
      'id': product.id,
      'name': state
          .displayName, // ✅ Sử dụng displayName (đã bao gồm tên biến thể nếu chỉ có 1)
      'brand': product.category?.name ?? 'Chưa phân loại',
      'rating': product.averageRating,
      'reviewCount': product.reviewCount,
      'price': state.discountedPrice,
      'originalPrice': variant.price,
      'discountPercentage': variant.discountPercentage,
      'unit': variant.unit,
      'description': product.description ?? 'Chưa có mô tả',
      'supplier': product.supplier?.name ?? 'Chưa có thông tin',
      'productOf': 'Việt Nam', // Default value
      'images': state.sortedImages.map((img) => img.mediaUrl).toList(),
      'variants': product.variants
          .map((v) => {'name': v.name, 'price': v.discountedPrice ?? v.price})
          .toList(),
      'stockQuantity': variant.stockQuantity,
      'soldCount': product.sellNumber ?? 0, // ⚡ Sử dụng sellNumber từ backend
      'hasSingleVariant':
          product.variants.length == 1, // ✅ Flag để ẩn phần chọn loại
    };
  }

  @override
  void dispose() {
    _mainScrollController.dispose();
    _relatedProductsScrollController.dispose();
    _thumbnailScrollController.dispose();
    _relatedProductsCubit.close();
    _reviewCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      scrollController: _mainScrollController,
      child: Container(
        color: Colors.white,
        child: PageStorage(
          bucket: _pageStorageBucket,
          child: SingleChildScrollView(
            key: const PageStorageKey<String>('product_detail_scroll'),
            controller: _mainScrollController,
            child: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: _relatedProductsCubit),
                BlocProvider.value(value: _reviewCubit),
              ],
              child: BlocBuilder<ProductDetailCubit, ProductDetailState>(
                builder: (context, state) {
                  // ✅ SWR Pattern: Chỉ hiển thị skeleton khi hoàn toàn không có dữ liệu
                  // Nếu đã có cache, hiển thị ngay và âm thầm cập nhật từ API
                  if (state is ProductDetailLoading) {
                    return const LoadingProductDetail();
                  }

                  if (state is ProductDetailError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.red,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Lỗi tải sản phẩm',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(state.message),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state is! ProductDetailLoaded) {
                    return const SizedBox.shrink();
                  }

                  // ✅ Convert ProductResponse to Map format for UI
                  final productData = _convertProductToMap(state);
                  final selectedVariantIndex = state.product.variants.indexOf(
                    state.selectedVariant,
                  );

                  return ProductDetailSection(
                    productData: productData,
                    selectedImageIndex: _selectedImageIndex,
                    selectedVariantIndex: selectedVariantIndex,
                    quantity: state.selectedQuantity,
                    isWishlisted: state.isWishlisted,
                    wishlistedProductIds: _wishlistedIds,
                    relatedProductsScrollController:
                        _relatedProductsScrollController,
                    thumbnailScrollController: _thumbnailScrollController,
                    reviewTitleKey: _reviewTitleKey,
                    onImageSelected: _onImageSelected,
                    onVariantSelected: (index) {
                      // ✅ Select variant in cubit
                      final variantId = state.product.variants[index].id;
                      context.read<ProductDetailCubit>().selectVariant(
                        variantId,
                      );
                    },
                    onQuantityChanged: (quantity) {
                      // ✅ Update quantity in cubit
                      context.read<ProductDetailCubit>().updateQuantity(
                        quantity,
                      );
                    },
                    onToggleWishlist: () {
                      // 💖 Toggle wishlist với FavoritesCubit
                      _handleToggleWishlist();
                    },
                    onToggleRelatedProductWishlist:
                        _toggleRelatedProductWishlist,
                    onAddToCart: () {
                      // ✅ Kiểm tra đăng nhập và role customer
                      final authState = context.read<AuthCubit>().state;
                      if (authState is! AuthAuthenticated) {
                        // Chưa đăng nhập → không làm gì
                        return;
                      }

                      // ✅ Kiểm tra role - chỉ CUSTOMER mới được thêm giỏ hàng
                      if (authState.user.primaryRole != 'CUSTOMER') {
                        // Không phải customer → không làm gì
                        return;
                      }

                      // ✅ Thêm hoặc cập nhật giỏ hàng (backend tự động cộng dồn nếu đã có)
                      context.read<CartCubit>().addOrUpdateCart(
                        productVariantId: state.selectedVariant.id,
                        quantity: state.selectedQuantity,
                      );
                    },
                    onBuyNow: () async {
                      // ✅ Kiểm tra đăng nhập trước khi mua ngay
                      final authCubit = context.read<AuthCubit>();
                      final isAuthenticated =
                          authCubit.state is AuthAuthenticated;

                      if (!isAuthenticated) {
                        // ⚠️ Chưa đăng nhập → Hiển thị PopupAuth
                        await showDialog(
                          context: context,
                          barrierDismissible: true,
                          builder: (ctx) => const PopupAuth(),
                        );

                        // Sau khi đóng popup, kiểm tra lại trạng thái đăng nhập
                        final authStateAfterLogin = context
                            .read<AuthCubit>()
                            .state;
                        if (authStateAfterLogin is! AuthAuthenticated) {
                          // User không đăng nhập → Không làm gì
                          return;
                        }

                        // ✅ Kiểm tra role - chỉ CUSTOMER mới được mua hàng
                        if (authStateAfterLogin.user.primaryRole !=
                            'CUSTOMER') {
                          // Không phải customer → không làm gì
                          return;
                        }
                        // Nếu đã đăng nhập và là customer → Tiếp tục thực hiện mua hàng bên dưới
                      } else {
                        // Đã đăng nhập, kiểm tra role
                        final authState = authCubit.state as AuthAuthenticated;
                        if (authState.user.primaryRole != 'CUSTOMER') {
                          // Không phải customer → không làm gì
                          return;
                        }
                      }

                      // ✅ Đã đăng nhập và là customer → Tạo CartItem instance giống CheckOut
                      final buyNowItem = CartItem(
                        id: 'buy-now-${state.selectedVariant.id}', // Temporary ID
                        variantId:
                            state.selectedVariant.id, // ⭐ Required for order
                        name: state.displayName,
                        imageUrl: state.sortedImages.isNotEmpty
                            ? state.sortedImages.first.mediaUrl
                            : '',
                        originalPrice: state.selectedVariant.price,
                        discountPrice: state.discountedPrice,
                        unit: state.selectedVariant.unit,
                        quantity: state.selectedQuantity,
                        isSelected: true, // Auto-selected for buy now
                        stockQuantity: state
                            .selectedVariant
                            .stockQuantity, // ⭐ Stock từ backend
                      );

                      print('🛍️ [Buy Now] Navigating to payment:');
                      print('   name: ${buyNowItem.name}');
                      print('   variantId: ${buyNowItem.variantId}');
                      print('   quantity: ${buyNowItem.quantity}');
                      print('   finalPrice: ${buyNowItem.finalPrice}');

                      // Navigate đến payment screen với 1 sản phẩm
                      context.goNamed('payment', extra: [buyNowItem]);
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
