// lib/features/2_products/widgets/LoadingProductCard.dart

import 'package:flutter/material.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';

/// Loading skeleton card với hiệu ứng shimmer như Shopee
/// Hiển thị khi đang load dữ liệu sản phẩm
class LoadingProductCard extends StatefulWidget {
  final ProductCardSize size;

  const LoadingProductCard({super.key, this.size = ProductCardSize.medium});

  @override
  State<LoadingProductCard> createState() => _LoadingProductCardState();
}

class _LoadingProductCardState extends State<LoadingProductCard>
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
    final dimensions = _getDimensions();

    return Container(
      width: dimensions['width'],
      height: dimensions['height'],
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Skeleton cho phần ảnh
            _buildShimmerBox(
              width: dimensions['width']!,
              height: dimensions['imageHeight']!,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
            ),

            // ✅ Skeleton cho phần thông tin
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(dimensions['padding']!),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Skeleton giá
                    Row(
                      children: [
                        _buildShimmerBox(width: 60, height: 18),
                        const SizedBox(width: 8),
                        _buildShimmerBox(width: 45, height: 14),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Skeleton tên sản phẩm (2 dòng)
                    _buildShimmerBox(
                      width: dimensions['width']! - dimensions['padding']! * 2,
                      height: 14,
                    ),
                    const SizedBox(height: 6),
                    _buildShimmerBox(
                      width:
                          (dimensions['width']! - dimensions['padding']! * 2) *
                          0.7,
                      height: 14,
                    ),

                    const Spacer(),

                    // Skeleton rating và số lượng đã bán
                    Row(
                      children: [
                        _buildShimmerBox(width: 70, height: 12),
                        const SizedBox(width: 8),
                        _buildShimmerBox(width: 50, height: 12),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget shimmer box với animation gradient
  Widget _buildShimmerBox({
    required double width,
    required double height,
    BorderRadius? borderRadius,
  }) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: borderRadius ?? BorderRadius.circular(4),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFE0E0E0), // Xám đậm
                const Color(0xFFF0F0F0), // Xám nhạt - tăng độ sáng
                const Color(0xFFE0E0E0), // Xám đậm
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

  /// Lấy kích thước tương ứng với ProductCardSize
  Map<String, double> _getDimensions() {
    switch (widget.size) {
      case ProductCardSize.small:
        return {'width': 140, 'height': 250, 'imageHeight': 120, 'padding': 8};
      case ProductCardSize.medium:
        return {'width': 180, 'height': 310, 'imageHeight': 160, 'padding': 10};
      case ProductCardSize.large:
        return {'width': 220, 'height': 370, 'imageHeight': 200, 'padding': 14};
    }
  }
}
