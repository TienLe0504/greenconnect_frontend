// lib/features/16_CheckOut/Widget/CheckOutSkeleton.dart
import 'package:flutter/material.dart';

/// Skeleton loader cho ListOrder
class ListOrderSkeleton extends StatelessWidget {
  final bool isSmallScreen;

  const ListOrderSkeleton({Key? key, this.isSmallScreen = false})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header skeleton (ẩn khi small screen)
          if (!isSmallScreen) _buildHeaderSkeleton(),
          if (!isSmallScreen) const SizedBox(height: 12),

          // Cart items skeleton
          ...List.generate(
            3,
            (index) => Column(
              children: [
                isSmallScreen
                    ? _buildCartItemSkeletonMobile()
                    : _buildCartItemSkeleton(),
                if (index < 2)
                  Padding(
                    padding: EdgeInsets.only(
                      left: isSmallScreen ? 0 : 138,
                      top: 12,
                      bottom: 12,
                    ),
                    child: const Divider(
                      height: 0,
                      thickness: 0.4,
                      color: Color(0xFFE0E0E0),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSkeleton() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
      child: Row(
        children: [
          const SizedBox(width: 33),
          _buildShimmer(width: 132, height: 20),
          Expanded(child: Container()),
          const SizedBox(width: 12),
          _buildShimmer(width: 110, height: 20),
          const SizedBox(width: 16),
          _buildShimmer(width: 110, height: 20),
          const SizedBox(width: 12),
          _buildShimmer(width: 112, height: 20),
        ],
      ),
    );
  }

  Widget _buildCartItemSkeleton() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildShimmer(width: 24, height: 24, borderRadius: 4),
        const SizedBox(width: 12),
        _buildShimmer(width: 100, height: 100, borderRadius: 8),
        const SizedBox(width: 16),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildShimmer(width: double.infinity, height: 16),
              const SizedBox(height: 8),
              _buildShimmer(width: 120, height: 14),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _buildShimmer(width: 110, height: 40),
        const SizedBox(width: 16),
        _buildShimmer(width: 110, height: 40, borderRadius: 20),
        const SizedBox(width: 12),
        _buildShimmer(width: 112, height: 20),
      ],
    );
  }

  Widget _buildCartItemSkeletonMobile() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start, // ✅ Start như real layout
      children: [
        // Checkbox - căn giữa với ảnh
        Padding(
          padding: const EdgeInsets.only(top: 38), // ✅ Căn giữa với ảnh 100px
          child: _buildShimmer(width: 24, height: 24, borderRadius: 4),
        ),
        const SizedBox(width: 12),

        // Image
        _buildShimmer(width: 100, height: 100, borderRadius: 8),
        const SizedBox(width: 12),

        // Expanded content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, // ✅ Không chiếm thêm space
            children: [
              // Row: Tên + Số lượng (cùng hàng)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildShimmer(width: double.infinity, height: 16),
                        const SizedBox(height: 4),
                        _buildShimmer(width: 120, height: 14),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildShimmer(
                    width: 110,
                    height: 40,
                    borderRadius: 20,
                  ), // Số lượng
                ],
              ),

              const SizedBox(height: 4),

              // Đơn vị
              _buildShimmer(width: 60, height: 14),

              const SizedBox(height: 8),

              // Row: Đơn giá + Tiền
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildShimmer(width: 100, height: 16),
                  _buildShimmer(width: 100, height: 16),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShimmer({
    required double width,
    required double height,
    double borderRadius = 8,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Skeleton loader cho AreaBuy
class AreaBuySkeleton extends StatelessWidget {
  final bool isCompact;

  const AreaBuySkeleton({Key? key, this.isCompact = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return _buildCompactSkeleton();
    }
    return _buildFullSkeleton();
  }

  Widget _buildFullSkeleton() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildShimmer(width: 24, height: 24, borderRadius: 4),
              const SizedBox(width: 12),
              _buildShimmer(width: 100, height: 20),
              const Spacer(),
              _buildShimmer(width: 80, height: 36, borderRadius: 8),
            ],
          ),
          const SizedBox(height: 20),
          _buildShimmer(width: 150, height: 24),
          const SizedBox(height: 16),
          _buildShimmer(width: double.infinity, height: 20),
          const SizedBox(height: 8),
          _buildShimmer(width: double.infinity, height: 20),
          const SizedBox(height: 24),
          _buildShimmer(width: double.infinity, height: 20),
          const SizedBox(height: 20),
          _buildShimmer(width: double.infinity, height: 48, borderRadius: 8),
        ],
      ),
    );
  }

  Widget _buildCompactSkeleton() {
    return Column(
      children: [
        Row(
          children: [
            _buildShimmer(width: 24, height: 24, borderRadius: 4),
            const SizedBox(width: 12),
            _buildShimmer(width: 100, height: 20),
            const Spacer(),
            _buildShimmer(width: 80, height: 36, borderRadius: 8),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              _buildShimmer(width: double.infinity, height: 20),
              const SizedBox(height: 8),
              _buildShimmer(width: double.infinity, height: 20),
              const SizedBox(height: 16),
              _buildShimmer(width: double.infinity, height: 24),
              const SizedBox(height: 8),
              _buildShimmer(width: 100, height: 16),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildShimmer(width: double.infinity, height: 48, borderRadius: 8),
      ],
    );
  }

  Widget _buildShimmer({
    required double width,
    required double height,
    double borderRadius = 8,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
