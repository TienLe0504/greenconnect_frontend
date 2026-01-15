import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/core/data/mock_product_repository.dart';
import 'package:green_connect/features/2_products/cubit/products_state.dart';

/// Cubit for managing products state
class ProductsCubit extends Cubit<ProductsState> {
  final MockProductRepository _repository;
  int _currentPage = 1; // ✅ Fixed: Repository expects 1-indexed pagination
  final int _pageSize = 12;

  ProductsCubit({MockProductRepository? repository})
    : _repository = repository ?? MockProductRepository(),
      super(const ProductsInitial());

  // Load products with optional filters
  Future<void> loadProducts({
    String? category,
    String? searchQuery,
    bool? isFeatured,
  }) async {
    emit(const ProductsLoading());

    try {
      _currentPage = 1; // ✅ Fixed: Start from page 1
      final products = await _repository.getProducts(
        page: _currentPage,
        limit: _pageSize,
        category: category,
        search: searchQuery,
        isFeatured: isFeatured,
      );

      emit(
        ProductsLoaded(
          products: products,
          hasMoreData: products.length == _pageSize,
          currentPage: _currentPage,
        ),
      );
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> loadMoreProducts() async {
    final currentState = state;
    if (currentState is! ProductsLoaded) return;

    emit(
      ProductsLoadingMore(
        products: currentState.products,
        wishlistedProductIds: currentState.wishlistedProductIds,
        currentPage: currentState.currentPage,
      ),
    );

    try {
      _currentPage++;
      final moreProducts = await _repository.getProducts(
        page: _currentPage,
        limit: _pageSize,
      );

      emit(
        ProductsLoaded(
          products: [...currentState.products, ...moreProducts],
          wishlistedProductIds: currentState.wishlistedProductIds,
          hasMoreData: moreProducts.length >= _pageSize,
          currentPage: _currentPage,
        ),
      );
    } catch (e) {
      _currentPage--; // Revert page on error
      emit(
        ProductsLoaded(
          products: currentState.products,
          wishlistedProductIds: currentState.wishlistedProductIds,
          hasMoreData: false,
          currentPage: currentState.currentPage,
        ),
      );
    }
  }

  void toggleWishlist(String productId) {
    final currentState = state;
    if (currentState is ProductsLoaded) {
      final wishlistedIds = Set<String>.from(currentState.wishlistedProductIds);

      if (wishlistedIds.contains(productId)) {
        wishlistedIds.remove(productId);
      } else {
        wishlistedIds.add(productId);
      }

      emit(currentState.copyWith(wishlistedProductIds: wishlistedIds));
    }
  }

  void refreshProducts() {
    loadProducts();
  }
}
