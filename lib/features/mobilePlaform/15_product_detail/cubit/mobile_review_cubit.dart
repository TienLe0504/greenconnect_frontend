// lib/features/mobilePlaform/15_product_detail/cubit/mobile_review_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/cubit/mobile_review_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/product_review_repository.dart';
import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// 📱 Mobile Review Cubit with SWR Pattern
///
/// Quản lý đánh giá sản phẩm cho mobile platform với SWR (Stale-While-Revalidate)
/// - Hiển thị ngay lập tức dữ liệu từ cache (stale)
/// - Âm thầm fetch dữ liệu mới từ server (revalidate)
/// - Cập nhật cache và UI khi có dữ liệu mới
class MobileReviewCubit extends Cubit<MobileReviewState> {
  final ProductReviewRepository _repository;
  final String _productId;
  static const String _cacheKeyPrefix = 'mobile_review_cache_';

  MobileReviewCubit({
    required String productId,
    ProductReviewRepository? repository,
  }) : _productId = productId,
       _repository = repository ?? ProductReviewRepository(),
       super(const MobileReviewInitial());

  /// 🔄 Load reviews với SWR pattern
  ///
  /// Luồng:
  /// 1. Stale: Load ngay từ cache (nếu có) → UI hiển thị tức thì
  /// 2. While-Revalidate: Fetch từ server trong background
  /// 3. So sánh và cập nhật cache + UI nếu có thay đổi
  Future<void> loadReviewsWithSWR() async {
    try {
      // ✅ STEP 1: STALE - Load from cache immediately
      final cachedData = await _loadFromCache();
      if (cachedData != null) {
        // Emit cached data ngay lập tức (UI load tức thì)
        emit(
          MobileReviewLoaded(
            reviews: cachedData['reviews'],
            averageRating: cachedData['averageRating'],
            totalReviews: cachedData['totalReviews'],
            isFromCache: true, // ✅ Đánh dấu là từ cache
          ),
        );
      } else {
        // Không có cache - hiển thị loading
        emit(const MobileReviewLoading());
      }

      // ✅ STEP 2: WHILE-REVALIDATE - Fetch từ server trong background
      final pageResponse = await _repository.getReviewsByProduct(
        productId: _productId,
        page: 0,
        size: 3, // ✅ Chỉ lấy 3 reviews
      );

      // Tính stats
      final averageRating = _calculateAverageRating(pageResponse.content);
      final totalReviews = pageResponse.totalElements;

      // ✅ STEP 3: So sánh và cập nhật
      final currentState = state;
      bool shouldUpdate = true;

      if (currentState is MobileReviewLoaded && currentState.isFromCache) {
        // So sánh dữ liệu cache vs server
        shouldUpdate = _hasDataChanged(
          cachedReviews: currentState.reviews,
          newReviews: pageResponse.content,
        );
      }

      if (shouldUpdate) {
        // Cập nhật cache
        await _saveToCache(
          reviews: pageResponse.content,
          averageRating: averageRating,
          totalReviews: totalReviews,
        );

        // Emit fresh data
        emit(
          MobileReviewLoaded(
            reviews: pageResponse.content,
            averageRating: averageRating,
            totalReviews: totalReviews,
            isFromCache: false, // ✅ Đánh dấu là từ server
          ),
        );
      }
    } catch (e) {
      // Nếu có cache và xảy ra lỗi khi fetch, giữ nguyên cache
      if (state is MobileReviewLoaded) {
        return;
      }
      emit(MobileReviewError(message: e.toString()));
    }
  }

  /// 💾 Load dữ liệu từ cache
  Future<Map<String, dynamic>?> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cacheKeyPrefix$_productId';
      final cachedJson = prefs.getString(cacheKey);

      if (cachedJson == null) return null;

      final Map<String, dynamic> cachedMap = json.decode(cachedJson);

      // Parse reviews
      final List<ProductReviewResponse> reviews = (cachedMap['reviews'] as List)
          .map((r) => ProductReviewResponse.fromJson(r))
          .toList();

      return {
        'reviews': reviews,
        'averageRating': cachedMap['averageRating'] as double,
        'totalReviews': cachedMap['totalReviews'] as int,
      };
    } catch (e) {
      return null;
    }
  }

  /// 💾 Lưu dữ liệu vào cache
  Future<void> _saveToCache({
    required List<ProductReviewResponse> reviews,
    required double averageRating,
    required int totalReviews,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cacheKeyPrefix$_productId';

      final cacheData = {
        'reviews': reviews.map((r) => r.toJson()).toList(),
        'averageRating': averageRating,
        'totalReviews': totalReviews,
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

      // So sánh ID và shop reply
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

  /// 📊 Tính trung bình rating
  double _calculateAverageRating(List<ProductReviewResponse> reviews) {
    if (reviews.isEmpty) return 0.0;
    final sum = reviews.fold<int>(0, (acc, review) => acc + review.rating);
    return sum / reviews.length;
  }

  /// 🔄 Force refresh (pull-to-refresh)
  Future<void> refresh() async {
    // Clear cache và load lại
    await _clearCache();
    await loadReviewsWithSWR();
  }

  /// 🗑️ Clear cache
  Future<void> _clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cacheKeyPrefix$_productId';
      await prefs.remove(cacheKey);
    } catch (e) {
      // Ignore
    }
  }
}
