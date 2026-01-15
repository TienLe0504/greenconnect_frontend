// lib/presentation/common_widgets/product_card.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/BLoCPattern/core/widgets/cached_image_widget.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/utils/error_message_extractor.dart';
import 'package:green_connect/core/widgets/cart_quantity_button.dart';
import 'package:intl/intl.dart';

enum ProductCardSize { small, medium, large }

// ✅ Global Manager để quản lý tối đa 2 popup
class _CartPopupManager {
  static final List<OverlayEntry> _activePopups = [];
  static const int maxPopups = 2;
  static const double popupHeight = 140.0; // Chiều cao mỗi popup
  static const double spacing = 15.0; // Khoảng cách giữa các popup
  static const double bottomMargin = 20.0;

  static void addPopup(OverlayEntry entry) {
    // Nếu đã đầy, xóa popup cũ nhất (index 0 = vị trí thấp nhất)
    if (_activePopups.length >= maxPopups) {
      final oldestPopup = _activePopups.removeAt(0);
      oldestPopup.remove();

      // Rebuild các popup còn lại để cập nhật vị trí
      for (var popup in _activePopups) {
        popup.markNeedsBuild();
      }
    }
    _activePopups.add(entry);
  }

  static void removePopup(OverlayEntry entry) {
    _activePopups.remove(entry);
    entry.remove();

    // Rebuild các popup còn lại để cập nhật vị trí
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

class ProductCard extends StatefulWidget {
  final Product product;
  final ProductCardSize size;
  final VoidCallback? onTap;
  final VoidCallback? onWishlistTap;
  final bool isWishlisted;
  final bool showAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    this.size = ProductCardSize.medium,
    this.onTap,
    this.onWishlistTap,
    this.isWishlisted = false,
    this.showAddToCart = true,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isHovered = false;

  /// 💖 Xử lý toggle favorite với Optimistic UI
  Future<void> _handleFavoriteToggle(BuildContext context) async {
    // ✅ Kiểm tra đăng nhập trước
    final authCubit = context.read<AuthCubit>();
    final authState = authCubit.state;

    if (authState is! AuthAuthenticated) {
      // Chưa đăng nhập → không làm gì
      return;
    }

    // ✅ Kiểm tra role - chỉ CUSTOMER mới được thêm yêu thích
    final user = authState.user;
    if (user.primaryRole != 'CUSTOMER') {
      // Không phải customer → không làm gì
      return;
    }

    final favoritesCubit = context.read<FavoritesCubit>();

    try {
      await favoritesCubit.toggleFavorite(widget.product.id);
    } catch (e) {
      // Hiển thị Snackbar khi lỗi (UI đã được rollback tự động)
      if (mounted) {
        final errorMessage = ErrorMessageExtractor.extractMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Giới hạn 20 sản phẩm yêu thích'),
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
      cursor: SystemMouseCursors.click, // ✅ Chỉ áp dụng cho vùng có nội dung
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
          scale: _isHovered ? 1.03 : 1.0, // ✅ Phóng to nhẹ 3% khi hover
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            width: dimensions['width'],
            constraints: BoxConstraints(minHeight: dimensions['height']!),
            decoration: BoxDecoration(
              color: Colors.white, // ✅ Luôn màu trắng, không đổi màu
              borderRadius: BorderRadius.circular(8),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.0),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ], // ✅ Shadow thay đổi khi hover - nổi lên khi hover
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageSection(dimensions['imageHeight']!),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(dimensions['padding']!),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ✅ Giá hiện tại và giá gốc nằm cùng hàng
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Giá hiện tại (giá sau giảm)
                              Text(
                                '${NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(widget.product.discountedPrice)}',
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
                              // Giá gốc gạch ngang nằm cùng hàng
                            ],
                          ),
                          if (widget.product.hasDiscount)
                            Text(
                              '${NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(widget.product.price)}',
                              style: TextStyle(
                                fontSize: 12 * textScale,
                                color: Colors.grey.shade600,
                                decoration: TextDecoration.lineThrough,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                          SizedBox(height: 3),

                          // ✅ Tên sản phẩm - chữ nhỏ hơn, bớt dày, 2 dòng
                          Text(
                            widget.product.name,
                            style: TextStyle(
                              fontSize: 13 * textScale, // ✅ Giảm size
                              fontWeight: FontWeight.w600, // ✅ Bớt dày
                              color: const Color.fromARGB(
                                255,
                                83,
                                83,
                                83,
                              ), // ✅ Màu nhẹ hơn
                              height: 1.4, // ✅ Giãn dòng
                              fontFamily: 'Montserrat',
                              letterSpacing: 0.15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          // Khoảng cách nhỏ giữa tên và rating
                          // ✅ Rating
                          if (widget.product.averageRating > 0)
                            _buildRating(textScale),
                          if (widget.product.averageRating > 0)
                            SizedBox(
                              height: 4 * textScale,
                            ), // Khoảng cách giữa rating và đã bán
                          // ✅ Số lượng đã bán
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
          ), // ✅ Đóng AnimatedScale
        ),
      ),
    );
  }

  Widget _buildImageSection(double height) {
    return Stack(
      children: [
        // ✅ Background xanh nhạt với BoxFit.contain để hiện viền xanh xung quanh
        Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 246, 253, 255),
            // borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            // border: Border.all(
            //   color: const Color(0xFFE0F2F7),
            //   width: 1.5,
            // ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            child:
                widget.product.mainImageUrl != null &&
                    widget.product.mainImageUrl!.isNotEmpty
                ? CachedImageWidget(
                    imageUrl: widget.product.mainImageUrl!,
                    fit: BoxFit.contain,
                    errorWidget: Center(
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey.shade400,
                        size: height * 0.4,
                      ),
                    ),
                  )
                : Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.grey.shade400,
                      size: height * 0.4,
                    ),
                  ),
          ),
        ),

        // ✅ Badge giảm giá/NEW/HOT ở góc trái trên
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

        // ✅ Nút + ở góc phải dưới của ảnh - sử dụng CartQuantityButton để đồng bộ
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
          buildWhen: (previous, current) {
            // Debug log
            print(
              '🔍 [ProductCard ${widget.product.id.substring(0, 8)}] buildWhen',
            );
            print('   Previous: ${previous.runtimeType}');
            print('   Current: ${current.runtimeType}');
            if (current is FavoritesLoaded) {
              print('   Total favorites: ${current.favoriteProductIds.length}');
              print(
                '   Is favorited: ${current.isFavorite(widget.product.id)}',
              );
            }
            return true;
          },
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
                          ? const Color.fromARGB(
                              255,
                              33,
                              61,
                              243,
                            ) // 💙 Màu xanh dương khi đã yêu thích
                          : const Color.fromARGB(
                              255,
                              33,
                              40,
                              243,
                            ).withOpacity(0.6), // Xanh nhạt khi chưa yêu thích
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
      children: [
        ...List.generate(5, (index) {
          return Icon(
            index < rating.floor()
                ? Icons.star
                : (index < rating ? Icons.star_half : Icons.star_border),
            color: Colors.amber,
            size: 12 * textScale,
          );
        }),
      ],
    );
  }

  // ✅ Hiển thị popup nhỏ ở góc dưới bên phải với animation

  Map<String, double> _getDimensions() {
    switch (widget.size) {
      case ProductCardSize.small:
        return {'width': 140, 'height': 250, 'imageHeight': 120, 'padding': 8};
      case ProductCardSize.medium:
        return {
          'width': 180,
          'height': 310,
          'imageHeight': 160,
          'padding': 10,
        }; // ✅ Giảm từ 12 xuống 10
      case ProductCardSize.large:
        return {
          'width': 220,
          'height': 370,
          'imageHeight': 200,
          'padding': 14,
        }; // ✅ Giảm từ 16 xuống 14
    }
  }

  double _getTextScale() {
    switch (widget.size) {
      case ProductCardSize.small:
        return 0.9;
      case ProductCardSize.medium:
        return 1.0;
      case ProductCardSize.large:
        return 1.1;
    }
  }
}
