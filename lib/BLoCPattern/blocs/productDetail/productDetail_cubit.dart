import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/productDetail/productDetail_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/product_detail_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/product_detail_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_detail_response.dart';

/// 🎯 Product Detail Cubit - Quản lý chi tiết sản phẩm với SWR pattern
///
/// Features:
/// - Load product detail với SWR (cache-first)
/// - Select variant (tự động chọn default hoặc variant đầu tiên)
/// - Update quantity selection
/// - Toggle wishlist
/// - Sort images (main image first, then by displayOrder)
class ProductDetailCubit extends Cubit<ProductDetailState> {
  final ProductDetailRepository _repository;

  ProductDetailCubit({ProductDetailRepository? repository})
    : _repository = repository ?? ProductDetailRepositoryImpl(),
      super(const ProductDetailInitial());

  // ============================================
  // 📦 LOAD PRODUCT DETAIL
  // ============================================

  /// Load product detail by ID với SWR pattern
  Future<void> loadProductDetail(String productId) async {
    if (state is ProductDetailLoading) return; // Prevent duplicate calls

    emit(ProductDetailLoading(productId));

    try {
      print('[ProductDetailCubit] 📦 Loading product detail: $productId');

      await _repository.getProductDetailWithSWR(
        productId: productId,
        onDataReceived: (product, {required isFromCache}) {
          print('[ProductDetailCubit] ✅ Data received (cache=$isFromCache)');
          _emitLoadedState(product, isFromCache: isFromCache);
        },
      );
    } catch (e, stackTrace) {
      print('[ProductDetailCubit] ❌ Error loading product: $e');
      print('[ProductDetailCubit] ❌ Stack trace: $stackTrace');

      emit(
        ProductDetailError(
          message: 'Lỗi tải sản phẩm: ${e.toString()}',
          productId: productId,
          hasData: false,
        ),
      );
    }
  }

  /// Refresh product detail (background revalidation)
  Future<void> refreshProductDetail() async {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;
    final productId = currentState.product.id;

    try {
      await _repository.getProductDetailWithSWR(
        productId: productId,
        onDataReceived: (product, {required isFromCache}) {
          if (!isFromCache) {
            // Only emit if fresh data from API
            _emitLoadedState(product, isFromCache: false);
          }
        },
      );
    } catch (e) {
      print('[ProductDetailCubit] ❌ Error refreshing product: $e');
      // Keep current state on error
      emit(currentState);
    }
  }

  /// Helper: Emit loaded state với sorted images và selected variant
  void _emitLoadedState(
    ProductDetailResponse product, {
    required bool isFromCache,
  }) {
    print('[ProductDetailCubit] 📦 Product: ${product.name}');
    print('[ProductDetailCubit] 🖼️ Images count: ${product.images.length}');
    print('[ProductDetailCubit] 🎯 Variants count: ${product.variants.length}');

    if (product.variants.isEmpty) {
      print('[ProductDetailCubit] ❌ ERROR: Product has no variants!');
      print(
        '[ProductDetailCubit] 📋 Product data: id=${product.id}, name=${product.name}',
      );
      throw Exception('Product "${product.name}" has no variants');
    }

    // ✅ Sort images: main image first, then by displayOrder
    final sortedImages = _sortImages(product.images);

    // ✅ Select default variant hoặc variant đầu tiên
    final selectedVariant = _getDefaultVariant(product.variants);
    print('[ProductDetailCubit] ✅ Selected variant: ${selectedVariant.name}');

    // ✅ Nếu chỉ có 1 biến thể: thêm tên biến thể vào tên sản phẩm
    final displayName = product.variants.length == 1
        ? '${product.name} - ${selectedVariant.name}'
        : product.name;
    print('[ProductDetailCubit] 📝 Display name: $displayName');

    // ✅ Check wishlist status
    final isWishlisted = _repository.isWishlisted(product.id);

    emit(
      ProductDetailLoaded(
        product: product,
        isWishlisted: isWishlisted,
        isFromCache: isFromCache,
        selectedVariant: selectedVariant,
        selectedQuantity: 1, // Default quantity
        sortedImages: sortedImages,
        displayName:
            displayName, // Tên hiển thị đã bao gồm tên biến thể (nếu chỉ có 1)
      ),
    );
  }

  /// Sort images: main image first, then by displayOrder
  List<ProductImageInfo> _sortImages(List<ProductImageInfo> images) {
    if (images.isEmpty) return [];

    final sorted = List<ProductImageInfo>.from(images);
    sorted.sort((a, b) {
      // Main image luôn lên đầu
      if (a.isMain && !b.isMain) return -1;
      if (!a.isMain && b.isMain) return 1;
      // Nếu cả hai đều main hoặc không main, sort theo displayOrder
      return a.displayOrder.compareTo(b.displayOrder);
    });

    return sorted;
  }

  /// Get default variant hoặc variant đầu tiên
  ProductVariantInfo _getDefaultVariant(List<ProductVariantInfo> variants) {
    if (variants.isEmpty) {
      throw Exception('Product has no variants');
    }

    // Tìm variant có isDefault = true
    final defaultVariant = variants.firstWhere(
      (v) => v.isDefault,
      orElse: () => variants.first, // Fallback to first variant
    );

    return defaultVariant;
  }

  // ============================================
  // 🎯 VARIANT SELECTION
  // ============================================

  /// Select variant by ID
  void selectVariant(String variantId) {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;
    final variant = currentState.product.variants.firstWhere(
      (v) => v.id == variantId,
      orElse: () => currentState.selectedVariant,
    );

    // ✅ Cập nhật displayName nếu có nhiều hơn 1 variant
    // (Nếu chỉ có 1 variant thì displayName đã được set từ đầu và không thay đổi)
    final displayName = currentState.product.variants.length == 1
        ? currentState
              .displayName // Giữ nguyên (đã có tên variant)
        : currentState.product.name; // Chỉ tên sản phẩm

    emit(
      currentState.copyWith(
        selectedVariant: variant,
        selectedQuantity: 1, // Reset quantity when changing variant
        displayName: displayName,
      ),
    );
  }

  // ============================================
  // 🔢 QUANTITY SELECTION
  // ============================================

  /// Update selected quantity
  void updateQuantity(int quantity) {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;

    // Validate quantity (minimum 1)
    final validQuantity = quantity < 1 ? 1 : quantity;

    emit(currentState.copyWith(selectedQuantity: validQuantity));
  }

  /// Increment quantity
  void incrementQuantity() {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;
    updateQuantity(currentState.selectedQuantity + 1);
  }

  /// Decrement quantity
  void decrementQuantity() {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;
    if (currentState.selectedQuantity > 1) {
      updateQuantity(currentState.selectedQuantity - 1);
    }
  }

  // ============================================
  // 💖 WISHLIST
  // ============================================

  /// Toggle wishlist status
  Future<void> toggleWishlist() async {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;
    final productId = currentState.product.id;

    try {
      final newWishlistStatus = await _repository.toggleWishlist(productId);

      emit(currentState.copyWith(isWishlisted: newWishlistStatus));

      print('[ProductDetailCubit] 💖 Wishlist toggled: $newWishlistStatus');
    } catch (e) {
      print('[ProductDetailCubit] ❌ Error toggling wishlist: $e');
    }
  }

  // ============================================
  // 🗑️ CACHE MANAGEMENT
  // ============================================

  /// Clear cache for current product
  Future<void> clearCurrentProductCache() async {
    if (state is! ProductDetailLoaded) return;

    final currentState = state as ProductDetailLoaded;
    await _repository.clearProductCache(currentState.product.id);
    print('[ProductDetailCubit] 🗑️ Cleared cache for current product');
  }

  /// Clear all product detail cache
  Future<void> clearAllCache() async {
    await _repository.clearAllCache();
    print('[ProductDetailCubit] 🗑️ Cleared all product detail cache');
  }
}
