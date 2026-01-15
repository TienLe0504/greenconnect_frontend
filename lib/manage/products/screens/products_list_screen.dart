// Đây là file mới - sẽ thay thế products_list_screen.dart
// Copy toàn bộ nội dung file list_supplier.dart và thay đổi cho products

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/products/products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/products/products_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/manage/products/widgets/batch_price_update_dialog.dart';

class ProductsListScreen extends StatefulWidget {
  final String initialTab; // 'all', 'active', 'inactive', 'featured'
  final int initialPage; // 1-indexed

  const ProductsListScreen({
    Key? key,
    this.initialTab = 'all',
    this.initialPage = 1,
  }) : super(key: key);

  @override
  State<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends State<ProductsListScreen> {
  final TextEditingController searchController = TextEditingController();
  int currentPage = 1;

  // ✅ Số items mỗi page
  static const int itemsPerPage = 20;

  // Trạng thái cho bộ lọc
  String filterStatus = 'all'; // 'all', 'active', 'inactive', 'featured'

  // 🔍 Search mode tracking
  bool isSearchMode = false;
  String lastSearchKeyword = '';

  // ✅ Checkbox selection - Reset khi đổi page
  Set<String> _selectedProductIds = {};

  @override
  void initState() {
    super.initState();

    // ✅ Khởi tạo state từ URL parameters
    currentPage = widget.initialPage;
    filterStatus = widget.initialTab;

    // ✅ QUAN TRỌNG: Đồng bộ trạng thái search từ Cubit về UI
    // Khi quay lại từ Edit screen, Cubit vẫn giữ trạng thái search
    final cubit = context.read<ProductsCubit>();
    if (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty) {
      isSearchMode = true;
      lastSearchKeyword = cubit.lastSearchKeyword;
      searchController.text = cubit.lastSearchKeyword;
      // Restore page từ Cubit nếu có
      currentPage = cubit.currentPage + 1; // API page 0-indexed -> UI 1-indexed
      print(
        '[ListProduct] initState - RESTORED search mode: keyword="$lastSearchKeyword", page=$currentPage',
      );
    } else {
      print('[ListProduct] initState - tab=$filterStatus, page=$currentPage');
    }

    // ✅ Load data (SWR sẽ tự động: cache first → API background)
    _loadProductsFromCubit();
  }

  /// Detect khi GoRouter navigate back với params mới
  @override
  void didUpdateWidget(ProductsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final tabChanged = oldWidget.initialTab != widget.initialTab;
    final pageChanged = oldWidget.initialPage != widget.initialPage;

    if (tabChanged || pageChanged) {
      print(
        '[ListProduct] didUpdateWidget - tab changed: $tabChanged, page changed: $pageChanged',
      );
      filterStatus = widget.initialTab;
      currentPage = widget.initialPage;
      // ✅ Clear checkbox selection khi đổi page/tab
      _selectedProductIds.clear();
      _loadProductsFromCubit();
    }
  }

  /// Load products từ Cubit - SWR pattern
  /// Ưu tiên kiểm tra trạng thái search từ cả UI và Cubit
  void _loadProductsFromCubit() {
    final cubit = context.read<ProductsCubit>();
    final apiPage = currentPage - 1;

    // ✅ Kiểm tra search mode từ cả UI state VÀ Cubit state
    // Điều này đảm bảo khi quay lại từ Edit, trạng thái search được giữ
    final shouldSearch =
        (isSearchMode && lastSearchKeyword.isNotEmpty) ||
        (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty);

    // Ưu tiên keyword từ UI, fallback sang Cubit
    final searchKeyword = lastSearchKeyword.isNotEmpty
        ? lastSearchKeyword
        : cubit.lastSearchKeyword;

    if (shouldSearch && searchKeyword.isNotEmpty) {
      print(
        '[ListProduct] _loadProductsFromCubit - SEARCH mode: keyword="$searchKeyword"',
      );
      cubit.searchProducts(
        keyword: searchKeyword,
        filter: filterStatus,
        page: apiPage,
        size: itemsPerPage,
      );
    } else {
      print(
        '[ListProduct] _loadProductsFromCubit - FILTER mode: filter=$filterStatus',
      );
      cubit.loadProductsWithSWR(
        filter: filterStatus,
        page: apiPage,
        size: itemsPerPage,
      );
    }
  }

  /// Xử lý search
  void _handleSearch() {
    final keyword = searchController.text.trim();

    if (keyword.isEmpty) {
      if (isSearchMode) {
        setState(() {
          isSearchMode = false;
          lastSearchKeyword = '';
          currentPage = 1;
        });
        context.read<ProductsCubit>().exitSearchMode();
        _loadProductsFromCubit();
      }
      return;
    }

    if (keyword != lastSearchKeyword) {
      setState(() {
        currentPage = 1;
      });
    }

    setState(() {
      isSearchMode = true;
      lastSearchKeyword = keyword;
    });

    context.read<ProductsCubit>().enterSearchMode(keyword);
    print('[ListProduct] Search triggered: keyword="$keyword"');
    _loadProductsFromCubit();
  }

  /// Xử lý khi text search thay đổi
  void _handleSearchTextChanged(String value) {
    if (value.isEmpty && isSearchMode) {
      setState(() {
        isSearchMode = false;
        lastSearchKeyword = '';
        currentPage = 1;
      });
      context.read<ProductsCubit>().exitSearchMode();
      _loadProductsFromCubit();
    }
  }

  // ============================================
  // ✅ CHECKBOX SELECTION METHODS
  // ============================================

  /// Toggle checkbox cho một sản phẩm
  void _toggleProductSelection(String productId) {
    setState(() {
      if (_selectedProductIds.contains(productId)) {
        _selectedProductIds.remove(productId);
      } else {
        _selectedProductIds.add(productId);
      }
    });
  }

  /// Toggle chọn tất cả sản phẩm trên trang hiện tại
  void _toggleSelectAll(List<ProductResponse> products) {
    setState(() {
      final allSelected = products.every(
        (p) => _selectedProductIds.contains(p.id),
      );
      if (allSelected) {
        // Bỏ chọn tất cả
        for (final product in products) {
          _selectedProductIds.remove(product.id);
        }
      } else {
        // Chọn tất cả
        for (final product in products) {
          _selectedProductIds.add(product.id);
        }
      }
    });
  }

  /// Clear tất cả selection
  void _clearSelection() {
    setState(() {
      _selectedProductIds.clear();
    });
  }

  /// Mở dialog chỉnh giá nhanh
  void _openBatchPriceUpdateDialog(List<ProductResponse> allProducts) {
    // Lọc ra các sản phẩm đã chọn
    final selectedProducts = allProducts
        .where((p) => _selectedProductIds.contains(p.id))
        .toList();

    if (selectedProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Vui lòng chọn ít nhất một sản phẩm',
            style: GoogleFonts.montserrat(fontSize: 12),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BatchPriceUpdateDialog(
        selectedProducts: selectedProducts,
        onUpdateSuccess: () {
          // Clear selection và reload data
          _clearSelection();
          _loadProductsFromCubit();
        },
      ),
    );
  }

  /// Toggle product status
  void _toggleProductStatus(ProductResponse product, bool newStatus) {
    context.read<ProductsCubit>().toggleProductStatus(product.id, newStatus);
  }

  /// Toggle featured status
  void _toggleFeaturedStatus(ProductResponse product, bool newFeatured) {
    context.read<ProductsCubit>().toggleFeaturedStatus(product.id, newFeatured);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductsCubit, ProductsState>(
      listener: (context, state) {
        // ✅ QUAN TRỌNG: Lắng nghe ProductOperationSuccess để trigger SWR reload
        if (state is ProductOperationSuccess) {
          print(
            '[ListProduct] ✅ ProductOperationSuccess - triggering SWR reload...',
          );

          // ✅ Reload lại trang hiện tại với SWR (cache-first → API background)
          _loadProductsFromCubit();

          // ✅ Hiển thị snackbar thành công
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Thao tác thành công! Đang cập nhật danh sách...',
                style: GoogleFonts.montserrat(fontSize: 12),
              ),
              backgroundColor: AdminColors.success,
              duration: const Duration(seconds: 2),
            ),
          );
        }

        // ✅ Lắng nghe BatchPriceUpdated để reload và reset selection
        if (state is BatchPriceUpdated) {
          print(
            '[ListProduct] ✅ BatchPriceUpdated - ${state.successCount}/${state.totalUpdated} updated',
          );

          // ✅ Clear checkbox selection
          _clearSelection();

          // ✅ Reload data từ API
          _loadProductsFromCubit();
        }

        // ✅ Hiển thị lỗi khi batch update thất bại
        if (state is BatchPriceUpdateError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message,
                style: GoogleFonts.montserrat(fontSize: 12),
              ),
              backgroundColor: AdminColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }

        // ✅ Hiển thị lỗi khi operation thất bại
        if (state is ProductOperationError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message,
                style: GoogleFonts.montserrat(fontSize: 12),
              ),
              backgroundColor: AdminColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      child: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          // Check if any product is locked (during toggle)
          final isUILocked =
              state is PaginatedProductsLoaded && state.lockedProductId != null;

          return AdminLayout(
            pageTitle: 'Quản lý Sản phẩm',
            currentRoute: '/manage/products',
            child: _buildContentOrLoading(state, isUILocked),
          );
        },
      ),
    );
  }

  Widget _buildContentOrLoading(ProductsState state, bool isUILocked) {
    // ✅ Nếu có data (cache hoặc loaded) → hiển thị full page
    if (state is PaginatedProductsLoaded) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isUILocked, state.products),
            const SizedBox(height: 16),
            // ✅ Luôn hiển thị selection bar (cố định vị trí)
            _buildSelectionBar(state.products),
            const SizedBox(height: 12),
            _buildSearchAndFilters(isUILocked),
            const SizedBox(height: 16),
            _buildProductsTable(state, isUILocked),
            const SizedBox(height: 16),
            _buildPagination(state),
          ],
        ),
      );
    }

    // ✅ Loading state → Hiển thị header/search + skeleton CHỈ cho table
    if (state is PaginatedProductsLoading) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(
              context,
              true,
              [],
            ), // ✅ Pass empty list for loading state
            const SizedBox(height: 16),
            _buildSearchAndFilters(true),
            const SizedBox(height: 16),
            _buildSkeletonLoading(),
          ],
        ),
      );
    }

    // ✅ Error state
    if (state is PaginatedProductsError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Lỗi: ${state.message}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProductsFromCubit,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    // ✅ Default fallback
    return const Center(child: CircularProgressIndicator());
  }

  /// Widget hiển thị thanh selection - LUÔN CỐ ĐỊNH VỊ TRÍ
  Widget _buildSelectionBar(List<ProductResponse> allProducts) {
    final hasSelection = _selectedProductIds.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: hasSelection ? Colors.blue.shade50 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasSelection ? Colors.blue.shade200 : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Icon(
            hasSelection ? Icons.check_circle : Icons.check_circle_outline,
            color: hasSelection ? Colors.blue.shade700 : Colors.grey.shade500,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            hasSelection
                ? 'Đã chọn ${_selectedProductIds.length} sản phẩm'
                : 'Chưa chọn sản phẩm nào',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: hasSelection ? Colors.blue.shade700 : Colors.grey.shade600,
            ),
          ),
          const Spacer(),
          // Nút xóa selection
          if (hasSelection)
            TextButton.icon(
              onPressed: _clearSelection,
              icon: Icon(Icons.close, size: 16, color: Colors.blue.shade700),
              label: Text(
                'Bỏ chọn',
                style: GoogleFonts.montserrat(
                  fontSize: 11,
                  color: Colors.blue.shade700,
                ),
              ),
            ),
          const SizedBox(width: 8),
          // 💰 Nút cập nhật giá nhanh
          ElevatedButton.icon(
            onPressed: hasSelection
                ? () => _openBatchPriceUpdateDialog(allProducts)
                : null,
            icon: const Icon(Icons.flash_on, size: 16),
            label: Text(
              'Cập nhật giá nhanh',
              style: GoogleFonts.montserrat(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: hasSelection
                  ? Colors.orange
                  : Colors.grey.shade400,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              disabledForegroundColor: Colors.grey.shade500,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    bool isUILocked,
    List<ProductResponse> products,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quản lý Sản phẩm',
              style: GoogleFonts.montserrat(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Quản lý toàn bộ sản phẩm trong hệ thống',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: isUILocked
              ? null
              : () {
                  // ✅ Save current page/tab/search state before navigating
                  context.read<ProductsCubit>().savePageState(
                    page: currentPage,
                    filter: filterStatus,
                    isSearchMode: isSearchMode,
                    searchKeyword: lastSearchKeyword,
                  );

                  // ✅ Navigate to add page WITH tab/page parameters
                  context.go('/manage/products/add/$filterStatus/$currentPage');
                },
          icon: const Icon(Icons.add, size: 18),
          label: Text(
            'Thêm sản phẩm',
            style: GoogleFonts.montserrat(fontSize: 12),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters(bool isUILocked) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search bar
          TextField(
            controller: searchController,
            enabled: !isUILocked,
            onChanged: _handleSearchTextChanged,
            onSubmitted: (_) => _handleSearch(),
            decoration: InputDecoration(
              hintText: 'Tìm kiếm sản phẩm...',
              hintStyle: GoogleFonts.montserrat(
                fontSize: 12,
                color: AdminColors.textSecondary,
              ),
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: isUILocked
                          ? null
                          : () {
                              searchController.clear();
                              _handleSearchTextChanged('');
                            },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AdminColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AdminColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AdminColors.primary,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            style: GoogleFonts.montserrat(fontSize: 12),
          ),
          const SizedBox(height: 12),
          // Filters
          Wrap(
            spacing: 8,
            children: [
              _buildFilterButton('Tất cả', 'all', isUILocked),
              _buildFilterButton('Đang bán', 'active', isUILocked),
              _buildFilterButton('Tạm ngừng', 'inactive', isUILocked),
              _buildFilterButton('Nổi bật', 'featured', isUILocked),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, String value, bool isUILocked) {
    final isActive = filterStatus == value;
    return FilterChip(
      label: Text(
        label,
        style: GoogleFonts.montserrat(
          fontSize: 11,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          color: isActive ? Colors.white : AdminColors.textSecondary,
        ),
      ),
      backgroundColor: isActive ? AdminColors.primary : Colors.transparent,
      side: BorderSide(
        color: isActive ? AdminColors.primary : AdminColors.border,
      ),
      onSelected: isUILocked
          ? null
          : (selected) {
              setState(() {
                filterStatus = value;
                currentPage = 1;
              });

              // ✅ Update URL
              context.go('/manage/products/$value/1');

              // Exit search mode when changing filter
              if (isSearchMode) {
                searchController.clear();
                isSearchMode = false;
                lastSearchKeyword = '';
                context.read<ProductsCubit>().exitSearchMode();
              }

              _loadProductsFromCubit();
            },
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildProductsTable(PaginatedProductsLoaded state, bool isUILocked) {
    // ✅ Kiểm tra xem tất cả sản phẩm trên trang hiện tại có được chọn không
    final allSelected =
        state.products.isNotEmpty &&
        state.products.every((p) => _selectedProductIds.contains(p.id));
    final someSelected = state.products.any(
      (p) => _selectedProductIds.contains(p.id),
    );

    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1250),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AdminColors.border)),
                ),
                child: Row(
                  children: [
                    // ✅ Checkbox header - Select All
                    SizedBox(
                      width: 50,
                      child: Checkbox(
                        value: allSelected,
                        tristate: someSelected && !allSelected,
                        onChanged: isUILocked
                            ? null
                            : (_) => _toggleSelectAll(state.products),
                        activeColor: AdminColors.primary,
                      ),
                    ),
                    SizedBox(
                      width: 320,
                      child: _buildHeaderCell('TÊN SẢN PHẨM'),
                    ),
                    SizedBox(width: 150, child: _buildHeaderCell('DANH MỤC')),
                    SizedBox(width: 120, child: _buildHeaderCell('GIÁ')),
                    SizedBox(width: 80, child: _buildHeaderCell('KHO')),
                    SizedBox(width: 100, child: _buildHeaderCell('ĐÁNH GIÁ')),
                    const SizedBox(
                      width: 100,
                      child: Center(child: Text('TRẠNG THÁI')),
                    ),
                    const SizedBox(
                      width: 100,
                      child: Center(child: Text('NỔI BẬT')),
                    ),
                    const SizedBox(
                      width: 80,
                      child: Center(child: Text('THAO TÁC')),
                    ),
                  ],
                ),
              ),
              // Body
              ...state.products.map((product) {
                final isLocked = state.lockedProductId == product.id;
                final isSelected = _selectedProductIds.contains(product.id);

                // Get min/max price from variants
                final minPrice = product.minValue ?? 0;
                final maxPrice = product.maxValue ?? 0;
                final priceText = minPrice == maxPrice
                    ? '${minPrice.toStringAsFixed(0)}đ'
                    : '${minPrice.toStringAsFixed(0)}đ - ${maxPrice.toStringAsFixed(0)}đ';

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: AdminColors.border.withOpacity(0.5),
                      ),
                    ),
                    // ✅ Highlight row nếu được chọn
                    color: isSelected
                        ? Colors.blue.shade50
                        : isLocked
                        ? Colors.grey.shade50
                        : null,
                  ),
                  child: Row(
                    children: [
                      // ✅ Checkbox cho mỗi row
                      SizedBox(
                        width: 50,
                        child: Checkbox(
                          value: isSelected,
                          onChanged: isLocked || isUILocked
                              ? null
                              : (_) => _toggleProductSelection(product.id),
                          activeColor: AdminColors.primary,
                        ),
                      ),
                      // Name + Image
                      SizedBox(
                        width: 320,
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child:
                                  product.mainImageUrl != null &&
                                      product.mainImageUrl!.isNotEmpty
                                  ? Image.network(
                                      product.mainImageUrl!,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 50,
                                        height: 50,
                                        color: Colors.grey.shade200,
                                        child: const Icon(
                                          Icons.image_not_supported,
                                        ),
                                      ),
                                    )
                                  : Container(
                                      width: 50,
                                      height: 50,
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.image),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (product.isFeatured)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade100,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          '⭐ Nổi bật',
                                          style: GoogleFonts.montserrat(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.amber.shade900,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Category
                      SizedBox(
                        width: 150,
                        child: Text(
                          product.category?.name ?? 'N/A',
                          style: GoogleFonts.montserrat(fontSize: 11),
                        ),
                      ),
                      // Price
                      SizedBox(
                        width: 120,
                        child: Text(
                          priceText,
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.primary,
                          ),
                        ),
                      ),
                      // Stock
                      SizedBox(
                        width: 80,
                        child: Text(
                          product.variants.isNotEmpty
                              ? product.variants
                                    .fold<int>(
                                      0,
                                      (sum, v) => sum + v.stockQuantity,
                                    )
                                    .toString()
                              : '0',
                          style: GoogleFonts.montserrat(fontSize: 11),
                        ),
                      ),
                      // Rating
                      SizedBox(
                        width: 100,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 12,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              product.averageRating.toStringAsFixed(1),
                              style: GoogleFonts.montserrat(fontSize: 11),
                            ),
                            Text(
                              ' (${product.reviewCount})',
                              style: GoogleFonts.montserrat(
                                fontSize: 9,
                                color: AdminColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Status Switch
                      SizedBox(
                        width: 100,
                        child: Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            value: product.isActive,
                            onChanged: isLocked || isUILocked
                                ? null
                                : (value) =>
                                      _toggleProductStatus(product, value),
                            activeColor: AdminColors.success,
                          ),
                        ),
                      ),
                      // Featured Switch
                      SizedBox(
                        width: 100,
                        child: Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            value: product.isFeatured,
                            onChanged: isLocked || isUILocked
                                ? null
                                : (value) =>
                                      _toggleFeaturedStatus(product, value),
                            activeColor: Colors.amber,
                          ),
                        ),
                      ),
                      // Actions
                      SizedBox(
                        width: 80,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: isLocked || isUILocked
                                  ? null
                                  : () {
                                      // ✅ Save current page/tab/search state
                                      context
                                          .read<ProductsCubit>()
                                          .savePageState(
                                            page: currentPage,
                                            filter: filterStatus,
                                            isSearchMode: isSearchMode,
                                            searchKeyword: lastSearchKeyword,
                                          );

                                      // ✅ Navigate WITH tab/page parameters
                                      context.go(
                                        '/manage/products/${product.id}/edit/$filterStatus/$currentPage',
                                      );
                                    },
                              icon: const Icon(Icons.edit, size: 18),
                              tooltip: 'Sửa',
                              color: AdminColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Text(
      text,
      style: GoogleFonts.montserrat(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AdminColors.textSecondary,
      ),
    );
  }

  Widget _buildPagination(PaginatedProductsLoaded state) {
    final totalPages = state.totalPages;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Hiển thị ${state.products.length} / ${state.totalElements} sản phẩm',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
          Row(
            children: [
              // Previous button
              IconButton(
                onPressed: currentPage > 1
                    ? () {
                        setState(() => currentPage--);
                        context.go(
                          '/manage/products/$filterStatus/$currentPage',
                        );
                        _loadProductsFromCubit();
                      }
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              // Page numbers
              ...List.generate(totalPages > 5 ? 5 : totalPages, (index) {
                int pageNum;
                if (totalPages <= 5) {
                  pageNum = index + 1;
                } else if (currentPage <= 3) {
                  pageNum = index + 1;
                } else if (currentPage >= totalPages - 2) {
                  pageNum = totalPages - 4 + index;
                } else {
                  pageNum = currentPage - 2 + index;
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    onTap: () {
                      setState(() => currentPage = pageNum);
                      context.go('/manage/products/$filterStatus/$pageNum');
                      _loadProductsFromCubit();
                    },
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: currentPage == pageNum
                            ? AdminColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: currentPage == pageNum
                              ? AdminColors.primary
                              : AdminColors.border,
                        ),
                      ),
                      child: Text(
                        pageNum.toString(),
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: currentPage == pageNum
                              ? Colors.white
                              : AdminColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              // Next button
              IconButton(
                onPressed: currentPage < totalPages
                    ? () {
                        setState(() => currentPage++);
                        context.go(
                          '/manage/products/$filterStatus/$currentPage',
                        );
                        _loadProductsFromCubit();
                      }
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Skeleton Loading - CHỈ cho table, không bao gồm header/search
  Widget _buildSkeletonLoading() {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1250),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AdminColors.border)),
                ),
                child: Row(
                  children: [
                    // ✅ Checkbox placeholder
                    const SizedBox(width: 50),
                    SizedBox(
                      width: 320,
                      child: _buildHeaderCell('TÊN SẢN PHẨM'),
                    ),
                    SizedBox(width: 150, child: _buildHeaderCell('DANH MỤC')),
                    SizedBox(width: 120, child: _buildHeaderCell('GIÁ')),
                    SizedBox(width: 80, child: _buildHeaderCell('KHO')),
                    SizedBox(width: 100, child: _buildHeaderCell('ĐÁNH GIÁ')),
                    const SizedBox(
                      width: 100,
                      child: Center(child: Text('TRẠNG THÁI')),
                    ),
                    const SizedBox(
                      width: 100,
                      child: Center(child: Text('NỔI BẬT')),
                    ),
                    const SizedBox(
                      width: 80,
                      child: Center(child: Text('THAO TÁC')),
                    ),
                  ],
                ),
              ),
              // Skeleton rows
              ...List.generate(
                10,
                (index) => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: AdminColors.border.withOpacity(0.5),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      // ✅ Checkbox skeleton
                      SizedBox(
                        width: 50,
                        child: _buildSkeletonBox(
                          width: 18,
                          height: 18,
                          radius: 4,
                        ),
                      ),
                      SizedBox(
                        width: 320,
                        child: Row(
                          children: [
                            _buildSkeletonBox(width: 50, height: 50, radius: 8),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSkeletonBox(
                                    width: 200,
                                    height: 12,
                                    radius: 4,
                                  ),
                                  const SizedBox(height: 8),
                                  _buildSkeletonBox(
                                    width: 150,
                                    height: 10,
                                    radius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 150,
                        child: _buildSkeletonBox(
                          width: 100,
                          height: 12,
                          radius: 4,
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: _buildSkeletonBox(
                          width: 80,
                          height: 12,
                          radius: 4,
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: _buildSkeletonBox(
                          width: 40,
                          height: 12,
                          radius: 4,
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: _buildSkeletonBox(
                          width: 60,
                          height: 12,
                          radius: 4,
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: _buildSkeletonBox(
                          width: 40,
                          height: 20,
                          radius: 10,
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: _buildSkeletonBox(
                          width: 40,
                          height: 20,
                          radius: 10,
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: _buildSkeletonBox(
                          width: 32,
                          height: 32,
                          radius: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
