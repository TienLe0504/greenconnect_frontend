// lib/features/15_ProductDetail/LoadingProductDetail.dart

import 'package:flutter/material.dart';
import 'package:green_connect/core/utils/device_utils.dart';

/// Loading skeleton cho Product Detail Section
/// Hiển thị khi đang load dữ liệu sản phẩm
class LoadingProductDetail extends StatefulWidget {
  const LoadingProductDetail({Key? key}) : super(key: key);

  @override
  State<LoadingProductDetail> createState() => _LoadingProductDetailState();
}

class _LoadingProductDetailState extends State<LoadingProductDetail>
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
    final isDesktop = DeviceUtils.isDesktop(context);
    final isTablet = DeviceUtils.isTablet(context);

    if (isDesktop) {
      return _buildDesktopLayout();
    } else {
      return _buildMobileTabletLayout(isTablet);
    }
  }

  Widget _buildDesktopLayout() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Skeleton cho phần ảnh (45%)
          Expanded(flex: 45, child: _buildImageSkeleton()),

          const SizedBox(width: 40),

          // ✅ Skeleton cho phần thông tin (55%)
          Expanded(flex: 55, child: _buildInfoSkeleton()),
        ],
      ),
    );
  }

  Widget _buildMobileTabletLayout(bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 24.0 : 16.0,
        vertical: 16.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Skeleton ảnh
          _buildImageSkeleton(),
          const SizedBox(height: 24),

          // Skeleton thông tin
          _buildInfoSkeleton(),
        ],
      ),
    );
  }

  Widget _buildImageSkeleton() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Thumbnail list
        Column(
          children: List.generate(
            5,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildShimmerBox(width: 64, height: 64, borderRadius: 8),
            ),
          ),
        ),

        const SizedBox(width: 16),

        // Main image
        Expanded(
          child: _buildShimmerBox(
            width: double.infinity,
            height: 400,
            borderRadius: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Brand
        _buildShimmerBox(width: 100, height: 16),
        const SizedBox(height: 12),

        // Product name (3 lines)
        _buildShimmerBox(width: double.infinity, height: 18),
        const SizedBox(height: 8),
        _buildShimmerBox(width: double.infinity, height: 18),
        const SizedBox(height: 8),
        _buildShimmerBox(width: 200, height: 18),

        const SizedBox(height: 16),

        // Rating & sold
        Row(
          children: [
            _buildShimmerBox(width: 150, height: 20),
            const SizedBox(width: 16),
            _buildShimmerBox(width: 100, height: 20),
          ],
        ),

        const SizedBox(height: 24),

        // Price section
        Row(
          children: [
            _buildShimmerBox(width: 80, height: 28),
            const SizedBox(width: 12),
            _buildShimmerBox(width: 50, height: 24),
            const SizedBox(width: 12),
            _buildShimmerBox(width: 60, height: 20),
          ],
        ),

        const SizedBox(height: 24),

        // Variants
        _buildShimmerBox(width: 100, height: 16),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildShimmerBox(width: 80, height: 40, borderRadius: 20),
            const SizedBox(width: 12),
            _buildShimmerBox(width: 80, height: 40, borderRadius: 20),
            const SizedBox(width: 12),
            _buildShimmerBox(width: 80, height: 40, borderRadius: 20),
          ],
        ),

        const SizedBox(height: 24),

        // Stock status
        _buildShimmerBox(width: 120, height: 16),

        const SizedBox(height: 16),

        // Quantity
        _buildShimmerBox(width: 100, height: 16),
        const SizedBox(height: 12),
        _buildShimmerBox(width: 140, height: 44, borderRadius: 6),

        const SizedBox(height: 24),

        // Action buttons
        Row(
          children: [
            _buildShimmerBox(width: 50, height: 50, borderRadius: 8),
            const SizedBox(width: 16),
            Expanded(
              child: _buildShimmerBox(
                width: double.infinity,
                height: 50,
                borderRadius: 8,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildShimmerBox(
                width: double.infinity,
                height: 50,
                borderRadius: 8,
              ),
            ),
          ],
        ),

        const SizedBox(height: 40),

        // Description section
        const Divider(thickness: 1.5, color: Color(0xFFDDE2E8)),
        const SizedBox(height: 24),

        _buildShimmerBox(width: 150, height: 20),
        const SizedBox(height: 16),
        _buildShimmerBox(width: double.infinity, height: 14),
        const SizedBox(height: 8),
        _buildShimmerBox(width: double.infinity, height: 14),
        const SizedBox(height: 8),
        _buildShimmerBox(width: double.infinity, height: 14),
        const SizedBox(height: 8),
        _buildShimmerBox(width: 250, height: 14),
      ],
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
