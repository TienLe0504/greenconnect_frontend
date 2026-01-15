import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_cubit.dart';
import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_state.dart';
import 'package:green_connect/features/mobilePlaform/1_home/wigdet/product/ProductVerticalMobile.dart';
import 'package:shimmer/shimmer.dart';

/// Section cho Find Mobile
/// Sử dụng ElasticsearchSearchCubit để hiển thị kết quả tìm kiếm
/// Favorites được quản lý tự động bởi FavoritesCubit trong ProductCartMobile
class FindMobileSection extends StatelessWidget {
  final ScrollController scrollController;
  final String searchQuery;

  const FindMobileSection({
    Key? key,
    required this.scrollController,
    required this.searchQuery,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ElasticsearchSearchCubit, ElasticsearchSearchState>(
      builder: (context, state) {
        // ✅ Loading state
        if (state is ElasticsearchSearchLoading) {
          return _buildLoadingSkeleton();
        }

        // ✅ Error state
        if (state is ElasticsearchSearchError) {
          return _buildErrorState(state.message);
        }

        // ✅ Loaded state
        if (state is ElasticsearchSearchLoaded) {
          if (state.products.isEmpty) {
            return _buildEmptyState();
          }

          return SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ✅ Spacing để tránh navbar che
                SizedBox(height: kToolbarHeight + 52),
                // MediaQuery.of(context).padding.top +
                // Hiển thị thông tin tìm kiếm
                // if (searchQuery.isNotEmpty)
                //   Padding(
                //     padding: const EdgeInsets.all(16),
                //     child: Text(
                //       'Kết quả tìm kiếm cho "$searchQuery" (${state.totalElements} sản phẩm)',
                //       style: const TextStyle(
                //         fontFamily: 'Montserrat',
                //         fontSize: 16,
                //         fontWeight: FontWeight.bold,
                //         color: Color(0xFF212121),
                //       ),
                //     ),
                //   ),

                // Product Grid
                ProductVerticalMobile(
                  products: state.products,
                  onAddToCart: (product) {
                    debugPrint('🛒 Thêm vào giỏ: ${product.name}');
                  },
                ),

                // Loading more indicator với dots
                if (state.isLoadingMore)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildLoadingDot(delay: 0),
                        const SizedBox(width: 8),
                        _buildLoadingDot(delay: 200),
                      ],
                    ),
                  ),

                // Thông báo hết sản phẩm
                if (!state.hasNextPage && state.products.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Đã hiển thị tất cả sản phẩm',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ),

                // Padding bottom để tránh bị che và đảm bảo scroll trigger
                SizedBox(height: 120 + MediaQuery.of(context).padding.bottom),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildLoadingSkeleton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 16,
                color: Color(0xFF757575),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Color(0xFFBDBDBD)),
            const SizedBox(height: 16),
            Text(
              searchQuery.isNotEmpty
                  ? 'Không tìm thấy sản phẩm nào cho "$searchQuery"'
                  : 'Không có sản phẩm nào',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF757575),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingDot({required int delay}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return FutureBuilder(
          future: Future.delayed(Duration(milliseconds: delay)),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF2196F3),
                  shape: BoxShape.circle,
                ),
              );
            }
            return AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(value),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      },
    );
  }
}
