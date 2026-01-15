// lib/features/16_CheckOut/Widget/ListOrder.dart
import 'package:flutter/material.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/core/utils/currency_formatter.dart';
import 'package:green_connect/features/16_CheckOut/Widget/routeFindCheckOut.dart';

class ListOrder extends StatefulWidget {
  final List<CartItem> cartItems;
  final bool selectAll;
  final Function(bool?) onSelectAll;
  final Function(String) onToggleItem;
  final Function(String, int) onUpdateQuantity;
  final Function(String) onDeleteItem;
  final ScrollController? scrollController;

  const ListOrder({
    Key? key,
    required this.cartItems,
    required this.selectAll,
    required this.onSelectAll,
    required this.onToggleItem,
    required this.onUpdateQuantity,
    required this.onDeleteItem,
    this.scrollController,
  }) : super(key: key);

  @override
  State<ListOrder> createState() => _ListOrderState();
}

class _ListOrderState extends State<ListOrder> {
  static const int _itemsPerPage = 8;
  int _displayedItemCount = _itemsPerPage;
  bool _isLoadingMore = false;
  ScrollController? _internalScrollController;

  ScrollController get _scrollController =>
      widget.scrollController ?? _internalScrollController!;

  @override
  void initState() {
    super.initState();
    // Tạo internal scroll controller nếu không được truyền vào
    if (widget.scrollController == null) {
      _internalScrollController = ScrollController();
    }

    // Reset displayed count khi widget khởi tạo
    _displayedItemCount = _itemsPerPage.clamp(0, widget.cartItems.length);

    // Add scroll listener
    _scrollController.addListener(_onScroll);

    // Check và load thêm nếu màn hình chưa đầy
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndLoadMoreIfNeeded();
    });
  }

  @override
  void didUpdateWidget(ListOrder oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset nếu cart items thay đổi đáng kể
    if (widget.cartItems.length != oldWidget.cartItems.length) {
      setState(() {
        _displayedItemCount = _itemsPerPage.clamp(0, widget.cartItems.length);
      });
      // Check lại sau khi update
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAndLoadMoreIfNeeded();
      });
    }
  }

  /// Check và tự động load thêm nếu màn hình chưa đầy
  void _checkAndLoadMoreIfNeeded() {
    if (!mounted || !_scrollController.hasClients) return;

    if (_isLoadingMore || _displayedItemCount >= widget.cartItems.length) {
      return;
    }

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    // Nếu màn hình chưa đầy hoặc đang ở cuối
    if (maxScroll <= 0 || maxScroll - currentScroll <= 200) {
      _loadMore();
    }
  }

  /// Scroll listener
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    // Trigger load more khi scroll gần cuối (còn 200px)
    if (!_isLoadingMore &&
        _displayedItemCount < widget.cartItems.length &&
        maxScroll - currentScroll <= 200) {
      _loadMore();
    }
  }

  /// Load thêm items
  void _loadMore() {
    if (_isLoadingMore || _displayedItemCount >= widget.cartItems.length) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
    });

    // Simulate loading delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _displayedItemCount = (_displayedItemCount + _itemsPerPage).clamp(
            0,
            widget.cartItems.length,
          );
          _isLoadingMore = false;
        });

        // Check lại sau khi load xong
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _checkAndLoadMoreIfNeeded();
        });
      }
    });
  }

  @override
  void dispose() {
    if (widget.scrollController == null) {
      _internalScrollController?.removeListener(_onScroll);
      _internalScrollController?.dispose();
    } else {
      widget.scrollController?.removeListener(_onScroll);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 790;

    if (widget.cartItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: 80,
                color: Colors.grey[300],
              ),
              const SizedBox(height: 16),
              Text(
                'Giỏ hàng trống',
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    final displayedItems = widget.cartItems.take(_displayedItemCount).toList();
    final hasMore = _displayedItemCount < widget.cartItems.length;

    // ✅ SỬA ĐỔI: Sử dụng Column để đặt Header Row bên ngoài Container viền
    return Column(
      children: [
        // ✅ Header Row - Ẩn khi màn hình < 790px, NẰM NGOÀI CONTAINER
        // routeFindCheckOut(),
        if (!isSmallScreen)
          Padding(
            // Thêm Padding để căn chỉnh với nội dung bên trong container
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildHeaderRow(),
          ),
        if (!isSmallScreen) const SizedBox(height: 12),

        // ✅ Container chứa danh sách sản phẩm (với viền)
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE0E7FF), width: 1),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ✅ Header Row đã được di chuyển ra ngoài

              // ✅ Danh sách sản phẩm hiển thị
              ...List.generate(displayedItems.length, (index) {
                final item = displayedItems[index];
                return Column(
                  children: [
                    isSmallScreen
                        ? _buildCartItemMobile(context, item)
                        : _buildCartItem(context, item),
                    // ✅ Không hiển thị divider cho item cuối cùng TRƯỚC loading
                    if (index < displayedItems.length - 1 ||
                        (_isLoadingMore && hasMore))
                      Padding(
                        padding: EdgeInsets.only(
                          left: isSmallScreen ? 0 : 138,
                          top: 12,
                          bottom: 12,
                        ),
                        child: const Divider(
                          height: 0,
                          thickness: 0.4,
                          color: Color(0xFFE0E0E0),
                        ),
                      ),
                  ],
                );
              }),

              // ✅ Loading skeleton khi đang load more
              if (_isLoadingMore)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Column(
                    children: List.generate(
                      2, // Hiển thị 2 skeleton items
                      (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildLoadingSkeleton(isSmallScreen),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Loading skeleton item
  Widget _buildLoadingSkeleton(bool isSmallScreen) {
    return Container(
      height: isSmallScreen ? 120 : 100,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Checkbox skeleton
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          // Image skeleton
          Container(
            width: 100,
            height: 100,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 16),
          // Content skeleton
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: double.infinity,
                  height: 16,
                  margin: const EdgeInsets.only(right: 60),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 120,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartItem item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ✅ Checkbox - hình vuông màu xanh dương đậm
        _buildCheckbox(item),

        const SizedBox(width: 12),

        // ✅ Ảnh sản phẩm với background xanh nhạt
        _buildProductImage(item),

        const SizedBox(width: 16),

        // ✅ Column cho tên và đơn vị (căn giữa theo chiều dọc)
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Tên sản phẩm - expand nhưng limit 2 dòng
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                  fontFamily: 'Montserrat',
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              // const SizedBox(height: 4),
              // // Đơn vị
              // Text(
              //   item.unit,
              //   style: const TextStyle(
              //     fontSize: 13,
              //     color: Color(0xFF6B7280),
              //     fontFamily: 'Montserrat',
              //     fontWeight: FontWeight.w500,
              //   ),
              // ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        // ✅ Column cho giá (width tăng lên để chứa số tiền VN dài)
        SizedBox(
          width: 110, // ✅ Tăng từ 90 lên 110 để chứa đủ "100.000.000 đ"
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [_buildPriceInfo(item)],
          ),
        ),

        const SizedBox(width: 16),

        // ✅ Quantity controls - Desktop/Tablet: nút xóa ở dưới
        _buildQuantityControlsDesktop(item),

        const SizedBox(width: 12),

        // ✅ Giá tổng (giá × số lượng) - Căn giữa theo chiều dọc
        SizedBox(
          width: 112,
          child: Align(
            alignment: Alignment.centerRight, // ✅ Căn giữa theo chiều dọc
            child: Text(
              CurrencyFormatter.formatFullVietnameseCurrency(item.totalPrice),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF000000),
                fontFamily: 'Montserrat',
              ),
            ),
          ),
        ),

        // ✅ Removed: Delete button column
      ],
    );
  }

  // ✅ Cart Item cho màn hình mobile < 790px - Layout tối ưu
  Widget _buildCartItemMobile(BuildContext context, CartItem item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start, // ✅ Start để control height
      children: [
        // Checkbox - căn giữa với ảnh
        Padding(
          padding: const EdgeInsets.only(top: 38), // ✅ Căn giữa với ảnh 100px
          child: _buildCheckbox(item),
        ),

        const SizedBox(width: 12),

        // Ảnh sản phẩm
        _buildProductImage(item),

        const SizedBox(width: 12),

        // Column: (Tên + Số lượng) + Đơn vị + (Đơn giá + Tiền)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, // ✅ Không chiếm thêm không gian
            children: [
              // Row: Tên + Số lượng (cùng hàng)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tên sản phẩm
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                        fontFamily: 'Montserrat',
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Số lượng controls - Mobile: nút xóa ngang hàng
                  _buildQuantityControlsMobile(item),
                ],
              ),

              // const SizedBox(height: 4),

              // Đơn vị
              // Text(
              //   item.unit,
              //   style: const TextStyle(
              //     fontSize: 13,
              //     color: Color(0xFF6B7280),
              //     fontFamily: 'Montserrat',
              //     fontWeight: FontWeight.w500,
              //   ),
              // ),
              const SizedBox(height: 8),

              // Row: Đơn giá + Tiền (cùng hàng)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Đơn giá
                  Row(
                    children: [
                      Text(
                        'Đơn giá: ',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey[600],
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            CurrencyFormatter.formatFullVietnameseCurrency(
                              item.finalPrice,
                            ),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF000000),
                              fontFamily: 'Montserrat',
                            ),
                          ),
                          if (item.discountPrice != null &&
                              item.discountPrice! < item.originalPrice)
                            Text(
                              CurrencyFormatter.formatFullVietnameseCurrency(
                                item.originalPrice,
                              ),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF9CA3AF),
                                decoration: TextDecoration.lineThrough,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),

                  // Tiền
                  Row(
                    children: [
                      Text(
                        'Tiền: ',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey[600],
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatFullVietnameseCurrency(
                          item.totalPrice,
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF000000),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ✅ Checkbox với hiệu ứng xanh dương đậm
  Widget _buildCheckbox(CartItem item) {
    return InkWell(
      onTap: () => widget.onToggleItem(item.id),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: item.isSelected ? const Color(0xFF1E40AF) : Colors.white,
          border: Border.all(
            color: item.isSelected
                ? const Color(0xFF1E40AF)
                : const Color(0xFFD1D5DB),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: item.isSelected
            ? const Icon(Icons.check, size: 16, color: Colors.white)
            : null,
      ),
    );
  }

  // ✅ Ảnh sản phẩm với background xanh nhạt - Dùng ảnh thật từ data
  Widget _buildProductImage(CartItem item) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 237, 251, 255), // Background xanh nhạt
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: item.imageUrl.isNotEmpty
            ? Image.network(
                item.imageUrl, // ✅ Dùng ảnh thật từ backend
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.image_not_supported_outlined,
                  size: 40,
                  color: Color(0xFF9CA3AF),
                ),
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
              )
            : const Icon(
                Icons.image_not_supported_outlined,
                size: 40,
                color: Color(0xFF9CA3AF),
              ),
      ),
    );
  }

  // ✅ Hiển thị giá với format tiền Việt Nam - Căn giữa giá chính
  Widget _buildPriceInfo(CartItem item) {
    final hasDiscount =
        item.discountPrice != null && item.discountPrice! < item.originalPrice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center, // ✅ Căn giữa theo chiều dọc
      children: [
        // ✅ Giá hiện tại (format VN) - Luôn ở giữa
        Text(
          CurrencyFormatter.formatFullVietnameseCurrency(item.finalPrice),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF000000),
            fontFamily: 'Montserrat',
          ),
        ),
        // ✅ Giá gốc gạch ngang ở hàng riêng phía dưới
        if (hasDiscount) ...[
          const SizedBox(height: 2),
          Text(
            CurrencyFormatter.formatFullVietnameseCurrency(item.originalPrice),
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF9CA3AF),
              decoration: TextDecoration.lineThrough,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  // ✅ Nút cộng/trừ số lượng - Desktop/Tablet: nút xóa ở dưới
  Widget _buildQuantityControlsDesktop(CartItem item) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ✅ Quantity controls
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color.fromARGB(255, 240, 247, 255),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(
                  255,
                  66,
                  105,
                  234,
                ).withOpacity(0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ✅ Nút trừ - luôn hiện dấu trừ (-)
              _buildQuantityButton(
                icon: Icons.remove,
                onPressed: () {
                  if (item.quantity > 1) {
                    widget.onUpdateQuantity(item.id, item.quantity - 1);
                  } else {
                    // Khi quantity = 1, nút trừ sẽ xóa item
                    widget.onDeleteItem(item.id);
                  }
                },
              ),

              const SizedBox(width: 4),

              // Số lượng
              Container(
                constraints: const BoxConstraints(minWidth: 32),
                child: Text(
                  '${item.quantity}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E40AF),
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),

              const SizedBox(width: 4),

              // Nút cộng - ⭐ Disable khi quantity >= stock
              _buildQuantityButton(
                icon: Icons.add,
                onPressed: item.quantity < item.stockQuantity
                    ? () => widget.onUpdateQuantity(item.id, item.quantity + 1)
                    : null,
                isDisabled: item.quantity >= item.stockQuantity,
              ),
            ],
          ),
        ),

        // ✅ "Remove" button ở dưới số lượng
        const SizedBox(height: 6),
        _buildRemoveText(item),
      ],
    );
  }

  // ✅ Nút cộng/trừ số lượng - Mobile: nút xóa nằm ngang
  Widget _buildQuantityControlsMobile(CartItem item) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ✅ Quantity controls
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color.fromARGB(255, 240, 247, 255),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(
                  255,
                  66,
                  105,
                  234,
                ).withOpacity(0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ✅ Nút trừ - luôn hiện dấu trừ (-)
              _buildQuantityButton(
                icon: Icons.remove,
                onPressed: () {
                  if (item.quantity > 1) {
                    widget.onUpdateQuantity(item.id, item.quantity - 1);
                  } else {
                    // Khi quantity = 1, nút trừ sẽ xóa item
                    widget.onDeleteItem(item.id);
                  }
                },
              ),

              const SizedBox(width: 4),

              // Số lượng
              Container(
                constraints: const BoxConstraints(minWidth: 32),
                child: Text(
                  '${item.quantity}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E40AF),
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),

              const SizedBox(width: 4),

              // Nút cộng - ⭐ Disable khi quantity >= stock
              _buildQuantityButton(
                icon: Icons.add,
                onPressed: item.quantity < item.stockQuantity
                    ? () => widget.onUpdateQuantity(item.id, item.quantity + 1)
                    : null,
                isDisabled: item.quantity >= item.stockQuantity,
              ),
            ],
          ),
        ),

        // ✅ "Remove" button bên phải số lượng (cùng hàng)
        const SizedBox(width: 8),
        _buildRemoveText(item),
      ],
    );
  }

  // ✅ Text "Remove" màu xanh nhạt với hover
  Widget _buildRemoveText(CartItem item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.onDeleteItem(item.id),
        borderRadius: BorderRadius.circular(4),
        hoverColor: const Color(0xFFDEEBFF).withOpacity(0.3),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Text(
            'Xóa',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF007AFF),
              fontFamily: 'Montserrat',
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Nút +/- với hover effect (không có border)
  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback? onPressed, // ⭐ Nullable để support disabled
    bool isDisabled = false, // ⭐ Disabled flag
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        hoverColor: isDisabled
            ? Colors.transparent
            : const Color(0xFFDEEBFF), // Xanh nhạt khi hover
        child: Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 16,
            color: isDisabled
                ? Colors.grey[300] // ⭐ Xám khi disabled
                : const Color(0xFF1E40AF),
          ),
        ),
      ),
    );
  }

  // ✅ Header Row - Tiêu đề các cột (Removed "Xóa" column)
  Widget _buildHeaderRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
      // decoration: const BoxDecoration(color: Colors.white), // Không cần màu nền nữa
      child: Row(
        children: [
          // Checkbox (width 24) + spacing (width 12) + Image (width 80) + spacing (width 16) = 132
          // Đặt "Tên sản phẩm" ở giữa khu vực này
          const SizedBox(width: 33),
          SizedBox(
            width: 132, // 24 + 12 + 80 + 16
            child: Text(
              'Tên sản phẩm',
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color.fromARGB(255, 0, 0, 0),
                fontFamily: 'Montserrat',
              ),
            ),
          ),

          // Expanded: Tên sản phẩm text (phần mở rộng)
          Expanded(flex: 3, child: Container()),

          const SizedBox(width: 12),

          // Cột: Đơn giá (match với data column width: 110)
          SizedBox(
            width: 110, // ✅ Tăng từ 90 lên 110 để match với data column
            child: Text(
              'Đơn giá',
              textAlign: TextAlign.right,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color.fromARGB(255, 0, 0, 0),
                fontFamily: 'Montserrat',
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Cột: Số lượng
          SizedBox(
            width: 110,
            child: Text(
              'Số lượng',
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color.fromARGB(255, 0, 0, 0),
                fontFamily: 'Montserrat',
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Cột: Tiền (match với data column width: 110)
          SizedBox(
            width: 112, // ✅ Tăng từ 80 lên 110 để match với data column
            child: Text(
              'Tiền',
              textAlign: TextAlign.right,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color.fromARGB(255, 0, 0, 0),
                fontFamily: 'Montserrat',
              ),
            ),
          ),

          // ✅ Removed: "Xóa" column header
        ],
      ),
    );
  }
}
