// lib/features/15_ProductDetail/cubit/review_state.dart

import 'package:equatable/equatable.dart';
import 'package:green_connect/domain/entities/review_entity.dart';

abstract class ReviewState extends Equatable {
  const ReviewState();

  @override
  List<Object?> get props => [];
}

class ReviewInitial extends ReviewState {
  const ReviewInitial();
}

class ReviewLoading extends ReviewState {
  const ReviewLoading();
}

class ReviewLoaded extends ReviewState {
  final List<Review> reviews;
  final ReviewStats stats;
  final bool hasMoreData;
  final int currentPage;
  final String currentFilter;
  final bool
  isLoadingMore; // ✅ Thêm flag để track loading khi pagination/filter

  const ReviewLoaded({
    required this.reviews,
    required this.stats,
    required this.hasMoreData,
    required this.currentPage,
    required this.currentFilter,
    this.isLoadingMore = false, // ✅ Mặc định false
  });

  @override
  List<Object?> get props => [
    reviews,
    stats,
    hasMoreData,
    currentPage,
    currentFilter,
    isLoadingMore, // ✅ Thêm vào props
  ];

  ReviewLoaded copyWith({
    List<Review>? reviews,
    ReviewStats? stats,
    bool? hasMoreData,
    int? currentPage,
    String? currentFilter,
    bool? isLoadingMore, // ✅ Thêm parameter
  }) {
    return ReviewLoaded(
      reviews: reviews ?? this.reviews,
      stats: stats ?? this.stats,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
      currentFilter: currentFilter ?? this.currentFilter,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore, // ✅ Thêm vào copyWith
    );
  }
}

class ReviewError extends ReviewState {
  final String message;

  const ReviewError({required this.message});

  @override
  List<Object?> get props => [message];
}
