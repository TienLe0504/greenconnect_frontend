// 🛍️ Product Tab - Phân tích Sản phẩm
// ✅ Tab 2: Top Sản phẩm + Sản phẩm hoàn trả

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/analytical_report_models.dart';
import 'package:intl/intl.dart';

import '../widgets/report_card_widget.dart';

class ProductTab extends StatelessWidget {
  final ProductResponse? productData;
  final bool isLoading;
  final String dateRangeLabel;

  const ProductTab({
    Key? key,
    required this.productData,
    required this.isLoading,
    required this.dateRangeLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingSkeleton();
    }

    if (productData == null) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ==================== 1️⃣ TOP PRODUCTS ====================
          ReportCardWidget(
            title: '🏆 Top Sản phẩm Bán chạy',
            subtitle: 'Theo doanh thu - $dateRangeLabel',
            child: _buildTopProductsList(),
          ),
          const SizedBox(height: 24),

          // ==================== 2️⃣ SẢN PHẨM HOÀN TRẢ ====================
          ReportCardWidget(
            title: '🔄 Sản phẩm có Tỷ lệ Hoàn trả Cao',
            subtitle: 'Bad Performers - $dateRangeLabel',
            child: _buildReturnedProductsList(),
          ),
        ],
      ),
    );
  }

  // ==================== 1️⃣ TOP PRODUCTS ====================

  Widget _buildTopProductsList() {
    final topProducts = productData?.topProducts ?? [];

    if (topProducts.isEmpty) {
      return _buildEmptyCard('Không có dữ liệu sản phẩm');
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    );

    final displayProducts = topProducts;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: displayProducts.asMap().entries.map((entry) {
        final index = entry.key;
        final product = entry.value;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AdminColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AdminColors.border),
          ),
          child: Row(
            children: [
              // Ranking badge
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _getRankingColor(index),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Product info
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.productName,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AdminColors.info.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        product.categoryName,
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          color: AdminColors.info,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Stats
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      currencyFormat.format(product.revenue),
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.success,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${NumberFormat('#,###').format(product.quantitySold)} sản phẩm',
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.textSecondary,
                      ),
                    ),
                    Text(
                      '(Số lượng items đã bán)',
                      style: GoogleFonts.montserrat(
                        fontSize: 9,
                        color: AdminColors.textHint,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ==================== 2️⃣ RETURNED PRODUCTS ====================

  Widget _buildReturnedProductsList() {
    final returnedProducts = productData?.returnedProducts ?? [];

    if (returnedProducts.isEmpty) {
      return _buildEmptyCard('Không có dữ liệu sản phẩm hoàn trả');
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: returnedProducts.map((product) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AdminColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AdminColors.border),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AdminColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.assignment_return_outlined,
                  size: 24,
                  color: AdminColors.error,
                ),
              ),
              const SizedBox(width: 16),

              // Product info
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.productName,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (product.topReturnReason != null)
                      Row(
                        children: [
                          // Icon(
                          //   Icons.error_outline,
                          //   size: 12,
                          //   color: AdminColors.error.withOpacity(0.7),
                          // ),
                          const SizedBox(width: 4),
                          // Expanded(
                          //   child: Text(
                          //     product.topReturnReason!,
                          //     style: GoogleFonts.montserrat(
                          //       fontSize: 11,
                          //       color: AdminColors.textSecondary,
                          //       fontStyle: FontStyle.italic,
                          //     ),
                          //     maxLines: 1,
                          //     overflow: TextOverflow.ellipsis,
                          //   ),
                          // ),
                        ],
                      ),
                  ],
                ),
              ),

              // Stats
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${product.returnRate.toStringAsFixed(1)}%',
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.error,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tỷ lệ hoàn',
                      style: GoogleFonts.montserrat(
                        fontSize: 10,
                        color: AdminColors.textHint,
                      ),
                    ),
                    const Divider(height: 8),
                    Text(
                      '${NumberFormat('#,###').format(product.returnCount)} đơn hàng',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.error,
                      ),
                    ),
                    Text(
                      '(Số đơn có hoàn trả)',
                      style: GoogleFonts.montserrat(
                        fontSize: 9,
                        color: AdminColors.textHint,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ==================== HELPER METHODS ====================

  Color _getRankingColor(int index) {
    switch (index) {
      case 0:
        return const Color(0xFFFFD700); // Gold
      case 1:
        return const Color(0xFFC0C0C0); // Silver
      case 2:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return AdminColors.primary;
    }
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 48,
              color: AdminColors.border.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== LOADING & EMPTY STATE ====================

  Widget _buildLoadingSkeleton() {
    // ✅ Thêm SingleChildScrollView để tránh overflow
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSkeletonList(),
          const SizedBox(height: 24),
          _buildSkeletonList(),
        ],
      ),
    );
  }

  Widget _buildSkeletonList() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3, // ✅ Hiển thị 3 skeleton items (đồng bộ với top 3)
          (index) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 70,
            decoration: BoxDecoration(
              color: AdminColors.border.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: AdminColors.border.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có dữ liệu sản phẩm',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
