// lib/features/mobilePlaform/15_product_detail/cubit/mobile_review_list_state.dart

import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart';

/// 📱 Mobile Review List State (cho màn hình xem tất cả reviews với scroll load more)
abstract class MobileReviewListState extends Equatable {
  const MobileReviewListState();

  @override
  List<Object?> get props => [];
}

/// 🔵 Initial state
class MobileReviewListInitial extends MobileReviewListState {
  const MobileReviewListInitial();
}

/// ⏳ Loading state (chỉ khi không có cache và chưa có data)
class MobileReviewListLoading extends MobileReviewListState {
  const MobileReviewListLoading();
}

/// ✅ Loaded state với SWR support và pagination
class MobileReviewListLoaded extends MobileReviewListState {
  final List<ProductReviewResponse> reviews;
  final double averageRating;
  final int totalReviews;
  final int currentPage; // 0-indexed
  final bool hasMoreData;
  final bool isLoadingMore; // Đang load more
  final bool isFromCache; // Dữ liệu từ cache hay server
  final int? selectedRating; // Filter: rating (1-5)
  final bool? hasComment; // Filter: có comment
  final bool? hasMedia; // Filter: có media
  final String? sortBy; // Filter: "rating_asc" | "rating_desc"

  const MobileReviewListLoaded({
    required this.reviews,
    required this.averageRating,
    required this.totalReviews,
    required this.currentPage,
    required this.hasMoreData,
    this.isLoadingMore = false,
    this.isFromCache = false,
    this.selectedRating,
    this.hasComment,
    this.hasMedia,
    this.sortBy,
  });

  /// Copy with để update state
  MobileReviewListLoaded copyWith({
    List<ProductReviewResponse>? reviews,
    double? averageRating,
    int? totalReviews,
    int? currentPage,
    bool? hasMoreData,
    bool? isLoadingMore,
    bool? isFromCache,
    int? selectedRating,
    bool? hasComment,
    bool? hasMedia,
    String? sortBy,
  }) {
    return MobileReviewListLoaded(
      reviews: reviews ?? this.reviews,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      currentPage: currentPage ?? this.currentPage,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFromCache: isFromCache ?? this.isFromCache,
      selectedRating: selectedRating ?? this.selectedRating,
      hasComment: hasComment ?? this.hasComment,
      hasMedia: hasMedia ?? this.hasMedia,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  @override
  List<Object?> get props => [
    reviews,
    averageRating,
    totalReviews,
    currentPage,
    hasMoreData,
    isLoadingMore,
    isFromCache,
    selectedRating,
    hasComment,
    hasMedia,
    sortBy,
  ];
}

/// ❌ Error state
class MobileReviewListError extends MobileReviewListState {
  final String message;

  const MobileReviewListError({required this.message});

  @override
  List<Object?> get props => [message];
}
