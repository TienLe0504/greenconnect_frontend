// lib/features/mobilePlaform/15_product_detail/cubit/mobile_review_list_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/cubit/mobile_review_list_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/product_review_repository.dart';
import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// 📱 Mobile Review List Cubit with SWR Pattern + Scroll Load More
///
/// Quản lý danh sách đánh giá với:
/// - SWR (Stale-While-Revalidate): Load cache ngay, fetch mới sau
/// - Scroll load more: Mỗi lần load 6 items
/// - Filter: rating, hasComment, hasMedia, sortBy
/// - Cache theo filter key
class MobileReviewListCubit extends Cubit<MobileReviewListState> {
  final ProductReviewRepository _repository;
  final String _productId;
  static const String _cacheKeyPrefix = 'mobile_review_list_cache_';
  static const int _pageSize = 6; // ✅ Load 6 items mỗi lần

  MobileReviewListCubit({
    required String productId,
    ProductReviewRepository? repository,
  }) : _productId = productId,
       _repository = repository ?? ProductReviewRepository(),
       super(const MobileReviewListInitial());

  /// 🔄 Load initial data với SWR pattern
  ///
  /// Flow:
  /// 1. Load từ cache (nếu có) → Emit ngay
  /// 2. Fetch từ server
  /// 3. So sánh và update nếu có thay đổi
  Future<void> loadInitialReviews({
    int? rating,
    bool? hasComment,
    bool? hasMedia,
    String? sortBy,
  }) async {
    try {
      // ✅ STEP 1: STALE - Load from cache
      final cacheKey = _buildCacheKey(
        rating: rating,
        hasComment: hasComment,
        hasMedia: hasMedia,
        sortBy: sortBy,
      );
      final cachedData = await _loadFromCache(cacheKey);

      if (cachedData != null) {
        // Emit cached data ngay lập tức (với currentPage đã lưu)
        emit(
          MobileReviewListLoaded(
            reviews: cachedData['reviews'],
            averageRating: cachedData['averageRating'],
            totalReviews: cachedData['totalReviews'],
            currentPage: cachedData['currentPage'], // ✅ Giữ nguyên page đã load
            hasMoreData: cachedData['hasMoreData'],
            isFromCache: true,
            selectedRating: rating,
            hasComment: hasComment,
            hasMedia: hasMedia,
            sortBy: sortBy,
          ),
        );
      } else {
        // Không có cache - hiển thị loading
        emit(const MobileReviewListLoading());
      }

      // ✅ STEP 2: WHILE-REVALIDATE - Fetch từ server
      final pageResponse = await _repository.getReviewsWithFilter(
        productId: _productId,
        rating: rating,
        hasComment: hasComment,
        hasMedia: hasMedia,
        sortBy: sortBy,
        page: 0,
        size: _pageSize,
      );

      final averageRating = _calculateAverageRating(pageResponse.content);

      // ✅ STEP 3: So sánh và update
      final currentState = state;
      bool shouldUpdate = true;

      if (currentState is MobileReviewListLoaded && currentState.isFromCache) {
        // ✅ Chỉ so sánh PAGE 0 (reviews mới fetch)
        final cachedPage0 = currentState.reviews.take(_pageSize).toList();
        shouldUpdate = _hasDataChanged(
          cachedReviews: cachedPage0,
          newReviews: pageResponse.content,
        );
      }

      if (shouldUpdate) {
        // ✅ NẾU page 0 thay đổi → Cập nhật page 0, giữ nguyên các page khác
        List<ProductReviewResponse> finalReviews;
        int finalCurrentPage;

        if (currentState is MobileReviewListLoaded &&
            currentState.reviews.length > _pageSize) {
          // Có reviews load more → Chỉ thay page 0, giữ nguyên phần còn lại
          finalReviews = [
            ...pageResponse.content,
            ...currentState.reviews.skip(_pageSize),
          ];
          finalCurrentPage =
              currentState.currentPage; // ✅ Giữ nguyên currentPage
        } else {
          // Chưa load more → Chỉ có page 0
          finalReviews = pageResponse.content;
          finalCurrentPage = 0;
        }

        // Cập nhật cache với đầy đủ reviews
        await _saveToCache(
          cacheKey: cacheKey,
          reviews: finalReviews,
          averageRating: averageRating,
          totalReviews: pageResponse.totalElements,
          hasMoreData:
              finalReviews.length < pageResponse.totalElements &&
              pageResponse.content.length >= _pageSize,
          currentPage: finalCurrentPage,
        );

        // Emit fresh data với đầy đủ reviews
        emit(
          MobileReviewListLoaded(
            reviews: finalReviews,
            averageRating: averageRating,
            totalReviews: pageResponse.totalElements,
            currentPage: finalCurrentPage,
            hasMoreData:
                finalReviews.length < pageResponse.totalElements &&
                pageResponse.content.length >= _pageSize,
            isFromCache: false,
            selectedRating: rating,
            hasComment: hasComment,
            hasMedia: hasMedia,
            sortBy: sortBy,
          ),
        );
      }
    } catch (e) {
      // Nếu có cache và xảy ra lỗi, giữ nguyên cache
      if (state is MobileReviewListLoaded) {
        return;
      }
      emit(MobileReviewListError(message: e.toString()));
    }
  }

  /// 📄 Load more data (scroll pagination)
  Future<void> loadMoreReviews() async {
    final currentState = state;
    if (currentState is! MobileReviewListLoaded) return;
    if (currentState.isLoadingMore) return; // Đang load
    if (!currentState.hasMoreData) return; // Không còn data

    // Emit state đang load more
    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;

      final pageResponse = await _repository.getReviewsWithFilter(
        productId: _productId,
        rating: currentState.selectedRating,
        hasComment: currentState.hasComment,
        hasMedia: currentState.hasMedia,
        sortBy: currentState.sortBy,
        page: nextPage,
        size: _pageSize,
      );

      // Append reviews
      final updatedReviews = [...currentState.reviews, ...pageResponse.content];

      final hasMoreData =
          pageResponse.content.length >= _pageSize &&
          updatedReviews.length < pageResponse.totalElements;

      // Emit updated state
      emit(
        currentState.copyWith(
          reviews: updatedReviews,
          currentPage: nextPage,
          hasMoreData: hasMoreData,
          isLoadingMore: false,
        ),
      );

      // Update cache với currentPage
      final cacheKey = _buildCacheKey(
        rating: currentState.selectedRating,
        hasComment: currentState.hasComment,
        hasMedia: currentState.hasMedia,
        sortBy: currentState.sortBy,
      );
      await _saveToCache(
        cacheKey: cacheKey,
        reviews: updatedReviews,
        averageRating: currentState.averageRating,
        totalReviews: pageResponse.totalElements,
        hasMoreData: hasMoreData,
        currentPage: nextPage, // ✅ Lưu currentPage vào cache
      );
    } catch (e) {
      // Emit error nhưng giữ data cũ
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  /// 🔍 Thay đổi filter (reset về page 0)
  Future<void> applyFilter({
    int? rating,
    bool? hasComment,
    bool? hasMedia,
    String? sortBy,
  }) async {
    // Load lại từ đầu với filter mới
    await loadInitialReviews(
      rating: rating,
      hasComment: hasComment,
      hasMedia: hasMedia,
      sortBy: sortBy,
    );
  }

  /// 🔑 Build cache key dựa trên filter
  String _buildCacheKey({
    int? rating,
    bool? hasComment,
    bool? hasMedia,
    String? sortBy,
  }) {
    final parts = <String>[
      _cacheKeyPrefix,
      _productId,
      if (rating != null) 'rating_$rating',
      if (hasComment == true) 'hasComment',
      if (hasMedia == true) 'hasMedia',
      if (sortBy != null) 'sort_$sortBy',
    ];
    return parts.join('_');
  }

  /// 💾 Load từ cache
  Future<Map<String, dynamic>?> _loadFromCache(String cacheKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(cacheKey);

      if (cachedJson == null) return null;

      final Map<String, dynamic> cachedMap = json.decode(cachedJson);

      final List<ProductReviewResponse> reviews = (cachedMap['reviews'] as List)
          .map((r) => ProductReviewResponse.fromJson(r))
          .toList();

      return {
        'reviews': reviews,
        'averageRating': cachedMap['averageRating'] as double,
        'totalReviews': cachedMap['totalReviews'] as int,
        'hasMoreData': cachedMap['hasMoreData'] as bool? ?? false,
        'currentPage':
            cachedMap['currentPage'] as int? ?? 0, // ✅ Đọc currentPage
      };
    } catch (e) {
      return null;
    }
  }

  /// 💾 Lưu vào cache
  Future<void> _saveToCache({
    required String cacheKey,
    required List<ProductReviewResponse> reviews,
    required double averageRating,
    required int totalReviews,
    required bool hasMoreData,
    int? currentPage, // ✅ Thêm currentPage để cache
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final cacheData = {
        'reviews': reviews.map((r) => r.toJson()).toList(),
        'averageRating': averageRating,
        'totalReviews': totalReviews,
        'hasMoreData': hasMoreData,
        'currentPage': currentPage ?? 0, // ✅ Lưu currentPage
        'cachedAt': DateTime.now().toIso8601String(),
      };

      await prefs.setString(cacheKey, json.encode(cacheData));
    } catch (e) {
      // Ignore cache errors
    }
  }

  /// 🔍 So sánh dữ liệu cache vs server
  bool _hasDataChanged({
    required List<ProductReviewResponse> cachedReviews,
    required List<ProductReviewResponse> newReviews,
  }) {
    if (cachedReviews.length != newReviews.length) return true;

    for (int i = 0; i < cachedReviews.length; i++) {
      final cached = cachedReviews[i];
      final newReview = newReviews[i];

      if (cached.id != newReview.id) return true;
      if ((cached.shopReply == null) != (newReview.shopReply == null)) {
        return true;
      }
      if (cached.shopReply != null &&
          newReview.shopReply != null &&
          cached.shopReply!.content != newReview.shopReply!.content) {
        return true;
      }
    }

    return false;
  }

  /// 📊 Tính average rating
  double _calculateAverageRating(List<ProductReviewResponse> reviews) {
    if (reviews.isEmpty) return 0.0;
    final sum = reviews.fold<int>(0, (acc, review) => acc + review.rating);
    return sum / reviews.length;
  }

  /// 🔄 Force refresh (pull to refresh - fetch lại TẤT CẢ pages đã load)
  Future<void> forceRefreshAll() async {
    final currentState = state;
    if (currentState is! MobileReviewListLoaded) {
      await loadInitialReviews();
      return;
    }

    try {
      // Tính số page cần fetch dựa vào số reviews đã load
      final totalLoadedPages = (currentState.reviews.length / _pageSize).ceil();

      // Emit loading state nhưng giữ data cũ
      emit(currentState.copyWith(isLoadingMore: true));

      // Fetch ALL pages đã load song song
      final futures = <Future<dynamic>>[];
      for (int page = 0; page < totalLoadedPages; page++) {
        futures.add(
          _repository.getReviewsWithFilter(
            productId: _productId,
            rating: currentState.selectedRating,
            hasComment: currentState.hasComment,
            hasMedia: currentState.hasMedia,
            sortBy: currentState.sortBy,
            page: page,
            size: _pageSize,
          ),
        );
      }

      // Đợi tất cả requests hoàn thành
      final results = await Future.wait(futures);

      // Gộp tất cả reviews lại
      final allReviews = <ProductReviewResponse>[];
      for (var pageResponse in results) {
        allReviews.addAll(pageResponse.content);
      }

      final averageRating = _calculateAverageRating(allReviews);
      final totalReviews = results.first.totalElements;
      final hasMoreData = allReviews.length < totalReviews;

      // Cập nhật cache
      final cacheKey = _buildCacheKey(
        rating: currentState.selectedRating,
        hasComment: currentState.hasComment,
        hasMedia: currentState.hasMedia,
        sortBy: currentState.sortBy,
      );
      await _saveToCache(
        cacheKey: cacheKey,
        reviews: allReviews,
        averageRating: averageRating,
        totalReviews: totalReviews,
        hasMoreData: hasMoreData,
        currentPage: totalLoadedPages - 1,
      );

      // Emit fresh data
      emit(
        MobileReviewListLoaded(
          reviews: allReviews,
          averageRating: averageRating,
          totalReviews: totalReviews,
          currentPage: totalLoadedPages - 1,
          hasMoreData: hasMoreData,
          isFromCache: false,
          selectedRating: currentState.selectedRating,
          hasComment: currentState.hasComment,
          hasMedia: currentState.hasMedia,
          sortBy: currentState.sortBy,
        ),
      );
    } catch (e) {
      // Giữ nguyên state cũ nếu lỗi
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  /// 🔄 Force refresh (legacy - giữ để tương thích)
  Future<void> refresh() async {
    final currentState = state;
    if (currentState is MobileReviewListLoaded) {
      await applyFilter(
        rating: currentState.selectedRating,
        hasComment: currentState.hasComment,
        hasMedia: currentState.hasMedia,
        sortBy: currentState.sortBy,
      );
    } else {
      await loadInitialReviews();
    }
  }
}
