import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';
import 'package:intl/intl.dart';

// Helper function: Format giá theo chuẩn Việt Nam
String _formatPrice(double price) {
  final formatter = NumberFormat('#,###', 'vi_VN');
  return '${formatter.format(price.round())}đ';
}

class NameButtonProductDetail extends StatelessWidget {
  final String productId; // 💖 Thêm productId
  final String productName;
  final String brand;
  final double rating;
  final int reviewCount;
  final double price;
  final double? originalPrice;
  final double? discountPercentage;
  final List<Map<String, dynamic>> variants;
  final int selectedVariantIndex;
  final int quantity;
  final int stockQuantity; // ✅ Thêm stockQuantity
  final int soldCount; // ✅ Thêm soldCount
  final Function(int) onVariantSelected;
  final Function(int) onQuantityChanged;
  final VoidCallback onToggleWishlist;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const NameButtonProductDetail({
    Key? key,
    required this.productId, // 💖 Thêm required productId
    required this.productName,
    required this.brand,
    required this.rating,
    required this.reviewCount,
    required this.price,
    this.originalPrice,
    this.discountPercentage,
    required this.variants,
    required this.selectedVariantIndex,
    required this.quantity,
    required this.stockQuantity, // ✅ Thêm required
    required this.soldCount, // ✅ Thêm required
    required this.onVariantSelected,
    required this.onQuantityChanged,
    required this.onToggleWishlist,
    required this.onAddToCart,
    required this.onBuyNow,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          productName,
          style: const TextStyle(
            fontSize: 21.5,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            height: 1.3,
            fontFamily: 'Montserrat',
          ),
        ),

        // const SizedBox(height: 12),

        // ✅ Rating & Reviews & Sold count
        _buildRatingAndSoldSection(),

        // ✅ Price section
        _buildPriceSection(),

        const SizedBox(height: 10),
        // ✅ Stock status
        _buildStockStatus(),
        const SizedBox(height: 14),

        // ✅ Variants selection - CHỈ HIỂN THỊ KHI CÓ 2+ BIẾN THỂ
        if (variants.length > 1) ...[
          Text(
            'Chọn loại:',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color.fromARGB(221, 61, 61, 61),
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 12),
          _buildVariantSelector(),
          const SizedBox(height: 24),
        ],

        // ✅ Quantity selector
        Text(
          'Số lượng:',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color.fromARGB(221, 61, 61, 61),
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 12),
        _buildQuantitySelector(),

        const SizedBox(height: 28),

        // ✅ Action buttons
        _buildActionButtons(),
      ],
    );
  }

  Widget _buildPriceSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Current price (màu đỏ)
        Text(
          _formatPrice(price),
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 233, 37, 37),
            fontFamily: 'Montserrat',
          ),
        ),

        if (originalPrice != null &&
            discountPercentage != null &&
            discountPercentage! > 0) ...[
          const SizedBox(width: 10),

          // Discount percentage (chữ đen, background xám)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '-${discountPercentage!.toStringAsFixed(0)}%',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Colors.black87,
                fontFamily: 'Montserrat',
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Original price (strikethrough)
          Text(
            _formatPrice(originalPrice!),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.grey[500],
              decoration: TextDecoration.lineThrough,
              decorationColor: Colors.grey[500],
              decorationThickness: 1.4,
              fontFamily: 'Montserrat',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVariantSelector() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: List.generate(variants.length, (index) {
        final variant = variants[index];
        final isSelected = index == selectedVariantIndex;

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => onVariantSelected(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.grey[100] : Colors.grey[50],
                border: Border.all(
                  color: isSelected ? Colors.grey[600]! : Colors.grey[300]!,

                  // color: isSelected ? Colors.grey[600]! : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                variant['name'],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.grey[800] : Colors.grey[700],
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildQuantitySelector() {
    return Container(
      width: 140,
      height: 44,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          // Minus button
          _buildQuantityButton(
            icon: Icons.remove,
            onTap: () {
              if (quantity > 1) {
                onQuantityChanged(quantity - 1);
              }
            },
          ),

          // Quantity display
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: Colors.grey[300]!),
                  right: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              child: Text(
                quantity.toString(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
          ),

          // Plus button
          _buildQuantityButton(
            icon: Icons.add,
            onTap: () {
              // ✅ Kiểm tra không vượt quá stock
              if (quantity < stockQuantity) {
                onQuantityChanged(quantity + 1);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: Colors.grey[700]),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    final isOutOfStock = stockQuantity == 0;

    return Row(
      children: [
        // ✅ Add to Cart button (Thêm giỏ hàng)
        Expanded(
          child: Opacity(
            opacity: isOutOfStock ? 0.5 : 1.0,
            child: _ActionButton(
              onTap: isOutOfStock ? () {} : onAddToCart,
              backgroundColor: Colors.white,
              borderColor: const Color.fromARGB(255, 0, 185, 242),
              textColor: const Color.fromARGB(255, 0, 185, 242),
              text: 'Thêm giỏ hàng',
            ),
          ),
        ),

        const SizedBox(width: 12),

        // ✅ Buy Now button (Mua ngay)
        Expanded(
          child: Opacity(
            opacity: isOutOfStock ? 0.5 : 1.0,
            child: _ActionButton(
              onTap: isOutOfStock ? () {} : onBuyNow,
              backgroundColor: const Color.fromARGB(255, 0, 185, 242),
              borderColor: const Color.fromARGB(255, 0, 185, 242),
              textColor: Colors.white,
              text: 'Mua ngay',
            ),
          ),
        ),
      ],
    );
  }

  // ✅ Hàm tính toán trạng thái tồn kho
  Map<String, dynamic> _calculateStockStatus() {
    // Lấy số lượng nhỏ nhất từ variants
    final smallestVariantQuantity = variants.isEmpty
        ? 0.0
        : variants
              .map(
                (v) =>
                    double.tryParse(
                      v['name'].toString().replaceAll(RegExp(r'[^0-9.]'), ''),
                    ) ??
                    0.0,
              )
              .reduce((a, b) => a < b ? a : b);

    const stockThreshold = 20; // Ngưỡng cảnh báo sắp hết hàng

    String statusMessage;
    List<Map<String, dynamic>> variantsWithStatus = [];

    // Bước 1: Kiểm tra hết hàng
    if (stockQuantity < smallestVariantQuantity) {
      statusMessage = 'Hết hàng';
      variantsWithStatus = variants
          .map(
            (v) => {
              'name': v['name'],
              'price': v['price'],
              'isAvailable': false,
            },
          )
          .toList();
    }
    // Bước 2: Kiểm tra sắp hết hàng
    else if (stockQuantity < stockThreshold) {
      statusMessage = 'Chỉ còn ${stockQuantity}kg';
      variantsWithStatus = variants.map((v) {
        final variantQty =
            double.tryParse(
              v['name'].toString().replaceAll(RegExp(r'[^0-9.]'), ''),
            ) ??
            0.0;
        return {
          'name': v['name'],
          'price': v['price'],
          'isAvailable': variantQty <= stockQuantity,
        };
      }).toList();
    }
    // Bước 3: Còn hàng
    else {
      statusMessage = 'Còn hàng';
      variantsWithStatus = variants
          .map(
            (v) => {
              'name': v['name'],
              'price': v['price'],
              'isAvailable': true,
            },
          )
          .toList();
    }

    return {
      'statusMessage': statusMessage,
      'variantsWithStatus': variantsWithStatus,
    };
  }

  // ✅ Widget hiển thị rating & sold count
  Widget _buildRatingAndSoldSection() {
    return Row(
      children: [
        // Rating number
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(width: 6),

        // Stars (4 sao đầy, 1 sao rỗng)
        ...List.generate(5, (index) {
          if (index < rating.floor()) {
            return Icon(Icons.star, color: Colors.amber[700], size: 16.5);
          } else {
            return Icon(
              Icons.star_border,
              color: Colors.amber[700],
              size: 16.5,
            );
          }
        }),

        const SizedBox(width: 8),

        // Review count
        Text(
          '($reviewCount)',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(width: 8),

        // Divider
        Container(height: 14, width: 1, color: Colors.grey[400]),

        const SizedBox(width: 8),

        // Sold count
        Text(
          'Đã bán ${_formatSoldCount(soldCount)}',
          style: TextStyle(
            fontSize: 13.5,
            color: Colors.grey[600],
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w500,
          ),
        ),

        const Spacer(),

        // Wishlist button with FavoritesCubit
        BlocBuilder<FavoritesCubit, FavoritesState>(
          builder: (context, favState) {
            final isFavorited = favState is FavoritesLoaded
                ? favState.isFavorite(productId)
                : false;
            return _buildWishlistButton(isFavorited);
          },
        ),
      ],
    );
  }

  // ✅ Format sold count (14000 -> 14k)
  String _formatSoldCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(0)}k';
    }
    return count.toString();
  }

  // ✅ Widget hiển thị trạng thái tồn kho
  Widget _buildStockStatus() {
    final stockStatus = _calculateStockStatus();
    final statusMessage = stockStatus['statusMessage'] as String;
    final isOutOfStock = statusMessage == 'Hết hàng';

    return Row(
      children: [
        Text(
          'Tình trạng: ',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color.fromARGB(221, 61, 61, 61),
            fontFamily: 'Montserrat',
          ),
        ),
        Text(
          statusMessage,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: isOutOfStock ? Colors.red : Colors.green,
            fontFamily: 'Montserrat',
          ),
        ),
      ],
    );
  }

  Widget _buildWishlistButton(bool isFavorited) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          // Chỉ gọi callback - logic kiểm tra role đã được xử lý ở ProductDetailScreen
          onToggleWishlist();
        },
        child: _WishlistButtonAnimated(isWishlisted: isFavorited),
      ),
    );
  }
}

// ✅ Stateful widget riêng cho animation wishlist button
class _WishlistButtonAnimated extends StatefulWidget {
  final bool isWishlisted;

  const _WishlistButtonAnimated({required this.isWishlisted});

  @override
  State<_WishlistButtonAnimated> createState() =>
      _WishlistButtonAnimatedState();
}

class _WishlistButtonAnimatedState extends State<_WishlistButtonAnimated> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 0),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            // ✅ THAY ĐỔI CHÍNH Ở ĐÂY
            // Bây giờ màu viền chỉ phụ thuộc vào trạng thái hover (_isHovered)
            // chứ không phụ thuộc vào trạng thái đã chọn (widget.isWishlisted) nữa.
            color: _isHovered
                ? const Color.fromARGB(255, 112, 147, 178)
                : Colors.grey[400]!,
            width: 0.9,
          ),
        ),
        child: AnimatedScale(
          scale: _isHovered ? 1.15 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: Icon(
            // Phần logic cho icon này vẫn giữ nguyên vì đã đúng yêu cầu
            widget.isWishlisted ? Icons.bookmark : Icons.bookmark_border,
            color: widget.isWishlisted
                ? const Color(0xFF1976D2) // Màu xanh dương khi đã lưu
                : Colors.grey[600],
            size: 23,
          ),
        ),
      ),
    );
  }
}

// ✅ Stateful widget cho action button với hover effect
class _ActionButton extends StatefulWidget {
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final String text;

  const _ActionButton({
    required this.onTap,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    required this.text,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    // Tính màu hover (sáng hơn một chút)
    final hoverBackgroundColor = widget.backgroundColor == Colors.white
        ? Colors.grey[50]!
        : Color.lerp(widget.backgroundColor, Colors.white, 0.15)!;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 50,
          decoration: BoxDecoration(
            color: _isHovered ? hoverBackgroundColor : widget.backgroundColor,
            border: Border.all(color: widget.borderColor, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: widget.textColor,
              fontFamily: 'Montserrat',
            ),
          ),
        ),
      ),
    );
  }
}
