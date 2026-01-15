// lib/features/13_account/Profile/form_save_product/cubit/saved_products_state.dart

import 'package:equatable/equatable.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

/// Base state cho Saved Products
abstract class SavedProductsState extends Equatable {
  const SavedProductsState();

  @override
  List<Object?> get props => [];
}

/// State khởi tạo
class SavedProductsInitial extends SavedProductsState {
  const SavedProductsInitial();
}

/// State đang loading
class SavedProductsLoading extends SavedProductsState {
  const SavedProductsLoading();
}

/// State đã load xong với danh sách sản phẩm đã lưu
class SavedProductsLoaded extends SavedProductsState {
  final List<Product> products;
  final bool hasMoreData;
  final int currentPage;
  final bool isLoadingMore;
  final int totalElements; // Tổng số sản phẩm yêu thích
  final int totalPages; // Tổng số trang

  const SavedProductsLoaded({
    required this.products,
    this.hasMoreData = true,
    this.currentPage = 0,
    this.isLoadingMore = false,
    this.totalElements = 0,
    this.totalPages = 0,
  });

  SavedProductsLoaded copyWith({
    List<Product>? products,
    bool? hasMoreData,
    int? currentPage,
    bool? isLoadingMore,
    int? totalElements,
    int? totalPages,
  }) {
    return SavedProductsLoaded(
      products: products ?? this.products,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
    );
  }

  @override
  List<Object?> get props => [
    products,
    hasMoreData,
    currentPage,
    isLoadingMore,
    totalElements,
    totalPages,
  ];
}

/// State lỗi
class SavedProductsError extends SavedProductsState {
  final String message;

  const SavedProductsError(this.message);

  @override
  List<Object?> get props => [message];
}

/// State khi không có sản phẩm nào
class SavedProductsEmpty extends SavedProductsState {
  const SavedProductsEmpty();
}
