import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/config/router/mobile_router.dart';
import 'package:green_connect/core/utils/currency_formatter.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';
import 'package:green_connect/BLoCPattern/core/utils/error_message_extractor.dart';
import 'package:green_connect/core/widgets/cart_quantity_button.dart';

/// Card sản phẩm mobile với UI theo thiết kế:
/// - Icon bookmark (lưu) luôn hiển thị, tích hợp với FavoritesCubit
/// - Nút + không có hiệu ứng hover
/// - Giá màu đỏ, giá gốc màu xám gạch ngang
/// - Badge giảm giá góc trái trên (chữ trắng nền đỏ)
/// - Thẻ tag dưới: Mới (xanh lá), Giảm giá (đỏ/hồng), Nổi bật (cam/vàng)
/// - Đã bán (nền xanh nhạt)
/// - Nền card trắng, nền ảnh trắng
class ProductCartMobile extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;

  const ProductCartMobile({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
  });

  @override
  State<ProductCartMobile> createState() => _ProductCartMobileState();
}

class _ProductCartMobileState extends State<ProductCartMobile> {
  // ✅ Quản lý trạng thái load ảnh
  bool _isImageLoaded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final productSlug = widget.product.name
            .toLowerCase()
            .replaceAll(RegExp(r'[^\w\s-]'), '')
            .replaceAll(RegExp(r'\s+'), '-');

        Navigator.pushNamed(
          context,
          MobileRouter.productDetail,
          arguments: {
            'productId': widget.product.id,
            'productSlug': productSlug,
          },
        );
        widget.onTap?.call();
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_buildImageSection(), _buildInfoSection()],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Stack(
      children: [
        // ✅ Ảnh sản phẩm với chiều cao cố định 150px - LUÔN CỐ ĐỊNH để tránh layout shift
        Container(
          // 🔥 KEY FIX: Luôn giữ chiều cao 150px (giống Weee) để không bị nhảy layout
          height: 160,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              widget.product.primaryImageUrl,
              fit: BoxFit.contain,
              width: double.infinity,
              // 🔥 KEY FIX: Để ảnh tự scale trong khung 150px
              height: null,
              loadingBuilder: (context, child, loadingProgress) {
                // Nếu ảnh đã load xong
                if (loadingProgress == null) {
                  // 🔥 KEY FIX: Đợi frame tiếp theo để setState, tránh setState trong build
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && !_isImageLoaded) {
                      setState(() {
                        _isImageLoaded = true;
                      });
                    }
                  });
                  return child;
                }

                // Đang load: hiển thị vòng loading trong khung 150px
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                        : null,
                    color: const Color(0xFF263283),
                    strokeWidth: 2.5,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                    size: 40,
                  ),
                );
              },
            ),
          ),
        ),

        // ✅ Badge giảm giá góc trái trên (có viền trắng)
        if (widget.product.hasDiscount)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '-${widget.product.discountPercentage!.toInt()}%',
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),

        // ✅ Icon bookmark (lưu) góc phải trên - LUÔN HIỂN THỊ với FavoritesCubit
        Positioned(
          top: 5.5,
          right: 4,
          child: BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, favState) {
              final isFavorited = favState is FavoritesLoaded
                  ? favState.isFavorite(widget.product.id)
                  : false;

              return GestureDetector(
                onTap: () async {
                  // 💖 Xử lý toggle favorite với Optimistic UI
                  final favoritesCubit = context.read<FavoritesCubit>();

                  try {
                    await favoritesCubit.toggleFavorite(widget.product.id);
                  } catch (e) {
                    // Hiển thị Snackbar khi lỗi (UI đã được rollback tự động)
                    if (context.mounted) {
                      final errorMessage = ErrorMessageExtractor.extractMessage(
                        e,
                      );
                      // ✅ Kiểm tra lỗi giới hạn 20 sản phẩm
                      if (errorMessage.contains('giới hạn') ||
                          errorMessage.contains('20')) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Đã đạt giới hạn 20 sản phẩm yêu thích',
                            ),
                            backgroundColor: Color(0xFFFF6F00),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      } else {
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
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    isFavorited ? Icons.bookmark : Icons.bookmark_border,
                    color: isFavorited
                        ? const Color(
                            0xFF263283,
                          ) // 💙 Màu xanh khi đã yêu thích
                        : const Color(
                            0xFF263283,
                          ), // Màu xanh khi chưa yêu thích
                    size: 27,
                  ),
                ),
              );
            },
          ),
        ),

        // ✅ Nút + góc phải dưới của ảnh - sử dụng CartQuantityButtonMobile để đồng bộ
        Positioned(
          bottom: 8,
          right: 8,
          child: CartQuantityButtonMobile(
            variantId: widget.product.variantId,
            productId: widget.product.id,
            stockQuantity: widget.product.stockQuantity,
            buttonSize: 36,
            iconSize: 26,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    final soldCount =
        widget.product.sellNumber ?? 0; // ⚡ Sử dụng sellNumber từ backend
    final soldText = 'Đã Bán ${soldCount > 0 ? '+' : ''}$soldCount';
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10, top: 0, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Giá - MÀU ĐỎ, giá gốc gạch ngang màu xám
          if (widget.product.hasDiscount) ...[
            // Giá giảm
            Text(
              CurrencyFormatter.formatFullVietnameseCurrency(
                widget.product.discountedPrice,
              ),
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color.fromARGB(255, 196, 48, 37),
              ),
            ),
            const SizedBox(height: 0),
            // Giá gốc
            Text(
              CurrencyFormatter.formatFullVietnameseCurrency(
                widget.product.price,
              ),
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 15,
                color: Color.fromARGB(255, 109, 109, 109),
                decoration: TextDecoration.lineThrough,
                decorationColor: Color.fromARGB(255, 109, 109, 109),
                decorationThickness: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else ...[
            Text(
              CurrencyFormatter.formatFullVietnameseCurrency(
                widget.product.price,
              ),
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color.fromARGB(255, 196, 48, 37),
              ),
            ),
          ],
          const SizedBox(height: 0),

          // ✅ Tên sản phẩm - TỐI ĐA 3 DÒNG
          Text(
            widget.product.name,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: Colors.black87,
            ),
          ),

          // ✅ Thẻ tag (Mới/Giảm giá/Nổi bật) - Chỉ thêm SizedBox nếu có tag
          if (_hasTagBadge()) ...[const SizedBox(height: 2), _buildTagBadge()],

          const SizedBox(height: 3),

          // ✅ Đã bán (nền xanh nhạt) - Sử dụng sellNumber từ backend
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 245, 246, 255),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              soldText,
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 11,
                color: Color.fromARGB(255, 0, 0, 0),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Kiểm tra xem có tag badge hay không
  bool _hasTagBadge() {
    final isNew =
        DateTime.now().difference(widget.product.createdAt).inDays <= 30;
    return isNew || widget.product.hasDiscount || widget.product.isFeatured;
  }

  Widget _buildTagBadge() {
    String text;
    Color bgColor;
    Color textColor;

    // ✅ Kiểm tra createdAt để xác định sản phẩm mới (trong 30 ngày)
    final isNew =
        DateTime.now().difference(widget.product.createdAt).inDays <= 30;

    if (widget.product.isFeatured) {
      // ✅ Mới - Xanh lá

      text = 'Nổi bật';
      bgColor = const Color(0xFFFFF3E0);
      textColor = const Color(0xFFFF6F00);
    } else if (widget.product.hasDiscount) {
      // ✅ Giảm giá - Chữ đỏ thẩm, nền hồng (giống ảnh)
      text = 'Giá tốt mỗi ngày';
      bgColor = const Color(0xFFFFE5E8);
      textColor = const Color(0xFFD32F2F);
    } else if (isNew) {
      // ✅ Nổi bật - Chữ cam đậm, nền vàng cam
      text = 'Mới';
      bgColor = const Color(0xFFE8F5E9);
      textColor = const Color(0xFF4CAF50);
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Montserrat',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
