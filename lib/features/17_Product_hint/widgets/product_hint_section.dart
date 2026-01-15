import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';
import '../cubit/product_hint_cubit.dart';
import '../cubit/product_hint_state.dart';
import 'product_hint_skeleton.dart';

/// Widget hiển thị danh sách sản phẩm gợi ý (15 sản phẩm)
/// ✅ KHÔNG infinite scroll - load một lần duy nhất
/// Xuất hiện sau khi scroll hết lịch sử đơn hàng
class ProductHintSection extends StatefulWidget {
  const ProductHintSection({Key? key}) : super(key: key);

  @override
  State<ProductHintSection> createState() => _ProductHintSectionState();
}

class _ProductHintSectionState extends State<ProductHintSection> {
  late ProductHintCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ProductHintCubit>();
    _cubit.loadProductHints();
  }

  /// ✅ Tính số cột dựa vào breakpoint chi tiết (giống VerticalSavedProducts)
  int _getCrossAxisCount(double screenWidth) {
    if (screenWidth >= 1535) return 5;
    if (screenWidth >= 1450) return 5;
    if (screenWidth >= 1000) return 4;
    if (screenWidth >= 880) return 3;
    if (screenWidth >= 700) return 2;
    if (screenWidth >= 571) return 3;
    return 2;
  }

  /// ✅ Tính spacing dựa vào screen width
  double _getSpacing(double screenWidth) {
    if (screenWidth >= 1200) return 16.0;
    if (screenWidth >= 768) return 12.0;
    return 8.0;
  }

  /// ✅ Tính card height dựa vào screen width
  static double getCardHeight({required double screenWidth}) {
    if (screenWidth >= 1535) return 420;
    if (screenWidth >= 1450) return 420;
    if (screenWidth >= 1000) return 450;
    if (screenWidth >= 880) return 480;
    if (screenWidth >= 700) return 560;
    if (screenWidth >= 571) return 320;
    return 320;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductHintCubit, ProductHintState>(
      builder: (context, state) {
        if (state is ProductHintLoading) {
          return _buildSkeletonGrid();
        }

        if (state is ProductHintLoaded) {
          return _buildProductGrid(state);
        }

        if (state is ProductHintError) {
          return _buildErrorState(state.message);
        }

        if (state is ProductHintEmpty) {
          return const SizedBox.shrink();
        }

        return const SizedBox.shrink();
      },
    );
  }

  /// Build danh sách sản phẩm (15 sản phẩm, không infinite scroll)
  Widget _buildProductGrid(ProductHintLoaded state) {
    final products = state.products;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tiêu đề
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Text(
            'Sản phẩm gợi ý',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),

        // Grid sản phẩm - Responsive layout (giống VerticalSavedProducts)
        LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = MediaQuery.of(context).size.width;
            final crossAxisCount = _getCrossAxisCount(screenWidth);
            final spacing = _getSpacing(screenWidth);

            final desiredCardHeight = getCardHeight(screenWidth: screenWidth);

            // ✅ Fix padding overflow: tính available width chính xác
            final availableWidth =
                screenWidth - (spacing * (crossAxisCount - 1)) - 24;
            final itemWidth = availableWidth / crossAxisCount;
            final dynamicAspectRatio = itemWidth / desiredCardHeight;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: dynamicAspectRatio,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return ProductCard(product: products[index]);
              },
            );
          },
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  /// Build skeleton loading grid
  Widget _buildSkeletonGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Skeleton tiêu đề
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Container(
            width: 150,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        // Skeleton grid - Responsive layout (giống VerticalSavedProducts)
        LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = MediaQuery.of(context).size.width;
            final crossAxisCount = _getCrossAxisCount(screenWidth);
            final spacing = _getSpacing(screenWidth);

            final desiredCardHeight = getCardHeight(screenWidth: screenWidth);

            // ✅ Fix padding overflow: tính available width chính xác
            final availableWidth =
                screenWidth - (spacing * (crossAxisCount - 1)) - 24;
            final itemWidth = availableWidth / crossAxisCount;
            final dynamicAspectRatio = itemWidth / desiredCardHeight;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: dynamicAspectRatio,
              ),
              itemCount: 6, // Show 6 skeleton items
              itemBuilder: (context, index) {
                return const ProductHintSkeleton();
              },
            );
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  /// Build error state
  Widget _buildErrorState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(
            'Không thể tải sản phẩm gợi ý',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              _cubit.retryLoadProductHints();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1976D2),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
