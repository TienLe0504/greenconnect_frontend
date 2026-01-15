// lib/presentation/product_section/cubit/product_section_state.dart

import 'package:equatable/equatable.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

/// Base state for product sections
abstract class ProductSectionState extends Equatable {
  const ProductSectionState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ProductSectionInitial extends ProductSectionState {
  const ProductSectionInitial();
}

/// Loading state
class ProductSectionLoading extends ProductSectionState {
  const ProductSectionLoading();
}

/// Loaded state with products
class ProductSectionLoaded extends ProductSectionState {
  final List<Product> products;
  final bool hasMoreData;
  final int currentPage;
  final bool isLoadingMore;

  const ProductSectionLoaded({
    required this.products,
    this.hasMoreData = true,
    this.currentPage = 1,
    this.isLoadingMore = false,
  });

  ProductSectionLoaded copyWith({
    List<Product>? products,
    bool? hasMoreData,
    int? currentPage,
    bool? isLoadingMore,
  }) {
    return ProductSectionLoaded(
      products: products ?? this.products,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    products,
    hasMoreData,
    currentPage,
    isLoadingMore,
  ];
}

/// Error state
class ProductSectionError extends ProductSectionState {
  final String message;

  const ProductSectionError(this.message);

  @override
  List<Object?> get props => [message];
}
