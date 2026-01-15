import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/category_item.dart';

/// Widget thẻ category với thiết kế như trong ảnh:
/// - Nền trắng, viền xám mỏng
/// - Bo tròn 4 góc
/// - Ảnh bo tròn ở trên
/// - Tên màu đen font Montserrat ở dưới
/// - Badge NEW (đỏ) hoặc FLASH SALE (đỏ) nếu có
class CategoryCard extends StatelessWidget {
  final CategoryItem item;
  final VoidCallback? onTap;

  const CategoryCard({Key? key, required this.item, this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Đây là phần thân chính của Card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              // SỬA ĐỔI 1: Tăng độ bo tròn để giống hình viên thuốc (pill shape) hơn
              borderRadius: BorderRadius.circular(14),
              // Viền màu xám rất nhạt, giống trong ảnh
              border: Border.all(color: const Color(0xFFF0F0F0), width: 1),
              // SỬA ĐỔI 2: Thêm BoxShadow để tạo hiệu ứng nổi mềm mại
              boxShadow: [
                BoxShadow(
                  color: const Color.fromARGB(
                    255,
                    222,
                    219,
                    219,
                  ).withOpacity(0.2), // Màu xám rất nhạt
                  spreadRadius: 1, // Làm bóng lan ra một chút để dễ thấy hơn
                  blurRadius: 4, // Độ mờ của bóng (giá trị nhỏ để không lan xa)
                  offset: const Offset(
                    0,
                    2,
                  ), // Di chuyển bóng xuống dưới 2 pixel
                ),
              ],
            ),
            child: Padding(
              // Giữ nguyên các giá trị bạn đã tinh chỉnh
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 7.0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ✅ Icon bên trái - hiển thị ảnh nếu có, fallback icon nếu không
                  ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: item.imageUrl != null
                        ? Image.network(
                            item.imageUrl!,
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildFallbackIcon();
                            },
                          )
                        : _buildFallbackIcon(),
                  ),

                  const SizedBox(width: 10),

                  // Tên category
                  Flexible(
                    child: Text(
                      item.name,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: GoogleFonts.montserrat(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Phần Badge giữ nguyên
          if (item.isNew || item.isFlashSale)
            Positioned(
              top: -6,
              left: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 0.15,
                ),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.isFlashSale ? 'KHUYẾN MÃI' : 'MỚI',
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// ✅ Widget icon fallback khi không có ảnh (cho 5 danh mục đặc biệt)
  Widget _buildFallbackIcon() {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFFE8E8FF), // Màu tím nhạt
        shape: BoxShape.circle,
      ),
      child: Icon(
        _getIconForCategory(),
        color: const Color(0xFF263283),
        size: 16,
      ),
    );
  }

  /// ✅ Lấy icon phù hợp cho từng loại danh mục đặc biệt
  IconData _getIconForCategory() {
    switch (item.id) {
      case 'promotion':
        return Icons.local_offer; // Icon khuyến mãi
      case 'latest':
        return Icons.new_releases; // Icon mới
      case 'featured':
        return Icons.star; // Icon nổi bật
      case 'best-selling':
        return Icons.trending_up; // Icon bán chạy
      case 'top-rated':
        return Icons.thumb_up; // Icon đánh giá cao
      default:
        return Icons.category; // Icon mặc định
    }
  }
}
