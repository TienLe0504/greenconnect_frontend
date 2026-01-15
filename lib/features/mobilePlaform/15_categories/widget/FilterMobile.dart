import 'package:flutter/material.dart';
import 'package:green_connect/data/models/enums/product_sort_type.dart';
import 'package:green_connect/data/models/enums/price_range.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';

class FilterMobile extends StatefulWidget {
  // State từ parent
  final ProductSortType selectedSortOption;
  final Set<String> selectedSuppliers;
  final PriceRange? selectedPriceRange;
  final List<SupplierModel> availableSuppliers; // Load từ cubit
  final String? selectedCategory; // Single category cho Categories screen
  final Set<String>
  selectedCategories; // Multi-select categories cho Find screen
  final List<CategoryModel> availableCategories; // Danh sách categories từ API
  final bool showCategoryFilter; // Hiển thị category filter hay không
  final ScrollController?
  scrollController; // ScrollController để scroll lên đầu

  // Callbacks để thông báo parent
  final Function(ProductSortType) onSortOptionChanged;
  final Function(Set<String>) onSuppliersChanged;
  final Function(PriceRange?) onPriceRangeChanged;
  final Function(String?)? onCategoryChanged; // Callback cho single category
  final Function(Set<String>)? onCategoriesChanged; // Callback cho multi-select
  final VoidCallback onApplyFilters;
  final VoidCallback onResetFilters;

  const FilterMobile({
    Key? key,
    required this.selectedSortOption,
    required this.selectedSuppliers,
    required this.selectedPriceRange,
    required this.availableSuppliers,
    required this.onSortOptionChanged,
    required this.onSuppliersChanged,
    required this.onPriceRangeChanged,
    required this.onApplyFilters,
    required this.onResetFilters,
    this.selectedCategory,
    this.selectedCategories = const {},
    this.availableCategories = const [],
    this.showCategoryFilter = false, // Mặc định không hiển thị
    this.onCategoryChanged,
    this.onCategoriesChanged,
    this.scrollController, // Optional ScrollController
  }) : super(key: key);

  @override
  State<FilterMobile> createState() => _FilterMobileState();

  // ✅ Static method để show filter bottom sheet
  static void show(
    BuildContext context, {
    required ProductSortType selectedSortOption,
    required Set<String> selectedSuppliers,
    required PriceRange? selectedPriceRange,
    required List<SupplierModel> availableSuppliers,
    required Function(ProductSortType) onSortOptionChanged,
    required Function(Set<String>) onSuppliersChanged,
    required Function(PriceRange?) onPriceRangeChanged,
    required VoidCallback onApplyFilters,
    required VoidCallback onResetFilters,
    String? selectedCategory,
    Set<String> selectedCategories = const {},
    List<CategoryModel> availableCategories = const [],
    bool showCategoryFilter = false,
    Function(String?)? onCategoryChanged,
    Function(Set<String>)? onCategoriesChanged,
    ScrollController? scrollController, // Thêm ScrollController
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      transitionAnimationController: null,
      builder: (context) => FilterMobile(
        selectedSortOption: selectedSortOption,
        selectedSuppliers: selectedSuppliers,
        selectedPriceRange: selectedPriceRange,
        availableSuppliers: availableSuppliers,
        onSortOptionChanged: onSortOptionChanged,
        onSuppliersChanged: onSuppliersChanged,
        onPriceRangeChanged: onPriceRangeChanged,
        onApplyFilters: onApplyFilters,
        onResetFilters: onResetFilters,
        selectedCategory: selectedCategory,
        selectedCategories: selectedCategories,
        availableCategories: availableCategories,
        showCategoryFilter: showCategoryFilter,
        onCategoryChanged: onCategoryChanged,
        onCategoriesChanged: onCategoriesChanged,
        scrollController: scrollController, // Truyền ScrollController
      ),
    );
  }
}

class _FilterMobileState extends State<FilterMobile> {
  // Local state để xử lý thay đổi trước khi apply
  late ProductSortType _localSortOption;
  late Set<String> _localSuppliers;
  late PriceRange? _localPriceRange;
  late String? _localCategory; // Single category
  late Set<String> _localCategories; // Multi-select categories

  // Danh sách sort options từ enum
  final List<ProductSortType> _sortOptions = ProductSortType.values;

  // Danh sách price ranges từ enum (bỏ ALL)
  final List<PriceRange> _priceRanges = PriceRange.values
      .where((range) => range != PriceRange.ALL)
      .toList();

  @override
  void initState() {
    super.initState();
    // Copy state từ parent để xử lý local
    _localSortOption = widget.selectedSortOption;
    _localSuppliers = Set<String>.from(widget.selectedSuppliers);
    _localPriceRange = widget.selectedPriceRange;
    _localCategory = widget.selectedCategory;
    _localCategories = Set<String>.from(widget.selectedCategories);
  }

  void _handleReset() {
    setState(() {
      _localSortOption = ProductSortType.NEWEST; // Default về Mới nhất
      _localSuppliers.clear();
      _localPriceRange = null;
      _localCategory = null;
      _localCategories.clear(); // ✅ Reset multi-select categories
    });
  }

  void _handleApply() {
    // Update parent state
    widget.onSortOptionChanged(_localSortOption);
    widget.onSuppliersChanged(_localSuppliers);
    widget.onPriceRangeChanged(_localPriceRange);

    // ✅ Xử lý category: single hoặc multi-select
    if (widget.showCategoryFilter) {
      if (widget.onCategoryChanged != null) {
        // Single category (Categories screen)
        widget.onCategoryChanged!(_localCategory);
      }
      if (widget.onCategoriesChanged != null) {
        // Multi-select categories (Find screen)
        widget.onCategoriesChanged!(_localCategories);
      }
    }

    // Đóng bottom sheet
    Navigator.pop(context);

    // Scroll lên đầu trang trước khi load
    if (widget.scrollController != null &&
        widget.scrollController!.hasClients) {
      widget.scrollController!.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    // Delay một chút để animation scroll hoàn thành rồi mới apply filter
    Future.delayed(const Duration(milliseconds: 100), () {
      widget.onApplyFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // ✅ Header cố định - Hủy, Title, Cài đặt lại
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                // Nút hủy (X)
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 24),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),

                const SizedBox(width: 22),

                // Title
                const Expanded(
                  child: Text(
                    'Phân loại & Chọn lọc',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(width: 10),

                // Nút cài đặt lại
                GestureDetector(
                  onTap: _handleReset,
                  child: const Text(
                    'Cài đặt lại',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0091EA),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Divider

          // ✅ Nội dung có thể scroll
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ Danh mục Section (chỉ hiện khi showCategoryFilter = true)
                  if (widget.showCategoryFilter) ...[
                    _buildSectionHeader('Danh mục'),
                    const SizedBox(height: 12),
                    _buildCategoryList(),
                    const SizedBox(height: 24),
                  ],

                  // ✅ Phân loại Section
                  _buildSectionHeader('Phân loại'),
                  const SizedBox(height: 12),
                  _buildSortOptions(),

                  const SizedBox(height: 24),

                  // ✅ Giá Section
                  _buildSectionHeader('Giá'),
                  const SizedBox(height: 12),
                  _buildPriceRanges(),

                  const SizedBox(height: 24),

                  // ✅ Nhà cung cấp Section
                  if (widget.availableSuppliers.isNotEmpty) ...[
                    _buildSectionHeader('Nhà cung cấp'),
                    const SizedBox(height: 12),
                    _buildSupplierList(),
                  ],

                  const SizedBox(
                    height: 80,
                  ), // Padding để tránh bị che bởi nút áp dụng
                ],
              ),
            ),
          ),

          // ✅ Nút Áp dụng cố định ở dưới
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: MediaQuery.of(context).padding.bottom + 16,
              top: 16,
            ),
            // decoration: BoxDecoration(
            //   color: Colors.white,
            //   boxShadow: [
            //     BoxShadow(
            //       color: Colors.black.withOpacity(0.08),
            //       blurRadius: 8,
            //       offset: const Offset(0, -2),
            //     ),
            //   ],
            // ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _handleApply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0091EA),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Áp dụng',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.center, // Căn giữa theo chiều dọc cho đẹp
      children: [
        // 1. Bỏ Expanded, để Text chỉ chiếm đúng không gian nó cần
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        // 2. Thêm một khoảng cách nhỏ (bạn có thể đổi 12 thành 2 nếu muốn)
        const SizedBox(width: 12),
        // 3. Dùng Expanded để đường kẻ lấp đầy phần còn lại
        Expanded(
          child: Container(
            height: 1,
            color: const Color.fromARGB(255, 239, 239, 239),
          ),
        ),
      ],
    );
  }

  Widget _buildSortOptions() {
    return Column(
      children: _sortOptions.map((option) {
        final isSelected = _localSortOption == option;
        return InkWell(
          onTap: () {
            setState(() {
              _localSortOption = option;
            });
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    option.label, // Dùng extension .label
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF0091EA)
                          : Colors.black87,
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF0091EA)
                          : const Color(0xFFBDBDBD),
                      width: 2,
                    ),
                    color: isSelected
                        ? const Color(0xFF0091EA)
                        : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSupplierList() {
    return Column(
      children: widget.availableSuppliers.map((supplier) {
        final isSelected = _localSuppliers.contains(supplier.id);
        return InkWell(
          onTap: () {
            setState(() {
              if (isSelected) {
                _localSuppliers.remove(supplier.id);
              } else {
                _localSuppliers.add(supplier.id);
              }
            });
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    supplier.name, // Hiển thị tên nhà cung cấp
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF0091EA)
                          : Colors.black87,
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF0091EA)
                          : const Color(0xFFBDBDBD),
                      width: 2,
                    ),
                    color: isSelected
                        ? const Color(0xFF0091EA)
                        : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPriceRanges() {
    return Column(
      children: _priceRanges.map((range) {
        final isSelected = _localPriceRange == range;
        return InkWell(
          onTap: () {
            setState(() {
              _localPriceRange = isSelected ? null : range;
            });
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    range.label, // Dùng extension .label
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF0091EA)
                          : Colors.black87,
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF0091EA)
                          : const Color(0xFFBDBDBD),
                      width: 2,
                    ),
                    color: isSelected
                        ? const Color(0xFF0091EA)
                        : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategoryList() {
    // ✅ Nếu có multi-select categories (Find screen), dùng checkbox
    if (widget.onCategoriesChanged != null &&
        widget.availableCategories.isNotEmpty) {
      return Column(
        children: widget.availableCategories.map((category) {
          final isSelected = _localCategories.contains(category.id);
          return InkWell(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _localCategories.remove(category.id);
                } else {
                  _localCategories.add(category.id);
                }
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      category.name,
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isSelected
                            ? const Color(0xFF0091EA)
                            : Colors.black87,
                      ),
                    ),
                  ),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF0091EA)
                            : const Color(0xFFBDBDBD),
                        width: 2,
                      ),
                      color: isSelected
                          ? const Color(0xFF0091EA)
                          : Colors.transparent,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    }

    // ✅ Single category (Categories screen) - giữ nguyên UI cũ
    return const SizedBox.shrink(); // Categories screen không cần category filter
  }
}
