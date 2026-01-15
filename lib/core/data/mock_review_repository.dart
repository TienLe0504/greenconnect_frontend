// lib/core/data/mock_review_repository.dart

import 'package:green_connect/domain/entities/review_entity.dart';

class MockReviewRepository {
  // ✅ Danh sách avatar URLs thật từ internet
  static const List<String> _avatarUrls = [
    'https://randomuser.me/api/portraits/men/1.jpg',
    'https://randomuser.me/api/portraits/women/1.jpg',
    'https://randomuser.me/api/portraits/men/2.jpg',
    'https://randomuser.me/api/portraits/women/2.jpg',
    'https://randomuser.me/api/portraits/men/3.jpg',
    'https://randomuser.me/api/portraits/women/3.jpg',
    'https://randomuser.me/api/portraits/men/4.jpg',
    'https://randomuser.me/api/portraits/women/4.jpg',
    'https://randomuser.me/api/portraits/men/5.jpg',
    'https://randomuser.me/api/portraits/women/5.jpg',
    'https://randomuser.me/api/portraits/men/6.jpg',
    'https://randomuser.me/api/portraits/women/6.jpg',
    'https://randomuser.me/api/portraits/men/7.jpg',
    'https://randomuser.me/api/portraits/women/7.jpg',
    'https://randomuser.me/api/portraits/men/8.jpg',
    'https://randomuser.me/api/portraits/women/8.jpg',
    'https://randomuser.me/api/portraits/men/9.jpg',
    'https://randomuser.me/api/portraits/women/9.jpg',
    'https://randomuser.me/api/portraits/men/10.jpg',
    'https://randomuser.me/api/portraits/women/10.jpg',
  ];

  // Mock data - 30 reviews
  final List<Review> _allReviews = List.generate(
    30,
    (index) => Review(
      id: 'review_${index + 1}',
      userId: 'user_${(index % 10) + 1}',
      userName: _names[index % _names.length],
      userAvatar:
          _avatarUrls[index % _avatarUrls.length], // ✅ Sử dụng avatar thật
      rating: _ratings[index % _ratings.length],
      comment: _comments[index % _comments.length],
      mediaUrls: index % 3 == 0
          ? [
              'https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png',
              if (index % 5 == 0)
                'https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png',
              if (index % 7 == 0)
                'https://png.pngtree.com/png-clipart/20250416/original/pngtree-durian-fruit-on-transparent-background-png-image_20750732.png',
            ]
          : [],
      createdAt: DateTime.now().subtract(Duration(days: index)),
    ),
  );

  static const List<String> _names = [
    'Nguyễn Văn A',
    'Trần Thị B',
    'Lê Văn C',
    'Phạm Thị D',
    'Hoàng Văn E',
    'Vũ Thị F',
    'Đặng Văn G',
    'Bùi Thị H',
    'Đỗ Văn I',
    'Ngô Thị K',
  ];

  static const List<double> _ratings = [5.0, 5.0, 5.0, 4.0, 4.0, 3.0, 2.0, 1.0];

  static const List<String> _comments = [
    'Sản phẩm rất tốt, chất lượng cao, giao hàng nhanh! Sản phẩm rất tốt, chất lượng cao, giao hàng nhanh! Sản phẩm rất tốt, chất lượng cao, giao hàng nhanh! Sản phẩm rất tốt, chất lượng cao, giao hàng nhanh! Sản phẩm rất tốt, chất lượng cao, giao hàng nhanh! ',
    'Đóng gói cẩn thận, sản phẩm tươi ngon Sản phẩm rất tốt, chất lượng cao, giao hàng nhanh! Sản phẩm rất tốt, chất lượng cao, giao hàng nhanh!',
    'Giá hợp lý, sẽ mua lại lần sau',
    'Chất lượng ổn, đúng mô tả',
    'Sản phẩm bình thường, không có gì đặc biệt',
    'Hơi đắt so với chất lượng',
    'Không như kỳ vọng',
    'Tệ, không đáng tiền',
    'Rất hài lòng với sản phẩm này! 5 sao',
    'Giao hàng hơi chậm nhưng sản phẩm ok',
  ];

  Future<List<Review>> getReviews({
    required String productId,
    required int page,
    required int limit,
    String filter = 'all',
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    List<Review> filtered = List.from(_allReviews);

    // Apply filter
    switch (filter) {
      case 'star_asc':
        filtered.sort((a, b) => a.rating.compareTo(b.rating));
        break;
      case 'star_desc':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'with_comment':
        filtered = filtered.where((r) => r.comment.isNotEmpty).toList();
        break;
      case 'with_media':
        filtered = filtered.where((r) => r.mediaUrls.isNotEmpty).toList();
        break;
      default: // 'all'
        break;
    }

    // Pagination
    final start = (page - 1) * limit;
    final end = start + limit;

    if (start >= filtered.length) return [];

    return filtered.sublist(
      start,
      end > filtered.length ? filtered.length : end,
    );
  }

  Future<ReviewStats> getReviewStats(String productId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    // Calculate stats from all reviews
    final starCounts = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    double totalRating = 0;

    for (var review in _allReviews) {
      final star = review.rating.round();
      starCounts[star] = (starCounts[star] ?? 0) + 1;
      totalRating += review.rating;
    }

    return ReviewStats(
      averageRating: totalRating / _allReviews.length,
      totalReviews: _allReviews.length,
      starDistribution: starCounts,
    );
  }
}
