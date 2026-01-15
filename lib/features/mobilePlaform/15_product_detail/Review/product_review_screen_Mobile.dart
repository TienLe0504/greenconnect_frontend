import 'package:flutter/material.dart';
import 'package:green_connect/domain/entities/review_entity.dart';
import 'package:green_connect/features/mobilePlaform/2_header/mobile_scafold.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/Review/NavbarReviewMobile.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/Review/ReviewSectionMobile.dart';

/// Màn hình hiển thị tất cả reviews của sản phẩm
class ProductReviewScreenMobile extends StatefulWidget {
  final String productId;
  final int totalReviews;
  final double averageRating;

  const ProductReviewScreenMobile({
    Key? key,
    required this.productId,
    required this.totalReviews,
    required this.averageRating,
  }) : super(key: key);

  @override
  State<ProductReviewScreenMobile> createState() =>
      _ProductReviewScreenMobileState();
}

class _ProductReviewScreenMobileState extends State<ProductReviewScreenMobile> {
  final ScrollController _scrollController = ScrollController();
  String _selectedFilter = 'all';
  List<Review> _reviews = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 0;
  static const int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Load reviews từ API hoặc mock data
  Future<void> _loadReviews({bool reset = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      if (reset) {
        _currentPage = 0;
        _reviews.clear();
        _hasMore = true;
      }
    });

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock data
    final newReviews = _generateMockReviews(
      page: _currentPage,
      pageSize: _pageSize,
      filter: _selectedFilter,
    );

    setState(() {
      _reviews.addAll(newReviews);
      _currentPage++;
      _hasMore = newReviews.length == _pageSize;
      _isLoading = false;
    });
  }

  /// Thay đổi filter
  void _onFilterChanged(String filter) {
    if (_selectedFilter == filter) return;

    setState(() {
      _selectedFilter = filter;
    });

    // Scroll về đầu trang
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );

    // Reset và load lại data
    _loadReviews(reset: true);
  }

  /// Generate mock reviews
  List<Review> _generateMockReviews({
    required int page,
    required int pageSize,
    required String filter,
  }) {
    final List<Review> mockReviews = [];

    // Nếu page lớn hơn 3, không còn data
    if (page > 3) return [];

    for (int i = 0; i < pageSize; i++) {
      final index = page * pageSize + i;

      // Tạo rating dựa trên filter
      double rating;
      if (filter == 'rating_asc') {
        rating = 1.0 + (index % 5).toDouble();
      } else if (filter == 'rating_desc') {
        rating = 5.0 - (index % 5).toDouble();
      } else {
        rating = 3.0 + (index % 3).toDouble();
      }

      // Tạo comment
      String comment;
      if (filter == 'with_comment') {
        comment =
            'Sản phẩm rất tốt, tươi ngon, đóng gói cẩn thận. Giao hàng nhanh, nhân viên nhiệt tình. Tôi sẽ mua lại lần sau. Cảm ơn shop! Đây là lần thứ ${index + 1} tôi mua ở đây.';
      } else {
        final comments = [
          'Tốt!',
          'Sản phẩm chất lượng, giao hàng nhanh. Rất hài lòng!',
          'Đóng gói cẩn thận, sản phẩm tươi ngon',
          'Giá cả hợp lý, chất lượng tốt',
          'Sẽ ủng hộ shop lâu dài',
        ];
        comment = comments[index % comments.length];
      }

      // Tạo media
      List<String> mediaUrls = [];
      if (filter == 'with_media' || index % 2 == 0) {
        final imageCount = (index % 3) + 1; // 1-3 ảnh
        for (int j = 0; j < imageCount; j++) {
          mediaUrls.add(
            'https://via.placeholder.com/300x300.png?text=Review+${index + 1}+Img+${j + 1}',
          );
        }
        // Thêm video cho một số review
        if (index % 3 == 0) {
          mediaUrls.add('https://www.example.com/video${index + 1}.mp4');
        }
      }

      mockReviews.add(
        Review(
          id: 'review_$index',
          userId: 'user_$index',
          userName: 'Người dùng ${index + 1}',
          userAvatar: 'https://i.pravatar.cc/150?img=${(index % 70) + 1}',
          rating: rating,
          comment: comment,
          mediaUrls: mediaUrls,
          createdAt: DateTime.now().subtract(Duration(days: index)),
        ),
      );
    }

    return mockReviews;
  }

  @override
  Widget build(BuildContext context) {
    return MobileScaffold(
      appBar: NavbarReviewMobile(
        onBackPressed: () => Navigator.of(context).pop(),
        totalReviews: widget.totalReviews,
        selectedFilter: _selectedFilter,
        onFilterChanged: _onFilterChanged,
      ),
      body: Column(
        children: [
          // Spacing cho navbar
          SizedBox(
            height:
                MediaQuery.of(context).padding.top +
                kToolbarHeight +
                50, // Navbar height + filter height
          ),

          // Review list
          Expanded(
            child: ReviewSectionMobile(
              reviews: _reviews,
              scrollController: _scrollController,
              isLoading: _isLoading,
              hasMore: _hasMore,
              onLoadMore: () => _loadReviews(),
            ),
          ),
        ],
      ),
    );
  }
}
