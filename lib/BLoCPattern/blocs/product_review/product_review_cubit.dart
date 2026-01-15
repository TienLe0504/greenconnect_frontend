import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/product_review/product_review_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/product_review_repository.dart';
import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart';
import 'package:green_connect/BLoCPattern/core/requests/create_review_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/create_shop_reply_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/admin_review/admin_review_search_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/admin_review/admin_review_response.dart'
    as admin;

/// 🏪 Product Review Cubit
///
/// Quản lý state cho đánh giá sản phẩm
class ProductReviewCubit extends Cubit<ProductReviewState> {
  final ProductReviewRepository _repository;
  final String _productId;
  final int _pageSize;

  ProductReviewCubit({
    required String productId,
    ProductReviewRepository? repository,
    int pageSize = 10,
  }) : _productId = productId,
       _repository = repository ?? ProductReviewRepository(),
       _pageSize = pageSize,
       super(const ProductReviewInitial());

  /// 📋 Load danh sách đánh giá (trang đầu tiên)
  Future<void> loadReviews() async {
    emit(const ProductReviewLoading());

    try {
      final pageResponse = await _repository.getReviewsByProduct(
        productId: _productId,
        page: 0,
        size: _pageSize,
      );

      // ✅ Tính overall product stats từ tất cả reviews (page đầu tiên)
      final productAverageRating = _calculateAverageRating(
        pageResponse.content,
      );
      final productTotalReviews = pageResponse.totalElements;

      emit(
        ProductReviewLoaded(
          reviews: pageResponse.content,
          totalElements: pageResponse.totalElements,
          totalPages: pageResponse.totalPages,
          currentPage: pageResponse.number,
          hasMoreData: !pageResponse.last,
          productAverageRating: productAverageRating, // ✅ Lưu stats tổng thể
          productTotalReviews: productTotalReviews, // ✅ Lưu stats tổng thể
        ),
      );
    } catch (e) {
      emit(ProductReviewError(message: e.toString()));
    }
  }

  /// 🔍 Load danh sách đánh giá với bộ lọc
  ///
  /// sortBy: "rating_asc", "rating_desc", hoặc null (mới nhất)
  /// page: Trang cần load (0-indexed), mặc định là 0
  Future<void> loadReviewsWithFilter({
    int? rating,
    bool? hasComment,
    bool? hasMedia,
    String? sortBy,
    int page = 0, // ✅ THÊM page parameter
  }) async {
    // ✅ SWR Pattern: Chỉ emit loading nếu chưa có dữ liệu
    final currentState = state;
    double productAverageRating = 0.0;
    int productTotalReviews = 0;

    if (currentState is ProductReviewLoaded) {
      // ✅ Giữ nguyên stats tổng thể của sản phẩm
      productAverageRating = currentState.productAverageRating;
      productTotalReviews = currentState.productTotalReviews;
    } else {
      emit(const ProductReviewLoading());
    }

    try {
      final pageResponse = await _repository.getReviewsWithFilter(
        productId: _productId,
        rating: rating,
        hasComment: hasComment,
        hasMedia: hasMedia,
        sortBy:
            sortBy, // ✅ Truyền thẳng giá trị: "rating_asc", "rating_desc", null
        page: page, // ✅ Sử dụng page parameter
        size: _pageSize,
      );

      // ✅ Nếu chưa có stats tổng thể, tính từ page đầu tiên (chỉ lần đầu)
      if (productTotalReviews == 0 && page == 0) {
        productAverageRating = _calculateAverageRating(pageResponse.content);
        productTotalReviews = pageResponse.totalElements;
      }

      emit(
        ProductReviewLoaded(
          reviews: pageResponse.content,
          totalElements: pageResponse.totalElements,
          totalPages: pageResponse.totalPages,
          currentPage: pageResponse.number,
          hasMoreData: !pageResponse.last,
          productAverageRating:
              productAverageRating, // ✅ Giữ nguyên stats tổng thể
          productTotalReviews:
              productTotalReviews, // ✅ Giữ nguyên stats tổng thể
          selectedRating: rating,
          hasComment: hasComment,
          hasMedia: hasMedia,
          sortBy: sortBy,
        ),
      );
    } catch (e) {
      emit(ProductReviewError(message: e.toString()));
    }
  }

  /// 📄 Load thêm đánh giá (pagination)
  Future<void> loadMoreReviews() async {
    final currentState = state;
    if (currentState is! ProductReviewLoaded || !currentState.hasMoreData) {
      return;
    }

    if (currentState.isLoadingMore) return; // Tránh duplicate request

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;

      // Load with current filters
      final pageResponse = await _repository.getReviewsWithFilter(
        productId: _productId,
        rating: currentState.selectedRating,
        hasComment: currentState.hasComment,
        hasMedia: currentState.hasMedia,
        sortBy: currentState.sortBy,
        page: nextPage,
        size: _pageSize,
      );

      emit(
        ProductReviewLoaded(
          reviews: [...currentState.reviews, ...pageResponse.content],
          totalElements: pageResponse.totalElements,
          totalPages: pageResponse.totalPages,
          currentPage: pageResponse.number,
          hasMoreData: !pageResponse.last,
          isLoadingMore: false,
          productAverageRating:
              currentState.productAverageRating, // ✅ Giữ nguyên
          productTotalReviews: currentState.productTotalReviews, // ✅ Giữ nguyên
          selectedRating: currentState.selectedRating,
          hasComment: currentState.hasComment,
          hasMedia: currentState.hasMedia,
          sortBy: currentState.sortBy,
        ),
      );
    } catch (e) {
      // Giữ nguyên state, chỉ tắt loading
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  /// 📊 Helper: Tính trung bình rating từ danh sách reviews
  double _calculateAverageRating(List<ProductReviewResponse> reviews) {
    if (reviews.isEmpty) return 0.0;
    final sum = reviews.fold<int>(0, (acc, review) => acc + review.rating);
    return sum / reviews.length;
  }

  /// ✅ Tạo đánh giá mới
  Future<void> createReview({required CreateReviewRequest request}) async {
    emit(const ProductReviewLoading());

    try {
      final newReview = await _repository.createReview(
        productId: _productId,
        request: request,
      );

      emit(ProductReviewCreated(review: newReview));

      // Auto reload sau khi tạo thành công
      await loadReviews();
    } catch (e) {
      emit(ProductReviewError(message: e.toString()));
    }
  }

  /// ✏️ Cập nhật đánh giá
  Future<void> updateReview({
    required String reviewId,
    required CreateReviewRequest request,
  }) async {
    emit(const ProductReviewLoading());

    try {
      final updatedReview = await _repository.updateReview(
        reviewId: reviewId,
        request: request,
      );

      emit(ProductReviewUpdated(review: updatedReview));

      // Auto reload sau khi update thành công
      await loadReviews();
    } catch (e) {
      emit(ProductReviewError(message: e.toString()));
    }
  }

  /// 💬 [ADMIN] Shop phản hồi đánh giá với Optimistic Update
  Future<void> createShopReply({
    required String reviewId,
    required CreateShopReplyRequest request,
  }) async {
    final currentState = state;

    // ✅ CHỈ áp dụng Optimistic Update cho AdminReviewLoaded
    if (currentState is AdminReviewLoaded) {
      try {
        // ===== STEP 1: OPTIMISTIC UPDATE =====
        // Tìm review và cập nhật shopReply
        final updatedReviews = currentState.reviews.map((r) {
          if (r.review.reviewId == reviewId) {
            // Tạo shopReply mới với dữ liệu tạm (optimistic)
            final newShopReply = admin.ShopReplyInfo(
              content: request.content,
              repliedAt: DateTime.now(),
              replierName: 'Shop', // Tạm thời, server sẽ trả về đúng
            );

            // Tạo AdminReviewResponse mới với shopReply
            return admin.AdminReviewResponse(
              user: r.user,
              product: r.product,
              review: r.review,
              shopReply: newShopReply,
            );
          }
          return r;
        }).toList();

        // Emit state mới với shopReply đã tạo
        emit(currentState.copyWith(reviews: updatedReviews));

        // ✅ Cập nhật CACHE ngay lập tức (tránh cache cũ đè lên)
        await _repository.updateReviewInCache(
          reviewId: reviewId,
          shopReply: admin.ShopReplyInfo(
            content: request.content,
            repliedAt: DateTime.now(),
            replierName: 'Shop',
          ),
        );
        print('✅ [Cubit] Updated review in cache (createReply)');

        // ===== STEP 2: CALL API =====
        await _repository.createShopReply(reviewId: reviewId, request: request);
        print('✅ [Cubit] Create reply API success');

        // ✅ KHÔNG CẦN RELOAD: Cache đã cập nhật, SWR sẽ tự revalidate
      } catch (e) {
        print('❌ [Cubit] Create reply API failed: $e');
        // Rollback: reload lại data từ server
        final filterState = currentState.filterState;
        await adminSearchReviews(
          keyword: filterState.keyword,
          replyStatus: filterState.replyStatus,
          rating: filterState.rating,
          hasMedia: filterState.hasMedia,
          page: currentState.currentPage,
          pageSize: currentState.pageSize,
        );
        emit(ProductReviewError(message: e.toString()));
      }
    } else {
      // ⚠️ Client mode: giữ nguyên logic cũ
      try {
        final updatedReview = await _repository.createShopReply(
          reviewId: reviewId,
          request: request,
        );
        emit(ShopReplyCreated(review: updatedReview));
        await loadReviews();
      } catch (e) {
        emit(ProductReviewError(message: e.toString()));
      }
    }
  }

  /// ✏️ [ADMIN] Cập nhật phản hồi của shop với Optimistic Update
  Future<void> updateShopReply({
    required String reviewId,
    required CreateShopReplyRequest request,
  }) async {
    final currentState = state;

    // ✅ CHỈ áp dụng Optimistic Update cho AdminReviewLoaded
    if (currentState is AdminReviewLoaded) {
      try {
        // ===== STEP 1: OPTIMISTIC UPDATE =====
        // Tìm review và cập nhật shopReply
        final updatedReviews = currentState.reviews.map((r) {
          if (r.review.reviewId == reviewId && r.shopReply != null) {
            // Cập nhật content của shopReply hiện tại
            final updatedShopReply = admin.ShopReplyInfo(
              content: request.content,
              repliedAt: r.shopReply!.repliedAt,
              replierName: r.shopReply!.replierName,
            );

            // Tạo AdminReviewResponse mới với shopReply đã cập nhật
            return admin.AdminReviewResponse(
              user: r.user,
              product: r.product,
              review: r.review,
              shopReply: updatedShopReply,
            );
          }
          return r;
        }).toList();

        // Emit state mới với shopReply đã cập nhật
        emit(currentState.copyWith(reviews: updatedReviews));

        // ✅ Cập nhật CACHE ngay lập tức (tránh cache cũ đè lên)
        // Tìm shopReply hiện tại trong updatedReviews
        final updatedReview = updatedReviews.firstWhere(
          (r) => r.review.reviewId == reviewId,
        );
        if (updatedReview.shopReply != null) {
          await _repository.updateReviewInCache(
            reviewId: reviewId,
            shopReply: updatedReview.shopReply!,
          );
          print('✅ [Cubit] Updated review in cache (updateReply)');
        }

        // ===== STEP 2: CALL API =====
        await _repository.updateShopReply(reviewId: reviewId, request: request);
        print('✅ [Cubit] Update reply API success');

        // ✅ KHÔNG CẦN RELOAD: Cache đã cập nhật, SWR sẽ tự revalidate
      } catch (e) {
        print('❌ [Cubit] Update reply API failed: $e');
        // Rollback: reload lại data từ server
        final filterState = currentState.filterState;
        await adminSearchReviews(
          keyword: filterState.keyword,
          replyStatus: filterState.replyStatus,
          rating: filterState.rating,
          hasMedia: filterState.hasMedia,
          page: currentState.currentPage,
          pageSize: currentState.pageSize,
        );
        emit(ProductReviewError(message: e.toString()));
      }
    } else {
      // ⚠️ Client mode: giữ nguyên logic cũ
      try {
        final updatedReview = await _repository.updateShopReply(
          reviewId: reviewId,
          request: request,
        );
        emit(ShopReplyUpdated(review: updatedReview));
        await loadReviews();
      } catch (e) {
        emit(ProductReviewError(message: e.toString()));
      }
    }
  }

  /// ❌ [ADMIN] Xóa đánh giá với Optimistic Update
  Future<void> deleteReview({required String reviewId}) async {
    final currentState = state;

    // ✅ CHỈ áp dụng Optimistic Update cho AdminReviewLoaded
    if (currentState is AdminReviewLoaded) {
      try {
        // ===== STEP 1: OPTIMISTIC UPDATE (UI + CACHE) =====
        // Tìm và xóa review khỏi list hiện tại
        final updatedReviews = currentState.reviews
            .where((r) => r.review.reviewId != reviewId)
            .toList();

        final newTotalElements = currentState.totalElements - 1;

        // Emit state mới với review đã xóa
        emit(
          currentState.copyWith(
            reviews: updatedReviews,
            totalElements: newTotalElements,
          ),
        );

        // ✅ Cập nhật CACHE ngay lập tức (tránh cache cũ đè lên)
        await _repository.removeReviewFromCache(reviewId: reviewId);
        print('✅ [Cubit] Removed review from cache');

        // ===== STEP 2: CALL API =====
        await _repository.deleteReview(reviewId: reviewId);
        print('✅ [Cubit] Delete API success');

        // ✅ KHÔNG CẦN RELOAD: Cache đã cập nhật, SWR sẽ tự revalidate
        // Nếu cần force refresh, user có thể pull-to-refresh
      } catch (e) {
        print('❌ [Cubit] Delete API failed: $e');
        // Rollback: reload lại data từ server
        final filterState = currentState.filterState;
        await adminSearchReviews(
          keyword: filterState.keyword,
          replyStatus: filterState.replyStatus,
          rating: filterState.rating,
          hasMedia: filterState.hasMedia,
          page: currentState.currentPage,
          pageSize: currentState.pageSize,
        );
        emit(ProductReviewError(message: e.toString()));
      }
    } else {
      // ⚠️ Client mode: giữ nguyên logic cũ
      try {
        await _repository.deleteReview(reviewId: reviewId);
        emit(const ProductReviewDeleted());
        await loadReviews();
      } catch (e) {
        emit(ProductReviewError(message: e.toString()));
      }
    }
  }

  /// 🔄 Refresh danh sách
  Future<void> refresh() async {
    await loadReviews();
  }

  // ==================== ADMIN REVIEW SEARCH/FILTER ====================

  /// 🔍 [ADMIN] Tìm kiếm và lọc review với SWR pattern
  ///
  /// **Tham số:**
  /// - [keyword] Tìm kiếm theo nội dung review hoặc tên người dùng
  /// - [replyStatus] Trạng thái phản hồi: "all" (mặc định), "replied", "not_replied"
  /// - [rating] Lọc theo số sao: "all" (mặc định), "1", "2", "3", "4", "5"
  /// - [hasMedia] Lọc review có hình ảnh/video
  /// - [page] Trang hiện tại (0-indexed)
  /// - [pageSize] Số lượng items/trang
  ///
  /// **SWR Pattern:**
  /// 1. Emit cached data ngay lập tức (isFromCache = true)
  /// 2. Revalidate trong background
  /// 3. Emit fresh data nếu có thay đổi (isFromCache = false)
  Future<void> adminSearchReviews({
    String? keyword,
    String? replyStatus, // "all", "replied", "not_replied"
    String? rating, // "all" (default), "1", "2", "3", "4", "5"
    bool? hasMedia,
    int page = 0,
    int pageSize = 10,
  }) async {
    try {
      // Nếu đang ở trạng thái loaded, emit refreshing
      if (state is AdminReviewLoaded) {
        final currentState = state as AdminReviewLoaded;
        emit(
          AdminReviewRefreshing(
            currentReviews: currentState.reviews,
            totalElements: currentState.totalElements,
            totalPages: currentState.totalPages,
            currentPage: currentState.currentPage,
            pageSize: currentState.pageSize,
            filterState: currentState.filterState,
          ),
        );
      } else {
        emit(const AdminReviewLoading());
      }

      // Tạo filter state
      final filterState = AdminReviewFilterState(
        keyword: keyword,
        replyStatus: replyStatus,
        rating: rating,
        hasMedia: hasMedia,
      );

      final request = AdminReviewSearchRequest(
        keyword: keyword,
        replyStatus: replyStatus,
        rating: rating,
        hasMedia: hasMedia,
        pageNumber: page,
        pageSize: pageSize,
      );

      final response = await _repository.adminSearchReviews(
        request,
        onDataReceived: (response, {required bool isFromCache}) {
          emit(
            AdminReviewLoaded(
              reviews: response.content,
              totalElements: response.totalElements,
              totalPages: response.totalPages,
              currentPage: response.number,
              pageSize: response.size,
              isLastPage: response.last,
              filterState: filterState,
            ),
          );
        },
      );

      // Emit final state từ response cuối cùng
      emit(
        AdminReviewLoaded(
          reviews: response.content,
          totalElements: response.totalElements,
          totalPages: response.totalPages,
          currentPage: response.number,
          pageSize: response.size,
          isLastPage: response.last,
          filterState: filterState,
        ),
      );
    } catch (e) {
      // Giữ lại filter state khi có lỗi
      final filterState = AdminReviewFilterState(
        keyword: keyword,
        replyStatus: replyStatus,
        rating: rating,
        hasMedia: hasMedia,
      );
      emit(AdminReviewError(message: e.toString(), filterState: filterState));
    }
  }

  /// 📄 [ADMIN] Chuyển sang trang cụ thể
  Future<void> adminGoToPage(int page) async {
    if (state is! AdminReviewLoaded) return;

    final currentState = state as AdminReviewLoaded;
    final filterState = currentState.filterState;

    await adminSearchReviews(
      keyword: filterState.keyword,
      replyStatus: filterState.replyStatus,
      rating: filterState.rating,
      hasMedia: filterState.hasMedia,
      page: page,
      pageSize: currentState.pageSize,
    );
  }

  /// 🔄 [ADMIN] Refresh với filter hiện tại
  Future<void> adminRefresh() async {
    if (state is! AdminReviewLoaded) {
      // Nếu chưa load, load trang đầu tiên
      await adminSearchReviews();
      return;
    }

    final currentState = state as AdminReviewLoaded;
    final filterState = currentState.filterState;

    await adminSearchReviews(
      keyword: filterState.keyword,
      replyStatus: filterState.replyStatus,
      rating: filterState.rating,
      hasMedia: filterState.hasMedia,
      page: currentState.currentPage,
      pageSize: currentState.pageSize,
    );
  }

  /// 🗑️ [ADMIN] Clear tất cả bộ lọc
  Future<void> adminClearFilters() async {
    await adminSearchReviews(page: 0);
  }
}
