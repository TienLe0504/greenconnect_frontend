import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart';
import 'package:green_connect/BLoCPattern/core/requests/admin_review/admin_review_response.dart';

/// 📊 Product Review State
abstract class ProductReviewState extends Equatable {
  const ProductReviewState();

  @override
  List<Object?> get props => [];
}

/// 🔄 Initial State
class ProductReviewInitial extends ProductReviewState {
  const ProductReviewInitial();
}

/// ⏳ Loading State
class ProductReviewLoading extends ProductReviewState {
  const ProductReviewLoading();
}

/// ✅ Loaded State - Danh sách đánh giá đã load
class ProductReviewLoaded extends ProductReviewState {
  final List<ProductReviewResponse> reviews;
  final int totalElements; // Tổng số review theo filter hiện tại
  final int totalPages;
  final int currentPage;
  final bool hasMoreData; // Còn dữ liệu để load more không
  final bool isLoadingMore; // Đang load thêm data

  // ✅ Overall product stats (KHÔNG thay đổi theo filter)
  final double productAverageRating; // Trung bình sao của sản phẩm
  final int productTotalReviews; // Tổng số đánh giá của sản phẩm

  // Filter state
  final int? selectedRating;
  final bool? hasComment;
  final bool? hasMedia;
  final String? sortBy; // "rating_asc", "rating_desc", null

  const ProductReviewLoaded({
    required this.reviews,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.hasMoreData,
    this.isLoadingMore = false,
    this.productAverageRating = 0.0, // ✅ Mặc định 0
    this.productTotalReviews = 0, // ✅ Mặc định 0
    this.selectedRating,
    this.hasComment,
    this.hasMedia,
    this.sortBy,
  });

  @override
  List<Object?> get props => [
    reviews,
    totalElements,
    totalPages,
    currentPage,
    hasMoreData,
    isLoadingMore,
    productAverageRating,
    productTotalReviews,
    selectedRating,
    hasComment,
    hasMedia,
    sortBy,
  ];

  ProductReviewLoaded copyWith({
    List<ProductReviewResponse>? reviews,
    int? totalElements,
    int? totalPages,
    int? currentPage,
    bool? hasMoreData,
    bool? isLoadingMore,
    double? productAverageRating,
    int? productTotalReviews,
    int? selectedRating,
    bool? hasComment,
    bool? hasMedia,
    String? sortBy,
  }) {
    return ProductReviewLoaded(
      reviews: reviews ?? this.reviews,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      productAverageRating: productAverageRating ?? this.productAverageRating,
      productTotalReviews: productTotalReviews ?? this.productTotalReviews,
      selectedRating: selectedRating ?? this.selectedRating,
      hasComment: hasComment ?? this.hasComment,
      hasMedia: hasMedia ?? this.hasMedia,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

/// ❌ Error State
class ProductReviewError extends ProductReviewState {
  final String message;

  const ProductReviewError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// ✅ Review Created Success
class ProductReviewCreated extends ProductReviewState {
  final ProductReviewResponse review;

  const ProductReviewCreated({required this.review});

  @override
  List<Object?> get props => [review];
}

/// ✅ Review Updated Success
class ProductReviewUpdated extends ProductReviewState {
  final ProductReviewResponse review;

  const ProductReviewUpdated({required this.review});

  @override
  List<Object?> get props => [review];
}

/// ✅ Review Deleted Success
class ProductReviewDeleted extends ProductReviewState {
  const ProductReviewDeleted();
}

/// ✅ Shop Reply Created Success
class ShopReplyCreated extends ProductReviewState {
  final ProductReviewResponse review;

  const ShopReplyCreated({required this.review});

  @override
  List<Object?> get props => [review];
}

/// ✅ Shop Reply Updated Success
class ShopReplyUpdated extends ProductReviewState {
  final ProductReviewResponse review;

  const ShopReplyUpdated({required this.review});

  @override
  List<Object?> get props => [review];
}

// ==================== ADMIN REVIEW SEARCH STATES ====================

/// ⏳ [ADMIN] Loading State - Đang tải dữ liệu lần đầu
class AdminReviewLoading extends ProductReviewState {
  const AdminReviewLoading();
}

/// 🔄 [ADMIN] Refreshing State - Đang refresh dữ liệu (không hiện skeleton)
class AdminReviewRefreshing extends ProductReviewState {
  final List<AdminReviewResponse> currentReviews;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final AdminReviewFilterState filterState;

  const AdminReviewRefreshing({
    required this.currentReviews,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
    required this.filterState,
  });

  @override
  List<Object?> get props => [
    currentReviews,
    totalElements,
    totalPages,
    currentPage,
    pageSize,
    filterState,
  ];
}

/// ✅ [ADMIN] Loaded State - Đã tải dữ liệu thành công
class AdminReviewLoaded extends ProductReviewState {
  final List<AdminReviewResponse> reviews;
  final int totalElements;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final bool isLastPage;
  final AdminReviewFilterState filterState;

  const AdminReviewLoaded({
    required this.reviews,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
    required this.isLastPage,
    required this.filterState,
  });

  @override
  List<Object?> get props => [
    reviews,
    totalElements,
    totalPages,
    currentPage,
    pageSize,
    isLastPage,
    filterState,
  ];

  /// Copy with để giữ lại state hiện tại khi cập nhật
  AdminReviewLoaded copyWith({
    List<AdminReviewResponse>? reviews,
    int? totalElements,
    int? totalPages,
    int? currentPage,
    int? pageSize,
    bool? isLastPage,
    AdminReviewFilterState? filterState,
  }) {
    return AdminReviewLoaded(
      reviews: reviews ?? this.reviews,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      isLastPage: isLastPage ?? this.isLastPage,
      filterState: filterState ?? this.filterState,
    );
  }
}

/// ❌ [ADMIN] Error State
class AdminReviewError extends ProductReviewState {
  final String message;
  final AdminReviewFilterState? filterState;

  const AdminReviewError({required this.message, this.filterState});

  @override
  List<Object?> get props => [message, filterState];
}

/// 📋 [ADMIN] Filter State - Lưu trữ các bộ lọc đang áp dụng
///
/// State này được giữ lại khi điều hướng để user không mất dữ liệu
class AdminReviewFilterState extends Equatable {
  final String? keyword; // Tìm kiếm theo nội dung review hoặc tên user
  final String? replyStatus; // "all", "replied", "not_replied"
  final String? rating; // "all", "1", "2", "3", "4", "5"
  final bool? hasMedia; // Có hình ảnh/video

  const AdminReviewFilterState({
    this.keyword,
    this.replyStatus,
    this.rating,
    this.hasMedia,
  });

  /// Check if có bộ lọc nào đang được áp dụng không
  bool get hasActiveFilters {
    return (keyword != null && keyword!.isNotEmpty) ||
        (replyStatus != null && replyStatus != 'all') ||
        (rating != null && rating != 'all') ||
        hasMedia != null;
  }

  /// Reset tất cả bộ lọc
  AdminReviewFilterState reset() {
    return const AdminReviewFilterState();
  }

  /// Copy with để cập nhật một phần filter
  AdminReviewFilterState copyWith({
    String? keyword,
    String? replyStatus,
    String? rating,
    bool? hasMedia,
    bool clearKeyword = false,
    bool clearReplyStatus = false,
    bool clearRating = false,
    bool clearHasMedia = false,
  }) {
    return AdminReviewFilterState(
      keyword: clearKeyword ? null : (keyword ?? this.keyword),
      replyStatus: clearReplyStatus ? null : (replyStatus ?? this.replyStatus),
      rating: clearRating ? null : (rating ?? this.rating),
      hasMedia: clearHasMedia ? null : (hasMedia ?? this.hasMedia),
    );
  }

  @override
  List<Object?> get props => [keyword, replyStatus, rating, hasMedia];
}
