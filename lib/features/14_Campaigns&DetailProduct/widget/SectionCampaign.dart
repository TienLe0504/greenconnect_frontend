// lib/features/14_Campaigns&DetailProduct/widget/SectionCampaign.dart
// ✅ Clone from SectionCategories.dart

import 'package:flutter/material.dart';
import 'package:green_connect/features/14_Find/widget/CheckSreen.dart';
import 'package:green_connect/features/14_Find/widget/FindNavbar.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/widget/NameCampaignFilter.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/widget/SortProductCampaign.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/widget/FilterCampaign.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/widget/SectionProductCampaign.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';

class SectionCampaign extends StatefulWidget {
  final String title;
  final SortOptionCampaign currentSort;
  final Function(SortOptionCampaign) onSortChanged;

  final ScrollController? scrollController;
  final Set<String> wishlistedProductIds;
  final Function(String) onWishlistTap;

  // Filter state
  final bool showCategory; // Hiển thị danh mục hay không
  final bool showSort; // ✅ NEW: Hiển thị sort hay không (conditional)
  final int totalCount; // ✅ NEW: Total product count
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

  // Filter callbacks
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

  const SectionCampaign({
    Key? key,
    required this.title,
    required this.currentSort,
    required this.onSortChanged,
    this.scrollController,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
    this.showCategory = true,
    this.showSort = true, // ✅ NEW: Default true
    this.totalCount = 0, // ✅ NEW: Default 0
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

  @override
  State<SectionCampaign> createState() => _SectionCampaignState();
}

class _SectionCampaignState extends State<SectionCampaign> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Widget _buildFilterWidget({
    bool isDesktopDrawer = false,
    VoidCallback? onCloseDrawer,
  }) {
    return FilterCampaignWidget(
      key: FindNavbar.filterKey,
      showCategory: widget.showCategory,
      isDesktopDrawer: isDesktopDrawer,
      onCloseDrawer: onCloseDrawer,
      priceExpanded: widget.priceExpanded,
      categoryExpanded: widget.categoryExpanded,
      supplierExpanded: widget.supplierExpanded,
      selectedDeliveryTypes: widget.selectedDeliveryTypes,
      selectedProductTypes: widget.selectedProductTypes,
      selectedPrice: widget.selectedPrice,
      selectedCategories: widget.selectedCategories,
      selectedSuppliers: widget.selectedSuppliers,
      availableCategories: widget.availableCategories,
      availableSuppliers: widget.availableSuppliers,
      onPriceExpandedChanged: widget.onPriceExpandedChanged,
      onCategoryExpandedChanged: widget.onCategoryExpandedChanged,
      onSupplierExpandedChanged: widget.onSupplierExpandedChanged,
      onDeliveryTypesChanged: widget.onDeliveryTypesChanged,
      onProductTypesChanged: widget.onProductTypesChanged,
      onPriceChanged: widget.onPriceChanged,
      onCategoriesChanged: widget.onCategoriesChanged,
      onSuppliersChanged: widget.onSuppliersChanged,
      onResetFilters: widget.onResetFilters,
      onApplyFilters: widget.onApplyFilters,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = FindScreenUtils.isDesktop(context);
    final isTablet = FindScreenUtils.isTablet(context);
    final isMobile = FindScreenUtils.isMobile(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      endDrawer: (!isDesktop)
          ? Drawer(
              width: 280,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
              child: _buildFilterWidget(
                onCloseDrawer: () {
                  Navigator.of(context).pop();
                },
              ),
            )
          : null,
      body: isDesktop
          ? _buildDesktopLayout()
          : _buildMobileTabletLayout(isMobile, isTablet),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildMainContent(isDesktop: true)),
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

  Widget _buildMobileTabletLayout(bool isMobile, bool isTablet) {
    return _buildMainContent(isDesktop: false);
  }

  Widget _buildMainContent({required bool isDesktop}) {
    return SingleChildScrollView(
      key: const PageStorageKey<String>('campaign_main_scroll'),
      controller: widget.scrollController,
      child: Padding(
        padding: EdgeInsets.all(isDesktop ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NameCampaignFilter(title: widget.title),
            const SizedBox(height: 16),

            Row(
              children: [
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

                // ✅ CONDITIONAL: Only show sort if widget.showSort == true
                if (widget.showSort)
                  SortProductCampaign(
                    key: FindNavbar.sortProductKey,
                    currentSort: widget.currentSort,
                    onSortChanged: widget.onSortChanged,
                  ),

                const Spacer(),

                Text(
                  'Tất cả kết quả(${widget.totalCount})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color.fromARGB(255, 0, 0, 0),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            _buildProductGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    return SectionProductCampaign(
      wishlistedProductIds: widget.wishlistedProductIds,
      onWishlistTap: widget.onWishlistTap,
      scrollController: widget.scrollController,
    );
  }
}
