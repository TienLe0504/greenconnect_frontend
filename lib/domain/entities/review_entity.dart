// lib/domain/entities/review_entity.dart

import 'package:equatable/equatable.dart';

class Review extends Equatable {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final double rating;
  final String comment;
  final List<String> mediaUrls; // Ảnh/video
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.rating,
    required this.comment,
    required this.mediaUrls,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    userName,
    userAvatar,
    rating,
    comment,
    mediaUrls,
    createdAt,
  ];
}

class ReviewStats extends Equatable {
  final double averageRating;
  final int totalReviews;
  final Map<int, int> starDistribution; // {5: 120, 4: 45, 3: 10, 2: 5, 1: 2}

  const ReviewStats({
    required this.averageRating,
    required this.totalReviews,
    required this.starDistribution,
  });

  @override
  List<Object?> get props => [averageRating, totalReviews, starDistribution];
}
