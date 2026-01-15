// lib/features/14_Find/widget/SectionFind.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_cubit.dart';
import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_state.dart';
import 'package:green_connect/features/14_Find/widget/CheckSreen.dart';
import 'package:green_connect/features/14_Find/widget/FindNavbar.dart';
import 'package:green_connect/features/14_Find/widget/NameFind.dart';
import 'package:green_connect/features/14_Find/widget/SortProduct.dart';
import 'package:green_connect/features/14_Find/widget/Filter.dart';
import 'package:green_connect/features/14_Find/widget/SectionProductFindVertical.dart';

class SectionFind extends StatefulWidget {
  final String searchQuery;
  final bool showCategory; // Hiển thị danh mục trong filter hay không
  final SortOption currentSort; // Nhận state từ parent
  final Function(SortOption) onSortChanged; // Callback để thông báo thay đổi

  // ✅ NEW: Scroll controller và wishlist
  final ScrollController? scrollController;
  final Set<String> wishlistedProductIds;
  final Function(String) onWishlistTap;

  // Filter state từ FindScreen
  final bool priceExpanded;
  final bool categoryExpanded;
  final bool supplierExpanded;
  final Set<String> selectedDeliveryTypes;
  final Set<String> selectedProductTypes;
  final String? selectedPrice;
  final Set<String> selectedMadeIn;
  final Set<String> selectedSuppliers;
  final Set<String> selectedCategories; // ✅ NEW

  // Filter callbacks
  final Function(bool) onPriceExpandedChanged;
  final Function(bool) onCategoryExpandedChanged;
  final Function(bool) onSupplierExpandedChanged;
  final Function(Set<String>) onDeliveryTypesChanged;
  final Function(Set<String>) onProductTypesChanged;
  final Function(String?) onPriceChanged;
  final Function(Set<String>) onMadeInChanged;
  final Function(Set<String>) onSuppliersChanged;
  final Function(Set<String>) onCategoriesChanged; // ✅ NEW
  final VoidCallback onResetFilters;
  final VoidCallback onApplyFilters;

  const SectionFind({
    Key? key,
    required this.searchQuery,
    this.showCategory = true,
    required this.currentSort,
    required this.onSortChanged,
    this.scrollController,
    required this.wishlistedProductIds,
    required this.onWishlistTap,
    required this.priceExpanded,
    required this.categoryExpanded,
    required this.supplierExpanded,
    required this.selectedDeliveryTypes,
    required this.selectedProductTypes,
    required this.selectedPrice,
    required this.selectedMadeIn,
    required this.selectedSuppliers,
    required this.selectedCategories, // ✅ NEW
    required this.onPriceExpandedChanged,
    required this.onCategoryExpandedChanged,
    required this.onSupplierExpandedChanged,
    required this.onDeliveryTypesChanged,
    required this.onProductTypesChanged,
    required this.onPriceChanged,
    required this.onMadeInChanged,
    required this.onSuppliersChanged,
    required this.onCategoriesChanged, // ✅ NEW
    required this.onResetFilters,
    required this.onApplyFilters,
  }) : super(key: key);

  @override
  State<SectionFind> createState() => _SectionFindState();
}

class _SectionFindState extends State<SectionFind> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Tạo FilterWidget với state được truyền từ parent
  Widget _buildFilterWidget({
    bool isDesktopDrawer = false,
    VoidCallback? onCloseDrawer,
  }) {
    return FilterWidget(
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
      selectedMadeIn: widget.selectedMadeIn,
      selectedSuppliers: widget.selectedSuppliers,
      selectedCategories: widget.selectedCategories,
      onPriceExpandedChanged: widget.onPriceExpandedChanged,
      onCategoryExpandedChanged: widget.onCategoryExpandedChanged,
      onSupplierExpandedChanged: widget.onSupplierExpandedChanged,
      onDeliveryTypesChanged: widget.onDeliveryTypesChanged,
      onProductTypesChanged: widget.onProductTypesChanged,
      onPriceChanged: widget.onPriceChanged,
      onMadeInChanged: widget.onMadeInChanged,
      onSuppliersChanged: widget.onSuppliersChanged,
      onCategoriesChanged: widget.onCategoriesChanged,
      onResetFilters: widget.onResetFilters,
      onApplyFilters: widget.onApplyFilters,
      // ✅ Giữ madeInExpanded để không bị lỗi với FilterWidget cũ
      madeInExpanded: widget.categoryExpanded,
      onMadeInExpandedChanged: widget.onCategoryExpandedChanged,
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
        'find_main_scroll',
      ), // ✅ FIX: Thêm key để lưu scroll position
      controller:
          widget.scrollController, // ✅ FIX: Truyền scroll controller từ parent
      child: Padding(
        padding: EdgeInsets.all(isDesktop ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Breadcrumb navigation
            NameFind(productName: widget.searchQuery),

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
                SortProduct(
                  key: FindNavbar.sortProductKey,
                  currentSort: widget.currentSort,
                  onSortChanged: widget.onSortChanged,
                ),

                const Spacer(),

                // Result count - Hiển thị số lượng thật từ state
                BlocBuilder<ElasticsearchSearchCubit, ElasticsearchSearchState>(
                  builder: (context, state) {
                    int totalCount = 0;
                    if (state is ElasticsearchSearchLoaded) {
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
    // ✅ Thay thế placeholder bằng SectionProductFindVertical
    return SectionProductFindVertical(
      wishlistedProductIds: widget.wishlistedProductIds,
      onWishlistTap: (product) => widget.onWishlistTap(product.id),
      scrollController: widget.scrollController,
    );
  }
}
