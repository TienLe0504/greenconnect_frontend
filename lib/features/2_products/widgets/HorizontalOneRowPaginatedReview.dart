import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/2_products/widgets/ProductCardReview.dart';
import 'package:green_connect/features/2_products/widgets/LoadingProductCard.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';

/// Horizontal product review list - 1 row with pagination and scroll
///
/// Features:
/// - Scrollable horizontally (manual drag or buttons)
/// - Left/Right arrow buttons for navigation
/// - Responsive: Desktop shows 4, Tablet shows 2, Mobile shows 1
/// - Larger cards for review display
/// ✅ Review data comes from product.topReview (no external reviewsData needed)
class HorizontalOneRowPaginatedReview extends StatefulWidget {
  final String? title;
  final List<Product> products; // All products (parent manages)
  final Set<String> wishlistedProductIds;
  final bool isLoadingMore;
  final ScrollController? scrollController; // Optional: parent can provide

  // Callbacks
  final VoidCallback? onSeeAllTap;
  final Function(Product)? onProductTap;
  final Function(Product)? onWishlistTap;
  final VoidCallback? onLoadMore; // Parent handles loading

  const HorizontalOneRowPaginatedReview({
    super.key,
    this.title,
    required this.products,
    this.wishlistedProductIds = const {},
    this.isLoadingMore = false,
    this.scrollController,
    this.onSeeAllTap,
    this.onProductTap,
    this.onWishlistTap,
    this.onLoadMore,
  });

  @override
  State<HorizontalOneRowPaginatedReview> createState() =>
      _HorizontalOneRowPaginatedReviewState();
}

class _HorizontalOneRowPaginatedReviewState
    extends State<HorizontalOneRowPaginatedReview> {
  late ScrollController _scrollController;
  bool _shouldDisposeController = false;
  bool _isHoveringContainer = false;

  final ValueNotifier<bool> _canScrollPrevious = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _canScrollNext = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    if (widget.scrollController != null) {
      _scrollController = widget.scrollController!;
      _shouldDisposeController = false;
    } else {
      _scrollController = ScrollController();
      _shouldDisposeController = true;
    }
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateButtonStates();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _canScrollPrevious.dispose();
    _canScrollNext.dispose();
    if (_shouldDisposeController) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    _updateButtonStates();

    if (maxScroll - currentScroll <= 200 &&
        !widget.isLoadingMore &&
        widget.onLoadMore != null) {
      widget.onLoadMore!();
    }
  }

  void _updateButtonStates() {
    if (!_scrollController.hasClients) return;

    _canScrollPrevious.value = _scrollController.offset > 0;
    _canScrollNext.value =
        _scrollController.offset < _scrollController.position.maxScrollExtent;
  }

  void _scrollLeft(double cardWidth, double spacing, int itemsToShow) {
    if (!_scrollController.hasClients) return;

    final currentOffset = _scrollController.offset;
    final itemWidth = cardWidth + spacing;
    final currentIndex = (currentOffset / itemWidth).round();
    final targetIndex = (currentIndex - itemsToShow).clamp(
      0,
      widget.products.length - 1,
    );
    final targetOffset = (targetIndex * itemWidth).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
    );
  }

  void _scrollRight(double cardWidth, double spacing, int itemsToShow) {
    if (!_scrollController.hasClients) return;

    final currentOffset = _scrollController.offset;
    final itemWidth = cardWidth + spacing;
    final currentIndex = (currentOffset / itemWidth).round();
    final targetIndex = (currentIndex + itemsToShow).clamp(
      0,
      widget.products.length - 1,
    );
    final targetOffset = (targetIndex * itemWidth).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
    );
  }

  /// Calculate card width - Desktop: 4 cards, Tablet: 2 cards, Mobile: 1 card
  double _getCardWidth(
    BuildContext context,
    double spacing,
    double horizontalPadding,
    double containerWidth,
  ) {
    int itemsToShow;
    if (containerWidth < 600) {
      // Mobile: 1 card
      itemsToShow = 1;
    } else if (containerWidth < 900) {
      // Tablet: 2 cards
      itemsToShow = 2;
    } else {
      // Desktop: 4 cards
      itemsToShow = 4;
    }

    final totalSpacing = spacing * (itemsToShow - 1);
    final availableWidth = containerWidth - (horizontalPadding * 2);
    final cardWidth = (availableWidth - totalSpacing) / itemsToShow;

    return cardWidth;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final spacing = isMobile ? 12.0 : (screenWidth < 1100 ? 16.0 : 20.0);
    final double innerHorizontalPadding = 0.0;
    const double arrowOffset = 8.0;

    final scrollButtonSize = isMobile
        ? 36.0
        : (screenWidth < 1100 ? 40.0 : 44.0);
    final scrollButtonIconSize = isMobile ? 20.0 : 24.0;

    const double rowHeight = 500; // Larger height for review cards

    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          if (widget.title != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: innerHorizontalPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title!,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                      fontFamily: 'Montserrat',
                      letterSpacing: 0.15,
                    ),
                  ),
                  if (widget.onSeeAllTap != null)
                    _SeeAllButton(onTap: widget.onSeeAllTap!),
                ],
              ),
            ),

          if (widget.title != null) const SizedBox(height: 12),

          // Product list with scroll buttons
          MouseRegion(
            onEnter: (_) => setState(() => _isHoveringContainer = true),
            onExit: (_) => setState(() => _isHoveringContainer = false),
            child: SizedBox(
              height: rowHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final containerWidth = constraints.maxWidth;

                  int itemsToShow;
                  if (containerWidth < 600) {
                    itemsToShow = 1;
                  } else if (containerWidth < 900) {
                    itemsToShow = 2;
                  } else {
                    itemsToShow = 4;
                  }

                  final cardWidth = _getCardWidth(
                    context,
                    spacing,
                    innerHorizontalPadding,
                    containerWidth,
                  );

                  return Stack(
                    children: [
                      // ListView with products
                      ScrollConfiguration(
                        behavior: _MyCustomScrollBehavior(),
                        child: ListView.builder(
                          key: const PageStorageKey<String>(
                            'horizontal_review_list',
                          ),
                          controller: _scrollController,
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(
                            horizontal: innerHorizontalPadding,
                          ),
                          physics: const ClampingScrollPhysics(),
                          cacheExtent: 1000,
                          itemCount:
                              widget.products.length +
                              (widget.isLoadingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            // ✅ Loading skeleton khi đang load thêm sản phẩm
                            if (index == widget.products.length) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  right: spacing,
                                  top: 8,
                                  bottom: 8,
                                ),
                                child: SizedBox(
                                  width: cardWidth,
                                  child: const LoadingProductCard(
                                    size: ProductCardSize.large,
                                  ),
                                ),
                              );
                            }

                            final product = widget.products[index];
                            final isLastItem =
                                index == widget.products.length - 1;

                            return Padding(
                              padding: EdgeInsets.only(
                                right: isLastItem ? 0 : spacing,
                                top: 8,
                                bottom: 8,
                              ),
                              child: SizedBox(
                                width: cardWidth,
                                child: ProductCardReview(
                                  product: product,
                                  onTap: widget.onProductTap != null
                                      ? () => widget.onProductTap!(product)
                                      : null,
                                  onWishlistTap: widget.onWishlistTap != null
                                      ? () => widget.onWishlistTap!(product)
                                      : null,
                                  // 💖 Không truyền isWishlisted - ProductCardReview tự đọc từ FavoritesCubit
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Left scroll button
                      Positioned(
                        left: arrowOffset,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _canScrollPrevious,
                            builder: (context, canScroll, child) {
                              if (!canScroll || !_isHoveringContainer) {
                                return const SizedBox.shrink();
                              }

                              return _HoverScrollButton(
                                icon: Icons.chevron_left,
                                onTap: () => _scrollLeft(
                                  cardWidth,
                                  spacing,
                                  itemsToShow,
                                ),
                                buttonSize: scrollButtonSize,
                                iconSize: scrollButtonIconSize,
                              );
                            },
                          ),
                        ),
                      ),

                      // Right scroll button
                      Positioned(
                        right: arrowOffset,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _canScrollNext,
                            builder: (context, canScroll, child) {
                              if (!canScroll || !_isHoveringContainer) {
                                return const SizedBox.shrink();
                              }

                              return _HoverScrollButton(
                                icon: Icons.chevron_right,
                                onTap: () => _scrollRight(
                                  cardWidth,
                                  spacing,
                                  itemsToShow,
                                ),
                                buttonSize: scrollButtonSize,
                                iconSize: scrollButtonIconSize,
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
  };
}

class _HoverScrollButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double buttonSize;
  final double iconSize;

  const _HoverScrollButton({
    required this.icon,
    required this.onTap,
    required this.buttonSize,
    required this.iconSize,
  });

  @override
  State<_HoverScrollButton> createState() => _HoverScrollButtonState();
}

class _HoverScrollButtonState extends State<_HoverScrollButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: 56.0,
        height: 56.0,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isHovered ? 0.15 : 0.1),
              blurRadius: _isHovered ? 16 : 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(28),
            child: Center(
              child: Icon(widget.icon, color: Colors.black87, size: 28.0),
            ),
          ),
        ),
      ),
    );
  }
}

class _SeeAllButton extends StatefulWidget {
  final VoidCallback onTap;

  const _SeeAllButton({required this.onTap});

  @override
  State<_SeeAllButton> createState() => _SeeAllButtonState();
}

class _SeeAllButtonState extends State<_SeeAllButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: _isHovered
                ? const Color(0xFF2196F3)
                : const Color(0xFFBBDEFB),
            width: 1.6,
          ),
        ),
        child: TextButton(
          onPressed: widget.onTap,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: const Color(0xFF2196F3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
            backgroundColor: Colors.transparent,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'Xem tất cả',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2196F3),
                ),
              ),
              SizedBox(width: 4),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Color(0xFF2196F3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
