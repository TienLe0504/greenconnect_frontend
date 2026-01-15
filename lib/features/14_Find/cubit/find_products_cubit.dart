import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/core/data/mock_product_repository.dart';
import 'package:green_connect/features/14_Find/cubit/find_products_state.dart';

/// Cubit quản lý danh sách sản phẩm cho trang tìm kiếm
/// Hỗ trợ infinite scroll và filter
class FindProductsCubit extends Cubit<FindProductsState> {
  final MockProductRepository _repository;
  int _pageSize; // ✅ Load more: 1 row (crossAxisCount items)
  int _initialPageSize; // ✅ Initial load: 2 rows (crossAxisCount * 2)
  int _currentPage = 1;

  FindProductsCubit({MockProductRepository? repository})
    : _repository = repository ?? MockProductRepository(),
      // ✅ Khởi tạo với giá trị mặc định, sẽ được ghi đè bởi setPageSizeFromScreenWidth
      _pageSize = 5,
      _initialPageSize = 10,
      super(const FindProductsInitial());

  /// ✅ Tính page size dựa trên screen width (giống _getCrossAxisCount)
  static int calculatePageSize(double screenWidth) {
    int crossAxisCount;
    if (screenWidth >= 1535) {
      crossAxisCount = 5;
    } else if (screenWidth >= 1510) {
      crossAxisCount = 5;
    } else if (screenWidth >= 1310) {
      crossAxisCount = 4;
    } else if (screenWidth >= 1200) {
      crossAxisCount = 4;
    } else if (screenWidth >= 1100) {
      crossAxisCount = 4;
    } else if (screenWidth >= 1000) {
      crossAxisCount = 4;
    } else if (screenWidth >= 571) {
      crossAxisCount = 3;
    } else {
      crossAxisCount = 3;
    }
    return crossAxisCount;
  }

  /// ✅ Set page size dựa trên screen width (gọi từ FindScreen)
  void setPageSizeFromScreenWidth(double screenWidth) {
    final crossAxisCount = calculatePageSize(screenWidth);
    // ✅ Set cho cả initial load (2 rows) và load more (1 row)
    _initialPageSize = crossAxisCount * 2; // 2 rows cho lần đầu
    _pageSize = crossAxisCount; // 1 row cho load more
  }

  /// Load sản phẩm đầu tiên
  Future<void> loadProducts({
    String? searchQuery,
    String? category,
    List<String>? filters,
  }) async {
    emit(const FindProductsLoading());

    try {
      _currentPage = 1;

      final products = await _repository.getProducts(
        page: _currentPage,
        // ✅ Sử dụng _initialPageSize đã được tính động (crossAxisCount * 2)
        limit: _initialPageSize,
        search: searchQuery,
        category: category,
      );

      emit(
        FindProductsLoaded(
          products: products,
          // ✅ So sánh với _initialPageSize để check hasMoreData
          hasMoreData: products.length == _initialPageSize,
          currentPage: _currentPage,
          isLoadingMore: false,
          searchQuery: searchQuery,
          category: category,
        ),
      );
    } catch (e) {
      emit(FindProductsError(e.toString()));
    }
  }

  /// Load thêm sản phẩm khi scroll (infinite scroll)
  Future<void> loadMoreProducts() async {
    final currentState = state;
    if (currentState is! FindProductsLoaded) return;
    if (currentState.isLoadingMore || !currentState.hasMoreData) return;

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      _currentPage++;
      final moreProducts = await _repository.getProducts(
        page: _currentPage,
        // ✅ Sử dụng `_pageSize` đã được tính toán động cho việc "load more".
        limit: _pageSize,
        search: currentState.searchQuery,
        category: currentState.category,
      );

      emit(
        FindProductsLoaded(
          products: [...currentState.products, ...moreProducts],
          hasMoreData: moreProducts.length == _pageSize,
          currentPage: _currentPage,
          isLoadingMore: false,
          searchQuery: currentState.searchQuery,
          category: currentState.category,
        ),
      );
    } catch (e) {
      _currentPage--;
      emit(currentState.copyWith(isLoadingMore: false, hasMoreData: false));
    }
  }

  /// Refresh lại toàn bộ danh sách
  Future<void> refreshProducts() async {
    final currentState = state;
    if (currentState is FindProductsLoaded) {
      await loadProducts(
        searchQuery: currentState.searchQuery,
        category: currentState.category,
      );
    } else {
      await loadProducts();
    }
  }

  /// Apply filters
  Future<void> applyFilters({
    required String? searchQuery,
    String? category,
    List<String>? filters,
  }) async {
    await loadProducts(
      searchQuery: searchQuery,
      category: category,
      filters: filters,
    );
  }
}
