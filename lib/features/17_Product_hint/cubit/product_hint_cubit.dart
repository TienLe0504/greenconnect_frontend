import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'product_hint_state.dart';

/// Cubit quản lý sản phẩm gợi ý
/// ✅ Sử dụng CustomerProductRepository với SWR pattern
/// ✅ Load personal recommendations, fallback sang best-selling nếu trống
/// ✅ Load 15 sản phẩm một lần (KHÔNG infinite scroll)
class ProductHintCubit extends Cubit<ProductHintState> {
  final CustomerProductRepository _repository;
  static const int PRODUCT_LIMIT = 15; // ✅ Load 15 sản phẩm một lần
  bool _usedFallback = false;
  String _currentProductType = 'personal-recommendations';

  ProductHintCubit({CustomerProductRepository? repository})
    : _repository = repository ?? CustomerProductRepositoryImpl(),
      super(const ProductHintInitial());

  /// Load sản phẩm gợi ý (15 sản phẩm)
  /// ✅ Dùng personal recommendations, fallback sang best-selling
  Future<void> loadProductHints() async {
    _usedFallback = false;
    _currentProductType = 'personal-recommendations';

    emit(const ProductHintLoading());

    try {
      print('🎯 [ProductHintCubit] Loading personal recommendations...');

      await _repository.getPersonalRecommendationsWithSWR(
        page: 0,
        size: PRODUCT_LIMIT,
        onDataReceived: (pageResponse, {required bool isFromCache}) async {
          print(
            '🎯 [ProductHintCubit] Received ${pageResponse.content.length} items (cache=$isFromCache)',
          );

          // ✅ Check nếu personal recommendations trống → Fallback
          if (pageResponse.content.isEmpty && !_usedFallback) {
            print(
              '⚠️ [ProductHintCubit] Personal recommendations empty → Fallback to best-selling',
            );
            _usedFallback = true;
            _currentProductType = 'best-selling';
            await _loadBestSellingFallback();
            return;
          }

          // ✅ Convert ProductResponse → Product entity
          final products = pageResponse.content
              .map((item) => _convertToProductEntity(item))
              .toList();

          if (products.isEmpty) {
            emit(const ProductHintEmpty());
            return;
          }

          emit(ProductHintLoaded(products: products, isLoading: false));
        },
      );
    } catch (e) {
      print('❌ [ProductHintCubit] Error: $e');
      // ✅ Fallback on error
      if (!_usedFallback) {
        _usedFallback = true;
        _currentProductType = 'best-selling';
        await _loadBestSellingFallback();
      } else {
        emit(ProductHintError(e.toString()));
      }
    }
  }

  /// ✅ Fallback: Load best-selling products
  Future<void> _loadBestSellingFallback() async {
    try {
      await _repository.getBestSellingProductsWithSWR(
        page: 0,
        size: PRODUCT_LIMIT,
        onDataReceived: (pageResponse, {required bool isFromCache}) {
          print(
            '🔥 [ProductHintCubit] Best-selling fallback: ${pageResponse.content.length} items (cache=$isFromCache)',
          );

          final products = pageResponse.content
              .map((item) => _convertToProductEntity(item))
              .toList();

          if (products.isEmpty) {
            emit(const ProductHintEmpty());
            return;
          }

          emit(ProductHintLoaded(products: products, isLoading: false));
        },
      );
    } catch (e) {
      print('❌ [ProductHintCubit] Best-selling fallback error: $e');
      emit(ProductHintError(e.toString()));
    }
  }

  /// ✅ Convert ProductResponse → Product entity
  Product _convertToProductEntity(ProductResponse response) {
    final defaultVariant = response.variants.isNotEmpty
        ? response.variants.first
        : null;

    if (defaultVariant == null) {
      throw Exception('Product ${response.id} has no variants');
    }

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
      sellNumber: response.sellNumber,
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
      topReview: response.topReview,
    );
  }

  /// Retry load nếu lỗi
  Future<void> retryLoadProductHints() async {
    await loadProductHints();
  }

  /// Get current product type (for debugging)
  String get currentProductType => _currentProductType;
}
