// lib/features/mobilePlaform/1_home/wigdet/product/ProductSkeleton.dart

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Skeleton loading cho product cards mobile
/// Layout 2 cột giống ProductVerticalMobile
class ProductSkeleton extends StatelessWidget {
  final int itemCount;

  const ProductSkeleton({
    super.key,
    this.itemCount = 14, // ✅ Default 14 items cho mobile
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color.fromARGB(
        255,
        255,
        255,
        255,
      ), // ✅ Nền xanh nhạt giống ProductVerticalMobile
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Cột trái
          Expanded(
            child: Column(
              children: List.generate(
                (itemCount / 2).ceil(),
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12, right: 6),
                  child: _buildSkeletonCard(),
                ),
              ),
            ),
          ),

          // ✅ Cột phải
          Expanded(
            child: Column(
              children: List.generate(
                (itemCount / 2).floor(),
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12, left: 6),
                  child: _buildSkeletonCard(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Skeleton cho ảnh
          _buildShimmer(
            Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
              ),
            ),
          ),

          // ✅ Skeleton cho info section
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tên sản phẩm (3 dòng)
                _buildShimmer(
                  Container(
                    height: 12,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                _buildShimmer(
                  Container(
                    height: 12,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                _buildShimmer(
                  Container(
                    height: 12,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Giá
                _buildShimmer(
                  Container(
                    height: 16,
                    width: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Tag badge
                _buildShimmer(
                  Container(
                    height: 20,
                    width: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 6),

                // Đã bán
                _buildShimmer(
                  Container(
                    height: 20,
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmer(Widget child) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: child,
    );
  }
}
