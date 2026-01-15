// lib/features/15_Page_categories.dart/widget/SectionCategories.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_cubit.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_state.dart';
import 'package:green_connect/features/14_Find/widget/CheckSreen.dart';
import 'package:green_connect/features/14_Find/widget/FindNavbar.dart';
import 'package:green_connect/features/15_Page_categories.dart/widget/NameCategoriesFind.dart';
import 'package:green_connect/features/15_Page_categories.dart/widget/SortProductCategories.dart';
import 'package:green_connect/features/15_Page_categories.dart/widget/FilterCategory.dart';
import 'package:green_connect/features/15_Page_categories.dart/widget/SectionProductCategories.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart'; // ✅ THÊM

class SectionCategories extends StatefulWidget {
  final String categoryName;
  final SortOptionCategory currentSort; // Nhận state từ parent
  final Function(SortOptionCategory)
  onSortChanged; // Callback để thông báo thay đổi

  // ✅ NEW: Scroll controller và wishlist
  final ScrollController? scrollController;
  final Set<String> wishlistedProductIds;
  final Function(String) onWishlistTap;

  // Filter state từ CategoriesScreen
  final bool priceExpanded;
  final bool supplierExpanded;
  final Set<String> selectedDeliveryTypes;
  final Set<String> selectedProductTypes;
  final String? selectedPrice;
  final Set<String> selectedSuppliers;
  final List<SupplierModel> availableSuppliers; // ✅ THÊM: Danh sách suppliers

  // Filter callbacks
  final Function(bool) onPriceExpandedChanged;
  final Function(bool) onSupplierExpandedChanged;
  final Function(Set<String>) onDeliveryTypesChanged;
  final Function(Set<String>) onProductTypesChanged;
  final Function(String?) onPriceChanged;
  final Function(Set<String>) onSuppliersChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onApplyFilters;

  const SectionCategories({
    Key? key,
    required this.categoryName,
    required this.currentSort,
    required this.onSortChanged,
    this.scrollController, // ✅ NEW
    required this.wishlistedProductIds, // ✅ NEW
    required this.onWishlistTap, // ✅ NEW
    required this.priceExpanded,
    required this.supplierExpanded,
    required this.selectedDeliveryTypes,
    required this.selectedProductTypes,
    required this.selectedPrice,
    required this.selectedSuppliers,
    required this.availableSuppliers, // ✅ THÊM
    required this.onPriceExpandedChanged,
    required this.onSupplierExpandedChanged,
    required this.onDeliveryTypesChanged,
    required this.onProductTypesChanged,
    required this.onPriceChanged,
    required this.onSuppliersChanged,
    required this.onResetFilters,
    required this.onApplyFilters,
  }) : super(key: key);

  @override
  State<SectionCategories> createState() => _SectionCategoriesState();
}

class _SectionCategoriesState extends State<SectionCategories> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Tạo FilterCategoryWidget với state được truyền từ parent
  Widget _buildFilterWidget({
    bool isDesktopDrawer = false,
    VoidCallback? onCloseDrawer,
  }) {
    return FilterCategoryWidget(
      key: FindNavbar.filterKey,
      isDesktopDrawer: isDesktopDrawer,
      onCloseDrawer: onCloseDrawer,
      priceExpanded: widget.priceExpanded,
      supplierExpanded: widget.supplierExpanded,
      selectedDeliveryTypes: widget.selectedDeliveryTypes,
      selectedProductTypes: widget.selectedProductTypes,
      selectedPrice: widget.selectedPrice,
      selectedSuppliers: widget.selectedSuppliers,
      availableSuppliers: widget.availableSuppliers, // ✅ THÊM
      onPriceExpandedChanged: widget.onPriceExpandedChanged,
      onSupplierExpandedChanged: widget.onSupplierExpandedChanged,
      onDeliveryTypesChanged: widget.onDeliveryTypesChanged,
      onProductTypesChanged: widget.onProductTypesChanged,
      onPriceChanged: widget.onPriceChanged,
      onSuppliersChanged: widget.onSuppliersChanged,
      onResetFilters: widget.onResetFilters,
      onApplyFilters: widget.onApplyFilters,
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Sử dụng FindScreenUtils với breakpoint riêng (>= 1420px cho sidebar)
    final isDesktop = FindScreenUtils.isDesktop(context);
    final isTablet = FindScreenUtils.isTablet(context);
    final isMobile = FindScreenUtils.isMobile(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      // EndDrawer cho Mobile và Tablet - Hiển thị bên PHẢI
      endDrawer: (!isDesktop)
          ? Drawer(
              width: 280,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero, // Không bo góc
              ),
              child: _buildFilterWidget(
                onCloseDrawer: () {
                  Navigator.of(context).pop(); // Đóng drawer
                },
              ),
            )
          : null,
      body: isDesktop
          ? _buildDesktopLayout()
          : _buildMobileTabletLayout(isMobile, isTablet),
    );
  }

  // Layout cho Desktop: Sidebar cố định bên phải
  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main content area
        Expanded(child: _buildMainContent(isDesktop: true)),

        // Filter Sidebar - Cố định bên PHẢI
        Container(
          width: 260,
          height: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              left: BorderSide(color: Colors.grey.shade200, width: 1),
            ),
          ),
          child: _buildFilterWidget(isDesktopDrawer: true),
        ),
      ],
    );
  }

  // Layout cho Mobile và Tablet: Filter ẩn trong Drawer
  Widget _buildMobileTabletLayout(bool isMobile, bool isTablet) {
    return _buildMainContent(isDesktop: false);
  }

  Widget _buildMainContent({required bool isDesktop}) {
    return SingleChildScrollView(
      key: const PageStorageKey<String>(
        'category_main_scroll',
      ), // ✅ FIX: Thêm key để lưu scroll position
      controller:
          widget.scrollController, // ✅ FIX: Truyền scroll controller từ parent
      child: Padding(
        padding: EdgeInsets.all(isDesktop ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Breadcrumb navigation
            NameCategoriesFind(categoryName: widget.categoryName),

            const SizedBox(height: 16),

            // Filter button và Sort
            Row(
              children: [
                // Filter button (chỉ hiện trên Mobile/Tablet)
                if (!isDesktop) ...[
                  InkWell(
                    onTap: () {
                      _scaffoldKey.currentState?.openEndDrawer();
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.filter_list,
                            size: 20,
                            color: Colors.grey.shade700,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Bộ lọc',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                // Sort dropdown
                SortProductCategories(
                  key: FindNavbar.sortProductKey,
                  currentSort: widget.currentSort,
                  onSortChanged: widget.onSortChanged,
                ),

                const Spacer(),

                // Result count - Hiển thị số lượng thật từ state
                BlocBuilder<ProductCategoryCubit, ProductCategoryState>(
                  builder: (context, state) {
                    int totalCount = 0;
                    if (state is ProductCategoryLoaded) {
                      totalCount = state.totalElements;
                    }
                    return Text(
                      'Tất cả kết quả($totalCount)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Product Grid (Placeholder)
            _buildProductGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    // ✅ Thay thế placeholder bằng SectionProductCategories
    return SectionProductCategories(
      wishlistedProductIds: widget.wishlistedProductIds,
      onWishlistTap: widget
          .onWishlistTap, // ✅ FIX: Truyền trực tiếp callback vì đã nhận String
      scrollController: widget.scrollController,
    );
  }
}
