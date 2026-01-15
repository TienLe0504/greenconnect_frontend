import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/2_products/widgets/ProductCard.dart';
import 'package:green_connect/features/2_products/widgets/LoadingProductCard.dart';

/// Horizontal product list - 1 row with pagination and scroll
///
/// Features:
/// - Scrollable horizontally (manual drag or buttons)
/// - Left/Right arrow buttons for navigation
/// - Responsive spacing
/// - Stateless - parent manages products and pagination
class HorizontalOneRowPaginated extends StatefulWidget {
  final String? title;
  final List<Product> products; // All products (parent manages)
  final ProductCardSize cardSize;
  final Set<String> wishlistedProductIds;
  final bool isLoadingMore;
  final bool hasMoreData; // ✅ Còn data để load không
  final ScrollController? scrollController; // Optional: parent can provide
  final Widget? countdownWidget; // ✅ Optional countdown widget for Flash Sale

  // Callbacks
  final VoidCallback? onSeeAllTap;
  final Function(Product)? onProductTap;
  final Function(Product)? onWishlistTap;
  final VoidCallback? onLoadMore; // Parent handles loading

  const HorizontalOneRowPaginated({
    super.key,
    this.title,
    required this.products,
    this.cardSize = ProductCardSize.medium,
    this.wishlistedProductIds = const {},
    this.isLoadingMore = false,
    this.hasMoreData = true, // ✅ Default true
    this.scrollController,
    this.countdownWidget, // ✅ Optional countdown
    this.onSeeAllTap,
    this.onProductTap,
    this.onWishlistTap,
    this.onLoadMore,
  });

  @override
  State<HorizontalOneRowPaginated> createState() =>
      _HorizontalOneRowPaginatedState();
}

class _HorizontalOneRowPaginatedState extends State<HorizontalOneRowPaginated> {
  late ScrollController _scrollController;
  bool _shouldDisposeController = false;
  bool _isHoveringContainer = false; // ✅ Track hover state của container

  // ✅ ValueNotifier để chỉ update nút mũi tên, không rebuild toàn bộ
  final ValueNotifier<bool> _canScrollPrevious = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _canScrollNext = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    // Use parent's controller or create new one
    if (widget.scrollController != null) {
      _scrollController = widget.scrollController!;
      _shouldDisposeController = false;
    } else {
      _scrollController = ScrollController();
      _shouldDisposeController = true;
    }
    _scrollController.addListener(_onScroll);

    // Update button states after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateButtonStates();
    });
  }

  @override
  void didUpdateWidget(covariant HorizontalOneRowPaginated oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ✅ Update button states khi products thay đổi (load more success)
    if (oldWidget.products.length != widget.products.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateButtonStates();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _canScrollPrevious.dispose();
    _canScrollNext.dispose();
    // Only dispose if we created it
    if (_shouldDisposeController) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    // ✅ Chỉ update ValueNotifier, KHÔNG gọi setState()
    _updateButtonStates();

    // ✅ Trigger load more CHỈ KHI:
    // - Gần cuối (200px threshold)
    // - Không đang load
    // - Có callback onLoadMore
    // - Còn data để load (hasMoreData = true)
    if (maxScroll - currentScroll <= 200 &&
        !widget.isLoadingMore &&
        widget.hasMoreData &&
        widget.onLoadMore != null) {
      widget.onLoadMore!();
    }
  }

  void _updateButtonStates() {
    if (!_scrollController.hasClients) return;

    _canScrollPrevious.value = _scrollController.offset > 0;

    // ✅ Hiện nút phải NẾU:
    // - Chưa scroll hết (offset < maxScrollExtent) HOẶC
    // - Đã scroll hết NHƯNG còn data để load (hasMoreData = true)
    _canScrollNext.value =
        _scrollController.offset < _scrollController.position.maxScrollExtent ||
        widget.hasMoreData;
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

    // ✅ Animate mượt mà
    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
    );
  }

  void _scrollRight(double cardWidth, double spacing, int itemsToShow) {
    if (!_scrollController.hasClients) return;

    final currentOffset = _scrollController.offset;
    final maxScroll = _scrollController.position.maxScrollExtent;

    final itemWidth = cardWidth + spacing;
    final currentIndex = (currentOffset / itemWidth).round();
    final targetIndex = (currentIndex + itemsToShow).clamp(
      0,
      widget.products.length - 1,
    );
    final targetOffset = (targetIndex * itemWidth).clamp(0.0, maxScroll);

    // ✅ Animate mượt mà và load more SAU KHI scroll xong
    _scrollController
        .animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
        )
        .then((_) {
          // 🔥 FIX: SAU KHI animation hoàn tất, kiểm tra và load more
          if (!_scrollController.hasClients) return;

          final currentScroll = _scrollController.offset;
          final currentMaxScroll = _scrollController.position.maxScrollExtent;

          // Nếu đã scroll gần đến cuối (trong vòng 200px) VÀ còn data → load more
          if (currentMaxScroll - currentScroll <= 200 &&
              !widget.isLoadingMore &&
              widget.hasMoreData &&
              widget.onLoadMore != null) {
            print(
              '[HorizontalOneRowPaginated] 🔄 Scroll right button triggered load more',
            );
            widget.onLoadMore!();
          }
        });
  }

  /// Tính toán card width động - CĂN TRÀN CONTAINER CHA
  /// Card width = (containerWidth - padding*2 - spacing*(n-1)) / n
  double _getCardWidth(
    BuildContext context,
    double spacing,
    double horizontalPadding,
    double containerWidth,
  ) {
    // Xác định số sản phẩm hiển thị đầy đủ trên màn hình
    int itemsToShow;
    if (containerWidth < 600) {
      // Mobile: 2 sản phẩm
      itemsToShow = 2;
    } else if (containerWidth < 900) {
      // Tablet nhỏ: 3 sản phẩm
      itemsToShow = 3;
    } else if (containerWidth < 1200) {
      // Tablet lớn: 4 sản phẩm
      itemsToShow = 4;
    } else {
      // Desktop lớn: 6 sản phẩm
      itemsToShow = 6;
    }

    // Tính tổng spacing giữa các sản phẩm
    final totalSpacing = spacing * (itemsToShow - 1);

    // Tính available width (trừ padding 2 bên)
    final availableWidth = containerWidth - (horizontalPadding * 2);

    // Card width = (availableWidth - totalSpacing) / itemsToShow
    final cardWidth = (availableWidth - totalSpacing) / itemsToShow;

    return cardWidth;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final spacing = isMobile ? 8.0 : (screenWidth < 1100 ? 12.0 : 16.0);
    // The parent (HomeScreen) applies page-level horizontal padding. Set
    // inner padding to zero so product cards line up with banners.
    final double innerHorizontalPadding = 0.0;
    const double arrowOffset = 8.0; // small offset for arrow buttons

    // Kích thước nút scroll responsive
    final scrollButtonSize = isMobile
        ? 36.0
        : (screenWidth < 1100 ? 40.0 : 44.0);
    final scrollButtonIconSize = isMobile ? 20.0 : 24.0;

    // Calculate height based on card size (match ProductCard heights)
    double rowHeight;
    switch (widget.cardSize) {
      case ProductCardSize.small:
        rowHeight = 250;
        break;
      case ProductCardSize.medium:
        rowHeight = 310;
        break;
      case ProductCardSize.large:
        rowHeight = 370;
        break;
    }

    // ✅ Wrap Column với Container màu trắng để background đồng nhất
    return Container(
      color: Colors.white, // ✅ Background màu trắng cho toàn bộ section
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header with optional countdown
          if (widget.title != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: innerHorizontalPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Title and countdown - flexible to avoid overflow
                  Flexible(
                    child: Row(
                      children: [
                        Text(
                          widget.title!,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            height: 1.4, // ✅ Giãn dòng
                            fontFamily: 'Montserrat',
                            letterSpacing: 0.15,
                          ),
                        ),

                        if (widget.countdownWidget != null) ...[
                          const SizedBox(width: 12),
                          widget.countdownWidget!,
                        ],
                      ],
                    ),
                  ),
                  if (widget.onSeeAllTap != null)
                    _SeeAllButton(onTap: widget.onSeeAllTap!),
                ],
              ),
            ),

          if (widget.title != null) const SizedBox(height: 12),

          // *** DANH SÁCH SẢN PHẨM VỚI NÚT SCROLL ***
          MouseRegion(
            onEnter: (_) => setState(() => _isHoveringContainer = true),
            onExit: (_) => setState(() => _isHoveringContainer = false),
            child: SizedBox(
              height: rowHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // ✅ Lấy chiều rộng THỰC TẾ của container cha
                  final containerWidth = constraints.maxWidth;

                  // Tính số sản phẩm hiển thị và khoảng cách scroll
                  int itemsToShow;
                  if (containerWidth < 600) {
                    itemsToShow = 2;
                  } else if (containerWidth < 900) {
                    itemsToShow = 3;
                  } else if (containerWidth < 1200) {
                    itemsToShow = 4;
                  } else if (containerWidth < 1600) {
                    itemsToShow = 5;
                  } else {
                    itemsToShow = 6;
                  }

                  // Tính card width cho scroll và hiển thị
                  final cardWidth = _getCardWidth(
                    context,
                    spacing,
                    innerHorizontalPadding,
                    containerWidth,
                  );

                  return Stack(
                    children: [
                      // ListView chứa sản phẩm
                      ScrollConfiguration(
                        behavior: _MyCustomScrollBehavior(),
                        child: ListView.builder(
                          key: const PageStorageKey<String>(
                            'horizontal_product_list',
                          ), // ✅ Key để lưu scroll position
                          controller: _scrollController,
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(
                            horizontal: innerHorizontalPadding,
                          ),
                          physics: const ClampingScrollPhysics(),
                          cacheExtent: 1000,
                          itemCount:
                              widget.products.length +
                              (widget.hasMoreData
                                  ? 1
                                  : 0), // ✅ +1 nếu còn data (skeleton hoặc button)
                          itemBuilder: (context, index) {
                            // ✅ ITEM CUỐI CÙNG: Skeleton HOẶC Button "Load More"
                            if (index == widget.products.length) {
                              // ⏳ Đang load → Hiển thị skeleton
                              if (widget.isLoadingMore) {
                                return Padding(
                                  padding: EdgeInsets.only(
                                    right: spacing,
                                    top: 8,
                                    bottom: 8,
                                  ),
                                  child: SizedBox(
                                    width: cardWidth,
                                    child: LoadingProductCard(
                                      size: widget.cardSize,
                                    ),
                                  ),
                                );
                              }

                              // ✅ COMMENT: Ẩn nút "Load More" khi đã hết sản phẩm (hasMoreData = false)
                              // Nếu muốn hiển thị lại, uncomment đoạn code dưới
                              // 🔄 Chưa load → Hiển thị nút "Load More"
                              // return Padding(
                              //   padding: EdgeInsets.only(
                              //     right: spacing,
                              //     top: 8,
                              //     bottom: 8,
                              //   ),
                              //   child: SizedBox(
                              //     width: cardWidth,
                              //     child: _LoadMoreButton(
                              //       onTap: widget.onLoadMore ?? () {},
                              //       cardHeight:
                              //           cardWidth *
                              //           1.5, // Same aspect ratio as product card
                              //     ),
                              //   ),
                              // );

                              // ✅ Trả về SizedBox.shrink() thay vì hiển thị nút
                              return const SizedBox.shrink();
                            }

                            // ✅ PRODUCT CARDS (index < products.length)
                            final product = widget.products[index];
                            final isLastItem =
                                index == widget.products.length - 1 &&
                                !widget.hasMoreData;

                            return Padding(
                              padding: EdgeInsets.only(
                                right: isLastItem ? 0 : spacing,
                                top: 8, // ✅ Space cho shadow top
                                bottom: 8, // ✅ Space cho shadow bottom
                              ),
                              child: SizedBox(
                                width: cardWidth,
                                child: ProductCard(
                                  product: product,
                                  size: widget.cardSize,
                                  onTap: widget.onProductTap != null
                                      ? () => widget.onProductTap!(product)
                                      : null,
                                  onWishlistTap: widget.onWishlistTap != null
                                      ? () => widget.onWishlistTap!(product)
                                      : null,
                                  isWishlisted: widget.wishlistedProductIds
                                      .contains(product.id),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Nút scroll TRÁI (hover to expand)
                      Positioned(
                        left: arrowOffset,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _canScrollPrevious,
                            builder: (context, canScroll, child) {
                              // ✅ Chỉ hiện khi hover VÀ có thể scroll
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

                      // Nút scroll PHẢI (hover to expand)
                      Positioned(
                        right: arrowOffset,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _canScrollNext,
                            builder: (context, canScroll, child) {
                              // ✅ Chỉ hiện khi hover VÀ có thể scroll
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
                  ); // ✅ Đóng Stack
                }, // ✅ Đóng builder của LayoutBuilder
              ), // ✅ Đóng LayoutBuilder child của SizedBox
            ), // ✅ Đóng SizedBox child của MouseRegion
          ), // ✅ Đóng MouseRegion
        ],
      ), // ✅ Đóng Column child của Container
    ); // ✅ Đóng Container
  }
}

// Lớp helper để bật tính năng kéo-để-cuộn bằng chuột và cảm ứng.
class _MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
  };
}

/// Nút scroll với hiệu ứng hover - background tròn màu trắng, kích thước to hơn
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
        width: 56.0, // ✅ Kích thước to hơn
        height: 56.0,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle, // ✅ Hình tròn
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
            borderRadius: BorderRadius.circular(
              28,
            ), // ✅ Border radius cho hình tròn
            child: Center(
              child: Icon(
                widget.icon,
                color: Colors.black87,
                size: 28.0, // ✅ Icon to hơn
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nút "Xem tất cả" với hiệu ứng hover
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

/// Nút "Load More" với hiệu ứng hover - hiển thị khi còn data để load
class _LoadMoreButton extends StatefulWidget {
  final VoidCallback onTap;
  final double cardHeight;

  const _LoadMoreButton({required this.onTap, required this.cardHeight});

  @override
  State<_LoadMoreButton> createState() => _LoadMoreButtonState();
}

class _LoadMoreButtonState extends State<_LoadMoreButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: widget.cardHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isHovered
                ? const Color(0xFF4CAF50) // Green hover
                : const Color(0xFFE0E0E0),
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isHovered ? 0.1 : 0.05),
              blurRadius: _isHovered ? 12 : 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_circle_outline_rounded,
                    size: 48,
                    color: _isHovered
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFF9E9E9E),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tải thêm',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _isHovered
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFF9E9E9E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Xem thêm sản phẩm',
                    style: TextStyle(
                      fontSize: 12,
                      color: _isHovered
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
