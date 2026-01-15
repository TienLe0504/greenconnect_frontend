// lib/features/14_Campaigns&DetailProduct/widget/FilterCampaign.dart
// ✅ Copy from FilterCategory.dart - Logic giống hệt

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';

/// Widget filter cho Campaign/Filter Products
/// Logic giống hệt FilterCategoryWidget
class FilterCampaignWidget extends StatelessWidget {
  final bool showCategory; // Hiển thị danh mục hay không
  final bool isDesktopDrawer;
  final VoidCallback? onCloseDrawer;

  final bool priceExpanded;
  final bool categoryExpanded;
  final bool supplierExpanded;
  final Set<String> selectedDeliveryTypes;
  final Set<String> selectedProductTypes;
  final String? selectedPrice;
  final Set<String> selectedCategories;
  final Set<String> selectedSuppliers;
  final List<CategoryModel> availableCategories;
  final List<SupplierModel> availableSuppliers;

  final Function(bool) onPriceExpandedChanged;
  final Function(bool) onCategoryExpandedChanged;
  final Function(bool) onSupplierExpandedChanged;
  final Function(Set<String>) onDeliveryTypesChanged;
  final Function(Set<String>) onProductTypesChanged;
  final Function(String?) onPriceChanged;
  final Function(Set<String>) onCategoriesChanged;
  final Function(Set<String>) onSuppliersChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onApplyFilters;

  const FilterCampaignWidget({
    Key? key,
    this.showCategory = true,
    this.isDesktopDrawer = false,
    this.onCloseDrawer,
    required this.priceExpanded,
    required this.categoryExpanded,
    required this.supplierExpanded,
    required this.selectedDeliveryTypes,
    required this.selectedProductTypes,
    required this.selectedPrice,
    required this.selectedCategories,
    required this.selectedSuppliers,
    required this.availableCategories,
    required this.availableSuppliers,
    required this.onPriceExpandedChanged,
    required this.onCategoryExpandedChanged,
    required this.onSupplierExpandedChanged,
    required this.onDeliveryTypesChanged,
    required this.onProductTypesChanged,
    required this.onPriceChanged,
    required this.onCategoriesChanged,
    required this.onSuppliersChanged,
    required this.onResetFilters,
    required this.onApplyFilters,
  }) : super(key: key);

  static const List<String> _priceRanges = [
    'Tất cả',
    'Dưới 100.000đ',
    '100.000đ - 200.000đ',
    '200.000đ - 500.000đ',
    '500.000đ - 1.000.000đ',
    '1.000.000đ - 3.000.000đ',
    'Trên 3.000.000đ',
  ];

  @override
  Widget build(BuildContext context) {
    if (isDesktopDrawer) {
      return _buildDesktopLayout();
    }
    return _buildMobileTabletLayout();
  }

  Widget _buildDesktopLayout() {
    return Container(
      color: const Color(0xFFE8F5FE),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isDesktop: true),
          _buildDivider(),
          Expanded(child: _buildFilterContent()),
        ],
      ),
    );
  }

  Widget _buildMobileTabletLayout() {
    return Container(
      color: const Color(0xFFE8F5FE),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isDesktop: false),
          _buildDivider(),
          Expanded(child: _buildFilterContent()),
        ],
      ),
    );
  }

  Widget _buildHeader({required bool isDesktop}) {
    return Container(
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
                child: _buildButton(
                  label: 'Áp dụng',
                  color: Colors.blue.shade600,
                  backgroundColor: const Color(0xFFEAF2FF),
                  onTap: () {
                    onApplyFilters();
                    if (onCloseDrawer != null) onCloseDrawer!();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildButton(
                  label: 'Đặt lại',
                  color: Colors.grey.shade700,
                  backgroundColor: const Color(0xFFE8F5FE),
                  borderColor: Colors.grey.shade400,
                  onTap: onResetFilters,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required Color color,
    required Color backgroundColor,
    Color? borderColor,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor ?? color, width: 0.8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: const Divider(
        color: Color.fromARGB(255, 208, 208, 208),
        thickness: 0.6,
        height: 1,
      ),
    );
  }

  Widget _buildFilterContent() {
    return Container(
      color: const Color(0xFFE8F5FE),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            if (showCategory) ...[
              _buildDropdownSection(
                title: 'Danh mục',
                icon: Icons.category_outlined,
                isExpanded: categoryExpanded,
                onToggle: () => onCategoryExpandedChanged(!categoryExpanded),
                child: categoryExpanded
                    ? _buildCategoryList()
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 2),
            ],
            _buildDropdownSection(
              title: 'Nhà cung cấp',
              icon: Icons.store_outlined,
              isExpanded: supplierExpanded,
              onToggle: () => onSupplierExpandedChanged(!supplierExpanded),
              child: supplierExpanded
                  ? _buildSupplierList()
                  : const SizedBox.shrink(),
            ),
          ],
        ),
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
            onTap: () => onPriceChanged(isSelected ? null : price),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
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
                        ? const Icon(
                            Icons.circle,
                            size: 10,
                            color: Colors.white,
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

  Widget _buildCategoryList() {
    if (availableCategories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          'Không có danh mục',
          style: GoogleFonts.montserrat(fontSize: 13, color: Colors.grey),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 0),
      child: Column(
        children: availableCategories.map((category) {
          final isSelected = selectedCategories.contains(category.id);
          return InkWell(
            onTap: () {
              final newSet = Set<String>.from(selectedCategories);
              isSelected ? newSet.remove(category.id) : newSet.add(category.id);
              onCategoriesChanged(newSet);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
              child: Row(
                children: [
                  _buildCheckbox(isSelected),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      category.name,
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
    if (availableSuppliers.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          'Không có nhà cung cấp',
          style: GoogleFonts.montserrat(fontSize: 13, color: Colors.grey),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 0),
      child: Column(
        children: availableSuppliers.map((supplier) {
          final isSelected = selectedSuppliers.contains(supplier.id);
          return InkWell(
            onTap: () {
              final newSet = Set<String>.from(selectedSuppliers);
              isSelected ? newSet.remove(supplier.id) : newSet.add(supplier.id);
              onSuppliersChanged(newSet);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
              child: Row(
                children: [
                  _buildCheckbox(isSelected),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      supplier.name,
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

  Widget _buildCheckbox(bool isSelected) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: isSelected ? const Color(0xFF4A90E2) : Colors.grey.shade600,
          width: 2,
        ),
        color: isSelected ? const Color(0xFF4A90E2) : Colors.white,
      ),
      child: isSelected
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : null,
    );
  }
}
