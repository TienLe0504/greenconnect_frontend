// lib/presentation/product_sections/section_2_horizontal_paginated.dart

import 'package:flutter/material.dart';
import 'package:green_connect/core/utils/device_utils.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/2_products/widgets/HorizontalOneRowPaginated.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';
import 'package:green_connect/features/2_products/widgets/LoadingProductCard.dart';

class SectionHorizontalPaginated extends StatelessWidget {
  final String title;
  final List<Product> products;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMoreData;
  final Set<String> wishlistedProductIds;
  final Function(Product) onWishlistTap;
  final VoidCallback? onSeeAllTap;
  final Widget? countdownWidget;
  final VoidCallback? onLoadMore;
  final ScrollController? scrollController;

  const SectionHorizontalPaginated({
    super.key,
    required this.title,
    required this.products,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMoreData = false,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
    this.onSeeAllTap,
    this.countdownWidget,
    this.onLoadMore,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: isLoading
          ? _buildLoadingSkeleton(context)
          : products.isEmpty
          ? const SizedBox.shrink()
          : _Section2Content(
              title: title,
              products: products,
              isLoadingMore: isLoadingMore,
              hasMoreData: hasMoreData,
              wishlistedProductIds: wishlistedProductIds,
              onWishlistTap: onWishlistTap,
              onSeeAllTap: onSeeAllTap,
              countdownWidget: countdownWidget,
              onLoadMore: onLoadMore,
              scrollController: scrollController,
            ),
    );
  }

  Widget _buildLoadingSkeleton(BuildContext context) {
    // ... (Giữ nguyên code skeleton của bạn)
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final spacing = isMobile ? 8.0 : (screenWidth < 1100 ? 12.0 : 16.0);
    int skeletonCount;
    if (screenWidth < 600) {
      skeletonCount = 2;
    } else if (screenWidth < 900) {
      skeletonCount = 3;
    } else if (screenWidth < 1200) {
      skeletonCount = 4;
    } else {
      skeletonCount = 6;
    }
    final cardSize = context.isMobilePlatform
        ? ProductCardSize.small
        : (screenWidth < 600 ? ProductCardSize.medium : ProductCardSize.large);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 150,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                width: 100,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: cardSize == ProductCardSize.small
              ? 250
              : (cardSize == ProductCardSize.medium ? 310 : 370),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            itemCount: skeletonCount,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(
                  right: index < skeletonCount - 1 ? spacing : 0,
                  top: 8,
                  bottom: 8,
                ),
                child: LoadingProductCard(size: cardSize),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Section2Content extends StatefulWidget {
  final String title;
  final List<Product> products;
  final bool isLoadingMore;
  final bool hasMoreData;
  final Set<String> wishlistedProductIds;
  final Function(Product) onWishlistTap;
  final VoidCallback? onSeeAllTap;
  final Widget? countdownWidget;
  final VoidCallback? onLoadMore;
  final ScrollController? scrollController;

  const _Section2Content({
    required this.title,
    required this.products,
    required this.isLoadingMore,
    required this.hasMoreData,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
    this.onSeeAllTap,
    this.countdownWidget,
    this.onLoadMore,
    this.scrollController,
  });

  @override
  State<_Section2Content> createState() => _Section2ContentState();
}

class _Section2ContentState extends State<_Section2Content>
    with AutomaticKeepAliveClientMixin {
  late final ScrollController _scrollController;
  int _previousProductCount = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();

    // 🔥 FIX 1: Thêm Listener để lắng nghe sự kiện cuộn
    _scrollController.addListener(_onScroll);

    _previousProductCount = widget.products.length;
  }

  @override
  bool get wantKeepAlive => true;

  // 🔥 FIX 2: Hàm xử lý logic khi cuộn
  void _onScroll() {
    // Nếu chưa có clients (chưa render xong) thì return
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    // Threshold: Load trước khi chạm đáy khoảng 200px (tầm gần 1 card)
    const delta = 200.0;

    if (maxScroll - currentScroll <= delta) {
      print(
        '🔄 [SectionHorizontalPaginated] Near edge! maxScroll=$maxScroll, currentScroll=$currentScroll',
      );
      print('   - isLoadingMore: ${widget.isLoadingMore}');
      print('   - hasMoreData: ${widget.hasMoreData}');
      print('   - onLoadMore is null: ${widget.onLoadMore == null}');

      // Chỉ load nếu không đang load và còn data
      if (!widget.isLoadingMore && widget.hasMoreData) {
        print('   ✅ Calling _loadMoreProducts()');
        _loadMoreProducts();
      } else {
        print(
          '   ❌ Skipped: isLoadingMore=${widget.isLoadingMore}, hasMoreData=${widget.hasMoreData}',
        );
      }
    }
  }

  @override
  void didUpdateWidget(covariant _Section2Content oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.products.length > _previousProductCount &&
        _scrollController.hasClients) {
      // Chỉ animate một chút nếu cần, cẩn thận kẻo gây rối mắt người dùng
      // Logic cũ của bạn ok
    }
    _previousProductCount = widget.products.length;
  }

  @override
  void dispose() {
    // 🔥 FIX 3: Gỡ listener để tránh memory leak
    _scrollController.removeListener(_onScroll);

    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _loadMoreProducts() {
    if (widget.onLoadMore != null) {
      widget.onLoadMore!();
    }
  }

  ProductCardSize _getCardSize(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (context.isMobilePlatform) {
      return ProductCardSize.small;
    }
    if (screenWidth < 600) return ProductCardSize.medium;
    return ProductCardSize.large;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return HorizontalOneRowPaginated(
      title: widget.title,
      products: widget.products,
      cardSize: _getCardSize(context),
      scrollController: _scrollController,
      isLoadingMore: widget.isLoadingMore,
      hasMoreData: widget.hasMoreData,
      onLoadMore: _loadMoreProducts,
      wishlistedProductIds: widget.wishlistedProductIds,
      onWishlistTap: widget.onWishlistTap,
      onSeeAllTap: widget.onSeeAllTap,
      countdownWidget: widget.countdownWidget,
    );
  }
}
