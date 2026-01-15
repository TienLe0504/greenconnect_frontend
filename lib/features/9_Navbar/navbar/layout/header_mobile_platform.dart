// lib/features/9_Navbar/navbar/layout/header_mobile_platform.dart
import 'package:flutter/material.dart';
import 'package:green_connect/features/9_Navbar/navbar/GreenConnectLogo.dart';

// BỔ SUNG "implements PreferredSizeWidget"
class HeaderMobilePlatform extends StatelessWidget
    implements PreferredSizeWidget {
  final TextEditingController searchController;

  const HeaderMobilePlatform({super.key, required this.searchController});

  // BỔ SUNG HÀM NÀY ĐỂ CUNG CẤP CHIỀU CAO CHO APPBAR
  @override
  Size get preferredSize => const Size.fromHeight(110.0); // Điều chỉnh chiều cao nếu cần

  @override
  Widget build(BuildContext context) {
    // Toàn bộ code gốc của bạn được giữ nguyên
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          decoration: const BoxDecoration(
            color: Color.fromARGB(255, 255, 255, 255),
            border: Border(
              bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
            ),
          ),
          child: Column(
            children: [
              _buildTopRow(context),
              const SizedBox(height: 5.0),
              _buildSearchBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopRow(BuildContext context) {
    return Row(
      children: [
        Transform.scale(scale: 0.85, child: const GreenConnectLogo()),
        const Spacer(),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color.fromARGB(255, 181, 181, 181),
              width: 1.0,
            ),
          ),
          child: IconButton(
            icon: const Icon(Icons.favorite_border, size: 18),
            color: const Color.fromARGB(255, 39, 29, 146),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color.fromARGB(255, 181, 181, 181),
              width: 1.0,
            ),
          ),
          child: IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, size: 18),
            color: const Color.fromARGB(255, 39, 29, 146),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Icon(Icons.search, color: Color(0xFF757575), size: 20),
          ),
          Expanded(
            child: TextField(
              controller: searchController,
              textAlignVertical: TextAlignVertical.center,
              decoration: const InputDecoration(
                hintText: "Bạn đang tìm gì?",
                hintStyle: TextStyle(
                  color: Color(0xFF757575),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 0),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
