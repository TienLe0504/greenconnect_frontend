// lib/features/mobilePlaform/1_home/wigdet/product/ProductMobileSection.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/presentation/product_section/cubit/product_section_cubit.dart';
import 'package:green_connect/presentation/product_section/cubit/product_section_state.dart';
import 'ProductVerticalMobile.dart';
import 'ProductSkeleton.dart';

/// Section quản lý danh sách sản phẩm mobile với pagination
/// - Load ban đầu: 14 sản phẩm
/// - Load more: 8 sản phẩm/lần
/// - Hiển thị loading indicator khi load more
/// - Favorites được quản lý tự động bởi FavoritesCubit trong ProductCartMobile
class ProductMobileSection extends StatefulWidget {
  final Function(Product)? onAddToCart;
  final ScrollController scrollController;

  const ProductMobileSection({
    super.key,
    this.onAddToCart,
    required this.scrollController,
  });

  @override
  State<ProductMobileSection> createState() => _ProductMobileSectionState();
}

class _ProductMobileSectionState extends State<ProductMobileSection> {
  bool _isLoadingMore = false;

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
    if (_isLoadingMore) return;

    final maxScroll = widget.scrollController.position.maxScrollExtent;
    final currentScroll = widget.scrollController.position.pixels;
    final threshold = maxScroll - 200; // ✅ Load khi còn 200px đến cuối

    if (currentScroll >= threshold) {
      final cubit = context.read<ProductSectionCubit>();
      final state = cubit.state;

      if (state is ProductSectionLoaded && state.hasMoreData) {
        setState(() => _isLoadingMore = true);
        cubit.loadMoreProducts().then((_) {
          if (mounted) {
            setState(() => _isLoadingMore = false);
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductSectionCubit, ProductSectionState>(
      builder: (context, state) {
        if (state is ProductSectionLoading) {
          // ✅ Hiển thị skeleton khi đang load ban đầu (10 items)
          return const ProductSkeleton(itemCount: 10);
        }

        if (state is ProductSectionError) {
          return Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<ProductSectionCubit>().loadProducts();
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        }

        if (state is ProductSectionLoaded) {
          if (state.products.isEmpty) {
            return Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Không có sản phẩm nào',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              // ✅ Danh sách sản phẩm
              ProductVerticalMobile(
                products: state.products,
                onAddToCart: widget.onAddToCart,
              ),

              // ✅ Loading indicator khi load more (2 chấm xanh dương)
              // ✅ Thêm bottom padding để không bị che bởi bottom navigation (56px + safeArea)
              if (_isLoadingMore)
                Container(
                  padding: EdgeInsets.only(
                    top: 20,
                    bottom: 20 + 56 + MediaQuery.of(context).padding.bottom,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLoadingDot(delay: 0),
                      const SizedBox(width: 8),
                      _buildLoadingDot(delay: 200),
                    ],
                  ),
                ),

              // ✅ Thông báo hết sản phẩm
              // ✅ Thêm bottom padding để không bị che bởi bottom navigation
              if (!state.hasMoreData && state.products.isNotEmpty)
                Container(
                  padding: EdgeInsets.only(
                    top: 20,
                    bottom: 20 + 56 + MediaQuery.of(context).padding.bottom,
                  ),
                  child: Text(
                    'Đã hiển thị tất cả sản phẩm',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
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
            // ✅ Animation nhảy lên xuống (bounce effect)
            final bounceValue = (1 - value).abs();
            final offsetY = bounceValue * 8; // Nhảy 8px lên xuống

            return Transform.translate(
              offset: Offset(0, -offsetY),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(
                    0xFF2196F3,
                  ).withOpacity(0.6 + (value * 0.4)),
                  shape: BoxShape.circle,
                ),
              ),
            );
          },
        );
      },
      onEnd: () {
        // ✅ Loop animation
        if (mounted) {
          setState(() {});
        }
      },
    );
  }
}
