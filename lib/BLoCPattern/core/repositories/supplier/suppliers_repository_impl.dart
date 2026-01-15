import 'dart:async';
import 'dart:convert';

import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/models/cache_key.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/suppliers_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/request_response/request_supplier.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/request_response/page_supplier.dart';

/// Suppliers Repository Implementation - SWR Pattern
class SuppliersRepositoryImpl implements SuppliersRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;
  final AuthCacheService _authCache;

  SuppliersRepositoryImpl({
    ApiClient? apiClient,
    CacheManager? cacheManager,
    AuthCacheService? authCache,
  }) : _apiClient = apiClient ?? ApiClient(),
       _cacheManager = cacheManager ?? CacheManager(),
       _authCache = authCache ?? AuthCacheService();

  Future<Map<String, dynamic>> _getHeadersWithToken() async {
    try {
      final token = await _authCache.getAccessToken();
      if (token?.isEmpty ?? true) {
        print('⚠️ [SuppliersRepo] No access token found');
        return {};
      }
      return {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
    } catch (e) {
      print('❌ [SuppliersRepo] Error getting token: $e');
      return {};
    }
  }

  /// Helper: Parse suppliers response từ API
  List<SupplierModel> _parseSuppliersResponse(
    Map<String, dynamic> responseData,
  ) {
    if (responseData['code'] == 1000 && responseData['data'] != null) {
      final List<dynamic> dataList = responseData['data'] as List<dynamic>;
      return dataList
          .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    throw Exception(
      'Invalid response: ${responseData['message'] ?? "Unknown error"}',
    );
  }

  /// Helper: Parse single supplier response
  SupplierModel _parseSupplierResponse(Map<String, dynamic> responseData) {
    if (responseData['code'] == 1000 && responseData['data'] != null) {
      return SupplierModel.fromJson(
        responseData['data'] as Map<String, dynamic>,
      );
    }
    throw Exception(
      'Invalid response: ${responseData['message'] ?? "Unknown error"}',
    );
  }

  /// Helper: Parse paginated response
  PageSupplierResponse _parsePageSupplierResponse(
    Map<String, dynamic> responseData,
  ) {
    if (responseData['code'] == 1000 && responseData['data'] != null) {
      return PageSupplierResponse.fromJson(
        responseData['data'] as Map<String, dynamic>,
      );
    }
    throw Exception(
      'Invalid response: ${responseData['message'] ?? "Unknown error"}',
    );
  }

  @override
  Future<List<SupplierModel>> getAllSuppliers({
    OnSuppliersDataReceived? onDataReceived,
  }) async {
    print('📦 [SuppliersRepo] getAllSuppliers');
    final cacheKey = CacheKey.suppliersAll();

    try {
      // Step 1: Check cache
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print('✅ [SuppliersRepo] Cache HIT');
        final suppliers = cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();
        onDataReceived?.call(suppliers, isFromCache: true);
      }

      // Step 2: Fetch from API
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.suppliersAllLatest,
        headers: headers,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final suppliers = _parseSuppliersResponse(response.data!);

      // Step 3: Save to cache
      await _cacheManager.set(
        cacheKey,
        suppliers.map((s) => s.toJson()).toList(),
        CachePolicy.suppliers,
      );

      // Step 4: Emit if different
      if (cachedData == null ||
          jsonEncode(cachedData) !=
              jsonEncode(suppliers.map((s) => s.toJson()).toList())) {
        onDataReceived?.call(suppliers, isFromCache: false);
      }

      return suppliers;
    } catch (e) {
      print('❌ [SuppliersRepo] getAllSuppliers error: $e');
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );
      if (cachedData != null) {
        return cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      rethrow;
    }
  }

  @override
  Future<List<SupplierModel>> getActiveSuppliers({
    OnSuppliersDataReceived? onDataReceived,
  }) async {
    print('📦 [SuppliersRepo] getActiveSuppliers');
    final cacheKey = CacheKey.suppliers(isActive: true);

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print('✅ [SuppliersRepo] Cache HIT');
        final suppliers = cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();
        onDataReceived?.call(suppliers, isFromCache: true);
      }

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.suppliersActiveLatest,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final suppliers = _parseSuppliersResponse(response.data!);
      await _cacheManager.set(
        cacheKey,
        suppliers.map((s) => s.toJson()).toList(),
        CachePolicy.suppliers,
      );

      if (cachedData == null ||
          jsonEncode(cachedData) !=
              jsonEncode(suppliers.map((s) => s.toJson()).toList())) {
        onDataReceived?.call(suppliers, isFromCache: false);
      }

      return suppliers;
    } catch (e) {
      print('❌ [SuppliersRepo] getActiveSuppliers error: $e');
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );
      if (cachedData != null) {
        return cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      rethrow;
    }
  }

  @override
  Future<List<SupplierModel>> getInactiveSuppliers({
    OnSuppliersDataReceived? onDataReceived,
  }) async {
    print('📦 [SuppliersRepo] getInactiveSuppliers');
    final cacheKey = CacheKey.suppliers(isActive: false);

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        print('✅ [SuppliersRepo] Cache HIT');
        final suppliers = cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();
        onDataReceived?.call(suppliers, isFromCache: true);
      }

      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.suppliersInactiveLatest,
        headers: headers,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final suppliers = _parseSuppliersResponse(response.data!);
      await _cacheManager.set(
        cacheKey,
        suppliers.map((s) => s.toJson()).toList(),
        CachePolicy.suppliers,
      );

      if (cachedData == null ||
          jsonEncode(cachedData) !=
              jsonEncode(suppliers.map((s) => s.toJson()).toList())) {
        onDataReceived?.call(suppliers, isFromCache: false);
      }

      return suppliers;
    } catch (e) {
      print('❌ [SuppliersRepo] getInactiveSuppliers error: $e');
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );
      if (cachedData != null) {
        return cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      rethrow;
    }
  }

  @override
  Future<List<SupplierModel>> getActiveSuppliersForDropdown({
    OnSuppliersDataReceived? onDataReceived,
  }) async {
    print('📦 [SuppliersRepo] getActiveSuppliersForDropdown (size=50)');
    const cacheKey = 'suppliers_dropdown_active';

    try {
      // Step 1: Check cache
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        final cachedSuppliers = cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();
        print(
          '✅ [SuppliersRepo] Dropdown cache hit: ${cachedSuppliers.length} suppliers',
        );
        onDataReceived?.call(cachedSuppliers, isFromCache: true);
      }

      // Step 2: Fetch from API (page=0, size=50)
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        '${ApiEndpoints.suppliersActiveLatestPage}?page=0&size=50',
        headers: headers,
      );

      if (!response.success || response.data == null) {
        throw Exception('Failed to get active suppliers for dropdown');
      }

      // Parse paginated response
      final pageResponse = _parsePageSupplierResponse(response.data!);
      final suppliers = pageResponse.content;

      print(
        '✅ [SuppliersRepo] API returned ${suppliers.length} active suppliers',
      );

      // Step 3: Save to cache
      await _cacheManager.set(
        cacheKey,
        suppliers.map((s) => s.toJson()).toList(),
        CachePolicy.suppliers,
      );

      // Step 4: Emit if different
      if (cachedData == null ||
          jsonEncode(cachedData) !=
              jsonEncode(suppliers.map((s) => s.toJson()).toList())) {
        onDataReceived?.call(suppliers, isFromCache: false);
      }

      return suppliers;
    } catch (e) {
      print('❌ [SuppliersRepo] getActiveSuppliersForDropdown error: $e');

      // Fallback to cache
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );
      if (cachedData != null) {
        return cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      rethrow;
    }
  }

  /// ✅ NEW: Get all suppliers (PUBLIC - no token needed) for dropdown filter
  /// Matches backend endpoint: GET /suppliers/public/all/latest/page?page=0&size=50
  Future<List<SupplierModel>> getAllSuppliersPublic({
    OnSuppliersDataReceived? onDataReceived,
  }) async {
    print(
      '📦 [SuppliersRepo] getAllSuppliersPublic (PUBLIC - no token, size=50)',
    );
    const cacheKey = 'suppliers_public_all_dropdown';

    try {
      // Step 1: Check cache
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        final cachedSuppliers = cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();
        print(
          '✅ [SuppliersRepo] Public cache hit: ${cachedSuppliers.length} suppliers',
        );
        onDataReceived?.call(cachedSuppliers, isFromCache: true);
      }

      // Step 2: Fetch from PUBLIC API (page=0, size=50) - ❌ NO TOKEN REQUIRED
      print(
        '🌐 [SuppliersRepo] Calling PUBLIC endpoint: ${ApiEndpoints.suppliersPublicAllLatestPage}?page=0&size=50',
      );

      final response = await _apiClient.get<Map<String, dynamic>>(
        '${ApiEndpoints.suppliersPublicAllLatestPage}?page=0&size=50',
        // ❌ NO headers with token - call without auth
      );

      if (!response.success || response.data == null) {
        print('⚠️ [SuppliersRepo] PUBLIC API failed: ${response.message}');
        throw Exception('Failed to get public suppliers: ${response.message}');
      }

      // Parse paginated response
      final pageResponse = _parsePageSupplierResponse(response.data!);
      final suppliers = pageResponse.content;

      print(
        '✅ [SuppliersRepo] PUBLIC API returned ${suppliers.length} suppliers',
      );

      // Step 3: Save to cache
      await _cacheManager.set(
        cacheKey,
        suppliers.map((s) => s.toJson()).toList(),
        CachePolicy.suppliers,
      );

      // Step 4: Emit if different
      if (cachedData == null ||
          jsonEncode(cachedData) !=
              jsonEncode(suppliers.map((s) => s.toJson()).toList())) {
        onDataReceived?.call(suppliers, isFromCache: false);
      }

      return suppliers;
    } catch (e) {
      print('❌ [SuppliersRepo] getAllSuppliersPublic error: $e');

      // Fallback to cache
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );
      if (cachedData != null) {
        print('⚠️ [SuppliersRepo] Using cached suppliers due to API error');
        return cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      rethrow;
    }
  }

  @override
  Future<SupplierModel> getSupplierById(String id) async {
    print('📦 [SuppliersRepo] getSupplierById: $id');
    final cacheKey = CacheKey.supplierById(id);

    try {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [SuppliersRepo] Cache HIT');
        return SupplierModel.fromJson(cachedData);
      }

      final headers = await _getHeadersWithToken();
      final endpoint = '${ApiEndpoints.suppliers}/$id/fullinfo';
      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        headers: headers,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final supplier = _parseSupplierResponse(response.data!);
      await _cacheManager.set(
        cacheKey,
        supplier.toJson(),
        CachePolicy.suppliers,
      );
      return supplier;
    } catch (e) {
      print('❌ [SuppliersRepo] getSupplierById error: $e');
      rethrow;
    }
  }

  @override
  Future<SupplierModel> createSupplier(CreateSupplierRequest request) async {
    print('📦 [SuppliersRepo] createSupplier: ${request.name}');
    try {
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.suppliersCreate,
        data: request.toJson(),
        headers: headers,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final supplier = _parseSupplierResponse(response.data!);

      // ✅ Update dropdown cache if supplier is active
      if (supplier.isActive) {
        await _updateDropdownCacheAfterCreate(supplier);
      }

      return supplier;
    } catch (e) {
      print('❌ [SuppliersRepo] createSupplier error: $e');
      rethrow;
    }
  }

  @override
  Future<SupplierModel> updateSupplier(
    String id,
    UpdateSupplierRequest request,
  ) async {
    print('📦 [SuppliersRepo] updateSupplier: $id');
    try {
      final headers = await _getHeadersWithToken();
      final endpoint = '${ApiEndpoints.suppliers}/$id/update';
      final response = await _apiClient.put<Map<String, dynamic>>(
        endpoint,
        data: request.toJson(),
        headers: headers,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final supplier = _parseSupplierResponse(response.data!);

      // ✅ Update detail cache with new data
      final detailCacheKey = CacheKey.supplierById(id);
      await _cacheManager.set(
        detailCacheKey,
        supplier.toJson(),
        CachePolicy.suppliers,
      );
      print('✅ [SuppliersRepo] Updated detail cache for supplier: $id');

      // ✅ Update dropdown cache
      await _updateDropdownCacheAfterUpdate(supplier);

      return supplier;
    } catch (e) {
      print('❌ [SuppliersRepo] updateSupplier error: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteSupplier(String id) async {
    print('📦 [SuppliersRepo] deleteSupplier: $id');
    try {
      final headers = await _getHeadersWithToken();
      final endpoint = '${ApiEndpoints.suppliers}/$id';
      final response = await _apiClient.delete<Map<String, dynamic>>(
        endpoint,
        headers: headers,
      );

      if (!response.success) {
        throw Exception('API Error: ${response.message}');
      }

      //await clearCache();
    } catch (e) {
      print('❌ [SuppliersRepo] deleteSupplier error: $e');
      rethrow;
    }
  }

  @override
  Future<SupplierModel> toggleSupplierStatus(String id, bool isActive) async {
    print('📦 [SuppliersRepo] toggleSupplierStatus: $id -> $isActive');
    try {
      final headers = await _getHeadersWithToken();
      final endpoint = '${ApiEndpoints.suppliers}/$id/active?active=$isActive';
      final response = await _apiClient.put<Map<String, dynamic>>(
        endpoint,
        data: {},
        headers: headers,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      return _parseSupplierResponse(response.data!);
    } catch (e) {
      print('❌ [SuppliersRepo] toggleSupplierStatus error: $e');
      rethrow;
    }
  }

  @override
  Future<PageSupplierResponse> getSuppliersWithCacheFirst({
    required String filter,
    required int page,
    required int size,
    required OnPaginatedSuppliersDataReceived onDataReceived,
  }) async {
    print(
      '📦 [SuppliersRepo] getSuppliersWithCacheFirst - filter: $filter, page: $page, size: $size',
    );
    final cacheKey = 'suppliers_${filter}_p${page}_s$size';

    try {
      // Step 1: Read cache
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [SuppliersRepo] Cache HIT: $cacheKey');
        final cachedPageData = PageSupplierResponse.fromJson(cachedData);
        onDataReceived(cachedPageData, isFromCache: true);
      }

      // Step 2: Fetch from API
      final String endpoint;
      switch (filter) {
        case 'active':
          endpoint =
              '${ApiEndpoints.suppliersActiveLatestPage}?page=$page&size=$size';
          break;
        case 'inactive':
          endpoint =
              '${ApiEndpoints.suppliersInactiveLatestPage}?page=$page&size=$size';
          break;
        case 'all':
        default:
          endpoint =
              '${ApiEndpoints.suppliersAllLatestPage}?page=$page&size=$size';
      }

      print('🌐 [SuppliersRepo] Fetching from API: $endpoint');
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        headers: headers,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final newPageData = _parsePageSupplierResponse(response.data!);

      // Step 3: Compare & save cache
      final String newDataJson = jsonEncode(newPageData.toJson());
      final String? cachedDataJson = cachedData != null
          ? jsonEncode(cachedData)
          : null;

      await _cacheManager.set(
        cacheKey,
        newPageData.toJson(),
        CachePolicy.suppliers,
      );

      // Step 4: Emit if different
      if (cachedDataJson == null || newDataJson != cachedDataJson) {
        print('🔄 [SuppliersRepo] Data changed, emitting new data');
        onDataReceived(newPageData, isFromCache: false);
      }

      return newPageData;
    } catch (e) {
      print('❌ [SuppliersRepo] getSuppliersWithCacheFirst error: $e');
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cachedData != null) {
        return PageSupplierResponse.fromJson(cachedData);
      }
      rethrow;
    }
  }

  @override
  Future<PageSupplierResponse> searchSuppliersWithCacheFirst({
    required String keyword,
    required String filter,
    required int page,
    required int size,
    required OnPaginatedSuppliersDataReceived onDataReceived,
  }) async {
    print(
      '🔍 [SuppliersRepo] searchSuppliersWithCacheFirst - keyword: $keyword, filter: $filter',
    );
    final cacheKey = 'suppliers_search_${keyword}_${filter}_p${page}_s$size';

    try {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        print('✅ [SuppliersRepo] Search Cache HIT');
        final cachedPageData = PageSupplierResponse.fromJson(cachedData);
        onDataReceived(cachedPageData, isFromCache: true);
      }

      final endpoint =
          '${ApiEndpoints.suppliersSearch}?keyword=$keyword&tab=$filter&page=$page&size=$size';
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        headers: headers,
      );

      if (!response.success || response.data == null) {
        throw Exception('API Error: ${response.message}');
      }

      final newPageData = _parsePageSupplierResponse(response.data!);
      final String newDataJson = jsonEncode(newPageData.toJson());
      final String? cachedDataJson = cachedData != null
          ? jsonEncode(cachedData)
          : null;

      await _cacheManager.set(
        cacheKey,
        newPageData.toJson(),
        CachePolicy.suppliers,
      );

      if (cachedDataJson == null || newDataJson != cachedDataJson) {
        onDataReceived(newPageData, isFromCache: false);
      }

      return newPageData;
    } catch (e) {
      print('❌ [SuppliersRepo] searchSuppliersWithCacheFirst error: $e');
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cachedData != null) {
        return PageSupplierResponse.fromJson(cachedData);
      }
      rethrow;
    }
  }

  @override
  Future<void> removeItemFromCache({
    required String filter,
    required String supplierId,
  }) async {
    print(
      '🗑️ [SuppliersRepo] removeItemFromCache - filter: $filter, id: $supplierId',
    );

    // Get all cached keys and filter by pattern
    final allKeys = _cacheManager.getAllCachedKeys();
    final pattern = 'suppliers_${filter}_p';
    final matchingKeys = allKeys
        .where((key) => key.startsWith(pattern))
        .toList();

    print(
      '🗑️ [SuppliersRepo] Found ${matchingKeys.length} cached pages for filter: $filter',
    );

    for (final cacheKey in matchingKeys) {
      try {
        final cachedData = _cacheManager.get<Map<String, dynamic>>(
          cacheKey,
          (data) => data as Map<String, dynamic>,
        );

        if (cachedData != null) {
          final pageResponse = PageSupplierResponse.fromJson(cachedData);
          final itemIndex = pageResponse.content.indexWhere(
            (s) => s.id == supplierId,
          );

          if (itemIndex != -1) {
            print(
              '🎯 [SuppliersRepo] Found supplier in cache: $cacheKey at index $itemIndex',
            );

            final updatedContent = List<SupplierModel>.from(
              pageResponse.content,
            )..removeAt(itemIndex);

            final updatedPageData = pageResponse.copyWith(
              content: updatedContent,
              totalElements: pageResponse.totalElements - 1,
            );

            await _cacheManager.set(
              cacheKey,
              updatedPageData.toJson(),
              CachePolicy.suppliers,
            );
            print('✅ [SuppliersRepo] Removed supplier from cache: $cacheKey');
          }
        }
      } catch (e) {
        print('⚠️ [SuppliersRepo] Error removing from cache $cacheKey: $e');
      }
    }
  }

  @override
  Future<void> updateSupplierInCache({
    required String filter,
    required String supplierId,
    required bool newIsActive,
  }) async {
    print(
      '🔄 [SuppliersRepo] updateSupplierInCache - filter: $filter, id: $supplierId, newIsActive: $newIsActive',
    );

    // Get all cached keys and filter by pattern
    final allKeys = _cacheManager.getAllCachedKeys();
    final pattern = 'suppliers_${filter}_p';
    final matchingKeys = allKeys
        .where((key) => key.startsWith(pattern))
        .toList();

    print(
      '🔄 [SuppliersRepo] Found ${matchingKeys.length} cached pages for filter: $filter',
    );

    for (final cacheKey in matchingKeys) {
      try {
        final cachedData = _cacheManager.get<Map<String, dynamic>>(
          cacheKey,
          (data) => data as Map<String, dynamic>,
        );

        if (cachedData != null) {
          final pageResponse = PageSupplierResponse.fromJson(cachedData);
          final itemIndex = pageResponse.content.indexWhere(
            (s) => s.id == supplierId,
          );

          if (itemIndex != -1) {
            print(
              '🎯 [SuppliersRepo] Found supplier to update in cache: $cacheKey',
            );

            final updatedContent = List<SupplierModel>.from(
              pageResponse.content,
            );
            updatedContent[itemIndex] = updatedContent[itemIndex].copyWith(
              isActive: newIsActive,
            );

            final updatedPageData = pageResponse.copyWith(
              content: updatedContent,
            );

            await _cacheManager.set(
              cacheKey,
              updatedPageData.toJson(),
              CachePolicy.suppliers,
            );
            print(
              '✅ [SuppliersRepo] Updated supplier status in cache: $cacheKey',
            );
          }
        }
      } catch (e) {
        print('⚠️ [SuppliersRepo] Error updating cache $cacheKey: $e');
      }
    }
  }

  @override
  Future<void> clearCache() async {
    print('🗑️ [SuppliersRepo] clearCache - all suppliers cache');
    try {
      await _cacheManager.deleteByPattern('suppliers_');
      print('✅ [SuppliersRepo] All supplier cache cleared');
    } catch (e) {
      print('❌ [SuppliersRepo] clearCache error: $e');
    }
  }

  @override
  Future<void> clearCacheForFilter(String filter) async {
    print('🗑️ [SuppliersRepo] clearCacheForFilter: $filter');
    try {
      await _cacheManager.deleteByPattern('suppliers_$filter');
      print('✅ [SuppliersRepo] Cache cleared for filter: $filter');
    } catch (e) {
      print('❌ [SuppliersRepo] clearCacheForFilter error: $e');
    }
  }

  // ============================================
  // 🔧 HELPER METHODS - Dropdown Cache Management
  // ============================================

  /// Update dropdown cache after creating a new supplier
  Future<void> _updateDropdownCacheAfterCreate(SupplierModel supplier) async {
    const cacheKey = 'suppliers_dropdown_active';

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        final cachedSuppliers = cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();

        // Add new supplier to beginning of list
        cachedSuppliers.insert(0, supplier);

        // Keep only 50 items
        final updatedList = cachedSuppliers.take(50).toList();

        await _cacheManager.set(
          cacheKey,
          updatedList.map((s) => s.toJson()).toList(),
          CachePolicy.suppliers,
        );

        print('✅ [SuppliersRepo] Added new supplier to dropdown cache');
      }
    } catch (e) {
      print(
        '⚠️ [SuppliersRepo] Error updating dropdown cache after create: $e',
      );
    }
  }

  /// Update dropdown cache after updating a supplier
  Future<void> _updateDropdownCacheAfterUpdate(SupplierModel supplier) async {
    const cacheKey = 'suppliers_dropdown_active';

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        final cachedSuppliers = cachedData
            .map((json) => SupplierModel.fromJson(json as Map<String, dynamic>))
            .toList();

        final index = cachedSuppliers.indexWhere((s) => s.id == supplier.id);

        if (index != -1) {
          if (supplier.isActive) {
            // Update existing supplier
            cachedSuppliers[index] = supplier;
            print('✅ [SuppliersRepo] Updated supplier in dropdown cache');
          } else {
            // Remove if changed to inactive
            cachedSuppliers.removeAt(index);
            print(
              '✅ [SuppliersRepo] Removed inactive supplier from dropdown cache',
            );
          }
        } else if (supplier.isActive) {
          // Add if changed from inactive to active
          cachedSuppliers.insert(0, supplier);
          print(
            '✅ [SuppliersRepo] Added newly active supplier to dropdown cache',
          );
        }

        // Keep only 50 items
        final updatedList = cachedSuppliers.take(50).toList();

        await _cacheManager.set(
          cacheKey,
          updatedList.map((s) => s.toJson()).toList(),
          CachePolicy.suppliers,
        );
      }
    } catch (e) {
      print(
        '⚠️ [SuppliersRepo] Error updating dropdown cache after update: $e',
      );
    }
  }

  /// ✅ Update supplier detail cache during status toggle
  Future<void> updateSupplierDetailCache(
    String supplierId,
    bool newIsActive,
  ) async {
    final detailCacheKey = CacheKey.supplierById(supplierId);

    try {
      final cachedData = _cacheManager.get<Map<String, dynamic>>(
        detailCacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        // Update isActive in cached detail
        final updatedData = Map<String, dynamic>.from(cachedData);
        updatedData['is_active'] = newIsActive;

        await _cacheManager.set(
          detailCacheKey,
          updatedData,
          CachePolicy.suppliers,
        );
        print(
          '✅ [SuppliersRepo] Updated detail cache for supplier $supplierId: isActive=$newIsActive',
        );
      }
    } catch (e) {
      print('⚠️ [SuppliersRepo] Error updating detail cache during toggle: $e');
    }
  }

  @override
  Future<void> clearSupplierDetailCache(String supplierId) async {
    final detailCacheKey = CacheKey.supplierById(supplierId);

    try {
      await _cacheManager.delete(detailCacheKey);
      print(
        '🗑️ [SuppliersRepo] Cleared detail cache for supplier: $supplierId',
      );
    } catch (e) {
      print('⚠️ [SuppliersRepo] Error clearing detail cache: $e');
    }
  }
}
