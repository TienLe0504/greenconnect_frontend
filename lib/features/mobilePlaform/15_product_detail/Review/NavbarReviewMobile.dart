import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NavbarReviewMobile extends StatelessWidget
    implements PreferredSizeWidget {
  final VoidCallback onBackPressed;
  final int totalReviews;
  final String selectedFilter;
  final Function(String) onFilterChanged;

  const NavbarReviewMobile({
    Key? key,
    required this.onBackPressed,
    required this.totalReviews,
    required this.selectedFilter,
    required this.onFilterChanged,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 40);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
        child: Column(
          children: [
            // Header với nút back và title
            Container(
              height: kToolbarHeight,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: const BoxDecoration(color: Colors.white),
              child: Row(
                children: [
                  // Nút quay lại
                  IconButton(
                    onPressed: onBackPressed,
                    icon: const Icon(Icons.arrow_back, size: 24),
                    color: const Color(0xFF263283),
                    padding: EdgeInsets.zero,
                  ),
                  // Title - căn giữa
                  Expanded(
                    child: Text(
                      'Đánh giá ($totalReviews)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF263283),
                      ),
                    ),
                  ),
                  // Spacer để cân bằng với nút back
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Filter tabs
            Container(
              height: 40,
              decoration: const BoxDecoration(color: Colors.white),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _buildFilterChip('Tất cả', 'all'),
                  const SizedBox(width: 8),
                  _buildFilterChip('⭐ Tăng dần', 'rating_asc'),
                  const SizedBox(width: 8),
                  _buildFilterChip('⭐ Giảm dần', 'rating_desc'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Có bình luận', 'with_comment'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Có ảnh/video', 'with_media'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = selectedFilter == value;
    return GestureDetector(
      onTap: () => onFilterChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF263283) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF263283)
                : const Color(0xFFE0E0E0),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF757575),
            ),
          ),
        ),
      ),
    );
  }
}
