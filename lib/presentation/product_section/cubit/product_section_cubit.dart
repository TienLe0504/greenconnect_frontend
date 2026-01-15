// lib/presentation/product_section/cubit/product_section_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/data/repositories/product_category_repository.dart';
import 'package:green_connect/data/repositories/impl/product_category_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/presentation/product_section/cubit/product_section_state.dart';

/// Cubit for managing product section state
/// Supports both static (fixed size) and paginated sections
/// ✅ Sử dụng API thật qua ProductCategoryRepository
class ProductSectionCubit extends Cubit<ProductSectionState> {
  final ProductCategoryRepository _repository;
  final int _initialPageSize;
  final int _loadMorePageSize;
  final bool _supportsPagination;
  int _currentPage = 0; // ✅ Backend uses 0-based pagination

  ProductSectionCubit({
    ProductCategoryRepository? repository,
    int pageSize = 10,
    int? loadMorePageSize,
    bool supportsPagination = true,
  }) : _repository = repository ?? ProductCategoryRepositoryImpl(),
       _initialPageSize = pageSize,
       _loadMorePageSize = loadMorePageSize ?? pageSize,
       _supportsPagination = supportsPagination,
       super(const ProductSectionInitial());

  /// Load initial products từ API
  /// ✅ Gọi searchProducts với filter chỉ có isActive=true
  /// ✅ Chỉ emit loading nếu chưa có data (tránh skeleton khi có cache)
  Future<void> loadProducts() async {
    if (isClosed) return;

    print('📦 [ProductSectionCubit] loadProducts - Initial load');

    // ✅ QUAN TRỌNG: Chỉ emit loading nếu chưa có data
    // Nếu đã có data (từ lần load trước), giữ nguyên để tránh flicker
    final currentState = state;
    if (currentState is! ProductSectionLoaded) {
      emit(const ProductSectionLoading());
      print('📦 [ProductSectionCubit] Emitting Loading (first time)');
    } else {
      print('📦 [ProductSectionCubit] Skipping Loading (reusing cache)');
    }

    try {
      _currentPage = 0; // Reset về page đầu tiên

      // ✅ Tạo filter với isActive=true (mặc định)
      final filter = const ProductFilterRequest(
        isActive: true, // Chỉ lấy sản phẩm active
      );

      // ✅ Gọi API với page=0, size=initialPageSize
      // Repository sẽ return cache ngay (STALE) và revalidate trong background
      final pageResponse = await _repository.searchProducts(
        filter,
        _currentPage,
        _initialPageSize,
      );

      if (isClosed) return;

      // ✅ Convert ProductResponse sang Product entity
      final products = pageResponse.content.map((productResponse) {
        return _convertToProductEntity(productResponse);
      }).toList();

      print('✅ [ProductSectionCubit] Loaded ${products.length} products');
      print('   - hasNextPage: ${!pageResponse.last}');
      print('   - totalElements: ${pageResponse.totalElements}');

      emit(
        ProductSectionLoaded(
          products: products,
          hasMoreData: _supportsPagination && !pageResponse.last,
          currentPage: _currentPage,
          isLoadingMore: false,
        ),
      );
    } catch (e, stackTrace) {
      if (isClosed) return;
      print('❌ [ProductSectionCubit] Load error: $e');
      print('📚 Stack trace: $stackTrace');
      emit(ProductSectionError(e.toString()));
    }
  }

  /// Load more products (pagination)
  Future<void> loadMoreProducts() async {
    if (!_supportsPagination) return;
    if (isClosed) return;

    final currentState = state;
    if (currentState is! ProductSectionLoaded) return;
    if (currentState.isLoadingMore || !currentState.hasMoreData) return;

    print(
      '📦 [ProductSectionCubit] loadMoreProducts - Page ${_currentPage + 1}',
    );

    // Set isLoadingMore flag
    emit(currentState.copyWith(isLoadingMore: true));

    try {
      _currentPage++; // Tăng page number

      // ✅ Tạo filter với isActive=true
      final filter = const ProductFilterRequest(isActive: true);

      // ✅ Gọi API với page mới, size=loadMorePageSize
      final pageResponse = await _repository.searchProducts(
        filter,
        _currentPage,
        _loadMorePageSize,
      );

      if (isClosed) return;

      // ✅ Convert ProductResponse sang Product entity
      final newProducts = pageResponse.content.map((productResponse) {
        return _convertToProductEntity(productResponse);
      }).toList();

      print(
        '✅ [ProductSectionCubit] Loaded more ${newProducts.length} products',
      );
      print('   - hasNextPage: ${!pageResponse.last}');

      emit(
        ProductSectionLoaded(
          products: [...currentState.products, ...newProducts],
          hasMoreData: !pageResponse.last,
          currentPage: _currentPage,
          isLoadingMore: false,
        ),
      );
    } catch (e, stackTrace) {
      if (isClosed) return;
      print('❌ [ProductSectionCubit] Load more error: $e');
      print('📚 Stack trace: $stackTrace');
      // Revert page on error
      _currentPage--;
      emit(currentState.copyWith(isLoadingMore: false, hasMoreData: false));
    }
  }

  /// Refresh products (reload from beginning)
  Future<void> refreshProducts() async {
    await loadProducts();
  }

  /// 🔄 Load products from pre-fetched list (for real API data)
  /// Used when data comes from CustomerProductsCubit instead of mock repository
  void loadFromList(List products, {bool hasMoreData = false}) {
    if (isClosed) return;

    // ✅ DEBUG LOG
    print('🔍 [ProductSectionCubit] loadFromList:');
    print('   - products count: ${products.length}');
    print('   - hasMoreData: $hasMoreData');

    emit(
      ProductSectionLoaded(
        products: products.cast(),
        hasMoreData: hasMoreData, // ✅ Dùng giá trị từ API
        currentPage: 1,
        isLoadingMore: false,
      ),
    );
  }

  /// ➕ Append products to existing list (for lazy loading from API)
  void appendToList(List newProducts, {bool hasMoreData = false}) {
    if (isClosed) return;

    final currentState = state;
    if (currentState is! ProductSectionLoaded) {
      // If no existing data, just load as new list
      loadFromList(newProducts, hasMoreData: hasMoreData);
      return;
    }

    // ✅ DEBUG LOG
    print('🔍 [ProductSectionCubit] appendToList:');
    print('   - existing products: ${currentState.products.length}');
    print('   - new products: ${newProducts.length}');
    print('   - hasMoreData: $hasMoreData');
    print(
      '   - new total: ${currentState.products.length + newProducts.length}',
    );

    // Append to existing products
    emit(
      ProductSectionLoaded(
        products: [...currentState.products, ...newProducts.cast()],
        hasMoreData: hasMoreData, // ✅ Dùng giá trị từ API (hasNextPage)
        currentPage: currentState.currentPage + 1,
        isLoadingMore: false,
      ),
    );
  }

  /// 📄 Get current page number
  int get currentPage {
    final currentState = state;
    if (currentState is ProductSectionLoaded) {
      return currentState.currentPage;
    }
    return 0;
  }

  /// ✅ Helper: Convert ProductResponse sang Product entity
  Product _convertToProductEntity(ProductResponse response) {
    // Lấy variant đầu tiên (default variant)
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
      topReview: response.topReview,
    );
  }
}
