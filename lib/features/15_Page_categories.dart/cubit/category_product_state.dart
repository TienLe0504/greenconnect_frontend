// // lib/features/15_Page_categories.dart/cubit/category_product_state.dart

// import 'package:equatable/equatable.dart';
// import 'package:green_connect/domain/entities/product_entity.dart';

// /// Base state cho Category Products
// abstract class CategoryProductsState extends Equatable {
//   const CategoryProductsState();

//   @override
//   List<Object?> get props => [];
// }

// /// State khởi tạo
// class CategoryProductsInitial extends CategoryProductsState {
//   const CategoryProductsInitial();
// }

// /// State đang loading
// class CategoryProductsLoading extends CategoryProductsState {
//   const CategoryProductsLoading();
// }

// /// State đã load xong với danh sách sản phẩm
// class CategoryProductsLoaded extends CategoryProductsState {
//   final List<Product> products;
//   final bool hasMoreData;
//   final int currentPage;
//   final bool isLoadingMore;
//   final String? category;

//   const CategoryProductsLoaded({
//     required this.products,
//     this.hasMoreData = true,
//     this.currentPage = 1,
//     this.isLoadingMore = false,
//     this.category,
//   });

//   CategoryProductsLoaded copyWith({
//     List<Product>? products,
//     bool? hasMoreData,
//     int? currentPage,
//     bool? isLoadingMore,
//     String? category,
//   }) {
//     return CategoryProductsLoaded(
//       products: products ?? this.products,
//       hasMoreData: hasMoreData ?? this.hasMoreData,
//       currentPage: currentPage ?? this.currentPage,
//       isLoadingMore: isLoadingMore ?? this.isLoadingMore,
//       category: category ?? this.category,
//     );
//   }

//   @override
//   List<Object?> get props => [
//     products,
//     hasMoreData,
//     currentPage,
//     isLoadingMore,
//     category,
//   ];
// }

// /// State lỗi
// class CategoryProductsError extends CategoryProductsState {
//   final String message;

//   const CategoryProductsError(this.message);

//   @override
//   List<Object?> get props => [message];
// }
