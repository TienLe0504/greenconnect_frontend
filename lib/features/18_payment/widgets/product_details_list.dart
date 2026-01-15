import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cart_item.dart';

class ProductDetailsListWidget extends StatefulWidget {
  final List<CartItem> cartItems;

  const ProductDetailsListWidget({Key? key, required this.cartItems})
    : super(key: key);

  @override
  State<ProductDetailsListWidget> createState() =>
      _ProductDetailsListWidgetState();
}

class _ProductDetailsListWidgetState extends State<ProductDetailsListWidget> {
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    debugPrint(
      '📋 [ProductDetailsListWidget] Init với ${widget.cartItems.length} sản phẩm',
    );
    for (final item in widget.cartItems) {
      debugPrint(
        '  - ${item.name} x${item.quantity}, URL: ${item.imageUrl.isNotEmpty ? '✅' : '❌'}',
      );
    }
  }

  String _formatVietnameseCurrency(double value) {
    final formatCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return formatCurrency.format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // const Text(
        //   'Chi tiết sản phẩm',
        //   style: TextStyle(
        //     fontSize: 14,
        //     fontWeight: FontWeight.w600,
        //     color: Color(0xFF1F2937),
        //   ),
        // ),
        // const SizedBox(height: 12),
        widget.cartItems.length <= 2
            ? _buildExpandedList()
            : _buildCompactListWithToggle(),
      ],
    );
  }

  // ✅ Layout khi <= 2 sản phẩm: Hiển thị đầy đủ
  Widget _buildExpandedList() {
    return Column(
      children: [
        for (int i = 0; i < widget.cartItems.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i < widget.cartItems.length - 1 ? 8 : 0,
            ),
            child: _buildProductCard(widget.cartItems[i]),
          ),
      ],
    );
  }

  // ✅ Layout khi > 2 sản phẩm: Compact hoặc expanded
  Widget _buildCompactListWithToggle() {
    return _isExpanded ? _buildDetailsList() : _buildCompactPreview();
  }

  // ✅ Preview dạng ảnh vuông + nút dropdown (✅ Hiển thị tất cả ảnh, scroll ngang nếu cần)
  Widget _buildCompactPreview() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          // ✅ Ảnh compact - hiển thị tất cả sản phẩm, scroll ngang nếu nhiều
          Expanded(
            child: SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: widget.cartItems.length, // ✅ Hiển thị tất cả ảnh
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      right: index < widget.cartItems.length - 1 ? 12 : 0,
                    ),
                    child: _buildCompactProductItem(widget.cartItems[index]),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Dropdown button (icon đen thuần)
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = true;
              });
            },
            child: const Icon(
              Icons.expand_more,
              color: Colors.black87,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Item sản phẩm dạng vuông + hình tròn đen bao "x2"
  Widget _buildCompactProductItem(CartItem product) {
    return Stack(
      children: [
        // Ảnh vuông bình thường
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: Colors.grey.shade100,
          ),
          child: _buildProductImage(product),
        ),
        // Hình tròn đen bao "x{quantity}" ở góc trên phải
        Positioned(
          top: -8,
          right: -8,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black87,
            ),
            child: Center(
              child: Text(
                'x${product.quantity}',
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ✅ Hiển thị danh sách chi tiết khi expand - nền trắng, bỏ divider
  Widget _buildDetailsList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, // ✅ Màu nền trắng
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Header với nút collapse - ✅ Bỏ padding để cùng level với section khác
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Thông tin chi tiết sản phẩm (${widget.cartItems.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                    fontFamily: 'Montserrat',
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isExpanded = false;
                    });
                  },
                  child: const Icon(
                    Icons.expand_less,
                    color: Colors.black87,
                    size: 28,
                  ),
                ),
              ],
            ),
          ),
          // ✅ Bỏ divider trên
          // Danh sách sản phẩm
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 350),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (int i = 0; i < widget.cartItems.length; i++)
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: _buildProductDetailRow(widget.cartItems[i]),
                        ),
                        // ✅ Bỏ divider giữa các sản phẩm
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Card sản phẩm dạng đầy đủ (khi <= 2 sản phẩm) - bỏ border
  Widget _buildProductCard(CartItem product) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 255, 255, 255),
              borderRadius: BorderRadius.circular(6),
            ),
            child: _buildProductImage(product),
          ),
          const SizedBox(width: 12),

          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                    fontFamily: 'Montserrat',
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    // ✅ Giá gốc (gạch ngang nếu có giảm giá)
                    Text(
                      _formatVietnameseCurrency(product.originalPrice),
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                        decoration: product.discountPrice != null
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    // ✅ Giá sau giảm (nếu có)
                    if (product.discountPrice != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        _formatVietnameseCurrency(product.discountPrice!),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFEF4444), // Đỏ để nổi bật
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                    // ✅ Số lượng
                    const SizedBox(width: 12),
                    Text(
                      'x${product.quantity}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ✅ Tổng tiền (giá × số lượng)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatVietnameseCurrency(product.totalPrice),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ Row hiển thị chi tiết sản phẩm trong expandable
  Widget _buildProductDetailRow(CartItem product) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product Image
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(6),
          ),
          child: _buildProductImage(product),
        ),
        const SizedBox(width: 10),

        // Product Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                  fontFamily: 'Montserrat',
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  // ✅ Giá gốc (gạch ngang nếu có giảm giá)
                  Text(
                    _formatVietnameseCurrency(product.originalPrice),
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF6B7280),
                      decoration: product.discountPrice != null
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  // ✅ Giá sau giảm (nếu có)
                  if (product.discountPrice != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      _formatVietnameseCurrency(product.discountPrice!),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFEF4444), // Đỏ để nổi bật
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                  // ✅ Số lượng
                  const SizedBox(width: 8),
                  Text(
                    'x${product.quantity}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ✅ Tổng tiền (giá × số lượng)
        const SizedBox(width: 8),
        Text(
          _formatVietnameseCurrency(product.totalPrice),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
            fontFamily: 'Montserrat',
          ),
        ),
      ],
    );
  }

  // ✅ Helper function để load hình ảnh (✅ CHỈ DÙNG URL - ảnh tải sau, không block UI)
  Widget _buildProductImage(CartItem product) {
    if (product.imageUrl.isNotEmpty) {
      return Image.network(
        product.imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
              strokeWidth: 2,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackImage();
        },
      );
    } else {
      return _buildFallbackImage();
    }
  }

  // ✅ Fallback image khi không có ảnh
  Widget _buildFallbackImage() {
    return Center(
      child: Icon(
        Icons.image_not_supported,
        size: 24,
        color: Colors.grey.shade400,
      ),
    );
  }
}
