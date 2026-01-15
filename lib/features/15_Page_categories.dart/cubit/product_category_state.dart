import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';

/// 🗄️ Category Cache Data Structure
/// Lưu trữ toàn bộ trạng thái của một category đã load
class CategoryCacheData {
  final List<ProductResponse>
  products; // Tất cả sản phẩm đã tải (bao gồm load more)
  final int currentPage; // Số trang hiện tại
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool hasNextPage; // Trạng thái còn load được nữa không
  final bool hasPreviousPage;
  final DateTime cachedAt; // Thời điểm cache
  final double scrollOffset; // Vị trí scroll
  final ProductFilterRequest filter; // Filter đầy đủ của cache này

  CategoryCacheData({
    required this.products,
    required this.currentPage,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
    required this.cachedAt,
    required this.filter,
    this.scrollOffset = 0.0,
  });

  /// Copy với giá trị mới
  CategoryCacheData copyWith({
    List<ProductResponse>? products,
    int? currentPage,
    int? pageSize,
    int? totalElements,
    int? totalPages,
    bool? hasNextPage,
    bool? hasPreviousPage,
    DateTime? cachedAt,
    double? scrollOffset,
    ProductFilterRequest? filter,
  }) {
    return CategoryCacheData(
      products: products ?? this.products,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
      cachedAt: cachedAt ?? this.cachedAt,
      scrollOffset: scrollOffset ?? this.scrollOffset,
      filter: filter ?? this.filter,
    );
  }
}

/// Base state cho Product Category
abstract class ProductCategoryState extends Equatable {
  const ProductCategoryState();

  @override
  List<Object?> get props => [];
}

/// State khởi tạo
class ProductCategoryInitial extends ProductCategoryState {
  const ProductCategoryInitial();
}

/// State đang loading lần đầu
class ProductCategoryLoading extends ProductCategoryState {
  const ProductCategoryLoading();
}

/// State đã load xong với danh sách sản phẩm
class ProductCategoryLoaded extends ProductCategoryState {
  final List<ProductResponse> products;
  final ProductFilterRequest currentFilter;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isLoadingMore; // ✅ Để hiển thị loading indicator khi load more
  final bool isFromCache; // ✅ Để biết data từ cache hay API

  const ProductCategoryLoaded({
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

  /// Tạo bản sao với các giá trị mới
  ProductCategoryLoaded copyWith({
    List<ProductResponse>? products,
    ProductFilterRequest? currentFilter,
    int? currentPage,
    int? pageSize,
    int? totalElements,
    int? totalPages,
    bool? hasNextPage,
    bool? hasPreviousPage,
    bool? isLoadingMore,
    bool? isFromCache,
  }) {
    return ProductCategoryLoaded(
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

/// State lỗi
class ProductCategoryError extends ProductCategoryState {
  final String message;

  const ProductCategoryError(this.message);

  @override
  List<Object?> get props => [message];
}
