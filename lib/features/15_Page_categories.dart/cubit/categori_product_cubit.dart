// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:green_connect/core/data/mock_product_repository.dart';
// import 'package:green_connect/core/data/mock_category_products.dart';
// import 'package:green_connect/features/15_Page_categories.dart/cubit/category_product_state.dart';

// /// Cubit quản lý danh sách sản phẩm cho trang danh mục
// /// Hỗ trợ infinite scroll và filter
// class CategoryProductsCubit extends Cubit<CategoryProductsState> {
//   final MockProductRepository _repository;
//   int _pageSize; // ✅ Load more: 1 row (crossAxisCount items)
//   int _initialPageSize; // ✅ Initial load: 2 rows (crossAxisCount * 2)
//   int _currentPage = 1;

//   CategoryProductsCubit({MockProductRepository? repository})
//     : _repository = repository ?? MockProductRepository(),
//       _pageSize = 5,
//       _initialPageSize = 10,
//       super(const CategoryProductsInitial());

//   /// ✅ Tính page size dựa trên screen width (giống _getCrossAxisCount)
//   static int calculatePageSize(double screenWidth) {
//     int crossAxisCount;
//     if (screenWidth >= 1535) {
//       crossAxisCount = 5;
//     } else if (screenWidth >= 1510) {
//       crossAxisCount = 5;
//     } else if (screenWidth >= 1310) {
//       crossAxisCount = 4;
//     } else if (screenWidth >= 1200) {
//       crossAxisCount = 4;
//     } else if (screenWidth >= 1100) {
//       crossAxisCount = 4;
//     } else if (screenWidth >= 1000) {
//       crossAxisCount = 4;
//     } else if (screenWidth >= 571) {
//       crossAxisCount = 3;
//     } else {
//       crossAxisCount = 2;
//     }
//     return crossAxisCount;
//   }

//   /// ✅ Set page size dựa trên screen width (gọi từ CategoriesScreen)
//   void setPageSizeFromScreenWidth(double screenWidth) {
//     // ✅ Màn hình lớn (>= 1000px) load 10 sản phẩm mỗi lần
//     if (screenWidth >= 1000) {
//       _initialPageSize = 10; // Load 10 sản phẩm cho lần đầu
//       _pageSize = 10; // Load 10 sản phẩm cho load more
//     } else {
//       final crossAxisCount = calculatePageSize(screenWidth);
//       // Set theo số cột cho màn hình nhỏ
//       _initialPageSize = crossAxisCount * 2; // 2 rows cho lần đầu
//       _pageSize = crossAxisCount; // 1 row cho load more
//     }
//   }

//   /// Load sản phẩm đầu tiên
//   Future<void> loadProducts({String? category, List<String>? filters}) async {
//     emit(const CategoryProductsLoading());

//     try {
//       _currentPage = 1;

//       // ✅ Map tên danh mục hiển thị sang category name để query
//       String? queryCategoryName = category;
//       if (category != null) {
//         queryCategoryName =
//             MockCategoryProducts.getCategoryName(category) ?? category;
//       }

//       // ✅ Load 2 rows cho lần đầu
//       final products = await _repository.getProducts(
//         page: _currentPage,
//         limit: _initialPageSize,
//         category: queryCategoryName,
//       );

//       final hasMore = products.length >= _initialPageSize;

//       emit(
//         CategoryProductsLoaded(
//           products: products,
//           hasMoreData: hasMore,
//           currentPage: _currentPage,
//           category: category,
//         ),
//       );
//     } catch (e) {
//       emit(CategoryProductsError('Không thể tải sản phẩm: ${e.toString()}'));
//     }
//   }

//   /// Load thêm sản phẩm khi scroll (infinite scroll)
//   Future<void> loadMoreProducts() async {
//     final currentState = state;
//     if (currentState is! CategoryProductsLoaded) return;
//     if (currentState.isLoadingMore || !currentState.hasMoreData) return;

//     emit(currentState.copyWith(isLoadingMore: true));

//     try {
//       _currentPage++;

//       // ✅ Map tên danh mục hiển thị sang category name để query
//       String? queryCategoryName = currentState.category;
//       if (currentState.category != null) {
//         queryCategoryName =
//             MockCategoryProducts.getCategoryName(currentState.category!) ??
//             currentState.category;
//       }

//       // ✅ Load 1 row cho load more
//       final moreProducts = await _repository.getProducts(
//         page: _currentPage,
//         limit: _pageSize,
//         category: queryCategoryName,
//       );

//       final hasMore = moreProducts.length >= _pageSize;
//       final allProducts = [...currentState.products, ...moreProducts];

//       emit(
//         CategoryProductsLoaded(
//           products: allProducts,
//           hasMoreData: hasMore,
//           currentPage: _currentPage,
//           isLoadingMore: false,
//           category: currentState.category,
//         ),
//       );
//     } catch (e) {
//       emit(currentState.copyWith(isLoadingMore: false));
//     }
//   }

//   /// Refresh lại toàn bộ danh sách
//   Future<void> refreshProducts() async {
//     final currentState = state;
//     if (currentState is CategoryProductsLoaded) {
//       await loadProducts(category: currentState.category);
//     }
//   }

//   /// Apply filters
//   Future<void> applyFilters({String? category, List<String>? filters}) async {
//     await loadProducts(category: category, filters: filters);
//   }
// }
