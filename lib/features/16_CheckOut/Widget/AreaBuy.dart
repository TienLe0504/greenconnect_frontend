// lib/features/16_CheckOut/Widget/AreaBuy.dart
import 'package:flutter/material.dart';
import 'package:green_connect/core/utils/currency_formatter.dart';

class AreaBuy extends StatefulWidget {
  final bool selectAll;
  final Function(bool?) onSelectAll;
  final VoidCallback onDeleteAllSelected;
  final VoidCallback onCheckout;
  final double selectedItemsTotal;
  final double selectedItemsOriginalTotal;
  final double selectedItemsDiscount;
  final int selectedItemsCount;
  final int totalItemsCount; // ✅ Tổng số sản phẩm (không chỉ selected)
  final bool isCompact; // Layout compact cho mobile/tablet
  final BuildContext? parentContext; // Thêm context để hiện snackbar

  const AreaBuy({
    Key? key,
    required this.selectAll,
    required this.onSelectAll,
    required this.onDeleteAllSelected,
    required this.onCheckout,
    required this.selectedItemsTotal,
    required this.selectedItemsOriginalTotal,
    required this.selectedItemsDiscount,
    required this.selectedItemsCount,
    required this.totalItemsCount, // ✅ Required parameter
    this.isCompact = false,
    this.parentContext,
  }) : super(key: key);

  @override
  State<AreaBuy> createState() => _AreaBuyState();
}

class _AreaBuyState extends State<AreaBuy> {
  bool _isCollapsed = false; // Trạng thái thu gọn cho sticky
  bool _isHovered = false; // Trạng thái hover cho toggle button

  @override
  Widget build(BuildContext context) {
    if (widget.isCompact) {
      return _buildCompactLayout();
    }
    return _buildFullLayout();
  }

  // ✅ Layout đầy đủ cho Desktop
  Widget _buildFullLayout() {
    return Container(
      // margin: const EdgeInsets.only(top: 12), // ✅ Thêm margin top để cách navbar
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Color(0xFFE0E7FF), width: 1),
        borderRadius: BorderRadius.circular(12),
        // ✅ Thêm shadow để tạo cảm giác nổi lên
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE0E7FF),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ✅ Chọn tất cả và Xóa tất cả nằm ngang
          Row(
            children: [
              Expanded(child: _buildSelectAllRow()),
              const SizedBox(width: 16),
              _buildDeleteAllButton(),
            ],
          ),

          const SizedBox(height: 20),
          // ✅ Title
          const Text(
            'Tóm tắt đơn hàng',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),

          const SizedBox(height: 16),

          // ✅ Items total với "x [số]" (format VN)
          _buildSummaryRow(
            label: 'Tổng sản phẩm',
            value: CurrencyFormatter.formatFullVietnameseCurrency(
              widget.selectedItemsOriginalTotal,
            ),
            quantityBadge: widget.selectedItemsCount > 0
                ? widget.selectedItemsCount
                : null, // ✅ Hiện x [số]
          ),

          // ✅ Discount (nếu có) (format VN)
          if (widget.selectedItemsDiscount > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow(
              label: 'Giảm giá',
              value:
                  '-${CurrencyFormatter.formatFullVietnameseCurrency(widget.selectedItemsDiscount)}',
              valueColor: const Color(0xFF059669),
            ),
          ],

          // ✅ Divider màu xám trước tổng cộng
          const Divider(height: 24, thickness: 1, color: Color(0xFFE0E7FF)),

          // ✅ Subtotal (format VN)
          _buildSummaryRow(
            label: 'Tổng cộng',
            value: CurrencyFormatter.formatFullVietnameseCurrency(
              widget.selectedItemsTotal,
            ),
            isTotal: true,
          ),

          const SizedBox(height: 20),

          // ✅ Checkout Button
          _buildCheckoutButton(),
        ],
      ),
    );
  }

  // ✅ Layout compact cho Mobile/Tablet - Tối ưu chiều cao + Toggle
  Widget _buildCompactLayout() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Row 1: Select All + Delete All + Toggle Button
        Row(
          children: [
            Expanded(child: _buildSelectAllRow()),
            const SizedBox(width: 12),
            _buildDeleteAllButton(),
            const SizedBox(width: 8),
            _buildToggleButton(), // ✅ Nút mũi tên
          ],
        ),

        // ✅ Hiện đầy đủ hoặc chỉ nút thanh toán
        if (!_isCollapsed) ...[
          const SizedBox(height: 12),

          // ✅ Tóm tắt - Bỏ border
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              borderRadius: BorderRadius.all(Radius.circular(8)),
              // ✅ Bỏ border
            ),
            child: Column(
              children: [
                // Tổng sản phẩm với "x [số]"
                _buildSummaryRow(
                  label: 'Tổng sản phẩm',
                  value: CurrencyFormatter.formatFullVietnameseCurrency(
                    widget.selectedItemsOriginalTotal,
                  ),
                  quantityBadge: widget.selectedItemsCount > 0
                      ? widget.selectedItemsCount
                      : null, // ✅ Hiện x [số]
                ),

                // Giảm giá (nếu có)
                if (widget.selectedItemsDiscount > 0) ...[
                  const SizedBox(height: 6),
                  _buildSummaryRow(
                    label: 'Giảm giá',
                    value:
                        '-${CurrencyFormatter.formatFullVietnameseCurrency(widget.selectedItemsDiscount)}',
                    valueColor: const Color(0xFF059669),
                  ),
                ],

                const Divider(
                  height: 12,
                  thickness: 1,
                  color: Color(0xFFE5E7EB),
                ),

                // Tổng cộng
                _buildSummaryRow(
                  label: 'Tổng cộng',
                  value: CurrencyFormatter.formatFullVietnameseCurrency(
                    widget.selectedItemsTotal,
                  ),
                  isTotal: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
        ],

        // Checkout Button (luôn hiện)
        _buildCheckoutButton(isCompact: true),
      ],
    );
  }

  // ✅ Select All Row - Hiển thị tổng số sản phẩm
  Widget _buildSelectAllRow() {
    return InkWell(
      onTap: () => widget.onSelectAll(!widget.selectAll),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            // Checkbox
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: widget.selectAll
                    ? const Color(0xFF1E40AF)
                    : Colors.white,
                border: Border.all(
                  color: widget.selectAll
                      ? const Color(0xFF1E40AF)
                      : const Color(0xFFD1D5DB),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: widget.selectAll
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),

            const SizedBox(width: 12),

            // ✅ "Chọn tất cả" + tổng số sản phẩm
            Row(
              children: [
                const Text(
                  'Chọn tất cả',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
                // if (widget.totalItemsCount > 0) ...[
                //   const SizedBox(width: 6),
                //   Text(
                //     '(${widget.totalItemsCount} sản phẩm)',
                //     style: TextStyle(
                //       fontSize: 13,
                //       fontWeight: FontWeight.w500,
                //       color: Colors.grey[600],
                //     ),
                //   ),
                // ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Toggle Button - Mũi tên xuống/lên với hover effect
  Widget _buildToggleButton() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isCollapsed = !_isCollapsed;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _isHovered ? const Color(0xFF1E40AF) : Colors.grey[200],
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            _isCollapsed ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            size: 20,
            color: _isHovered ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  // ✅ Delete All Button (compact)
  Widget _buildDeleteAllButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // ✅ Kiểm tra nếu chưa chọn sản phẩm nào thì hiện thông báo
          if (widget.selectedItemsCount == 0) {
            if (widget.parentContext != null) {
              ScaffoldMessenger.of(widget.parentContext!).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Vui lòng chọn sản phẩm để xóa',
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.black87,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          } else {
            widget.onDeleteAllSelected();
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            // border: Border.all(color: const Color(0xFFDC2626)),
            // borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline, size: 22, color: Color(0xFFDC2626)),
              SizedBox(width: 6),
              Text(
                'Xóa tất cả',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ Summary Row
  // ✅ Summary Row với hỗ trợ "x [số]"
  Widget _buildSummaryRow({
    required String label,
    required String value,
    Color? valueColor,
    bool valueBadge = false,
    bool isTotal = false,
    int? quantityBadge, // ✅ Số lượng sản phẩm (hiện "x [số]")
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Label với badge "x [số]" nếu có
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: isTotal
                    ? const Color(0xFF111827)
                    : const Color(0xFF6B7280),
              ),
            ),
            // ✅ Hiện "x [số]" kế bên label
            if (quantityBadge != null && quantityBadge > 0) ...[
              const SizedBox(width: 6),
              Text(
                'x$quantityBadge',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E40AF),
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ],
        ),

        valueBadge
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: valueColor ?? const Color(0xFF059669),
                  ),
                ),
              )
            : Text(
                value,
                style: TextStyle(
                  fontSize: isTotal ? 18 : 14,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
                  color:
                      valueColor ??
                      (isTotal
                          ? const Color(0xFF1E40AF)
                          : const Color(0xFF111827)),
                ),
              ),
      ],
    );
  }

  // ✅ Checkout Button
  Widget _buildCheckoutButton({bool isCompact = false}) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Xác định width của button dựa trên screen size
    Widget button = ElevatedButton(
      onPressed: widget.selectedItemsCount > 0 ? widget.onCheckout : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF10B981), // Xanh lá
        disabledBackgroundColor: Colors.grey[300],
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: isCompact ? 14 : 16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: Text(
        'Thanh toán',
        style: TextStyle(
          fontSize: isCompact ? 15 : 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    if (isCompact) {
      // Compact mode: mobile/tablet (< 1020px)
      if (screenWidth < 600) {
        // Mobile < 600: expand full width
        return SizedBox(width: double.infinity, child: button);
      } else {
        // Tablet 600-1020: fixed 600px, centered
        return Center(child: SizedBox(width: 350, child: button));
      }
    } else {
      // Desktop mode (> 1020px): full width
      return SizedBox(width: double.infinity, child: button);
    }
  }
}
