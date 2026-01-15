import 'package:green_connect/BLoCPattern/core/repositories/products/model/product_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/update_product.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';

typedef OnProductsDataReceived =
    void Function(List<ProductModel> products, {required bool isFromCache});

typedef OnPaginatedProductsDataReceived =
    void Function(PageProductResponse pageData, {required bool isFromCache});

abstract class ProductRepository {
  Future<List<ProductModel>> getAllProducts({
    OnProductsDataReceived? onDataReceived,
  });

  Future<List<ProductModel>> getActiveProducts({
    OnProductsDataReceived? onDataReceived,
  });

  Future<List<ProductModel>> getInactiveProducts({
    OnProductsDataReceived? onDataReceived,
  });

  Future<List<ProductModel>> getFeaturedProducts({
    OnProductsDataReceived? onDataReceived,
  });

  Future<ProductResponse> getProductById(String id);

  Future<ProductResponse> createProduct(CreateProductRequest request);

  Future<ProductResponse> updateProduct(
    String id,
    UpdateProductRequest request,
  );

  Future<void> deleteProduct(String id);

  Future<ProductResponse> toggleProductStatus(String id, bool isActive);

  Future<ProductResponse> toggleFeaturedStatus(String id, bool isFeatured);

  Future<PageProductResponse> getProductsWithCacheFirst({
    required String filter,
    required int page,
    required int size,
    required OnPaginatedProductsDataReceived onDataReceived,
  });

  Future<PageProductResponse> searchProductsWithCacheFirst({
    required String keyword,
    required String filter,
    required int page,
    required int size,
    required OnPaginatedProductsDataReceived onDataReceived,
  });

  Future<void> removeItemFromCache({
    required String filter,
    required String productId,
  });

  Future<void> updateProductInCache({
    required String filter,
    required String productId,
    bool? newIsActive,
    bool? newIsFeatured,
  });

  Future<void> clearCache();

  Future<void> clearCacheForFilter(String filter);

  /// Import sản phẩm từ file Excel
  Future<ProductImportResultResponse> importProductsFromExcel({
    String? filePath,
    dynamic webFile,
  });

  /// Cập nhật giá hàng loạt cho nhiều variant
  /// [updates] - List các object chứa productId, variantId, price (optional), discountPercentage (optional)
  Future<BatchPriceUpdateResponse> batchUpdatePrices({
    required List<BatchPriceUpdateItem> updates,
  });
}

/// Model cho request batch update giá
class BatchPriceUpdateItem {
  final String productId;
  final String variantId;
  final double? price;
  final double? discountPercentage;

  BatchPriceUpdateItem({
    required this.productId,
    required this.variantId,
    this.price,
    this.discountPercentage,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'productId': productId,
      'variantId': variantId,
    };
    if (price != null) map['price'] = price;
    if (discountPercentage != null)
      map['discountPercentage'] = discountPercentage;
    return map;
  }
}

/// Model cho response batch update giá
class BatchPriceUpdateResponse {
  final int totalUpdated;
  final int successCount;
  final int failedCount;
  final String? message;

  BatchPriceUpdateResponse({
    required this.totalUpdated,
    required this.successCount,
    required this.failedCount,
    this.message,
  });

  factory BatchPriceUpdateResponse.fromJson(Map<String, dynamic> json) {
    return BatchPriceUpdateResponse(
      totalUpdated: json['totalUpdated'] ?? 0,
      successCount: json['successCount'] ?? json['totalUpdated'] ?? 0,
      failedCount: json['failedCount'] ?? 0,
      message: json['message'],
    );
  }
}

/// Model cho kết quả import (để tránh circular dependency)
class ProductImportResultResponse {
  final int totalProcessed;
  final int successCount;
  final int failedCount;
  final List<ProductImportDetailModel> details;

  ProductImportResultResponse({
    required this.totalProcessed,
    required this.successCount,
    required this.failedCount,
    required this.details,
  });
}

class ProductImportDetailModel {
  final String refId;
  final String productName;
  final String status;
  final String? message;
  final List<String>? errors;

  ProductImportDetailModel({
    required this.refId,
    required this.productName,
    required this.status,
    this.message,
    this.errors,
  });
}
