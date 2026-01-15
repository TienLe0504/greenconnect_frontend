// lib/features/15_Page_categories.dart/widget/FilterCategory.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';

class FilterCategoryWidget extends StatelessWidget {
  final bool isDesktopDrawer; // Hiển thị như drawer desktop hay không
  final VoidCallback? onCloseDrawer; // Callback để đóng drawer (mobile/tablet)

  // State được truyền từ parent (controlled component)
  final bool priceExpanded;
  final bool supplierExpanded;
  final Set<String> selectedDeliveryTypes;
  final Set<String> selectedProductTypes;
  final String? selectedPrice;
  final Set<String> selectedSuppliers; // ✅ Lưu supplier IDs thay vì names
  final List<SupplierModel> availableSuppliers; // ✅ Danh sách suppliers từ API

  // Callbacks để thông báo parent khi có thay đổi
  final Function(bool) onPriceExpandedChanged;
  final Function(bool) onSupplierExpandedChanged;
  final Function(Set<String>) onDeliveryTypesChanged;
  final Function(Set<String>) onProductTypesChanged;
  final Function(String?) onPriceChanged;
  final Function(Set<String>) onSuppliersChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onApplyFilters;

  const FilterCategoryWidget({
    Key? key,
    this.isDesktopDrawer = false,
    this.onCloseDrawer,
    required this.priceExpanded,
    required this.supplierExpanded,
    required this.selectedDeliveryTypes,
    required this.selectedProductTypes,
    required this.selectedPrice,
    required this.selectedSuppliers,
    required this.availableSuppliers, // ✅ Required parameter
    required this.onPriceExpandedChanged,
    required this.onSupplierExpandedChanged,
    required this.onDeliveryTypesChanged,
    required this.onProductTypesChanged,
    required this.onPriceChanged,
    required this.onSuppliersChanged,
    required this.onResetFilters,
    required this.onApplyFilters,
  }) : super(key: key);

  // Dữ liệu mẫu - static constant
  static const List<String> _priceRanges = [
    'Tất cả',
    'Dưới 100.000đ',
    '100.000đ - 200.000đ',
    '200.000đ - 500.000đ',
    '500.000đ - 1.000.000đ',
    '1.000.000đ - 3.000.000đ',
    'Trên 3.000.000đ',
  ];

  // ✅ Không cần dữ liệu tĩnh nữa - dùng availableSuppliers từ API

  @override
  Widget build(BuildContext context) {
    // Nếu là desktop drawer, sử dụng layout đầy đủ không có margin và border radius
    if (isDesktopDrawer) {
      return Container(
        color: const Color(0xFFE8F5FE),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Filters, Reset và Áp dụng
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(color: Color(0xFFE8F5FE)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bộ lọc',
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () {
                              onApplyFilters();
                              // Đóng drawer nếu là desktop drawer
                              if (isDesktopDrawer && onCloseDrawer != null) {
                                onCloseDrawer!();
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF2FF),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.blue.shade600,
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                'Áp dụng',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.montserrat(
                                  fontSize: 13,
                                  color: Colors.blue.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: onResetFilters,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5FE),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.grey.shade400,
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                'Đặt lại',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.montserrat(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Divider
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: const Divider(
                color: Color.fromARGB(255, 208, 208, 208),
                thickness: 0.6,
                height: 1,
              ),
            ),

            // Nội dung - Chiếm hết không gian còn lại
            Expanded(
              child: Container(
                color: const Color(0xFFE8F5FE),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Giá
                      _buildDropdownSection(
                        title: 'Giá',
                        icon: Icons.attach_money_outlined,
                        isExpanded: priceExpanded,
                        onToggle: () => onPriceExpandedChanged(!priceExpanded),
                        child: priceExpanded
                            ? _buildPriceList()
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 2),

                      // Nhà cung cấp
                      _buildDropdownSection(
                        title: 'Nhà cung cấp',
                        icon: Icons.store_outlined,
                        isExpanded: supplierExpanded,
                        onToggle: () =>
                            onSupplierExpandedChanged(!supplierExpanded),
                        child: supplierExpanded
                            ? _buildSupplierList()
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Layout cho mobile/tablet - Drawer bên phải, chiếm hết không gian
    return Container(
      color: const Color(0xFFE8F5FE),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Filters, Reset và Áp dụng
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(color: Color(0xFFE8F5FE)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bộ lọc',
                  style: GoogleFonts.montserrat(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            onApplyFilters();
                            // Đóng drawer cho mobile/tablet
                            if (!isDesktopDrawer && onCloseDrawer != null) {
                              onCloseDrawer!();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF2FF),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.blue.shade600,
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              'Áp dụng',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.montserrat(
                                fontSize: 13,
                                color: Colors.blue.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: onResetFilters,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5FE),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.grey.shade400,
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              'Reset',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.montserrat(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Divider
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: const Divider(
              color: Color.fromARGB(255, 208, 208, 208),
              thickness: 0.6,
              height: 1,
            ),
          ),

          // Nội dung (không scroll)
          Expanded(
            child: Container(
              color: const Color(0xFFE8F5FE),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Giá
                    _buildDropdownSection(
                      title: 'Giá',
                      icon: Icons.attach_money_outlined,
                      isExpanded: priceExpanded,
                      onToggle: () => onPriceExpandedChanged(!priceExpanded),
                      child: priceExpanded
                          ? _buildPriceList()
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 2),

                    // Nhà cung cấp
                    _buildDropdownSection(
                      title: 'Nhà cung cấp',
                      icon: Icons.store_outlined,
                      isExpanded: supplierExpanded,
                      onToggle: () =>
                          onSupplierExpandedChanged(!supplierExpanded),
                      child: supplierExpanded
                          ? _buildSupplierList()
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownSection({
    required String title,
    required IconData icon,
    required bool isExpanded,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: GoogleFonts.montserrat(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.black87,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }

  Widget _buildPriceList() {
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 0),
      child: Column(
        children: _priceRanges.map((price) {
          final isSelected = selectedPrice == price;
          return InkWell(
            onTap: () {
              onPriceChanged(isSelected ? null : price);
            },
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle, // ✅ Hình tròn
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF4A90E2)
                            : Colors.grey.shade600,
                        width: 2,
                      ),
                      color: Colors.white,
                    ),
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF4A90E2),
                              ),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      price,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSupplierList() {
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 0),
      child: Column(
        children: availableSuppliers.map((supplier) {
          final isSelected = selectedSuppliers.contains(
            supplier.id,
          ); // ✅ Check by ID
          return InkWell(
            onTap: () {
              final newSet = Set<String>.from(selectedSuppliers);
              if (isSelected) {
                newSet.remove(supplier.id); // ✅ Remove ID
              } else {
                newSet.add(supplier.id); // ✅ Add ID
              }
              onSuppliersChanged(newSet);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.rectangle, // ✅ Hình vuông
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF4A90E2)
                            : Colors.grey.shade600,
                        width: 2,
                      ),
                      color: isSelected
                          ? const Color(0xFF4A90E2)
                          : Colors.white,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      supplier.name, // ✅ Hiển thị name
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
