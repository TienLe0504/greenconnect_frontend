// lib/features/15_ProductDetail/cubit/review_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/15_ProductDetail/cubit/review_state.dart';
import 'package:green_connect/core/data/mock_review_repository.dart';

/// Cubit quản lý đánh giá sản phẩm với phân trang
class ReviewCubit extends Cubit<ReviewState> {
  final MockReviewRepository _repository;
  final String _productId;
  final int _pageSize;
  int _currentPage = 1;
  String _currentFilter =
      'all'; // all, star_asc, star_desc, with_comment, with_media

  ReviewCubit({
    MockReviewRepository? repository,
    required String productId,
    int pageSize = 6,
  }) : _repository = repository ?? MockReviewRepository(),
       _productId = productId,
       _pageSize = pageSize,
       super(const ReviewInitial());

  /// Load đánh giá ban đầu
  Future<void> loadReviews({String filter = 'all'}) async {
    emit(const ReviewLoading());

    try {
      _currentPage = 1;
      _currentFilter = filter;

      final reviews = await _repository.getReviews(
        productId: _productId,
        page: _currentPage,
        limit: _pageSize,
        filter: filter,
      );

      final stats = await _repository.getReviewStats(_productId);

      emit(
        ReviewLoaded(
          reviews: reviews,
          stats: stats,
          hasMoreData: reviews.length >= _pageSize,
          currentPage: _currentPage,
          currentFilter: filter,
        ),
      );
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  /// Load thêm đánh giá (phân trang)
  Future<void> loadMoreReviews() async {
    final currentState = state;
    if (currentState is! ReviewLoaded || !currentState.hasMoreData) {
      return;
    }

    try {
      _currentPage++;

      final moreReviews = await _repository.getReviews(
        productId: _productId,
        page: _currentPage,
        limit: _pageSize,
        filter: _currentFilter,
      );

      emit(
        currentState.copyWith(
          reviews: [...currentState.reviews, ...moreReviews],
          hasMoreData: moreReviews.length >= _pageSize,
          currentPage: _currentPage,
        ),
      );
    } catch (e) {
      // Giữ nguyên state hiện tại nếu load more thất bại
    }
  }

  /// Chuyển sang trang cụ thể
  Future<void> goToPage(int page) async {
    final currentState = state;
    if (currentState is! ReviewLoaded) return;

    try {
      // ✅ Set loading state trước khi fetch
      emit(currentState.copyWith(isLoadingMore: true));

      _currentPage = page;

      final reviews = await _repository.getReviews(
        productId: _productId,
        page: _currentPage,
        limit: _pageSize,
        filter: _currentFilter,
      );

      emit(
        currentState.copyWith(
          reviews: reviews,
          hasMoreData: reviews.length >= _pageSize,
          currentPage: _currentPage,
          isLoadingMore: false, // ✅ Reset loading state
        ),
      );
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  /// Thay đổi bộ lọc
  Future<void> changeFilter(String filter) async {
    if (_currentFilter == filter) return;

    final currentState = state;
    if (currentState is! ReviewLoaded) {
      await loadReviews(filter: filter);
      return;
    }

    try {
      // ✅ Set loading state trước khi fetch
      emit(currentState.copyWith(isLoadingMore: true));

      _currentPage = 1;
      _currentFilter = filter;

      final reviews = await _repository.getReviews(
        productId: _productId,
        page: _currentPage,
        limit: _pageSize,
        filter: filter,
      );

      emit(
        currentState.copyWith(
          reviews: reviews,
          hasMoreData: reviews.length >= _pageSize,
          currentPage: _currentPage,
          currentFilter: filter,
          isLoadingMore: false, // ✅ Reset loading state
        ),
      );
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }
}
