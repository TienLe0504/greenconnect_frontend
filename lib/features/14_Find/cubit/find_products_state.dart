// lib/features/14_Find/cubit/find_products_state.dart

import 'package:equatable/equatable.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

/// Base state cho Find Products
abstract class FindProductsState extends Equatable {
  const FindProductsState();

  @override
  List<Object?> get props => [];
}

/// State khởi tạo
class FindProductsInitial extends FindProductsState {
  const FindProductsInitial();
}

/// State đang loading
class FindProductsLoading extends FindProductsState {
  const FindProductsLoading();
}

/// State đã load xong với danh sách sản phẩm
class FindProductsLoaded extends FindProductsState {
  final List<Product> products;
  final bool hasMoreData;
  final int currentPage;
  final bool isLoadingMore;
  final String? searchQuery;
  final String? category;

  const FindProductsLoaded({
    required this.products,
    this.hasMoreData = true,
    this.currentPage = 1,
    this.isLoadingMore = false,
    this.searchQuery,
    this.category,
  });

  FindProductsLoaded copyWith({
    List<Product>? products,
    bool? hasMoreData,
    int? currentPage,
    bool? isLoadingMore,
    String? searchQuery,
    String? category,
  }) {
    return FindProductsLoaded(
      products: products ?? this.products,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      category: category ?? this.category,
    );
  }

  @override
  List<Object?> get props => [
    products,
    hasMoreData,
    currentPage,
    isLoadingMore,
    searchQuery,
    category,
  ];
}

/// State lỗi
class FindProductsError extends FindProductsState {
  final String message;

  const FindProductsError(this.message);

  @override
  List<Object?> get props => [message];
}
