import 'package:flutter/material.dart';
import 'package:green_connect/core/utils/responsive_breakpoints.dart';

class ReviewProductDetail extends StatelessWidget {
  final String description;
  final String supplier;
  final String unit;
  final String productOf;

  const ReviewProductDetail({
    Key? key,
    required this.description,
    required this.supplier,
    required this.unit,
    required this.productOf,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ---- TÁCH STYLE RA ĐỂ DỄ ĐỌC ----
    const labelStyle = TextStyle(
      fontSize: 17.5,
      fontWeight: FontWeight.w600,
      color: Colors.black87,
      fontFamily: 'Montserrat',
    );

    const valueStyle = TextStyle(
      fontSize: 17.5,
      fontWeight: FontWeight.w600,
      color: Color.fromARGB(255, 68, 86, 109),
      fontFamily: 'Montserrat',
    );
    // ------------------------------------

    final isMobile = ResponsiveBreakpoints.isMobile(context);

    return Column(
      children: [
        // ✅ Divider phủ toàn bộ chiều ngang (không có padding)
        // Container(
        //   width: double.infinity,
        //   height: 1.5,
        //   color: const Color(0xFFDDE2E8),
        // ),
        const SizedBox(height: 24),

        // ✅ Nội dung chi tiết sản phẩm
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ Title
              const Text(
                'Chi tiết sản phẩm',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                  fontFamily: 'Montserrat',
                ),
              ),

              const SizedBox(height: 12),

              // ✅ Supplier and Unit row (RESPONSIVE)
              if (isMobile)
                // ✅ Mobile: Xếp dọc
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Cụm Nhà cung cấp ---
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        const Text('Nhà cung cấp:', style: labelStyle),
                        Text(supplier, style: valueStyle),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // --- Cụm Đơn vị (xuống dòng) ---
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        const Text('Đơn vị:', style: labelStyle),
                        Text(unit, style: valueStyle),
                      ],
                    ),
                  ],
                )
              else
                // ✅ Tablet/Desktop: Ngang hàng
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // --- Cụm Nhà cung cấp ---
                    const Text('Nhà cung cấp:', style: labelStyle),
                    const SizedBox(width: 8),
                    Text(supplier, style: valueStyle),

                    // --- Dấu ngăn cách ở giữa ---
                    const SizedBox(width: 30),
                    Container(
                      height: 24,
                      width: 1.5,
                      color: const Color(0xFFDDE2E8),
                    ),
                    const SizedBox(width: 30),
                    // --- Cụm Đơn vị ---
                    const Text('Đơn vị:', style: labelStyle),
                    const SizedBox(width: 8),
                    Text(unit, style: valueStyle),
                  ],
                ),

              const SizedBox(height: 30),

              // ✅ Description title
              const Text(
                'Mô tả sản phẩm',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                  fontFamily: 'Montserrat',
                ),
              ),

              const SizedBox(height: 12),

              // ✅ Description text
              Text(
                description,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color.fromARGB(221, 0, 0, 0),
                  height: 1.6,
                  fontFamily: 'Montserrat',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Helper function không sử dụng nhưng giữ lại cho tương lai
  // Widget _buildInfoRow({required String label, required String value}) {...}
}
