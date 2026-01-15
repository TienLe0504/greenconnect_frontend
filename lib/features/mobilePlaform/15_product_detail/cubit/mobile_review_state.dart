// lib/features/mobilePlaform/15_product_detail/cubit/mobile_review_state.dart

import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/models/product_review_model.dart';

/// 📱 Mobile Review State with SWR support
abstract class MobileReviewState extends Equatable {
  const MobileReviewState();

  @override
  List<Object?> get props => [];
}

/// 🔵 Initial state
class MobileReviewInitial extends MobileReviewState {
  const MobileReviewInitial();
}

/// ⏳ Loading state (chỉ khi không có cache)
class MobileReviewLoading extends MobileReviewState {
  const MobileReviewLoading();
}

/// ✅ Loaded state với SWR support
class MobileReviewLoaded extends MobileReviewState {
  final List<ProductReviewResponse> reviews; // ✅ Tối đa 3 reviews
  final double averageRating;
  final int totalReviews;
  final bool isFromCache; // ✅ Đánh dấu dữ liệu từ cache hay server

  const MobileReviewLoaded({
    required this.reviews,
    required this.averageRating,
    required this.totalReviews,
    this.isFromCache = false,
  });

  @override
  List<Object?> get props => [
    reviews,
    averageRating,
    totalReviews,
    isFromCache,
  ];
}

/// ❌ Error state
class MobileReviewError extends MobileReviewState {
  final String message;

  const MobileReviewError({required this.message});

  @override
  List<Object?> get props => [message];
}
