import 'package:equatable/equatable.dart';
import 'package:green_connect/domain/entities/product_entity.dart';

/// Base state for products
abstract class ProductsState extends Equatable {
  const ProductsState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

/// Loading state
class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

/// Loaded state with products
class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final Set<String> wishlistedProductIds;
  final bool hasMoreData;
  final int currentPage;

  const ProductsLoaded({
    required this.products,
    this.wishlistedProductIds = const {},
    this.hasMoreData = true,
    this.currentPage = 1,
  });

  ProductsLoaded copyWith({
    List<Product>? products,
    Set<String>? wishlistedProductIds,
    bool? hasMoreData,
    int? currentPage,
  }) {
    return ProductsLoaded(
      products: products ?? this.products,
      wishlistedProductIds: wishlistedProductIds ?? this.wishlistedProductIds,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [
    products,
    wishlistedProductIds,
    hasMoreData,
    currentPage,
  ];
}

/// Loading more products (pagination)
class ProductsLoadingMore extends ProductsState {
  final List<Product> products;
  final Set<String> wishlistedProductIds;
  final int currentPage;

  const ProductsLoadingMore({
    required this.products,
    this.wishlistedProductIds = const {},
    required this.currentPage,
  });

  @override
  List<Object?> get props => [products, wishlistedProductIds, currentPage];
}

/// Error state
class ProductsError extends ProductsState {
  final String message;

  const ProductsError(this.message);

  @override
  List<Object?> get props => [message];
}
