// lib/features/15_ProductDetail/LoadingReviewList.dart

import 'package:flutter/material.dart';

/// Loading skeleton cho danh sách reviews
/// Hiển thị 5 review items giả khi đang load
class LoadingReviewList extends StatefulWidget {
  const LoadingReviewList({Key? key}) : super(key: key);

  @override
  State<LoadingReviewList> createState() => _LoadingReviewListState();
}

class _LoadingReviewListState extends State<LoadingReviewList>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(5, (index) => _buildReviewItemSkeleton()),
    );
  }

  Widget _buildReviewItemSkeleton() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar skeleton
          _buildShimmerBox(width: 48, height: 48, borderRadius: 24),

          const SizedBox(width: 16),

          // Content skeleton
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                _buildShimmerBox(width: 150, height: 16),
                const SizedBox(height: 8),

                // Stars
                _buildShimmerBox(width: 100, height: 14),
                const SizedBox(height: 8),

                // Date
                _buildShimmerBox(width: 80, height: 12),
                const SizedBox(height: 12),

                // Comment (3 lines)
                _buildShimmerBox(width: double.infinity, height: 14),
                const SizedBox(height: 6),
                _buildShimmerBox(width: double.infinity, height: 14),
                const SizedBox(height: 6),
                _buildShimmerBox(width: 200, height: 14),

                const SizedBox(height: 12),

                // Media gallery
                Row(
                  children: [
                    _buildShimmerBox(width: 80, height: 80, borderRadius: 8),
                    const SizedBox(width: 8),
                    _buildShimmerBox(width: 80, height: 80, borderRadius: 8),
                    const SizedBox(width: 8),
                    _buildShimmerBox(width: 80, height: 80, borderRadius: 8),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Widget shimmer box với animation gradient
  Widget _buildShimmerBox({
    required double width,
    required double height,
    double borderRadius = 4,
  }) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Color(0xFFE0E0E0),
                Color(0xFFF5F5F5),
                Color(0xFFE0E0E0),
              ],
              stops: [
                _shimmerController.value - 0.3,
                _shimmerController.value,
                _shimmerController.value + 0.3,
              ].map((stop) => stop.clamp(0.0, 1.0)).toList(),
            ),
          ),
        );
      },
    );
  }
}
