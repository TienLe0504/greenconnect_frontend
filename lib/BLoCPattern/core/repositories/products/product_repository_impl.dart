import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/product_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/model/product_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/update_product.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html show FileReader;

/// Products Repository Implementation - SWR Pattern
class ProductRepositoryImpl implements ProductRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;
  final AuthCacheService _authCache;

  ProductRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
    AuthCacheService? authCache,
  }) : _apiClient = apiClient ?? ApiClient(),
       _cacheManager = cacheManager ?? CacheManager(),
       _authCache = authCache ?? AuthCacheService();

  Future<Map<String, dynamic>> _getHeadersWithToken() async {
    try {
      final token = await _authCache.getAccessToken();
      if (token != null) {
        return {'Authorization': 'Bearer $token'};
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  /// Helper: Parse products response từ API
  List<ProductModel> _parseProductsResponse(Map<String, dynamic> responseData) {
    if (responseData['data'] is List) {
      return (responseData['data'] as List)
          .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// Helper: Parse single product response
  ProductResponse _parseProductResponse(Map<String, dynamic> responseData) {
    final data = responseData['data'] as Map<String, dynamic>;
    return ProductResponse.fromJson(data);
  }

  /// Helper: Parse paginated response
  PageProductResponse _parsePageProductResponse(
    Map<String, dynamic> responseData,
  ) {
    final data = responseData['data'] as Map<String, dynamic>;
    return PageProductResponse.fromJson(data);
  }

  @override
  Future<List<ProductModel>> getAllProducts({
    OnProductsDataReceived? onDataReceived,
  }) async {
    // TODO: Implement cache-first strategy
    final headers = await _getHeadersWithToken();
    final response = await _apiClient.get(
      ApiEndpoints.products,
      headers: headers,
    );

    if (response.success && response.data != null) {
      final products = _parseProductsResponse(response.data!);
      onDataReceived?.call(products, isFromCache: false);
      return products;
    }

    throw Exception(response.message ?? 'Failed to load products');
  }

  @override
  Future<List<ProductModel>> getActiveProducts({
    OnProductsDataReceived? onDataReceived,
  }) async {
    // TODO: Implement cache-first strategy
    final response = await _apiClient.get(
      ApiEndpoints.products,
      queryParameters: {'isActive': true},
    );

    if (response.success && response.data != null) {
      final products = _parseProductsResponse(response.data!);
      onDataReceived?.call(products, isFromCache: false);
      return products;
    }

    throw Exception(response.message ?? 'Failed to load active products');
  }

  @override
  Future<List<ProductModel>> getInactiveProducts({
    OnProductsDataReceived? onDataReceived,
  }) async {
    final headers = await _getHeadersWithToken();
    final response = await _apiClient.get(
      ApiEndpoints.products,
      queryParameters: {'isActive': false},
      headers: headers,
    );

    if (response.success && response.data != null) {
      final products = _parseProductsResponse(response.data!);
      onDataReceived?.call(products, isFromCache: false);
      return products;
    }

    throw Exception(response.message ?? 'Failed to load inactive products');
  }

  @override
  Future<List<ProductModel>> getFeaturedProducts({
    OnProductsDataReceived? onDataReceived,
  }) async {
    final response = await _apiClient.get(ApiEndpoints.featuredProducts);

    if (response.success && response.data != null) {
      final products = _parseProductsResponse(response.data!);
      onDataReceived?.call(products, isFromCache: false);
      return products;
    }

    throw Exception(response.message ?? 'Failed to load featured products');
  }

  @override
  Future<ProductResponse> getProductById(String id) async {
    final endpoint = ApiEndpoints.productById.replaceAll('{productId}', id);
    final response = await _apiClient.get(endpoint);

    if (response.success && response.data != null) {
      return _parseProductResponse(response.data!);
    }

    throw Exception(response.message ?? 'Failed to load product');
  }

  @override
  Future<ProductResponse> createProduct(CreateProductRequest request) async {
    final headers = await _getHeadersWithToken();
    final response = await _apiClient.post(
      ApiEndpoints.productsCreate,
      data: request.toJson(),
      headers: headers,
    );

    if (response.success && response.data != null) {
      //await clearCache();
      return _parseProductResponse(response.data!);
    }

    throw Exception(response.message ?? 'Failed to create product');
  }

  @override
  Future<ProductResponse> updateProduct(
    String id,
    UpdateProductRequest request,
  ) async {
    final headers = await _getHeadersWithToken();
    final endpoint = ApiEndpoints.productsUpdate.replaceAll('{productId}', id);
    final response = await _apiClient.put(
      endpoint,
      data: request.toJson(),
      headers: headers,
    );

    if (response.success && response.data != null) {
      // await clearCache();
      return _parseProductResponse(response.data!);
    }

    throw Exception(response.message ?? 'Thât bại khi cập nhật sản phẩm');
  }

  @override
  Future<void> deleteProduct(String id) async {
    final headers = await _getHeadersWithToken();
    // NOTE: DELETE endpoint chưa có trong API spec
    // Nếu backend không support, cần dùng soft delete: PUT /products/update/{productId} với isActive=false
    final endpoint = ApiEndpoints.productById.replaceAll('{productId}', id);
    final response = await _apiClient.delete(endpoint, headers: headers);

    if (!response.success) {
      throw Exception(response.message ?? 'Failed to delete product');
    }

    //await clearCache();
  }

  @override
  Future<ProductResponse> toggleProductStatus(String id, bool isActive) async {
    final headers = await _getHeadersWithToken();
    final endpoint = ApiEndpoints.productsUpdate.replaceAll('{productId}', id);
    final response = await _apiClient.put(
      endpoint,
      data: {'isActive': isActive},
      headers: headers,
    );

    if (response.success && response.data != null) {
      return _parseProductResponse(response.data!);
    }

    throw Exception(response.message ?? 'Failed to toggle product status');
  }

  @override
  Future<ProductResponse> toggleFeaturedStatus(
    String id,
    bool isFeatured,
  ) async {
    final headers = await _getHeadersWithToken();
    final endpoint = ApiEndpoints.productsUpdate.replaceAll('{productId}', id);
    final response = await _apiClient.put(
      endpoint,
      data: {'isFeatured': isFeatured},
      headers: headers,
    );

    if (response.success && response.data != null) {
      return _parseProductResponse(response.data!);
    }

    throw Exception(response.message ?? 'Failed to toggle featured status');
  }

  @override
  Future<PageProductResponse> getProductsWithCacheFirst({
    required String filter,
    required int page,
    required int size,
    required OnPaginatedProductsDataReceived onDataReceived,
  }) async {
    // Generate cache key
    final cacheKey = 'products_paginated_${filter}_${page}_$size';

    // Step 1: Try to get from cache
    final cachedData = _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedPage = PageProductResponse.fromJson(cachedData);
        // Emit cached data immediately
        onDataReceived(cachedPage, isFromCache: true);
      } catch (e) {
        // Cache corrupted, continue to API
      }
    }

    // Step 2: Fetch from API in background
    String endpoint;
    Map<String, dynamic> queryParams = {'page': page, 'size': size};

    switch (filter) {
      case 'active':
        endpoint = ApiEndpoints.productsAdminActiveLatestPage;
        break;
      case 'inactive':
        endpoint = ApiEndpoints.productsAdminInactiveLatestPage;
        break;
      case 'featured':
        endpoint = ApiEndpoints.productsAdminFeaturedLatestPage;
        break;
      default: // 'all'
        endpoint = ApiEndpoints.productsAdminAllLatestPage;
    }

    final headers = await _getHeadersWithToken();
    final response = await _apiClient.get(
      endpoint,
      queryParameters: queryParams,
      headers: headers,
    );

    if (response.success && response.data != null) {
      final newPageData = _parsePageProductResponse(response.data!);

      // Step 3: Compare with cache
      if (cachedData == null ||
          jsonEncode(newPageData.toJson()) != jsonEncode(cachedData)) {
        // Data changed, update cache and emit
        await _cacheManager.set(
          cacheKey,
          newPageData.toJson(),
          CachePolicy.products,
        );
        onDataReceived(newPageData, isFromCache: false);
      }

      return newPageData;
    }

    // If API fails and we have cache, return cached data
    if (cachedData != null) {
      return PageProductResponse.fromJson(cachedData);
    }

    throw Exception(response.message ?? 'Failed to load products');
  }

  @override
  Future<PageProductResponse> searchProductsWithCacheFirst({
    required String keyword,
    required String filter,
    required int page,
    required int size,
    required OnPaginatedProductsDataReceived onDataReceived,
  }) async {
    // Generate cache key with keyword
    final cacheKey = 'products_search_${filter}_${keyword}_${page}_$size';

    // Step 1: Try to get from cache
    final cachedData = await _cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedPage = PageProductResponse.fromJson(cachedData);
        // Emit cached data immediately
        onDataReceived(cachedPage, isFromCache: true);
      } catch (e) {
        print('⚠️ [ProductRepo] Cache corrupted for search: $e');
        // Cache corrupted, continue to API
      }
    }

    // Step 2: Fetch from API with CORRECT endpoint & parameters
    // ✅ Backend expects: keyword, tab, page, size
    Map<String, dynamic> queryParams = {
      'keyword': keyword, // ✅ 'keyword' not 'search'
      'tab': filter, // ✅ 'tab' (all/active/inactive/featured)
      'page': page,
      'size': size,
    };

    final headers = await _getHeadersWithToken();
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.productsSearch, // ✅ Use /products/search endpoint
      queryParameters: queryParams,
      headers: headers,
    );

    if (response.success && response.data != null) {
      final newPageData = _parsePageProductResponse(response.data!);

      // Step 3: Compare and update cache
      if (cachedData == null ||
          jsonEncode(newPageData.toJson()) != jsonEncode(cachedData)) {
        await _cacheManager.set(
          cacheKey,
          newPageData.toJson(),
          CachePolicy.products,
        );
        onDataReceived(newPageData, isFromCache: false);
      }

      return newPageData;
    }

    if (cachedData != null) {
      return PageProductResponse.fromJson(cachedData);
    }

    throw Exception(response.message ?? 'Failed to search products');
  }

  @override
  Future<void> removeItemFromCache({
    required String filter,
    required String productId,
  }) async {
    // ⚠️ QUAN TRỌNG: Tab "all" KHÔNG xóa item khỏi cache
    // Chỉ update trạng thái trong cache, không remove
    if (filter == 'all') {
      print('📦 [ProductRepo] Tab "all" - Skip removing item from cache');
      return;
    }

    // Với các tab khác (active/inactive/featured): Xóa item khỏi cache
    print(
      '📦 [ProductRepo] Removing item $productId from cache (filter: $filter)',
    );

    // Get all cached keys and filter by pattern
    final allKeys = _cacheManager.getAllCachedKeys();
    final pattern = 'products_paginated_${filter}_';
    final matchingKeys = allKeys
        .where((key) => key.startsWith(pattern))
        .toList();

    print(
      '📦 [ProductRepo] Found ${matchingKeys.length} cached pages for filter: $filter',
    );

    for (final cacheKey in matchingKeys) {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        try {
          final pageData = PageProductResponse.fromJson(cachedData);
          final updatedContent = pageData.content
              .where((product) => product.id != productId)
              .toList();

          if (updatedContent.length != pageData.content.length) {
            // Item found and removed, update cache
            final updatedPage = pageData.copyWith(
              content: updatedContent,
              totalElements: pageData.totalElements - 1,
            );
            await _cacheManager.set(
              cacheKey,
              updatedPage.toJson(),
              CachePolicy.products,
            );
            print('📦 [ProductRepo] Removed item from cache key: $cacheKey');
          }
        } catch (e) {
          // Cache corrupted, delete it
          print(
            '📦 [ProductRepo] Cache corrupted for key $cacheKey, deleting...',
          );
          await _cacheManager.delete(cacheKey);
        }
      }
    }
  }

  @override
  Future<void> updateProductInCache({
    required String filter,
    required String productId,
    bool? newIsActive,
    bool? newIsFeatured,
  }) async {
    // Get all cached keys and filter by pattern
    final allKeys = _cacheManager.getAllCachedKeys();
    final pattern = 'products_paginated_${filter}_';
    final matchingKeys = allKeys
        .where((key) => key.startsWith(pattern))
        .toList();

    print(
      '📦 [ProductRepo] Updating item in ${matchingKeys.length} cached pages for filter: $filter',
    );

    for (final cacheKey in matchingKeys) {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        try {
          final pageData = PageProductResponse.fromJson(cachedData);
          bool updated = false;

          final updatedContent = pageData.content.map((product) {
            if (product.id == productId) {
              updated = true;
              return ProductResponse(
                id: product.id,
                name: product.name,
                description: product.description,
                slug: product.slug,
                isActive: newIsActive ?? product.isActive,
                isFeatured: newIsFeatured ?? product.isFeatured,
                averageRating: product.averageRating,
                reviewCount: product.reviewCount,
                createdAt: product.createdAt,
                updatedAt: product.updatedAt,
                minValue: product.minValue,
                maxValue: product.maxValue,
                category: product.category,
                supplier: product.supplier,
                mainImageUrl: product.mainImageUrl,
                images: product.images,
                variants: product.variants,
                isFavorited: product.isFavorited,
              );
            }
            return product;
          }).toList();

          if (updated) {
            final updatedPage = pageData.copyWith(content: updatedContent);
            await _cacheManager.set(
              cacheKey,
              updatedPage.toJson(),
              CachePolicy.products,
            );
            print('📦 [ProductRepo] Updated item in cache key: $cacheKey');
          }
        } catch (e) {
          print(
            '📦 [ProductRepo] Cache corrupted for key $cacheKey, deleting...',
          );
          await _cacheManager.delete(cacheKey);
        }
      }
    }
  }

  @override
  Future<void> clearCache() async {
    await _cacheManager.deleteByPattern('products_');
    await _cacheManager.deleteByPattern('product_');
  }

  @override
  Future<void> clearCacheForFilter(String filter) async {
    await _cacheManager.deleteByPattern('products_paginated_$filter');
    await _cacheManager.deleteByPattern('products_search_$filter');
  }

  @override
  Future<ProductImportResultResponse> importProductsFromExcel({
    String? filePath,
    dynamic webFile,
  }) async {
    print('[ProductRepository] importProductsFromExcel');

    try {
      final headers = await _getHeadersWithToken();

      // Tạo FormData
      final formData = FormData.fromMap({
        'file': filePath != null
            ? await MultipartFile.fromFile(filePath)
            : MultipartFile.fromBytes(
                await _readWebFile(webFile),
                filename: webFile.name,
              ),
      });

      // Gọi API
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        ApiEndpoints.importProducts,
        data: formData,
        options: Options(
          headers: {...headers, 'Content-Type': 'multipart/form-data'},
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
          validateStatus: (status) =>
              status! < 500, // Accept 4xx to handle gracefully
        ),
      );

      print('[ProductRepository] Response status: ${response.statusCode}');
      print('[ProductRepository] Response data: ${response.data}');

      // ✅ Xử lý response theo status code
      if (response.statusCode == 200 && response.data != null) {
        // Success: Parse response data
        final data = response.data!['data'] as Map<String, dynamic>;

        print(
          '[ProductRepository] 📊 Parsed data: totalProcessed=${data['totalProcessed']}, successCount=${data['successCount']}, failedCount=${data['failedCount']}',
        );
        print(
          '[ProductRepository] 📋 Details count: ${(data['details'] as List<dynamic>?)?.length ?? 0}',
        );

        final details =
            (data['details'] as List<dynamic>?)?.map((item) {
              final detail = ProductImportDetailModel(
                refId: item['refId'] as String? ?? '',
                productName: item['productName'] as String? ?? '',
                status: item['status'] as String? ?? '',
                message: item['message'] as String?,
                errors: (item['errors'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList(),
              );
              print(
                '[ProductRepository] 📦 Detail: ${detail.productName} - Status: ${detail.status} - Errors: ${detail.errors}',
              );
              return detail;
            }).toList() ??
            [];

        print('[ProductRepository] ✅ Parsed ${details.length} details');

        return ProductImportResultResponse(
          totalProcessed: data['totalProcessed'] as int? ?? 0,
          successCount: data['successCount'] as int? ?? 0,
          failedCount: data['failedCount'] as int? ?? 0,
          details: details,
        );
      } else if (response.statusCode == 400) {
        // Bad Request: File không hợp lệ hoặc validation error
        final errorMessage =
            response.data?['message'] as String? ??
            'File không hợp lệ hoặc dữ liệu không đúng định dạng';
        throw Exception('BAD_REQUEST: $errorMessage');
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        // Unauthorized/Forbidden
        throw Exception(
          'UNAUTHORIZED: Bạn không có quyền thực hiện thao tác này',
        );
      }

      throw Exception('UNKNOWN_ERROR: Có lỗi xảy ra khi import sản phẩm');
    } on DioException catch (e) {
      print('[ProductRepository] DioException: ${e.type} - ${e.message}');

      // Xử lý các lỗi network/timeout
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception(
          'TIMEOUT: Kết nối bị timeout. Vui lòng kiểm tra mạng và thử lại.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'CONNECTION_ERROR: Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng.',
        );
      } else if (e.response?.statusCode != null &&
          e.response!.statusCode! >= 500) {
        throw Exception(
          'SERVER_ERROR: Không thể xử lý yêu cầu. Vui lòng thử lại sau.',
        );
      }

      rethrow;
    } catch (e) {
      print('[ProductRepository] importProductsFromExcel error: $e');

      // Nếu đã là Exception với prefix, throw lại
      if (e.toString().contains('BAD_REQUEST:') ||
          e.toString().contains('SERVER_ERROR:') ||
          e.toString().contains('UNAUTHORIZED:') ||
          e.toString().contains('TIMEOUT:') ||
          e.toString().contains('CONNECTION_ERROR:')) {
        rethrow;
      }

      // Các lỗi khác
      throw Exception('UNKNOWN_ERROR: $e');
    }
  }

  /// Đọc file web thành bytes
  Future<List<int>> _readWebFile(dynamic webFile) async {
    if (!kIsWeb) {
      throw Exception('_readWebFile is only available on web platform');
    }

    final reader = html.FileReader();
    reader.readAsArrayBuffer(webFile);

    await reader.onLoad.first;

    final result = reader.result;
    if (result != null) {
      return (result as List<dynamic>).cast<int>();
    }

    throw Exception('Cannot read file');
  }

  @override
  Future<BatchPriceUpdateResponse> batchUpdatePrices({
    required List<BatchPriceUpdateItem> updates,
  }) async {
    print('[ProductRepository] batchUpdatePrices: ${updates.length} items');

    try {
      final headers = await _getHeadersWithToken();

      final requestData = {'updates': updates.map((u) => u.toJson()).toList()};

      print('[ProductRepository] Request body: $requestData');

      final response = await _apiClient.post(
        ApiEndpoints.productsUpdateFlash,
        data: requestData,
        headers: headers,
      );

      print('[ProductRepository] Response: ${response.statusCode}');

      if (response.success && response.data != null) {
        final data = response.data!['data'] as Map<String, dynamic>?;
        if (data != null) {
          return BatchPriceUpdateResponse.fromJson(data);
        }
        // Fallback: trả về success nếu không có data structure chuẩn
        return BatchPriceUpdateResponse(
          totalUpdated: updates.length,
          successCount: updates.length,
          failedCount: 0,
          message: 'Cập nhật thành công',
        );
      }

      throw Exception(response.message ?? 'Failed to batch update prices');
    } catch (e) {
      print('[ProductRepository] batchUpdatePrices error: $e');
      rethrow;
    }
  }
}
