// lib/features/13_account/form_order/widgets_order/order_detail_widgets/OrderDetailSkeleton.dart
import 'package:flutter/material.dart';

class OrderDetailSkeleton extends StatelessWidget {
  const OrderDetailSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header skeleton
        _buildSkeletonBox(height: 60, margin: EdgeInsets.zero),
        const Divider(height: 1, thickness: 1),

        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timeline and Address row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildTimelineSkeleton()),
                  const SizedBox(width: 24),
                  Expanded(child: _buildAddressSkeleton()),
                ],
              ),
              const SizedBox(height: 24),

              // Products section
              _buildProductsSkeleton(),
              const SizedBox(height: 24),

              // Payment section
              _buildPaymentSkeleton(),
              const SizedBox(height: 24),

              // Action buttons
              _buildSkeletonBox(height: 48, width: 150),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSkeletonBox(height: 20, width: 120),
        const SizedBox(height: 16),
        ...List.generate(
          3,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSkeletonBox(height: 16, width: 100),
                const SizedBox(height: 8),
                _buildSkeletonBox(height: 14, width: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSkeletonBox(height: 20, width: 120),
        const SizedBox(height: 16),
        _buildSkeletonBox(height: 16, width: double.infinity),
        const SizedBox(height: 8),
        _buildSkeletonBox(height: 16, width: double.infinity),
        const SizedBox(height: 8),
        _buildSkeletonBox(height: 16, width: 150),
      ],
    );
  }

  Widget _buildProductsSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSkeletonBox(height: 20, width: 150),
        const SizedBox(height: 16),
        ...List.generate(
          2,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSkeletonBox(height: 80, width: 80),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSkeletonBox(height: 16, width: double.infinity),
                      const SizedBox(height: 8),
                      _buildSkeletonBox(height: 14, width: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSkeletonBox(height: 20, width: 150),
        const SizedBox(height: 16),
        ...List.generate(
          4,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSkeletonBox(height: 14, width: 100),
                _buildSkeletonBox(height: 14, width: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkeletonBox({
    required double height,
    double? width,
    EdgeInsets margin = const EdgeInsets.all(0),
  }) {
    return Container(
      margin: margin,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
