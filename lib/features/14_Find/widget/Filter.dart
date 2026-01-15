// lib/features/14_Find/widget/Filter.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/suppliers_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/suppliers_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';

class FilterWidget extends StatefulWidget {
  final bool showCategory; // Hiển thị danh mục hay không
  final bool isDesktopDrawer; // Hiển thị như drawer desktop hay không
  final VoidCallback? onCloseDrawer; // Callback để đóng drawer (mobile/tablet)

  // State được truyền từ parent (controlled component)
  final bool priceExpanded;
  final bool madeInExpanded;
  final bool supplierExpanded;
  final bool categoryExpanded;
  final Set<String> selectedDeliveryTypes;
  final Set<String> selectedProductTypes;
  final String? selectedPrice;
  final Set<String> selectedMadeIn;
  final Set<String> selectedSuppliers;
  final Set<String> selectedCategories;

  // Callbacks để thông báo parent khi có thay đổi
  final Function(bool) onPriceExpandedChanged;
  final Function(bool) onMadeInExpandedChanged;
  final Function(bool) onSupplierExpandedChanged;
  final Function(bool) onCategoryExpandedChanged;
  final Function(Set<String>) onDeliveryTypesChanged;
  final Function(Set<String>) onProductTypesChanged;
  final Function(String?) onPriceChanged;
  final Function(Set<String>) onMadeInChanged;
  final Function(Set<String>) onSuppliersChanged;
  final Function(Set<String>) onCategoriesChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onApplyFilters;

  const FilterWidget({
    Key? key,
    this.showCategory = true,
    this.isDesktopDrawer = false,
    this.onCloseDrawer,
    required this.priceExpanded,
    required this.madeInExpanded,
    required this.supplierExpanded,
    required this.categoryExpanded,
    required this.selectedDeliveryTypes,
    required this.selectedProductTypes,
    required this.selectedPrice,
    required this.selectedMadeIn,
    required this.selectedSuppliers,
    required this.selectedCategories,
    required this.onPriceExpandedChanged,
    required this.onMadeInExpandedChanged,
    required this.onSupplierExpandedChanged,
    required this.onCategoryExpandedChanged,
    required this.onDeliveryTypesChanged,
    required this.onProductTypesChanged,
    required this.onPriceChanged,
    required this.onMadeInChanged,
    required this.onSuppliersChanged,
    required this.onCategoriesChanged,
    required this.onResetFilters,
    required this.onApplyFilters,
  }) : super(key: key);

  @override
  State<FilterWidget> createState() => _FilterWidgetState();
}

class _FilterWidgetState extends State<FilterWidget> {
  late final CategoriesRepository _categoriesRepo;
  late final SuppliersRepository _suppliersRepo;

  List<CategoryModel> _categories = [];
  List<SupplierModel> _suppliers = [];
  bool _isLoadingCategories = false;
  bool _isLoadingSuppliers = false;

  @override
  void initState() {
    super.initState();
    // ✅ Khởi tạo repository với dependencies
    _categoriesRepo = CategoriesRepositoryImpl(
      apiClient: ApiClient(),
      cacheManager: CacheManager(),
      authCache: AuthCacheService(),
    );
    _suppliersRepo = SuppliersRepositoryImpl(
      apiClient: ApiClient(),
      cacheManager: CacheManager(),
      authCache: AuthCacheService(),
    );

    _loadCategories();
    _loadSuppliers();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _categoriesRepo.getActiveCategories(
        onDataReceived: (data, {required bool isFromCache}) {
          if (mounted) {
            setState(() {
              _categories = data;
              // ✅ Nếu là cache, không hiện loading; nếu từ API, tắt loading
              if (!isFromCache) {
                _isLoadingCategories = false;
              }
            });
          }
        },
      );
      if (mounted) {
        setState(() {
          _categories = categories;
          _isLoadingCategories = false;
        });
      }
    } catch (e) {
      print('❌ [FilterWidget] Error loading categories: $e');
      if (mounted) {
        setState(() => _isLoadingCategories = false);
      }
    }
  }

  Future<void> _loadSuppliers() async {
    try {
      final suppliers = await _suppliersRepo.getAllSuppliersPublic(
        onDataReceived: (data, {required bool isFromCache}) {
          if (mounted) {
            setState(() {
              _suppliers = data;
              // ✅ Nếu là cache, không hiện loading; nếu từ API, tắt loading
              if (!isFromCache) {
                _isLoadingSuppliers = false;
              }
            });
          }
        },
      );
      if (mounted) {
        setState(() {
          _suppliers = suppliers;
          _isLoadingSuppliers = false;
        });
      }
    } catch (e) {
      print('❌ [FilterWidget] Error loading suppliers: $e');
      if (mounted) {
        setState(() => _isLoadingSuppliers = false);
      }
    }
  }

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

  @override
  Widget build(BuildContext context) {
    // Nếu là desktop drawer, sử dụng layout đầy đủ không có margin và border radius
    if (widget.isDesktopDrawer) {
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
                              widget.onApplyFilters();
                              // Đóng drawer nếu là desktop drawer
                              if (widget.isDesktopDrawer &&
                                  widget.onCloseDrawer != null) {
                                widget.onCloseDrawer!();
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
                            onTap: widget.onResetFilters,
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
                        isExpanded: widget.priceExpanded,
                        onToggle: () => widget.onPriceExpandedChanged(
                          !widget.priceExpanded,
                        ),
                        child: widget.priceExpanded
                            ? _buildPriceList()
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 2),

                      // Danh mục
                      if (widget.showCategory) ...[
                        _buildDropdownSection(
                          title: 'Danh mục',
                          icon: Icons.category_outlined,
                          isExpanded: widget.categoryExpanded,
                          onToggle: () => widget.onCategoryExpandedChanged(
                            !widget.categoryExpanded,
                          ),
                          child: widget.categoryExpanded
                              ? _buildCategoryList()
                              : const SizedBox.shrink(),
                        ),
                        const SizedBox(height: 2),
                      ],

                      // Nhà cung cấp
                      _buildDropdownSection(
                        title: 'Nhà cung cấp',
                        icon: Icons.store_outlined,
                        isExpanded: widget.supplierExpanded,
                        onToggle: () => widget.onSupplierExpandedChanged(
                          !widget.supplierExpanded,
                        ),
                        child: widget.supplierExpanded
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
                            widget.onApplyFilters();
                            // Đóng drawer cho mobile/tablet
                            if (!widget.isDesktopDrawer &&
                                widget.onCloseDrawer != null) {
                              widget.onCloseDrawer!();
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
                          onTap: widget.onResetFilters,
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
                      isExpanded: widget.priceExpanded,
                      onToggle: () =>
                          widget.onPriceExpandedChanged(!widget.priceExpanded),
                      child: widget.priceExpanded
                          ? _buildPriceList()
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 2),

                    // Danh mục
                    if (widget.showCategory) ...[
                      _buildDropdownSection(
                        title: 'Danh mục',
                        icon: Icons.category_outlined,
                        isExpanded: widget.categoryExpanded,
                        onToggle: () => widget.onCategoryExpandedChanged(
                          !widget.categoryExpanded,
                        ),
                        child: widget.categoryExpanded
                            ? _buildCategoryList()
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 2),
                    ],

                    // Nhà cung cấp
                    _buildDropdownSection(
                      title: 'Nhà cung cấp',
                      icon: Icons.store_outlined,
                      isExpanded: widget.supplierExpanded,
                      onToggle: () => widget.onSupplierExpandedChanged(
                        !widget.supplierExpanded,
                      ),
                      child: widget.supplierExpanded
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
          final isSelected = widget.selectedPrice == price;
          return InkWell(
            onTap: () {
              widget.onPriceChanged(isSelected ? null : price);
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

  /// ✅ Build category list từ API
  Widget _buildCategoryList() {
    // ✅ Chỉ hiện loading khi đang load VÀ chưa có dữ liệu cached
    if (_isLoadingCategories && _categories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_categories.isEmpty) {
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
        children: _categories.map((category) {
          final isSelected = widget.selectedCategories.contains(category.id);
          return InkWell(
            onTap: () {
              final newSet = Set<String>.from(widget.selectedCategories);
              if (isSelected) {
                newSet.remove(category.id);
              } else {
                newSet.add(category.id);
              }
              widget.onCategoriesChanged(newSet);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.rectangle,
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

  /// ✅ Build supplier list từ API
  Widget _buildSupplierList() {
    // ✅ Chỉ hiện loading khi đang load VÀ chưa có dữ liệu cached
    if (_isLoadingSuppliers && _suppliers.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_suppliers.isEmpty) {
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
        children: _suppliers.map((supplier) {
          final isSelected = widget.selectedSuppliers.contains(supplier.id);
          return InkWell(
            onTap: () {
              final newSet = Set<String>.from(widget.selectedSuppliers);
              if (isSelected) {
                newSet.remove(supplier.id);
              } else {
                newSet.add(supplier.id);
              }
              widget.onSuppliersChanged(newSet);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.rectangle,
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
}
