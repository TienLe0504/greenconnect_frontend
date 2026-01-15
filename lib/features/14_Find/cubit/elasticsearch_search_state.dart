import 'package:equatable/equatable.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/data/repositories/elasticsearch/request_response/es_product_filter_request.dart';

/// 🔍 Elasticsearch Search State
abstract class ElasticsearchSearchState extends Equatable {
  const ElasticsearchSearchState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ElasticsearchSearchInitial extends ElasticsearchSearchState {
  const ElasticsearchSearchInitial();
}

/// Loading state (first load)
class ElasticsearchSearchLoading extends ElasticsearchSearchState {
  const ElasticsearchSearchLoading();
}

/// Loaded state (with products)
class ElasticsearchSearchLoaded extends ElasticsearchSearchState {
  final List<Product> products;
  final EsProductFilterRequest currentFilter;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isLoadingMore;
  final bool isFromCache;

  const ElasticsearchSearchLoaded({
    required this.products,
    required this.currentFilter,
    required this.currentPage,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.isLoadingMore = false,
    this.isFromCache = false,
  });

  ElasticsearchSearchLoaded copyWith({
    List<Product>? products,
    EsProductFilterRequest? currentFilter,
    int? currentPage,
    int? pageSize,
    int? totalElements,
    int? totalPages,
    bool? hasNextPage,
    bool? hasPreviousPage,
    bool? isLoadingMore,
    bool? isFromCache,
  }) {
    return ElasticsearchSearchLoaded(
      products: products ?? this.products,
      currentFilter: currentFilter ?? this.currentFilter,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  @override
  List<Object?> get props => [
    products,
    currentFilter,
    currentPage,
    pageSize,
    totalElements,
    totalPages,
    hasNextPage,
    hasPreviousPage,
    isLoadingMore,
    isFromCache,
  ];
}

/// Error state
class ElasticsearchSearchError extends ElasticsearchSearchState {
  final String message;

  const ElasticsearchSearchError(this.message);

  @override
  List<Object?> get props => [message];
}
