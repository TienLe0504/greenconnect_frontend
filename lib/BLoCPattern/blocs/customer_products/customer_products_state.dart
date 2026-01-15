import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';

/// Base state cho Customer Products
abstract class CustomerProductsState extends Equatable {
  const CustomerProductsState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Trạng thái khởi tạo
class CustomerProductsInitial extends CustomerProductsState {}

/// 🔄 Đang tải danh sách products
class CustomerProductsLoading extends CustomerProductsState {}

/// ✅ Đã tải danh sách products thành công
class CustomerProductsLoaded extends CustomerProductsState {
  final List<ProductResponse> products;
  final int currentPage;
  final int totalPages;
  final int totalElements;
  final int pageSize;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isFromCache;
  final bool isLoadingMore; // ✅ Để hiển thị loading indicator khi load more
  final String
  productType; // 'latest', 'best-selling', 'flash-sale', 'featured'

  const CustomerProductsLoaded({
    required this.products,
    required this.currentPage,
    required this.totalPages,
    required this.totalElements,
    required this.pageSize,
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.isFromCache = false,
    this.isLoadingMore = false,
    required this.productType,
  });

  /// Tạo bản sao với các giá trị mới
  CustomerProductsLoaded copyWith({
    List<ProductResponse>? products,
    int? currentPage,
    int? totalPages,
    int? totalElements,
    int? pageSize,
    bool? hasNextPage,
    bool? hasPreviousPage,
    bool? isFromCache,
    bool? isLoadingMore,
    String? productType,
  }) {
    return CustomerProductsLoaded(
      products: products ?? this.products,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalElements: totalElements ?? this.totalElements,
      pageSize: pageSize ?? this.pageSize,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
      isFromCache: isFromCache ?? this.isFromCache,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      productType: productType ?? this.productType,
    );
  }

  @override
  List<Object?> get props => [
    products,
    currentPage,
    totalPages,
    totalElements,
    pageSize,
    hasNextPage,
    hasPreviousPage,
    isFromCache,
    isLoadingMore,
    productType,
  ];
}

/// ❌ Lỗi khi tải products
class CustomerProductsError extends CustomerProductsState {
  final String message;

  const CustomerProductsError(this.message);

  @override
  List<Object?> get props => [message];
}
