import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/core/widgets/cart_quantity_button.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/utils/error_message_extractor.dart';
import 'package:intl/intl.dart';

enum ProductCardFindSize { small, medium, large }

// Helper function: Format giá theo chuẩn Việt Nam
String _formatPrice(double price) {
  final formatter = NumberFormat('#,###', 'vi_VN');
  return '${formatter.format(price.round())}đ';
}

// Lớp quản lý popup giỏ hàng (không thay đổi)
class _CartPopupManager {
  static final List<OverlayEntry> _activePopups = [];
  static const int maxPopups = 2;
  static const double popupHeight = 140.0;
  static const double spacing = 15.0;
  static const double bottomMargin = 20.0;
  static void addPopup(OverlayEntry entry) {
    if (_activePopups.length >= maxPopups) {
      final oldestPopup = _activePopups.removeAt(0);
      oldestPopup.remove();
      for (var popup in _activePopups) {
        popup.markNeedsBuild();
      }
    }
    _activePopups.add(entry);
  }

  static void removePopup(OverlayEntry entry) {
    _activePopups.remove(entry);
    entry.remove();
    for (var popup in _activePopups) {
      popup.markNeedsBuild();
    }
  }

  static int getPopupIndex(OverlayEntry entry) {
    return _activePopups.indexOf(entry);
  }

  static double getBottomPosition(OverlayEntry entry) {
    final index = getPopupIndex(entry);
    if (index == -1) return bottomMargin;
    return bottomMargin + (index * (popupHeight + spacing));
  }
}

class ProductCardFind extends StatefulWidget {
  final Product product;
  final ProductCardFindSize size;
  final VoidCallback? onTap;
  final VoidCallback? onWishlistTap;
  final bool isWishlisted;
  final bool showAddToCart;

  const ProductCardFind({
    super.key,
    required this.product,
    this.size = ProductCardFindSize.medium,
    this.onTap,
    this.onWishlistTap,
    this.isWishlisted = false,
    this.showAddToCart = true,
  });

  /// ✅ GIỮ NGUYÊN HÀM NÀY: Nó quyết định chiều cao tổng thể của card để tránh lỗi tràn pixel.
  static double getCardHeight({required double screenWidth}) {
    if (screenWidth >= 1535) return 580.0; // Layout 5 items (màn hình rất lớn)
    if (screenWidth >= 1510) return 586.0; // Layout 5 items
    if (screenWidth >= 1335) return 632; // Layout 4 items
    if (screenWidth >= 1200)
      return 476; // Layout 3 items (card rộng nhất, cần cao nhất)
    if (screenWidth >= 1100) return 305.0; // Layout 4 items
    if (screenWidth >= 777) return 306.0; // Layout 4 items (tablet dọc)
    if (screenWidth >= 571) return 275.0; // Layout 3 items (tablet nhỏ)
    return 275.0; // Layout 2 items (mobile)
  }

  @override
  State<ProductCardFind> createState() => _ProductCardFindState();
}

class _ProductCardFindState extends State<ProductCardFind> {
  bool _isHovered = false;

  /// 💖 Xử lý toggle favorite với Optimistic UI
  Future<void> _handleFavoriteToggle(BuildContext context) async {
    // ✅ Kiểm tra đăng nhập và role customer
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      // Chưa đăng nhập → không làm gì
      return;
    }

    // ✅ Kiểm tra role - chỉ CUSTOMER mới được thêm yêu thích
    if (authState.user.primaryRole != 'CUSTOMER') {
      // Không phải customer → không làm gì
      return;
    }

    final favoritesCubit = context.read<FavoritesCubit>();

    try {
      await favoritesCubit.toggleFavorite(widget.product.id);
    } catch (e) {
      if (mounted) {
        final errorMessage = ErrorMessageExtractor.extractMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dimensions = _getDimensions();
    final textScale = _getTextScale();

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          // ✅ Điều hướng đến ProductDetailScreen với productId
          // ✅ Sử dụng push() thay vì go() để giữ navigation stack và state trang trước
          final productId = widget.product.id;
          context.push('/product-detail/$productId');
          // Nếu có custom onTap callback, gọi nó
          widget.onTap?.call();
        },
        child: AnimatedScale(
          scale: _isHovered ? 1.03 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            width: dimensions['width'],
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageSection(dimensions['imageHeight']!),

                  // ✅ SỬA LỖI LAYOUT: Quay lại dùng `Expanded` như code gốc của bạn.
                  // Điều này đảm bảo các phần tử text được xếp từ trên xuống một cách nhất quán.
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(dimensions['padding']!),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                _formatPrice(widget.product.discountedPrice),
                                style: TextStyle(
                                  fontSize: 17 * textScale,
                                  fontWeight: FontWeight.bold,
                                  color: const Color.fromARGB(255, 194, 37, 37),
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                              SizedBox(width: 8 * textScale),
                              // Text(
                              //   '/${widget.product.variantName}',
                              //   style: TextStyle(
                              //     fontSize: 12 * textScale,
                              //     color: Colors.grey.shade600,
                              //     fontWeight: FontWeight.w600,
                              //     fontFamily: 'Montserrat',
                              //   ),
                              // ),
                            ],
                          ),
                          if (widget.product.hasDiscount)
                            Text(
                              _formatPrice(widget.product.price),
                              style: TextStyle(
                                fontSize: 12 * textScale,
                                color: Colors.grey.shade600,
                                decoration: TextDecoration.lineThrough,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          const SizedBox(height: 3),
                          Text(
                            widget.product.name,
                            style: TextStyle(
                              fontSize: 13 * textScale,
                              fontWeight: FontWeight.w600,
                              color: const Color.fromARGB(255, 83, 83, 83),
                              height: 1.4,
                              fontFamily: 'Montserrat',
                              letterSpacing: 0.15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.product.averageRating > 0)
                            _buildRating(textScale),
                          if (widget.product.averageRating > 0)
                            SizedBox(height: 4 * textScale),
                          Text(
                            'Đã bán ${widget.product.sellNumber ?? 0}', // ⚡ Sử dụng sellNumber từ backend
                            style: TextStyle(
                              fontSize: 11 * textScale,
                              color: Colors.grey.shade600,
                              fontFamily: 'Montserrat',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildImageSection(double height) {
    return Stack(
      children: [
        Container(
          height: height,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color.fromARGB(255, 246, 253, 255),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            child: Image.network(
              widget.product.primaryImageUrl,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Icon(
                    Icons.image_not_supported,
                    color: Colors.grey.shade400,
                    size: height * 0.4,
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.product.hasDiscount)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9.5, vertical: 2),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 223, 44, 44),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '-${widget.product.discountPercentage}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
          ),
        // ✅ Nút + với chức năng cộng/trừ số lượng giỏ hàng - sử dụng CartQuantityButton để đồng bộ
        Positioned(
          bottom: 8,
          right: 8,
          child: CartQuantityButton(
            variantId: widget.product.variantId,
            productId: widget.product.id,
            stockQuantity: widget.product.stockQuantity,
            size: CartButtonSize.medium,
            showHoverText: true,
            isHovered: _isHovered,
          ),
        ),
        // ✅ Icon yêu thích: hiện luôn nếu đã yêu thích, ẩn nếu chưa (chỉ hiện khi hover)
        BlocBuilder<FavoritesCubit, FavoritesState>(
          builder: (context, favState) {
            final isFavorited = favState is FavoritesLoaded
                ? favState.isFavorite(widget.product.id)
                : false;

            // Hiện luôn nếu đã yêu thích, hoặc hiện khi hover (chưa yêu thích)
            final shouldShow = isFavorited || _isHovered;

            if (!shouldShow) return const SizedBox.shrink();

            return Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => _handleFavoriteToggle(context),
                child: AnimatedScale(
                  scale: _isHovered ? 1.0 : 0.8,
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE0F2F7),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      isFavorited ? Icons.favorite : Icons.favorite_border,
                      color: isFavorited
                          ? Colors
                                .blue // 💙 Màu xanh dương khi đã yêu thích
                          : Colors.blue.withOpacity(
                              0.6,
                            ), // Xanh nhạt khi chưa yêu thích
                      size: 22,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRating(double textScale) {
    final rating = widget.product.averageRating.clamp(0.0, 5.0);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating.floor()
              ? Icons.star
              : (index < rating ? Icons.star_half : Icons.star_border),
          color: Colors.amber,
          size: 12 * textScale,
        );
      }),
    );
  }

  Map<String, double> _getDimensions() {
    switch (widget.size) {
      case ProductCardFindSize.small: // Mobile
        return {'width': 140, 'imageHeight': 140, 'padding': 8};
      case ProductCardFindSize.medium: // Tablet
        return {'width': 180, 'imageHeight': 160, 'padding': 10};
      case ProductCardFindSize.large: // Desktop
        return {'width': 220, 'imageHeight': 220, 'padding': 14};
    }
  }

  double _getTextScale() {
    switch (widget.size) {
      case ProductCardFindSize.small:
        return 0.9;
      case ProductCardFindSize.medium:
        return 1.0;
      case ProductCardFindSize.large:
        return 1.1;
    }
  }
}
