import 'package:flutter/material.dart';
import 'package:green_connect/core/utils/currency_formatter.dart';

/// Product name, price, rating, tags, variants, and action buttons cho Mobile
class ProductDetailNameMobile extends StatelessWidget {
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
  final int soldCount;
  final int stockQuantity; // ✅ Số lượng tồn kho
  final bool isNew; // ✅ Sản phẩm mới
  final bool hasDiscount; // ✅ Có giảm giá
  final bool isFeatured; // ✅ Nổi bật
  final Function(int) onVariantSelected;
  final Function(int) onQuantityChanged;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;
  final GlobalKey? actionButtonsKey; // ✅ Key để đánh dấu vị trí 2 nút

  const ProductDetailNameMobile({
    super.key,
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
    required this.soldCount,
    required this.stockQuantity,
    this.isNew = false,
    this.hasDiscount = false,
    this.isFeatured = false,
    required this.onVariantSelected,
    required this.onQuantityChanged,
    required this.onAddToCart,
    required this.onBuyNow,
    this.actionButtonsKey,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ Logic: Nếu chỉ có 1 biến thể, ẩn selector
    final shouldShowVariantSelector = variants.length > 1;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Hàng 1: Giá + Sold count
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ✅ Giá (màu đỏ)
              Expanded(child: _buildPriceSection()),

              // ✅ Số lượng đã bán
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F6FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Đã bán ${_formatSoldCount(soldCount)}',
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ✅ Tên sản phẩm (không giới hạn dòng)
          Text(
            productName,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              height: 1.3,
            ),
          ),
          Row(
            children: [
              // Rating
              Row(
                children: [
                  Text(
                    rating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.star, color: Colors.amber[700], size: 16),
                ],
              ),

              const SizedBox(width: 8),

              // Review count
              Text(
                '($reviewCount)',
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(width: 12),

              // ✅ Tag (nếu có)
              if (isNew || hasDiscount || isFeatured) _buildTag(),
            ],
          ),

          const SizedBox(height: 8),

          // ✅ Tình trạng hàng
          _buildStockStatus(),

          const SizedBox(height: 2),

          // ✅ Chọn loại (nếu có > 1 variant)
          if (variants.length > 1) ...[
            const Text(
              'Chọn loại:',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            _buildVariantSelector(),
            // const SizedBox(height: 16),
          ],

          // ✅ Rating + Review count + Tags
          const SizedBox(height: 5),

          // ✅ Số lượng
          Row(
            children: [
              const Text(
                'Số lượng:',
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 12),
              _buildQuantitySelector(),
            ],
          ),

          const SizedBox(height: 24),

          // ✅ Action buttons (Thêm giỏ hàng + Mua ngay)
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    return Row(
      children: [
        // Giá hiện tại (màu đỏ)
        Text(
          CurrencyFormatter.formatFullVietnameseCurrency(price),
          style: const TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFFC43025),
          ),
        ),

        if (originalPrice != null &&
            discountPercentage != null &&
            discountPercentage! > 0) ...[
          const SizedBox(width: 8),
          // Giá gốc (gạch ngang)
          Text(
            CurrencyFormatter.formatFullVietnameseCurrency(originalPrice!),
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.grey[500],
              decoration: TextDecoration.lineThrough,
              decorationColor: Colors.grey[500],
              decorationThickness: 1.5,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVariantSelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(variants.length, (index) {
        final variant = variants[index];
        final isSelected = index == selectedVariantIndex;

        return GestureDetector(
          onTap: () => onVariantSelected(index),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFF5F6FF) : Colors.white,
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF263283)
                    : const Color(0xFFE5E7EB),
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              variant['name'],
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? const Color(0xFF263283) : Colors.black87,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTag() {
    String text;
    Color bgColor;
    Color textColor;

    // ✅ Đồng bộ logic với ProductCartMobile: isFeatured → hasDiscount → isNew
    if (isFeatured) {
      text = 'Nổi bật';
      bgColor = const Color(0xFFFFF3E0);
      textColor = const Color(0xFFFF6F00);
    } else if (hasDiscount) {
      text = 'Giá tốt mỗi ngày';
      bgColor = const Color(0xFFFFE5E8);
      textColor = const Color(0xFFD32F2F);
    } else if (isNew) {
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

  Widget _buildQuantitySelector() {
    final isOutOfStock = stockQuantity == 0;
    final isMaxQuantity = quantity >= stockQuantity; // ✅ Kiểm tra đã đạt max

    return Opacity(
      opacity: isOutOfStock ? 0.5 : 1.0,
      child: Container(
        width: 120,
        height: 38,
        decoration: BoxDecoration(
          border: Border.all(
            color: isOutOfStock ? Colors.grey[300]! : const Color(0xFFE5E7EB),
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            // Minus button
            GestureDetector(
              onTap: isOutOfStock
                  ? null
                  : () {
                      if (quantity > 1) {
                        onQuantityChanged(quantity - 1);
                      }
                    },
              child: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                child: Icon(
                  Icons.remove,
                  size: 18,
                  color: isOutOfStock ? Colors.grey[400] : Colors.grey,
                ),
              ),
            ),

            // Quantity display
            Expanded(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: isOutOfStock
                          ? Colors.grey[300]!
                          : const Color(0xFFE5E7EB),
                    ),
                    right: BorderSide(
                      color: isOutOfStock
                          ? Colors.grey[300]!
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
                ),
                child: Text(
                  quantity.toString(),
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isOutOfStock ? Colors.grey[400] : Colors.black87,
                  ),
                ),
              ),
            ),

            // ✅ Plus button - Disable khi quantity >= stockQuantity
            GestureDetector(
              onTap: isOutOfStock || isMaxQuantity
                  ? null
                  : () {
                      // <<<<<<< HEAD
                      //                       // ✅ Double check trước khi tăng
                      // =======
                      //                       // ✅ Kiểm tra không vượt quá stock
                      // >>>>>>> origin/main
                      if (quantity < stockQuantity) {
                        onQuantityChanged(quantity + 1);
                      }
                    },
              child: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                child: Icon(
                  Icons.add,
                  size: 18,
                  color: isOutOfStock || isMaxQuantity
                      ? Colors.grey[400]
                      : Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    final isOutOfStock = stockQuantity == 0;

    return Row(
      key: actionButtonsKey, // ✅ Key để đánh dấu vị trí
      children: [
        // ✅ Thêm giỏ hàng (viền xanh, nền trắng)
        Expanded(
          child: Opacity(
            opacity: isOutOfStock ? 0.5 : 1.0,
            child: GestureDetector(
              onTap: isOutOfStock ? null : onAddToCart,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isOutOfStock
                        ? Colors.grey[300]!
                        : const Color(0xFF00B9F2),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    'Thêm giỏ hàng',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isOutOfStock
                          ? Colors.grey[400]
                          : const Color(0xFF00B9F2),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        // ✅ Mua ngay (nền xanh)
        Expanded(
          child: Opacity(
            opacity: isOutOfStock ? 0.5 : 1.0,
            child: GestureDetector(
              onTap: isOutOfStock ? null : onBuyNow,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: isOutOfStock
                      ? Colors.grey[300]
                      : const Color(0xFF00B9F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    'Mua ngay',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isOutOfStock ? Colors.grey[500] : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formatSoldCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(0)}k';
    }
    return count.toString();
  }

  // ✅ Widget hiển thị tình trạng hàng
  Widget _buildStockStatus() {
    String text;
    Color bgColor;
    Color textColor;
    IconData icon;

    if (stockQuantity == 0) {
      // Hết hàng
      text = 'Hết hàng';
      bgColor = const Color(0xFFFFEBEE);
      textColor = const Color(0xFFD32F2F);
      icon = Icons.cancel_outlined;
    } else if (stockQuantity <= 20) {
      // Sắp hết hàng
      text = 'Chỉ còn $stockQuantity sản phẩm';
      bgColor = const Color(0xFFFFF3E0);
      textColor = const Color(0xFFFF6F00);
      icon = Icons.warning_amber_outlined;
    } else {
      // Còn hàng
      text = 'Còn hàng';
      bgColor = const Color(0xFFE8F5E9);
      textColor = const Color(0xFF4CAF50);
      icon = Icons.check_circle_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
