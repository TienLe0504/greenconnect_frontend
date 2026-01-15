import 'dart:async';
import 'dart:convert';

import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';
import 'package:green_connect/BLoCPattern/core/cache/models/cache_key.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/resquest_response/create_category.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/resquest_response/page_categoriess.dart';

///  Categories Repository Implementation
///
/// Quản lý:
/// - CRUD operations cho categories
/// - Cache management (in-memory caching)
/// - API calls (fetch fresh data)
/// - Fallback logic (cache -> network -> error)
///
/// Cache Strategy:
/// 1. UI gọi method -> emit cache data (nếu có) -> fetch network data
/// . Compare new data với cache -> nếu khác thì emit lại
/// 3. Lưu new data vào cache
class CategoriesRepositoryImpl implements CategoriesRepository {
  final ApiClient _apiClient;
  final CacheManager _cacheManager;
  final AuthCacheService _authCache;

  CategoriesRepositoryImpl({
    required ApiClient apiClient,
    CacheManager? cacheManager,
    AuthCacheService? authCache,
  }) : _apiClient = apiClient,
       _cacheManager = cacheManager ?? CacheManager(),
       _authCache = authCache ?? AuthCacheService();

  /// Helper: Lấy headers với Authorization token từ cache
  Future<Map<String, dynamic>> _getHeadersWithToken() async {
    final headers = <String, dynamic>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    try {
      // Lấy token từ cache
      final accessToken = await _authCache.getStoredAccessToken();
      if (accessToken != null && accessToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $accessToken';
        print('[CategoriesRepoImpl] Added Authorization token from cache');
      } else {
        print('[CategoriesRepoImpl] No access token found in cache');
      }
    } catch (e) {
      print('[CategoriesRepoImpl] Error getting access token: $e');
    }

    return headers;
  }

  /// ============================================
  /// Basic Methods (List)
  /// ============================================

  /// Lấy tất cả categories (Admin)
  /// Strategy: Cache first + async network update
  @override
  Future<List<CategoryModel>> getAllCategories({
    OnCategoriesDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.categoriesAll();

    try {
      print('[CategoriesRepoImpl] Loading all categories (admin)');

      // 1️⃣ Kiểm tra cache - nếu có thì emit liền
      final cachedData = await _getCachedCategories(cacheKey);
      if (cachedData != null && cachedData.isNotEmpty) {
        print(
          '[CategoriesRepoImpl] ✅ Found ${cachedData.length} categories in cache',
        );
        print('[CategoriesRepoImpl]  Emitting cached data to Cubit...');
        onDataReceived?.call(cachedData, isFromCache: true);
      }

      // ️⃣ Fetch fresh data từ API (không chặn emit cache)
      print('[CategoriesRepoImpl]  Fetching fresh data from API...');
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.categoriesAdminAll,
      );

      // Check if API response is successful
      if (!response.success || response.data == null) {
        throw Exception('API error: ${response.message}');
      }

      final categories = _parseCategoriesResponse(response.data!);

      // 3️⃣ Compare & update cache nếu khác
      if (cachedData == null || !_isSameList(cachedData, categories)) {
        print(
          '[CategoriesRepoImpl]  Data changed, updating cache and emitting...',
        );
        // Save as JSON to avoid storing complex objects in Hive
        await _cacheManager.set(
          cacheKey,
          categories.map((e) => e.toJson()).toList(),
          CachePolicy.categories,
        );
        // Emit lại nếu data mới khác
        onDataReceived?.call(categories, isFromCache: false);
      } else {
        print(
          '[CategoriesRepoImpl] ✅ API data matches cache - no update needed',
        );
      }

      return categories;
    } catch (e) {
      print('[CategoriesRepoImpl] Error loading all categories: $e');

      // Fallback to cache
      final fallback = await _getCachedCategories(cacheKey);
      if (fallback != null) {
        print('[CategoriesRepoImpl]  Using cached data as fallback');
        onDataReceived?.call(fallback, isFromCache: true);
        return fallback;
      }

      rethrow;
    }
  }

  /// Lấy categories đang hoạt động (Public)
  @override
  Future<List<CategoryModel>> getActiveCategories({
    OnCategoriesDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.categories(isActive: true);

    try {
      print('[CategoriesRepoImpl] Loading active categories');

      // 1️⃣ Emit cached data nếu có
      final cachedData = await _getCachedCategories(cacheKey);
      if (cachedData != null && cachedData.isNotEmpty) {
        print(
          '[CategoriesRepoImpl] ✅ Found ${cachedData.length} active categories in cache',
        );
        onDataReceived?.call(cachedData, isFromCache: true);
      }

      // ️⃣ Fetch from API
      print('[CategoriesRepoImpl]  Fetching active categories from API...');
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.activeCategories,
      );

      if (!response.success || response.data == null) {
        throw Exception('API error: ${response.message}');
      }

      final categories = _parseCategoriesResponse(response.data!);

      // 3️⃣ Update cache if different
      if (cachedData == null || !_isSameList(cachedData, categories)) {
        print(
          '[CategoriesRepoImpl]  Active categories data changed, updating cache',
        );
        // Save as JSON list to avoid Hive storing complex model objects
        await _cacheManager.set(
          cacheKey,
          categories.map((e) => e.toJson()).toList(),
          CachePolicy.categories,
        );
        onDataReceived?.call(categories, isFromCache: false);
      } else {
        print('[CategoriesRepoImpl] API data matches cache - no update');
      }

      return categories;
    } catch (e) {
      print('[CategoriesRepoImpl] Error loading active categories: $e');

      final fallback = await _getCachedCategories(cacheKey);
      if (fallback != null) {
        onDataReceived?.call(fallback, isFromCache: true);
        return fallback;
      }

      rethrow;
    }
  }

  /// Lấy categories không hoạt động (Admin)
  @override
  Future<List<CategoryModel>> getInactiveCategories({
    OnCategoriesDataReceived? onDataReceived,
  }) async {
    final cacheKey = CacheKey.categories(isActive: false);

    try {
      print('[CategoriesRepoImpl] Loading inactive categories');

      // 1️⃣ Emit cached data nếu có
      final cachedData = await _getCachedCategories(cacheKey);
      if (cachedData != null && cachedData.isNotEmpty) {
        print(
          '[CategoriesRepoImpl] ✅ Found ${cachedData.length} inactive categories in cache',
        );
        onDataReceived?.call(cachedData, isFromCache: true);
      }

      // ️⃣ Fetch from API
      print('[CategoriesRepoImpl]  Fetching inactive categories from API...');
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.categoriesAdminInactive,
      );

      if (!response.success || response.data == null) {
        throw Exception('API error: ${response.message}');
      }

      final categories = _parseCategoriesResponse(response.data!);

      // 3️⃣ Update cache if different
      if (cachedData == null || !_isSameList(cachedData, categories)) {
        print('[CategoriesRepoImpl] Inactive categories data changed');
        // Save as JSON list to avoid Hive storing complex model objects
        await _cacheManager.set(
          cacheKey,
          categories.map((e) => e.toJson()).toList(),
          CachePolicy.categories,
        );
        onDataReceived?.call(categories, isFromCache: false);
      } else {
        print('[CategoriesRepoImpl] API data matches cache - no update');
      }

      return categories;
    } catch (e) {
      print('[CategoriesRepoImpl] Error loading inactive categories: $e');

      final fallback = await _getCachedCategories(cacheKey);
      if (fallback != null) {
        onDataReceived?.call(fallback, isFromCache: true);
        return fallback;
      }

      rethrow;
    }
  }

  /// 🎯 Lấy tất cả active categories (size=50) cho dropdown - SWR
  @override
  Future<List<CategoryModel>> getActiveCategoriesForDropdown({
    OnCategoriesDataReceived? onDataReceived,
  }) async {
    print('📦 [CategoriesRepo] getActiveCategoriesForDropdown (size=50)');
    const cacheKey = 'categories_dropdown_active';

    try {
      // Step 1: Check cache
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        final cachedCategories = cachedData
            .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
            .toList();
        print(
          '✅ [CategoriesRepo] Dropdown cache hit: ${cachedCategories.length} categories',
        );
        onDataReceived?.call(cachedCategories, isFromCache: true);
      }

      // Step 2: Fetch from API (page=0, size=50)
      final headers = await _getHeadersWithToken();
      final response = await _apiClient.get<Map<String, dynamic>>(
        '${ApiEndpoints.activeCategoriesPage}?page=0&size=50',
        headers: headers,
      );

      if (!response.success || response.data == null) {
        throw Exception('Failed to get active categories for dropdown');
      }

      // Parse paginated response
      final pageResponse = PageCategoryResponse.fromJson(
        response.data!['data'],
      );
      final categories = pageResponse.content;

      print(
        '✅ [CategoriesRepo] API returned ${categories.length} active categories',
      );

      // Step 3: Save to cache
      await _cacheManager.set(
        cacheKey,
        categories.map((c) => c.toJson()).toList(),
        CachePolicy.categories,
      );

      // Step 4: Emit if different
      if (cachedData == null ||
          jsonEncode(cachedData) !=
              jsonEncode(categories.map((c) => c.toJson()).toList())) {
        onDataReceived?.call(categories, isFromCache: false);
      }

      return categories;
    } catch (e) {
      print('❌ [CategoriesRepo] getActiveCategoriesForDropdown error: $e');

      // Fallback to cache
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );
      if (cachedData != null) {
        return cachedData
            .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      rethrow;
    }
  }

  /// Lấy chi tiết 1 category theo ID
  @override
  Future<CategoryModel> getCategoryById(String id) async {
    final cacheKey = CacheKey.categoryById(id);

    try {
      print('[CategoriesRepoImpl] Loading category: $id');

      final cachedData = await _getCachedCategory(cacheKey);

      // Fetch from API
      final endpoint = ApiEndpoints.categoriesAdminById.replaceFirst(
        '{categoryId}',
        id,
      );
      final response = await _apiClient.get<Map<String, dynamic>>(endpoint);

      if (!response.success || response.data == null) {
        throw Exception('API error: ${response.message}');
      }

      final category = _parseSingleCategoryResponse(response.data!);

      // Update cache if different
      if (cachedData == null || cachedData != category) {
        // Store as JSON map to avoid storing CategoryModel instance directly
        await _cacheManager.set(
          cacheKey,
          category.toJson(),
          CachePolicy.categories,
        );
      }

      return category;
    } catch (e) {
      print('[CategoriesRepoImpl] Error loading category $id: $e');

      final cached = await _getCachedCategory(cacheKey);
      if (cached != null) {
        return cached;
      }

      rethrow;
    }
  }

  /// ============================================
  /// CRUD Operations
  /// ============================================

  /// Tạo category mới
  @override
  Future<CategoryModel> createCategory(CreateCategoryRequest request) async {
    try {
      print('[CategoriesRepoImpl] Creating category: ${request.name}');

      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.categoriesCreateAdmin,
        data: request.toJson(),
      );

      if (!response.success || response.data == null) {
        throw Exception('API error: ${response.message}');
      }

      final category = _parseSingleCategoryResponse(response.data!);

      print('[CategoriesRepoImpl] Category created: ${category.id}');

      // 🎯 Update dropdown cache after create
      if (category.isActive) {
        await _updateDropdownCacheAfterCreate(category);
      }

      //  Clear all category cache để reload
      //await _clearCategoriesCache();

      return category;
    } catch (e) {
      print('[CategoriesRepoImpl] Error creating category: $e');
      rethrow;
    }
  }

  /// Cập nhật category
  @override
  Future<CategoryModel> updateCategory(
    String categoryId,
    UpdateCategoryRequest request,
  ) async {
    try {
      print('[CategoriesRepoImpl] Updating category: $categoryId');

      final endpoint = ApiEndpoints.categoriesUpdateAdmin.replaceFirst(
        '{categoryId}',
        categoryId,
      );
      final response = await _apiClient.put<Map<String, dynamic>>(
        endpoint,
        data: request.toJson(),
      );

      if (!response.success || response.data == null) {
        throw Exception('API error: ${response.message}');
      }

      final category = _parseSingleCategoryResponse(response.data!);

      print('[CategoriesRepoImpl] Category updated: ${category.id}');

      // 🎯 Update dropdown cache after update
      await _updateDropdownCacheAfterUpdate(category);

      // Update single category cache (store JSON map)
      await _cacheManager.set(
        CacheKey.categoryById(categoryId),
        category.toJson(),
        CachePolicy.categories,
      );

      // Clear list caches
      //await _clearCategoriesListCache();

      return category;
    } catch (e) {
      print('[CategoriesRepoImpl] Error updating category: $e');
      rethrow;
    }
  }

  /// Xóa category
  @override
  Future<void> deleteCategory(String id) async {
    try {
      print('[CategoriesRepoImpl] Deleting category: $id');

      final endpoint = ApiEndpoints.categoriesAdminById.replaceFirst(
        '{categoryId}',
        id,
      );
      final response = await _apiClient.delete<Map<String, dynamic>>(endpoint);

      if (!response.success) {
        throw Exception('API error: ${response.message}');
      }

      print('[CategoriesRepoImpl] Category deleted: $id');

      // Clear all category cache
      //await _clearCategoriesCache();
    } catch (e) {
      print('[CategoriesRepoImpl] Error deleting category: $e');
      rethrow;
    }
  }

  /// Toggle category status (active/inactive)
  @override
  Future<CategoryModel> toggleCategoryStatus(String id) async {
    try {
      print('[CategoriesRepoImpl] Toggling category status: $id');

      final currentCategory = await getCategoryById(id);
      final request = UpdateCategoryRequest(
        name: currentCategory.name,
        description: currentCategory.description,
        imageUrl: currentCategory.imageUrl,
        displayOrder: currentCategory.displayOrder,
        isActive: !currentCategory.isActive,
      );

      return await updateCategory(id, request);
    } catch (e) {
      print('[CategoriesRepoImpl] Error toggling category status: $e');
      rethrow;
    }
  }

  /// ============================================
  /// Paginated Methods - SWR Pattern
  /// ============================================

  /// 🎯 SWR (Stale-While-Revalidate) - HÀM TỔNG QUÁT DUY NHẤT
  ///
  /// Flow chuẩn SWR:
  /// 1. Check cache → Nếu có → emit ngay (isFromCache=true) - UI instant
  /// 2. Background gọi API → Lấy data mới từ server
  /// 3. So sánh cache vs API data:
  ///    - Nếu khác → Update cache + emit lại (isFromCache=false) - UI refresh
  ///    - Nếu giống → Không emit (tránh re-render không cần thiết)
  /// 4. Return data cuối cùng (từ API)
  ///
  /// ✅ Dùng cho: List page, Add→Back, Edit→Back, Tab switching, F5 refresh
  /// ✅ THAY THẾ: getAllCategoriesPaginated, getActiveCategoriesPaginated, getInactiveCategoriesPaginated
  @override
  Future<PageCategoryResponse> getCategoriesWithCacheFirst({
    required String filter,
    required int page,
    required int size,
    required OnPaginatedCategoriesDataReceived onDataReceived,
  }) async {
    print('[SWR] 🎯 Start: filter=$filter, page=$page, size=$size');

    // 🔹 STEP 1: Đọc cache trước (Stale)
    final cacheKey = 'categories_paginated_${filter}_${page}_$size';
    PageCategoryResponse? cachedData;

    try {
      final cachedJson = await _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedJson != null) {
        cachedData = PageCategoryResponse.fromJson(cachedJson);
        print('[SWR] ✅ Cache HIT: ${cachedData.content.length} items');

        // 🚀 Emit cache NGAY (UI hiển thị instant - "Stale")
        onDataReceived(cachedData, isFromCache: true);
      } else {
        print('[SWR] ❌ Cache MISS → UI sẽ hiển thị skeleton');
      }
    } catch (e) {
      print('[SWR] ⚠️ Cache read error: $e');
      cachedData = null;
    }

    // 🔹 STEP 2: Background API call (Revalidate)
    try {
      print('[SWR] 🌐 Calling API in background...');

      final headers = await _getHeadersWithToken();
      String endpoint;

      // 📌 IF-ELSE để chọn endpoint theo filter
      if (filter == 'all') {
        endpoint = ApiEndpoints.categoriesAdminAllPage;
      } else if (filter == 'active') {
        endpoint = ApiEndpoints.activeCategoriesPage;
      } else if (filter == 'inactive') {
        endpoint = ApiEndpoints.categoriesAdminInactivePage;
      } else {
        throw Exception(
          'Unknown filter: $filter (allowed: all, active, inactive)',
        );
      }

      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: {'page': page, 'size': size},
        headers: headers,
      );

      if (response.data == null) {
        throw Exception('API returned null data');
      }

      // ✅ Parse response: API trả về {code, message, data: {content, page, ...}}
      final responseData = response.data!;

      // Extract "data" field (chứa paginated data thực sự)
      final paginatedData = responseData['data'] as Map<String, dynamic>?;
      if (paginatedData == null) {
        throw Exception('API response missing "data" field');
      }

      // Parse PageCategoryResponse từ "data" field
      final freshData = PageCategoryResponse.fromJson(paginatedData);
      print(
        '[SWR] ✅ API success: ${freshData.content.length} items, total: ${freshData.totalElements}',
      );

      // 🔹 STEP 3: So sánh cache vs API data
      final isDifferent =
          cachedData == null || !_isSamePage(cachedData, freshData);

      if (isDifferent) {
        print('[SWR] 🔄 Data CHANGED → Update cache + Emit UI refresh');

        // 💾 Lưu vào cache
        await _cacheManager.set(
          cacheKey,
          freshData.toJson(),
          CachePolicy.categories,
        );

        // 🚀 Emit fresh data (UI sẽ refresh) - chỉ khi data thực sự khác
        onDataReceived(freshData, isFromCache: false);
      } else {
        print('[SWR] ✅ Data SAME → No UI update (avoid unnecessary re-render)');
      }

      return freshData;
    } catch (e) {
      print('[SWR] ❌ API error: $e');

      // 🛡️ Fallback: Nếu có cache thì return cache (user vẫn thấy data cũ)
      if (cachedData != null) {
        print('[SWR] 🛡️ Using cached data as fallback');
        return cachedData;
      }

      // Không có cache → throw error
      rethrow;
    }
  }

  @override
  Future<PageCategoryResponse> searchCategoriesWithCacheFirst({
    required String keyword,
    required String filter,
    required int page,
    required int size,
    required OnPaginatedCategoriesDataReceived onDataReceived,
  }) async {
    print(
      '[SWR Search] 🎯 Start: keyword="$keyword", filter=$filter, page=$page, size=$size',
    );

    // 🔹 STEP 1: Đọc cache trước (với keyword trong cache key)
    final cacheKey = 'categories_search_${keyword}_${filter}_p${page}_s$size';
    PageCategoryResponse? cachedData;

    try {
      final cachedJson = _cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedJson != null) {
        cachedData = PageCategoryResponse.fromJson(cachedJson);
        print('[SWR Search] ✅ Cache HIT: ${cachedData.content.length} items');

        // 🚀 Emit cache NGAY (UI hiển thị instant)
        onDataReceived(cachedData, isFromCache: true);
      } else {
        print('[SWR Search] ❌ Cache MISS → UI sẽ hiển thị skeleton');
      }
    } catch (e) {
      print('[SWR Search] ⚠️ Cache read error: $e');
      cachedData = null;
    }

    // 🔹 STEP 2: Background API call
    try {
      print('[SWR Search] 🌐 Calling search API in background...');

      final headers = await _getHeadersWithToken();
      final endpoint = ApiEndpoints.categoriesSearch;

      final response = await _apiClient.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: {
          'keyword': keyword,
          'tab': filter,
          'page': page,
          'size': size,
        },
        headers: headers,
      );

      if (response.data == null) {
        throw Exception('Search API returned null data');
      }

      // Extract "data" field
      final responseData = response.data!;
      final paginatedData = responseData['data'] as Map<String, dynamic>?;
      if (paginatedData == null) {
        throw Exception('Search API response missing "data" field');
      }

      final freshData = PageCategoryResponse.fromJson(paginatedData);
      print(
        '[SWR Search] ✅ API success: ${freshData.content.length} items, total: ${freshData.totalElements}',
      );

      // 🔹 STEP 3: So sánh cache vs API data
      final isDifferent =
          cachedData == null || !_isSamePage(cachedData, freshData);

      if (isDifferent) {
        print('[SWR Search] 🔄 Data CHANGED → Update cache + Emit UI refresh');

        // 💾 Lưu vào cache
        await _cacheManager.set(
          cacheKey,
          freshData.toJson(),
          CachePolicy.categories,
        );

        // 🚀 Emit fresh data
        onDataReceived(freshData, isFromCache: false);
      } else {
        print('[SWR Search] ✅ Data SAME → No UI update');
      }

      return freshData;
    } catch (e) {
      print('[SWR Search] ❌ API error: $e');

      // 🛡️ Fallback
      if (cachedData != null) {
        print('[SWR Search] 🛡️ Using cached data as fallback');
        return cachedData;
      }

      rethrow;
    }
  }

  /// ============================================
  /// Helper Methods
  /// ============================================

  /// Parse single category from API response
  CategoryModel _parseSingleCategoryResponse(Map<String, dynamic> response) {
    try {
      if (response.containsKey('data') &&
          response['data'] is Map<String, dynamic>) {
        return CategoryModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      if (response.containsKey('id')) {
        return CategoryModel.fromJson(response);
      }
      throw Exception('Cannot find category data in response');
    } catch (e) {
      print('[CategoriesRepoImpl] Parse error: $e');
      throw Exception('Invalid category response format: $e');
    }
  }

  /// Parse list of categories from API response
  List<CategoryModel> _parseCategoriesResponse(Map<String, dynamic> response) {
    try {
      if (response.containsKey('data') && response['data'] is List) {
        final data = response['data'] as List;
        return data
            .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (response.containsKey('content') && response['content'] is List) {
        final content = response['content'] as List;
        return content
            .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Cannot find categories list in response');
    } catch (e) {
      print('[CategoriesRepoImpl] Parse error: $e');
      throw Exception('Invalid categories response format: $e');
    }
  }

  /// Get cached categories list
  Future<List<CategoryModel>?> _getCachedCategories(String cacheKey) async {
    try {
      final cached = _cacheManager.get<List<CategoryModel>>(cacheKey, (json) {
        if (json is List) {
          return json
              .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        return [];
      });
      return cached;
    } catch (e) {
      print('[CategoriesRepoImpl] Error reading cache: $e');
    }
    return null;
  }

  /// Get cached single category
  Future<CategoryModel?> _getCachedCategory(String cacheKey) async {
    try {
      final cached = _cacheManager.get<CategoryModel>(
        cacheKey,
        (json) => CategoryModel.fromJson(json as Map<String, dynamic>),
      );
      return cached;
    } catch (e) {
      print('[CategoriesRepoImpl] Error reading category cache: $e');
    }
    return null;
  }

  /// Compare two category lists
  bool _isSameList(List<CategoryModel> list1, List<CategoryModel> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i] != list2[i]) return false;
    }
    return true;
  }

  /// Compare two paginated responses
  bool _isSamePage(PageCategoryResponse page1, PageCategoryResponse page2) {
    if (page1.page != page2.page ||
        page1.size != page2.size ||
        page1.totalElements != page2.totalElements ||
        page1.totalPages != page2.totalPages) {
      return false;
    }
    return _isSameList(page1.content, page2.content);
  }

  /// Clear all category cache
  Future<void> _clearCategoriesCache() async {
    try {
      final pattern = CacheKey.categoriesPattern();
      await _cacheManager.deleteByPattern(pattern);
      print('[CategoriesRepoImpl] Cleared all category cache');
    } catch (e) {
      print('[CategoriesRepoImpl] Error clearing cache: $e');
    }
  }

  /// Clear category list cache
  // ========================================================================
  // 🎯 DROPDOWN CACHE HELPERS
  // ========================================================================

  /// Update dropdown cache after creating a new category
  Future<void> _updateDropdownCacheAfterCreate(
    CategoryModel newCategory,
  ) async {
    const cacheKey = 'categories_dropdown_active';
    print(
      '🔄 [CategoriesRepo] Updating dropdown cache after create: ${newCategory.id}',
    );

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        // Add to cache (keep max 50 items)
        final updatedList = [newCategory.toJson(), ...cachedData];

        // Keep only first 50 items
        final limitedList = updatedList.take(50).toList();

        await _cacheManager.set(cacheKey, limitedList, CachePolicy.categories);
        print('✅ [CategoriesRepo] Added new category to dropdown cache');
      }
    } catch (e) {
      print('⚠️ [CategoriesRepo] Error updating dropdown cache: $e');
    }
  }

  /// Update dropdown cache after updating a category
  Future<void> _updateDropdownCacheAfterUpdate(
    CategoryModel updatedCategory,
  ) async {
    const cacheKey = 'categories_dropdown_active';
    print(
      '🔄 [CategoriesRepo] Updating dropdown cache after update: ${updatedCategory.id}',
    );

    try {
      final cachedData = _cacheManager.get<List<dynamic>>(
        cacheKey,
        (data) => data as List<dynamic>,
      );

      if (cachedData != null) {
        // Remove old version
        final filteredList = cachedData.where((json) {
          final category = CategoryModel.fromJson(json as Map<String, dynamic>);
          return category.id != updatedCategory.id;
        }).toList();

        List<dynamic> updatedList;
        if (updatedCategory.isActive) {
          // Add back if still active
          updatedList = [updatedCategory.toJson(), ...filteredList];
        } else {
          // Remove from dropdown if no longer active
          updatedList = filteredList;
        }

        // Keep only first 50 items
        final limitedList = updatedList.take(50).toList();

        await _cacheManager.set(cacheKey, limitedList, CachePolicy.categories);
        print(
          '✅ [CategoriesRepo] Updated category in dropdown cache (isActive: ${updatedCategory.isActive})',
        );
      }
    } catch (e) {
      print('⚠️ [CategoriesRepo] Error updating dropdown cache: $e');
    }
  }

  // ========================================================================
  // HELPER METHODS
  // ========================================================================

  Future<void> _clearCategoriesListCache() async {
    try {
      await _cacheManager.delete(CacheKey.categoriesAll());
      await _cacheManager.delete(CacheKey.categories(isActive: true));
      await _cacheManager.delete(CacheKey.categories(isActive: false));
      print('[CategoriesRepoImpl] Cleared category list cache');
    } catch (e) {
      print('[CategoriesRepoImpl] Error clearing list cache: $e');
    }
  }

  @override
  Future<void> clearCategoryCache() async {
    await _clearCategoriesCache();
  }

  /// Clear cache của một filter cụ thể (all pages)
  Future<void> clearCacheByFilter(String filter) async {
    try {
      // Clear tất cả pages của filter này
      // Pattern: categories_paginated_{filter}_*
      final pattern = 'categories_paginated_${filter}_*';
      await _cacheManager.deleteByPattern(pattern);
      print('[CategoriesRepoImpl] Cleared cache for filter: $filter');
    } catch (e) {
      print('[CategoriesRepoImpl] Error clearing cache for filter $filter: $e');
    }
  }

  @override
  Future<void> removeItemFromCache({
    required String filter,
    required String categoryId,
  }) async {
    try {
      print(
        '[CategoriesRepoImpl] Removing item $categoryId from cache filter: $filter (all pages)',
      );

      // Get all cached keys and filter by pattern
      final allKeys = _cacheManager.getAllCachedKeys();
      final pattern = 'categories_${filter}_p';
      final matchingKeys = allKeys
          .where((key) => key.startsWith(pattern))
          .toList();

      print(
        '[CategoriesRepoImpl] Found ${matchingKeys.length} cached pages for filter: $filter',
      );

      for (final cacheKey in matchingKeys) {
        // Read cache
        final cachedData = _cacheManager.get<Map<String, dynamic>>(
          cacheKey,
          (data) => data as Map<String, dynamic>,
        );

        if (cachedData != null) {
          // Parse page data
          final pageResponse = PageCategoryResponse.fromJson(cachedData);

          // Find and remove item by ID
          final itemIndex = pageResponse.content.indexWhere(
            (c) => c.id == categoryId,
          );

          if (itemIndex != -1) {
            // Extract page and size from cache key
            // Format: categories_{filter}_p{page}_s{size}
            final regex = RegExp(r'_p(\d+)_s(\d+)');
            final match = regex.firstMatch(cacheKey);
            final page = match != null ? int.parse(match.group(1)!) : 0;
            final size = match != null ? int.parse(match.group(2)!) : 10;

            print(
              '[CategoriesRepoImpl] ✅ FOUND item "$categoryId" in cache key: $cacheKey - removing...',
            );

            // Remove item from list
            final updatedCategories = List<CategoryModel>.from(
              pageResponse.content,
            );
            updatedCategories.removeAt(itemIndex);

            // Update cache with removed item
            final updatedTotalElements = pageResponse.totalElements - 1;
            final updatedTotalPages = (updatedTotalElements / size).ceil();

            final updatedPageJson = {
              'content': updatedCategories.map((c) => c.toJson()).toList(),
              'page': page,
              'size': size,
              'totalElements': updatedTotalElements,
              'totalPages': updatedTotalPages,
            };

            await _cacheManager.set(
              cacheKey,
              updatedPageJson,
              CachePolicy.categories,
            );

            print(
              '[CategoriesRepoImpl] ✅ REMOVED item from cache - '
              'remaining items: ${updatedCategories.length}, '
              'totalElements: $updatedTotalElements',
            );
          }
        }
      }

      print('[CategoriesRepoImpl] Finished removing item from all cache pages');
    } catch (e) {
      print('[CategoriesRepoImpl] Error removing item from cache: $e');
    }
  }

  @override
  Future<void> updateCategoryInCache({
    required String filter,
    required int page,
    required int size,
    required int totalElements,
    required List<CategoryModel> updatedCategories,
  }) async {
    final cacheKey = 'categories_${filter}_p${page}_s$size';
    final totalPages = (totalElements / size).ceil();

    final pageJson = {
      'content': updatedCategories.map((c) => c.toJson()).toList(),
      'page': page,
      'size': size,
      'totalElements': totalElements,
      'totalPages': totalPages,
    };

    await _cacheManager.set(cacheKey, pageJson, CachePolicy.categories);
  }

  /// ============================================
  /// 🎯 Sidebar Active Categories (PUBLIC - no auth)
  /// ============================================

  @override
  Future<PageCategoryResponse> getSidebarActiveCategories({
    required int page,
    required int size,
    required OnPaginatedCategoriesDataReceived onDataReceived,
  }) async {
    print('[SWR] 🎯 Sidebar Active Categories: page=$page, size=$size');

    // 🔹 STEP 1: Đọc cache trước (Stale)
    final cacheKey = 'categories_sidebar_active_p${page}_s$size';
    PageCategoryResponse? cachedData;

    try {
      final cached = await _cacheManager.get(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );
      if (cached != null) {
        cachedData = PageCategoryResponse.fromJson(cached);
        print(
          '[SWR] ✅ Cache hit (sidebar): ${cachedData.content.length} items',
        );
        onDataReceived(cachedData, isFromCache: true);
      } else {
        print('[SWR] ❌ Cache miss (sidebar)');
      }
    } catch (e) {
      print('[SWR] ⚠️ Cache read error (sidebar): $e');
    }

    // 🔹 STEP 2: Background API call (Revalidate) - PUBLIC endpoint
    try {
      print('[SWR] 🌐 API call (sidebar - public endpoint)...');

      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.categoriesCustomerActiveLatestPage,
        queryParameters: {'page': page, 'size': size},
        // ✅ NO HEADERS - public endpoint
      );

      if (!response.success || response.data == null) {
        print('[SWR] ❌ API failed (sidebar): ${response.message}');
        if (cachedData != null) return cachedData;
        throw Exception(
          response.message ?? 'Failed to load sidebar categories',
        );
      }

      // 🎯 Extract "data" field from wrapped response {code, message, data}
      final responseData = response.data!;
      final paginatedData = responseData['data'] as Map<String, dynamic>?;
      if (paginatedData == null) {
        print('[SWR] ❌ Missing "data" field in response');
        throw Exception('Invalid response format: missing "data" field');
      }

      // Parse paginated response
      final freshData = PageCategoryResponse.fromJson(paginatedData);
      print('[SWR] ✅ API success (sidebar): ${freshData.content.length} items');

      // 🔹 STEP 3: Compare & update cache
      if (cachedData == null || !_isSamePage(cachedData, freshData)) {
        print('[SWR] 🔄 Data changed (sidebar) → Update cache + emit fresh');
        // ✅ SWR pattern: Cache indefinitely, revalidate on next load
        // Policy không enforce TTL vì SWR tự động revalidate
        await _cacheManager.set(
          cacheKey,
          paginatedData, // ✅ Cache the extracted paginated data, not wrapper
          CachePolicy.categories, // Metadata only, not enforced
        );
        onDataReceived(freshData, isFromCache: false);
      } else {
        print('[SWR] ✅ Data unchanged (sidebar) → No re-emit');
      }

      return freshData;
    } catch (e) {
      print('[SWR] ❌ API error (sidebar): $e');
      if (cachedData != null) {
        print('[SWR] 🔄 Fallback to cache (sidebar)');
        return cachedData;
      }
      rethrow;
    }
  }
}
