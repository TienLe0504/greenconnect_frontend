import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/model/product_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';

/// Base state cho Products
abstract class ProductsState extends Equatable {
  const ProductsState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Trạng thái khởi tạo
class ProductsInitial extends ProductsState {}

/// 🔄 Đang tải danh sách products
class ProductsLoading extends ProductsState {}

/// ✅ Đã tải danh sách products thành công
class ProductsLoaded extends ProductsState {
  final List<ProductModel> products;
  final bool isFromCache;

  const ProductsLoaded({required this.products, this.isFromCache = false});

  @override
  List<Object?> get props => [products, isFromCache];
}

/// ❌ Lỗi khi tải products
class ProductsError extends ProductsState {
  final String message;

  const ProductsError(this.message);

  @override
  List<Object?> get props => [message];
}

/// 🔄 Đang tạo product mới
class ProductCreating extends ProductsState {}

/// ✅ Tạo product thành công
class ProductCreated extends ProductsState {
  final ProductResponse product;

  const ProductCreated(this.product);

  @override
  List<Object?> get props => [product];
}

/// 🔄 Đang cập nhật product
class ProductUpdating extends ProductsState {}

/// ✅ Cập nhật product thành công
class ProductUpdated extends ProductsState {
  final ProductResponse product;

  const ProductUpdated(this.product);

  @override
  List<Object?> get props => [product];
}

/// 🔄 Đang xóa product
class ProductDeleting extends ProductsState {}

/// ✅ Xóa product thành công
class ProductDeleted extends ProductsState {
  final String productId;

  const ProductDeleted(this.productId);

  @override
  List<Object?> get props => [productId];
}

/// ❌ Lỗi thao tác CRUD
class ProductOperationError extends ProductsState {
  final String message;

  const ProductOperationError(this.message);

  @override
  List<Object?> get props => [message];
}

/// ✅ Thao tác thành công - UI nên reload data
///
/// Emit state này sau khi create/update/delete thành công
/// để trigger SWR reload trong list screen
class ProductOperationSuccess extends ProductsState {
  const ProductOperationSuccess();

  @override
  List<Object?> get props => [];

  @override
  String toString() => 'ProductOperationSuccess()';
}

/// 🔄 Đang tải danh sách products có phân trang
class PaginatedProductsLoading extends ProductsState {}

/// ✅ Tải danh sách products có phân trang thành công
class PaginatedProductsLoaded extends ProductsState {
  final List<ProductResponse> products;
  final int currentPage;
  final int totalPages;
  final int totalElements;
  final int pageSize;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isFromCache;
  final String? lockedProductId; // 🔒 ID của product đang toggle (UI lock)

  const PaginatedProductsLoaded({
    required this.products,
    required this.currentPage,
    required this.totalPages,
    required this.totalElements,
    required this.pageSize,
    required this.hasNextPage,
    required this.hasPreviousPage,
    this.isFromCache = false,
    this.lockedProductId,
  });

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
    lockedProductId,
  ];
}

/// ❌ Lỗi khi tải paginated products
class PaginatedProductsError extends ProductsState {
  final String message;

  const PaginatedProductsError(this.message);

  @override
  List<Object?> get props => [message];
}

// ============================================
// 📤 IMPORT PRODUCTS FROM EXCEL
// ============================================

/// 🔄 Đang import products từ Excel
class ProductsImporting extends ProductsState {}

/// ✅ Import products thành công
class ProductsImported extends ProductsState {
  final int totalProcessed;
  final int successCount;
  final int failedCount;
  final List<ProductImportDetail> details;

  const ProductsImported({
    required this.totalProcessed,
    required this.successCount,
    required this.failedCount,
    required this.details,
  });

  @override
  List<Object?> get props => [
    totalProcessed,
    successCount,
    failedCount,
    details,
  ];
}

/// ❌ Lỗi khi import products
class ProductsImportError extends ProductsState {
  final String message;

  const ProductsImportError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Model cho chi tiết import (inline để tránh circular dependency)
class ProductImportDetail {
  final String refId;
  final String productName;
  final String status;
  final String? message;
  final List<String>? errors;

  ProductImportDetail({
    required this.refId,
    required this.productName,
    required this.status,
    this.message,
    this.errors,
  });

  bool get isSuccess => status == 'SUCCESS';
  bool get isFailed =>
      status == 'FAILED' || status == 'SKIPPED'; // ✅ SKIPPED cũng là failed
  bool get isSkipped => status == 'SKIPPED';
}

// ============================================
// 💰 BATCH PRICE UPDATE
// ============================================

/// 🔄 Đang cập nhật giá hàng loạt
class BatchPriceUpdating extends ProductsState {}

/// ✅ Cập nhật giá hàng loạt thành công
class BatchPriceUpdated extends ProductsState {
  final int totalUpdated;
  final int successCount;
  final int failedCount;
  final String? message;

  const BatchPriceUpdated({
    required this.totalUpdated,
    required this.successCount,
    required this.failedCount,
    this.message,
  });

  @override
  List<Object?> get props => [totalUpdated, successCount, failedCount, message];
}

/// ❌ Lỗi khi cập nhật giá hàng loạt
class BatchPriceUpdateError extends ProductsState {
  final String message;

  const BatchPriceUpdateError(this.message);

  @override
  List<Object?> get props => [message];
}
