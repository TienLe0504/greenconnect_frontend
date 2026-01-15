import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_endpoints.dart';
import 'package:green_connect/BLoCPattern/core/repositories/base_repository.dart';
import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart';
import 'package:green_connect/BLoCPattern/core/requests/create_review_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/create_shop_reply_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/admin_review/admin_review_search_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/admin_review/admin_review_response.dart'
    as admin;
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';

/// 🔄 Callback type cho SWR Pattern - Admin Review Search
typedef OnAdminReviewDataReceived =
    void Function(
      admin.AdminReviewPageResponse pageData, {
      required bool isFromCache,
    });

/// 🏪 Product Review Repository
///
/// Repository quản lý đánh giá sản phẩm
class ProductReviewRepository extends BaseRepository {
  ProductReviewRepository({ApiClient? apiClient, CacheManager? cacheManager})
    : super(apiClient: apiClient, cacheManager: cacheManager);

  /// ✅ Tạo đánh giá mới cho sản phẩm
  /// POST /reviews/create/{productId}
  Future<ProductReviewResponse> createReview({
    required String productId,
    required CreateReviewRequest request,
  }) async {
    final response = await apiClient.post<ProductReviewResponse>(
      '/reviews/create/$productId',
      data: request.toJson(),
      fromJson: (json) {
        // Backend trả về: { success: true, data: {...}, message: "..." }
        final data = json['data'];
        return ProductReviewResponse.fromJson(data);
      },
    );

    if (!response.success || response.data == null) {
      throw Exception(response.message ?? 'Tạo đánh giá thất bại');
    }

    return response.data!;
  }

  /// 💬 Shop phản hồi đánh giá
  /// POST /reviews/reply/{reviewId}
  Future<ProductReviewResponse> createShopReply({
    required String reviewId,
    required CreateShopReplyRequest request,
  }) async {
    final response = await apiClient.post<ProductReviewResponse>(
      '/reviews/reply/$reviewId',
      data: request.toJson(),
      fromJson: (json) {
        final data = json['data'];
        return ProductReviewResponse.fromJson(data);
      },
    );

    if (!response.success || response.data == null) {
      throw Exception(response.message ?? 'Phản hồi đánh giá thất bại');
    }

    return response.data!;
  }

  /// 📋 Lấy danh sách đánh giá của sản phẩm (basic)
  /// GET /reviews/getReviews/{productId}
  Future<PageResponse<ProductReviewResponse>> getReviewsByProduct({
    required String productId,
    int page = 0,
    int size = 10,
  }) async {
    final response = await apiClient.get<PageResponse<ProductReviewResponse>>(
      '/reviews/getReviews/$productId',
      queryParameters: {'page': page, 'size': size},
      fromJson: (json) {
        final data = json['data'];
        return PageResponse<ProductReviewResponse>.fromJson(
          data,
          (item) => ProductReviewResponse.fromJson(item),
        );
      },
    );

    if (!response.success || response.data == null) {
      throw Exception(response.message ?? 'Lấy danh sách đánh giá thất bại');
    }

    return response.data!;
  }

  /// 🔍 Lấy danh sách đánh giá với bộ lọc nâng cao
  /// GET /reviews/filter/{productId}
  ///
  /// @param rating Lọc theo số sao (1-5), null = tất cả
  /// @param hasComment true = chỉ reviews có bình luận, false/null = tất cả
  /// @param hasMedia true = chỉ reviews có ảnh/video, false/null = tất cả
  /// @param sortBy "rating_asc" | "rating_desc" | null (mặc định mới nhất)
  Future<PageResponse<ProductReviewResponse>> getReviewsWithFilter({
    required String productId,
    int? rating,
    bool? hasComment,
    bool? hasMedia,
    String? sortBy, // "rating_asc", "rating_desc", or null
    int page = 0,
    int size = 10,
  }) async {
    // Build query parameters
    final Map<String, dynamic> queryParams = {'page': page, 'size': size};

    if (rating != null && rating >= 1 && rating <= 5) {
      queryParams['rating'] = rating;
    }

    if (hasComment != null) {
      queryParams['hasComment'] = hasComment;
    }

    if (hasMedia != null) {
      queryParams['hasMedia'] = hasMedia;
    }

    // ✅ Đảm bảo mapping đúng với backend
    // Backend nhận: "rating_asc", "rating_desc", hoặc null
    if (sortBy != null && sortBy.isNotEmpty) {
      queryParams['sortBy'] = sortBy; // Truyền thẳng giá trị từ UI
    }

    final response = await apiClient.get<PageResponse<ProductReviewResponse>>(
      '/reviews/filter/$productId',
      queryParameters: queryParams,
      fromJson: (json) {
        final data = json['data'];
        return PageResponse<ProductReviewResponse>.fromJson(
          data,
          (item) => ProductReviewResponse.fromJson(item),
        );
      },
    );

    if (!response.success || response.data == null) {
      throw Exception(response.message ?? 'Lọc đánh giá thất bại');
    }

    return response.data!;
  }

  /// ✏️ Customer sửa đánh giá của mình (chỉ trong vòng 3 ngày kể từ khi tạo)
  /// PUT /reviews/update/{reviewId}
  Future<ProductReviewResponse> updateReview({
    required String reviewId,
    required CreateReviewRequest request,
  }) async {
    final response = await apiClient.put<ProductReviewResponse>(
      '/reviews/update/$reviewId',
      data: request.toJson(),
      fromJson: (json) {
        final data = json['data'];
        return ProductReviewResponse.fromJson(data);
      },
    );

    if (!response.success || response.data == null) {
      throw Exception(response.message ?? 'Cập nhật đánh giá thất bại');
    }

    return response.data!;
  }

  /// ✏️ Sửa phản hồi của shop (chỉ admin hoặc customer support)
  /// PUT /reviews/reply/update/{reviewId}
  Future<ProductReviewResponse> updateShopReply({
    required String reviewId,
    required CreateShopReplyRequest request,
  }) async {
    final response = await apiClient.put<ProductReviewResponse>(
      '/reviews/reply/update/$reviewId',
      data: request.toJson(),
      fromJson: (json) {
        final data = json['data'];
        return ProductReviewResponse.fromJson(data);
      },
    );

    if (!response.success || response.data == null) {
      throw Exception(response.message ?? 'Cập nhật phản hồi thất bại');
    }

    return response.data!;
  }

  /// ❌ Xóa đánh giá (chỉ admin hoặc customer support)
  /// DELETE /reviews/delete/{reviewId}
  Future<void> deleteReview({required String reviewId}) async {
    final response = await apiClient.delete('/reviews/delete/$reviewId');

    if (!response.success) {
      throw Exception(response.message ?? 'Xóa đánh giá thất bại');
    }
  }

  /// 🔍 Admin Search & Filter Reviews với SWR Pattern
  /// GET /reviews/admin/search
  ///
  /// @param request AdminReviewSearchRequest
  /// @param onDataReceived Callback nhận data (cache + fresh)
  ///
  /// SWR Flow:
  /// 1. Check cache → Emit cached data (isFromCache=true)
  /// 2. Call API → Compare with cache
  /// 3. If changed → Emit fresh data (isFromCache=false)
  Future<admin.AdminReviewPageResponse> adminSearchReviews(
    AdminReviewSearchRequest request, {
    OnAdminReviewDataReceived? onDataReceived,
  }) async {
    final cacheKey = 'admin_reviews_search_${request.toString()}';

    // ✅ STEP 1: Check cache (SWR - Stale)
    final cachedData = cacheManager.get<Map<String, dynamic>>(
      cacheKey,
      (data) => data as Map<String, dynamic>,
    );

    if (cachedData != null) {
      try {
        final cachedResponse = _parseAdminReviewPage(cachedData);
        print('💾 [ReviewRepo] Cache hit - Emitting cached data');

        // Emit cached data immediately
        onDataReceived?.call(cachedResponse, isFromCache: true);

        // STEP 2: Revalidate in background
        _revalidateAdminReviews(request, cachedData, cacheKey, onDataReceived);

        return cachedResponse;
      } catch (e) {
        print('⚠️ [ReviewRepo] Cache corrupted: $e');
      }
    } else {
      print('❌ [ReviewRepo] Cache miss - Fetching from server');
    }

    // ✅ STEP 3: Fetch from server (no cache)
    return _fetchAdminReviewsFromServer(request, cacheKey);
  }

  /// 🔄 Revalidate Admin Reviews (background)
  Future<void> _revalidateAdminReviews(
    AdminReviewSearchRequest request,
    Map<String, dynamic> cachedData,
    String cacheKey,
    OnAdminReviewDataReceived? onDataReceived,
  ) async {
    try {
      final freshResponse = await _fetchAdminReviewsFromServer(
        request,
        cacheKey,
        skipCache: true,
      );

      // Compare with cached data
      if (_hasAdminReviewDataChanged(cachedData, freshResponse)) {
        print('🔄 [ReviewRepo] Data changed - Emitting fresh data');
        onDataReceived?.call(freshResponse, isFromCache: false);
      } else {
        print('✅ [ReviewRepo] Data unchanged - Cache is fresh');
      }
    } catch (e) {
      print('❌ [ReviewRepo] Revalidation failed: $e');
    }
  }

  /// 📡 Fetch Admin Reviews from server
  Future<admin.AdminReviewPageResponse> _fetchAdminReviewsFromServer(
    AdminReviewSearchRequest request,
    String cacheKey, {
    bool skipCache = false,
  }) async {
    try {
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.adminSearchReviews,
        queryParameters: request.toJson(),
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message ?? 'Tìm kiếm reviews thất bại');
      }

      final data = response.data!['data'] as Map<String, dynamic>;
      final pageResponse = _parseAdminReviewPage(data);

      // Save to cache (if not skip)
      if (!skipCache) {
        await cacheManager.set(cacheKey, data, CachePolicy.products);
        print('💾 [ReviewRepo] Cached admin reviews data');
      }

      return pageResponse;
    } catch (e) {
      print('❌ [ReviewRepo] Fetch admin reviews error: $e');
      rethrow;
    }
  }

  /// 🔍 Parse Admin Review Page Response
  PageResponse<admin.AdminReviewResponse> _parseAdminReviewPage(
    Map<String, dynamic> data,
  ) {
    final content = (data['content'] as List<dynamic>)
        .map(
          (item) =>
              admin.AdminReviewResponse.fromJson(item as Map<String, dynamic>),
        )
        .toList();

    return PageResponse<admin.AdminReviewResponse>(
      content: content,
      number: data['number'] as int,
      size: data['size'] as int,
      totalElements: data['totalElements'] as int,
      totalPages: data['totalPages'] as int,
      first: data['first'] as bool,
      last: data['last'] as bool,
      empty: data['empty'] as bool,
    );
  }

  /// 🔍 Compare admin review data
  bool _hasAdminReviewDataChanged(
    Map<String, dynamic> cached,
    admin.AdminReviewPageResponse fresh,
  ) {
    try {
      // Compare totalElements
      if (cached['totalElements'] != fresh.totalElements) {
        return true;
      }

      // Compare content length
      final cachedContent = cached['content'] as List<dynamic>?;
      if ((cachedContent?.length ?? 0) != fresh.content.length) {
        return true;
      }

      // Compare first review's updated time (quick check)
      if (cachedContent != null &&
          cachedContent.isNotEmpty &&
          fresh.content.isNotEmpty) {
        final cachedFirst = cachedContent[0] as Map<String, dynamic>;
        final freshFirst = fresh.content[0];

        final cachedReview = cachedFirst['review'] as Map<String, dynamic>;
        final cachedTime = cachedReview['reviewTime'] as String;
        final freshTime = freshFirst.review.reviewTime.toIso8601String();

        if (cachedTime != freshTime) {
          return true;
        }
      }

      return false;
    } catch (e) {
      print('❌ [ReviewRepo] Error comparing data: $e');
      return true; // If error, assume data changed
    }
  }

  /// 🔧 Update review in cache (for Optimistic Update)
  ///
  /// Cập nhật shopReply của một review trong tất cả các cache pages
  Future<void> updateReviewInCache({
    required String reviewId,
    required admin.ShopReplyInfo shopReply,
  }) async {
    final allKeys = cacheManager.getAllCachedKeys();
    final pattern = 'admin_reviews_';
    final matchingKeys = allKeys
        .where((key) => key.startsWith(pattern))
        .toList();

    print(
      '📦 [ReviewRepo] Updating review in ${matchingKeys.length} cached pages',
    );

    for (final cacheKey in matchingKeys) {
      final cachedData = cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        try {
          final pageData = _parseAdminReviewPage(cachedData);
          bool updated = false;

          final updatedContent = pageData.content.map((review) {
            if (review.review.reviewId == reviewId) {
              updated = true;
              // Tạo review mới với shopReply đã cập nhật
              return admin.AdminReviewResponse(
                user: review.user,
                product: review.product,
                review: review.review,
                shopReply: shopReply,
              );
            }
            return review;
          }).toList();

          if (updated) {
            // Tạo lại cấu trúc JSON để lưu vào cache
            final updatedJson = {
              'content': updatedContent.map((r) => r.toJson()).toList(),
              'number': pageData.number,
              'size': pageData.size,
              'totalElements': pageData.totalElements,
              'totalPages': pageData.totalPages,
              'first': pageData.first,
              'last': pageData.last,
              'empty': pageData.empty,
            };

            await cacheManager.set(cacheKey, updatedJson, CachePolicy.products);
            print('📦 [ReviewRepo] Updated review in cache key: $cacheKey');
          }
        } catch (e) {
          print('📦 [ReviewRepo] Cache corrupted for key $cacheKey: $e');
          await cacheManager.delete(cacheKey);
        }
      }
    }
  }

  /// 🗑️ Remove review from cache (for Optimistic Update)
  ///
  /// Xóa một review khỏi tất cả các cache pages và cập nhật totalElements
  Future<void> removeReviewFromCache({required String reviewId}) async {
    final allKeys = cacheManager.getAllCachedKeys();
    final pattern = 'admin_reviews_';
    final matchingKeys = allKeys
        .where((key) => key.startsWith(pattern))
        .toList();

    print(
      '📦 [ReviewRepo] Removing review from ${matchingKeys.length} cached pages',
    );

    for (final cacheKey in matchingKeys) {
      final cachedData = cacheManager.get<Map<String, dynamic>>(
        cacheKey,
        (data) => data as Map<String, dynamic>,
      );

      if (cachedData != null) {
        try {
          final pageData = _parseAdminReviewPage(cachedData);

          // Tìm và xóa review
          final updatedContent = pageData.content
              .where((review) => review.review.reviewId != reviewId)
              .toList();

          // Nếu có thay đổi (tìm thấy và xóa được review)
          if (updatedContent.length < pageData.content.length) {
            final newTotalElements = pageData.totalElements - 1;

            // Tạo lại cấu trúc JSON
            final updatedJson = {
              'content': updatedContent.map((r) => r.toJson()).toList(),
              'number': pageData.number,
              'size': pageData.size,
              'totalElements': newTotalElements,
              'totalPages': pageData.totalPages,
              'first': pageData.first,
              'last': pageData.last,
              'empty': updatedContent.isEmpty,
            };

            await cacheManager.set(cacheKey, updatedJson, CachePolicy.products);
            print('📦 [ReviewRepo] Removed review from cache key: $cacheKey');
          }
        } catch (e) {
          print('📦 [ReviewRepo] Cache corrupted for key $cacheKey: $e');
          await cacheManager.delete(cacheKey);
        }
      }
    }
  }

  /// 🗑️ Clear all review cache
  Future<void> clearAllReviewCache() async {
    await cacheManager.deleteByPattern('admin_reviews_');
    print('🗑️ [ReviewRepo] Cleared all review cache');
  }

  @override
  Future<void> clearCache() async {
    await clearAllReviewCache();
  }

  @override
  Future<void> refresh() async {
    await clearAllReviewCache();
  }
}
