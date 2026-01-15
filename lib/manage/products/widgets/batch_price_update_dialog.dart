import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/products/products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/products/products_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/product_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/manage/common/admin_colors.dart';

/// 💰 Dialog cập nhật giá nhanh hàng loạt cho các sản phẩm đã chọn
///
/// Hiển thị danh sách sản phẩm với:
/// - Ảnh sản phẩm
/// - Tên sản phẩm
/// - Tên từng biến thể
/// - Giá (có thể chỉnh sửa)
/// - % giảm giá (có thể chỉnh sửa)
/// - Giá sau giảm (tự động tính)
class BatchPriceUpdateDialog extends StatefulWidget {
  final List<ProductResponse> selectedProducts;
  final VoidCallback onUpdateSuccess;

  const BatchPriceUpdateDialog({
    Key? key,
    required this.selectedProducts,
    required this.onUpdateSuccess,
  }) : super(key: key);

  @override
  State<BatchPriceUpdateDialog> createState() => _BatchPriceUpdateDialogState();
}

class _BatchPriceUpdateDialogState extends State<BatchPriceUpdateDialog> {
  // Map lưu giá cho từng variant: variantId -> price
  late Map<String, TextEditingController> _priceControllers;
  // Map lưu discount % cho từng variant: variantId -> discountPercentage
  late Map<String, TextEditingController> _discountControllers;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    _priceControllers = {};
    _discountControllers = {};

    for (final product in widget.selectedProducts) {
      for (final variant in product.variants) {
        // Price controller
        _priceControllers[variant.id] = TextEditingController(
          text: _formatPrice(variant.price),
        );
        // Discount controller
        _discountControllers[variant.id] = TextEditingController(
          text: (variant.discountPercentage ?? 0).toStringAsFixed(0),
        );
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _priceControllers.values) {
      controller.dispose();
    }
    for (final controller in _discountControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Thu thập dữ liệu để gửi lên server
  List<BatchPriceUpdateItem> _collectUpdateData() {
    final List<BatchPriceUpdateItem> updates = [];

    for (final product in widget.selectedProducts) {
      for (final variant in product.variants) {
        final priceController = _priceControllers[variant.id];
        final discountController = _discountControllers[variant.id];

        if (priceController != null && discountController != null) {
          final priceText = priceController.text.replaceAll(',', '').trim();
          final discountText = discountController.text.trim();

          final price = double.tryParse(priceText);
          final discount = double.tryParse(discountText) ?? 0;

          updates.add(
            BatchPriceUpdateItem(
              productId: product.id,
              variantId: variant.id,
              price: price,
              discountPercentage: discount,
            ),
          );
        }
      }
    }

    return updates;
  }

  /// Gọi Cubit để update hàng loạt
  Future<void> _handleUpdate() async {
    final updates = _collectUpdateData();

    if (updates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không có dữ liệu để cập nhật'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Gọi cubit để update
    final success = await context.read<ProductsCubit>().batchUpdatePrices(
      updates: updates,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ Đã cập nhật giá cho ${updates.length} biến thể thành công!',
            style: GoogleFonts.montserrat(fontSize: 12),
          ),
          backgroundColor: AdminColors.success,
          duration: const Duration(seconds: 2),
        ),
      );

      // Đóng dialog và trigger reload
      Navigator.of(context).pop();
      widget.onUpdateSuccess();
    }
  }

  /// Áp dụng % giảm giá cho TẤT CẢ variants
  void _applyDiscountToAll(double discount) {
    setState(() {
      for (final controller in _discountControllers.values) {
        controller.text = discount.toStringAsFixed(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalVariants = widget.selectedProducts.fold<int>(
      0,
      (sum, p) => sum + p.variants.length,
    );

    return BlocListener<ProductsCubit, ProductsState>(
      listener: (context, state) {
        if (state is BatchPriceUpdateError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '❌ ${state.message}',
                style: GoogleFonts.montserrat(fontSize: 12),
              ),
              backgroundColor: AdminColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      child: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          final isLoading = state is BatchPriceUpdating;

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              width: 1000,
              height: 700,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(totalVariants, isLoading),
                  const SizedBox(height: 16),

                  // Quick action: Áp dụng % cho tất cả
                  _buildQuickActions(isLoading),
                  const SizedBox(height: 16),

                  // Table header
                  _buildTableHeader(),

                  // Products list
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AdminColors.border),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(8),
                          bottomRight: Radius.circular(8),
                        ),
                      ),
                      child: ListView.builder(
                        itemCount: widget.selectedProducts.length,
                        itemBuilder: (context, index) {
                          final product = widget.selectedProducts[index];
                          return _buildProductRow(product, isLoading);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Footer buttons
                  _buildFooter(isLoading),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(int totalVariants, bool isLoading) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '💰 Cập nhật giá nhanh',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.selectedProducts.length} sản phẩm • $totalVariants biến thể',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: isLoading ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  Widget _buildQuickActions(bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.flash_on, color: Colors.blue.shade700, size: 20),
          const SizedBox(width: 8),
          Text(
            'Áp dụng % giảm nhanh:',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.blue.shade700,
            ),
          ),
          const SizedBox(width: 12),
          ...[0, 5, 10, 15, 20, 30, 50].map((percent) {
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: InkWell(
                onTap: isLoading
                    ? null
                    : () => _applyDiscountToAll(percent.toDouble()),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.blue.shade300),
                  ),
                  child: Text(
                    '$percent%',
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 280,
            child: Text(
              'SẢN PHẨM / BIẾN THỂ',
              style: GoogleFonts.montserrat(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AdminColors.textSecondary,
              ),
            ),
          ),
          SizedBox(
            width: 150,
            child: Text(
              'GIÁ GỐC',
              style: GoogleFonts.montserrat(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AdminColors.textSecondary,
              ),
            ),
          ),
          SizedBox(
            width: 100,
            child: Text(
              '% GIẢM',
              style: GoogleFonts.montserrat(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AdminColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'GIÁ SAU GIẢM',
              style: GoogleFonts.montserrat(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AdminColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(bool isLoading) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          onPressed: isLoading ? null : () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            side: const BorderSide(color: AdminColors.border),
          ),
          child: Text(
            'Hủy',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton.icon(
          onPressed: isLoading ? null : _handleUpdate,
          icon: isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.save, size: 18),
          label: Text(
            isLoading ? 'Đang cập nhật...' : 'Cập nhật giá',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildProductRow(ProductResponse product, bool isLoading) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AdminColors.border, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product header (ảnh + tên)
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Row(
              children: [
                // Product image
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child:
                      product.mainImageUrl != null &&
                          product.mainImageUrl!.isNotEmpty
                      ? Image.network(
                          product.mainImageUrl!,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 40,
                            height: 40,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image, size: 20),
                          ),
                        )
                      : Container(
                          width: 40,
                          height: 40,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image, size: 20),
                        ),
                ),
                const SizedBox(width: 12),
                // Product name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AdminColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${product.variants.length} biến thể',
                        style: GoogleFonts.montserrat(
                          fontSize: 10,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Variants
          ...product.variants.map(
            (variant) => _buildVariantRow(variant, isLoading),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantRow(ProductVariantInfo variant, bool isLoading) {
    final priceController = _priceControllers[variant.id];
    final discountController = _discountControllers[variant.id];

    final priceText = priceController?.text.replaceAll(',', '') ?? '0';
    final discountText = discountController?.text ?? '0';
    final price = double.tryParse(priceText) ?? variant.price;
    final discount = double.tryParse(discountText) ?? 0;
    final discountedPrice = price * (1 - discount / 100);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Variant name (indent)
          SizedBox(
            width: 280,
            child: Row(
              children: [
                const SizedBox(width: 52), // Indent cho căn với ảnh
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AdminColors.textSecondary,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    variant.name,
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      color: AdminColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          // Giá gốc (editable)
          SizedBox(
            width: 150,
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  height: 32,
                  child: TextField(
                    controller: priceController,
                    enabled: !isLoading,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      _ThousandsSeparatorFormatter(),
                    ],
                    onChanged: (_) => setState(() {}),
                    textAlign: TextAlign.right,
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                          color: AdminColors.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'đ',
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    color: AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // % giảm (editable)
          SizedBox(
            width: 100,
            child: Row(
              children: [
                SizedBox(
                  width: 60,
                  height: 32,
                  child: TextField(
                    controller: discountController,
                    enabled: !isLoading,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      _MaxValueInputFormatter(100),
                    ],
                    onChanged: (_) => setState(() {}),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                          color: AdminColors.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '%',
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    color: AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Giá sau giảm (readonly, auto-calculated)
          Expanded(
            child: Text(
              discount > 0
                  ? '${_formatPrice(discountedPrice)}đ'
                  : '${_formatPrice(price)}đ',
              style: GoogleFonts.montserrat(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: discount > 0 ? AdminColors.success : AdminColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    return price
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}

/// Input formatter giới hạn giá trị max
class _MaxValueInputFormatter extends TextInputFormatter {
  final int maxValue;

  _MaxValueInputFormatter(this.maxValue);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final value = int.tryParse(newValue.text);
    if (value == null) return oldValue;
    if (value > maxValue) {
      return TextEditingValue(
        text: maxValue.toString(),
        selection: TextSelection.collapsed(offset: maxValue.toString().length),
      );
    }

    return newValue;
  }
}

/// Input formatter thêm dấu phẩy ngăn cách hàng nghìn
class _ThousandsSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    // Remove all existing commas
    final numericString = newValue.text.replaceAll(',', '');

    // Format with thousands separator
    final formatted = numericString.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
