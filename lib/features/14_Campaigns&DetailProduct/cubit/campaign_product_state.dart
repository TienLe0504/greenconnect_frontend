// lib/features/14_Campaigns&DetailProduct/cubit/campaign_product_state.dart

import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/filter_products_request.dart';

/// 🗄️ Campaign Cache Data Structure
/// Lưu trữ toàn bộ trạng thái của một campaign/filter đã load
class CampaignCacheData {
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
  final FilterProductsRequest filter; // Filter đầy đủ của cache này

  CampaignCacheData({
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
  CampaignCacheData copyWith({
    List<ProductResponse>? products,
    int? currentPage,
    int? pageSize,
    int? totalElements,
    int? totalPages,
    bool? hasNextPage,
    bool? hasPreviousPage,
    DateTime? cachedAt,
    double? scrollOffset,
    FilterProductsRequest? filter,
  }) {
    return CampaignCacheData(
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

/// Base state cho Campaign Products
abstract class CampaignProductState extends Equatable {
  const CampaignProductState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Trạng thái khởi tạo
class CampaignProductInitial extends CampaignProductState {
  const CampaignProductInitial();
}

/// 🔄 Đang tải danh sách products
class CampaignProductLoading extends CampaignProductState {
  const CampaignProductLoading();
}

/// ✅ Đã tải danh sách products thành công
class CampaignProductLoaded extends CampaignProductState {
  final List<ProductResponse> products;
  final FilterProductsRequest currentFilter;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isLoadingMore; // ✅ Để hiển thị loading indicator khi load more
  final bool isFromCache; // ✅ Để biết data từ cache hay API

  const CampaignProductLoaded({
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
  CampaignProductLoaded copyWith({
    List<ProductResponse>? products,
    FilterProductsRequest? currentFilter,
    int? currentPage,
    int? pageSize,
    int? totalElements,
    int? totalPages,
    bool? hasNextPage,
    bool? hasPreviousPage,
    bool? isLoadingMore,
    bool? isFromCache,
  }) {
    return CampaignProductLoaded(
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

/// ❌ Lỗi khi tải products
class CampaignProductError extends CampaignProductState {
  final String message;

  const CampaignProductError(this.message);

  @override
  List<Object?> get props => [message];
}
