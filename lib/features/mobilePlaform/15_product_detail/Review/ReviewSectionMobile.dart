import 'package:flutter/material.dart';
import 'package:green_connect/domain/entities/review_entity.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/Review/ReviewDetailMobile.dart';

/// Widget section chứa danh sách reviews với infinite scroll
class ReviewSectionMobile extends StatefulWidget {
  final List<Review> reviews;
  final ScrollController scrollController;
  final bool isLoading;
  final bool hasMore;
  final VoidCallback onLoadMore;

  const ReviewSectionMobile({
    Key? key,
    required this.reviews,
    required this.scrollController,
    required this.isLoading,
    required this.hasMore,
    required this.onLoadMore,
  }) : super(key: key);

  @override
  State<ReviewSectionMobile> createState() => _ReviewSectionMobileState();
}

class _ReviewSectionMobileState extends State<ReviewSectionMobile> {
  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (widget.scrollController.position.pixels >=
        widget.scrollController.position.maxScrollExtent - 200) {
      if (!widget.isLoading && widget.hasMore) {
        widget.onLoadMore();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: widget.reviews.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              controller: widget.scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: widget.reviews.length + (widget.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == widget.reviews.length) {
                  return _buildLoadingIndicator();
                }
                return ReviewDetailMobile(review: widget.reviews[index]);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.rate_review_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Chưa có đánh giá nào',
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF263283)),
      ),
    );
  }
}
