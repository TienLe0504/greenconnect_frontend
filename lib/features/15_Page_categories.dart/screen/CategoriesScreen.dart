import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_cubit.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_state.dart';
import 'package:green_connect/features/14_Find/widget/FindNavbar.dart';
import 'package:green_connect/features/15_Page_categories.dart/widget/SectionCategories.dart';
import 'package:green_connect/features/15_Page_categories.dart/widget/SortProductCategories.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/core/utils/error_message_extractor.dart';
import 'package:green_connect/data/models/enums/product_sort_type.dart';
import 'package:green_connect/data/models/enums/price_range.dart';
import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/suppliers_repository_impl.dart';

/// Helper function: Convert ProductSortType to SortOptionCategory
SortOptionCategory _toSortOptionCategory(ProductSortType type) {
  switch (type) {
    case ProductSortType.PRICE_ASC:
      return SortOptionCategory.priceAsc;
    case ProductSortType.PRICE_DESC:
      return SortOptionCategory.priceDesc;
    case ProductSortType.NAME_ASC:
      return SortOptionCategory.nameAsc;
    case ProductSortType.NAME_DESC:
      return SortOptionCategory.nameDesc;
    case ProductSortType.NEWEST:
      return SortOptionCategory.newest;
    case ProductSortType.OLDEST:
      return SortOptionCategory.oldest;
    case ProductSortType.RATING_ASC:
      return SortOptionCategory.ratingLow;
    case ProductSortType.RATING_DESC:
      return SortOptionCategory.ratingHigh;
  }
}

/// Helper function: Convert SortOptionCategory to ProductSortType
ProductSortType _toProductSortType(SortOptionCategory option) {
  switch (option) {
    case SortOptionCategory.priceAsc:
      return ProductSortType.PRICE_ASC;
    case SortOptionCategory.priceDesc:
      return ProductSortType.PRICE_DESC;
    case SortOptionCategory.nameAsc:
      return ProductSortType.NAME_ASC;
    case SortOptionCategory.nameDesc:
      return ProductSortType.NAME_DESC;
    case SortOptionCategory.newest:
      return ProductSortType.NEWEST;
    case SortOptionCategory.oldest:
      return ProductSortType.OLDEST;
    case SortOptionCategory.ratingLow:
      return ProductSortType.RATING_ASC;
    case SortOptionCategory.ratingHigh:
      return ProductSortType.RATING_DESC;
  }
}

class CategoriesScreen extends StatefulWidget {
  final String? categoryName;
  final String? categoryId; // ✅ ID từ query params

  const CategoriesScreen({Key? key, this.categoryName, this.categoryId})
    : super(key: key);

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late String _categoryName;
  final ScrollController _scrollController = ScrollController();
  late final SuppliersCubit _suppliersCubit; // ✅ Thêm SuppliersCubit
  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  // ✅ Global cubit - sẽ được khởi tạo trong didChangeDependencies
  ProductCategoryCubit? _cubit;

  ProductSortType _currentSort = ProductSortType.NEWEST;
  bool _showScrollToTop = false;

  // ✅ Flag để đánh dấu cần scroll lên đầu sau khi load xong
  bool _shouldScrollToTopAfterLoad = false;

  // ✅ Danh sách suppliers từ API
  List<SupplierModel> _availableSuppliers = [];

  // === FILTER STATE ===
  bool _priceExpanded = true;
  bool _supplierExpanded = true;
  Set<String> _selectedDeliveryTypes = {};
  Set<String> _selectedProductTypes = {};
  PriceRange? _selectedPriceRange;
  Set<String> _selectedSuppliers = {}; // ✅ Lưu supplier IDs

  @override
  void initState() {
    super.initState();
    _categoryName = widget.categoryName ?? 'Tất cả sản phẩm';
    _suppliersCubit = SuppliersCubit(
      repository: SuppliersRepositoryImpl(),
    ); // ✅ Khởi tạo
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ✅ Khởi tạo global cubit (chỉ lần đầu)
    if (_cubit == null) {
      _cubit = context.read<ProductCategoryCubit>();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _cubit != null) {
          final screenWidth = MediaQuery.of(context).size.width;
          _cubit!.setPageSizeFromScreenWidth(screenWidth);

          // ✅ Load suppliers cho dropdown filter
          _loadSuppliers();

          // ✅ Load sản phẩm với filter ban đầu
          final initialFilter = ProductFilterRequest(
            categoryId: widget.categoryId,
            sortBy: ProductSortType.NEWEST.apiValue, // ✅ GỬI "NEWEST"
          );

          _cubit!.fetchProducts(filter: initialFilter).then((_) {
            // ✅ Sau khi load xong lần đầu, check xem màn hình đã đầy chưa
            WidgetsBinding.instance.addPostFrameCallback((__) {
              _checkAndLoadMoreIfNeeded();
            });
          });
        }
      });
    }
  }

  // ✅ Load suppliers từ API (sử dụng endpoint PUBLIC)
  Future<void> _loadSuppliers() async {
    try {
      print('📦 [CategoriesScreen] Loading suppliers from PUBLIC API...');

      // ✅ Gọi hàm PUBLIC - không cần token
      final suppliers = await _suppliersCubit.getAllSuppliersPublic();

      if (mounted) {
        setState(() {
          _availableSuppliers = suppliers;
          print('✅ [CategoriesScreen] Loaded ${suppliers.length} suppliers');
        });
      }
    } catch (e) {
      print('⚠️ [CategoriesScreen] Error loading suppliers: $e');
      // Không hiển thị error cho user vì đây chỉ là filter dropdown
    }
  }

  /// ✅ Kiểm tra và tự động load thêm nếu màn hình chưa đầy
  void _checkAndLoadMoreIfNeeded() {
    if (!mounted || !_scrollController.hasClients || _cubit == null) return;

    final currentState = _cubit!.state;
    if (currentState is ProductCategoryLoaded &&
        !currentState.isLoadingMore &&
        currentState.hasNextPage) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.offset;

      print(
        '🔍 [CategoriesScreen] Check load more: maxScroll=$maxScroll, currentScroll=$currentScroll, distance=${maxScroll - currentScroll}',
      );

      // Nếu màn hình chưa đầy hoặc đang ở cuối
      if (maxScroll <= 0 || maxScroll - currentScroll <= 400) {
        print('✅ [CategoriesScreen] Auto load more triggered');
        _cubit!.fetchProducts(isLoadMore: true);
      }
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    // ✅ Nếu có flag scroll lên đầu đang chờ và user đã thả tay
    if (_shouldScrollToTopAfterLoad &&
        !_scrollController.position.isScrollingNotifier.value) {
      _shouldScrollToTopAfterLoad = false;
      _scrollController.jumpTo(0);
      return; // Dừng xử lý scroll trigger load more
    }

    // Hiển thị/ẩn nút scroll to top
    if (currentScroll > 300 && !_showScrollToTop) {
      setState(() => _showScrollToTop = true);
    } else if (currentScroll <= 300 && _showScrollToTop) {
      setState(() => _showScrollToTop = false);
    }

    // ✅ Trigger load more khi scroll gần cuối
    final currentState = _cubit!.state;
    if (currentState is ProductCategoryLoaded &&
        !currentState.isLoadingMore &&
        currentState.hasNextPage) {
      final distance = maxScroll - currentScroll;
      if (maxScroll <= 0 || distance <= 400) {
        print(
          '📜 [CategoriesScreen] Scroll load more: distance=$distance, trigger load',
        );
        _cubit!.fetchProducts(isLoadMore: true);
      }
    }
  }

  void _onPriceExpandedChanged(bool expanded) =>
      setState(() => _priceExpanded = expanded);
  void _onSupplierExpandedChanged(bool expanded) =>
      setState(() => _supplierExpanded = expanded);
  void _onDeliveryTypesChanged(Set<String> types) =>
      setState(() => _selectedDeliveryTypes = types);
  void _onProductTypesChanged(Set<String> types) =>
      setState(() => _selectedProductTypes = types);
  void _onPriceChanged(PriceRange? price) =>
      setState(() => _selectedPriceRange = price);
  void _onSuppliersChanged(Set<String> suppliers) =>
      setState(() => _selectedSuppliers = suppliers);

  void _onResetFilters() {
    setState(() {
      _selectedDeliveryTypes.clear();
      _selectedProductTypes.clear();
      _selectedPriceRange = null;
      _selectedSuppliers.clear();
      // ✅ Đánh dấu cần scroll sau khi load xong
      _shouldScrollToTopAfterLoad = true;
    });
    _applyFilters();
  }

  void _applyFilters() {
    if (_cubit == null) return;

    setState(() {
      // ✅ Đánh dấu cần scroll sau khi load xong
      _shouldScrollToTopAfterLoad = true;
    });

    // ✅ Tạo filter request mới - GỬI ENUM NAME cho backend + supplierIds
    final newFilter = ProductFilterRequest(
      categoryId: widget.categoryId,
      minPrice: _selectedPriceRange?.minPrice,
      maxPrice: _selectedPriceRange?.maxPrice,
      supplierIds: _selectedSuppliers.isNotEmpty
          ? _selectedSuppliers.toList()
          : null, // ✅ THÊM: Truyền supplier IDs
      sortBy: _currentSort.apiValue, // ✅ GỬI "NEWEST", "PRICE_ASC"...
      // ✅ KHÔNG cần sortOrder vì backend nhận enum trực tiếp
    );

    _cubit!.applyFilter(newFilter);
  }

  void _onSortChanged(ProductSortType sort) {
    if (_cubit == null) return;
    setState(() => _currentSort = sort);
    _cubit!.changeSortType(sort);
  }

  void _onSortChangedFromUI(SortOptionCategory sortOption) {
    final productSortType = _toProductSortType(sortOption);
    _onSortChanged(productSortType);
  }

  void _toggleWishlist(String productId) async {
    final favoritesCubit = context.read<FavoritesCubit>();
    try {
      await favoritesCubit.toggleFavorite(productId);
    } catch (e) {
      if (mounted) {
        final errorMessage = ErrorMessageExtractor.extractMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  void didUpdateWidget(CategoriesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ✅ Nếu categoryName hoặc categoryId thay đổi, reload dữ liệu
    if ((oldWidget.categoryName != widget.categoryName ||
            oldWidget.categoryId != widget.categoryId) &&
        _cubit != null) {
      _categoryName = widget.categoryName ?? 'Tất cả sản phẩm';

      // ✅ Reset sort về NEWEST khi đổi category
      _currentSort = ProductSortType.NEWEST;

      // Reset filters khi đổi category
      _selectedDeliveryTypes.clear();
      _selectedProductTypes.clear();
      _selectedPriceRange = null;
      _selectedSuppliers.clear();

      // Reload products với sort mặc định NEWEST
      final newFilter = ProductFilterRequest(
        categoryId: widget.categoryId,
        sortBy: ProductSortType.NEWEST.apiValue, // ✅ GỬI "NEWEST"
      );
      _cubit!.fetchProducts(filter: newFilter);

      // Scroll lên đầu
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    // ✅ KHÔNG close cubit vì giờ là global singleton
    _suppliersCubit.close(); // ✅ THÊM: Close SuppliersCubit
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Dùng global cubit từ context, không cần BlocProvider.value
    return BlocListener<ProductCategoryCubit, ProductCategoryState>(
      // ✅ Lắng nghe cả load lần đầu VÀ loadMore VÀ restore cache
      listenWhen: (previous, current) {
        // Trường hợp 1: Load lần đầu (Loading → Loaded)
        if (previous is ProductCategoryLoading &&
            current is ProductCategoryLoaded) {
          return true;
        }
        // Trường hợp 2: LoadMore xong (isLoadingMore: true → false)
        if (previous is ProductCategoryLoaded &&
            current is ProductCategoryLoaded &&
            previous.isLoadingMore &&
            !current.isLoadingMore) {
          return true;
        }
        // Trường hợp 3: Restore từ cache (isFromCache = true)
        if (current is ProductCategoryLoaded && current.isFromCache) {
          return true;
        }
        return false;
      },
      listener: (context, state) {
        // ✅ Sau khi load xong, kiểm tra xem màn hình đã đầy chưa
        if (state is ProductCategoryLoaded) {
          SchedulerBinding.instance.addPostFrameCallback((_) {
            if (!_scrollController.hasClients || !mounted) return;

            // ✅ Apply/Reset filter → Scroll lên đầu
            if (_shouldScrollToTopAfterLoad) {
              final position = _scrollController.position;
              if (!position.isScrollingNotifier.value) {
                _shouldScrollToTopAfterLoad = false;
                _scrollController.jumpTo(0);
              }
            }

            // ✅ Kiểm tra và load thêm nếu màn hình chưa đầy
            _checkAndLoadMoreIfNeeded();
          });
        }
      },
      child: FindNavbar(
        scrollController: _scrollController,
        searchQuery: null, // ✅ Không hiển thị gì trong search bar
        child: Stack(
          children: [
            // ✅ Filter UI luôn hiện sẵn, không chờ state loading
            PageStorage(
              bucket: _pageStorageBucket,
              child: BlocBuilder<ProductCategoryCubit, ProductCategoryState>(
                builder: (context, state) {
                  // ✅ Lấy wishlist IDs (dù state nào cũng lấy được)
                  final wishlistIds = _cubit?.getWishlistIds() ?? {};

                  // ✅ LUÔN HIỂN THỊ SectionCategories (filter UI)
                  // Phần skeleton loading CHỈ hiện trong SectionProductCategories
                  return SectionCategories(
                    categoryName: _categoryName,
                    currentSort: _toSortOptionCategory(_currentSort),
                    onSortChanged: _onSortChangedFromUI,
                    scrollController: _scrollController,
                    wishlistedProductIds: wishlistIds,
                    onWishlistTap: _toggleWishlist,
                    // Pass state & callbacks
                    priceExpanded: _priceExpanded,
                    supplierExpanded: _supplierExpanded,
                    selectedDeliveryTypes: _selectedDeliveryTypes,
                    selectedProductTypes: _selectedProductTypes,
                    selectedPrice:
                        _selectedPriceRange?.label, // ✅ Convert to String
                    selectedSuppliers: _selectedSuppliers,
                    availableSuppliers:
                        _availableSuppliers, // ✅ THÊM: Truyền danh sách suppliers
                    onPriceExpandedChanged: _onPriceExpandedChanged,
                    onSupplierExpandedChanged: _onSupplierExpandedChanged,
                    onDeliveryTypesChanged: _onDeliveryTypesChanged,
                    onProductTypesChanged: _onProductTypesChanged,
                    onPriceChanged: (String? priceLabel) {
                      // ✅ Convert String back to PriceRange
                      PriceRange? range;
                      if (priceLabel != null) {
                        for (var r in PriceRange.values) {
                          if (r.label == priceLabel) {
                            range = r;
                            break;
                          }
                        }
                      }
                      _onPriceChanged(range);
                    },
                    onSuppliersChanged: _onSuppliersChanged,
                    onResetFilters: _onResetFilters,
                    onApplyFilters: _applyFilters,
                  );
                },
              ),
            ),
            if (_showScrollToTop)
              Positioned(
                right: 20,
                bottom: 20,
                child: _ScrollToTopButton(onTap: _scrollToTop),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScrollToTopButton extends StatefulWidget {
  final VoidCallback onTap;
  const _ScrollToTopButton({required this.onTap});

  @override
  State<_ScrollToTopButton> createState() => _ScrollToTopButtonState();
}

class _ScrollToTopButtonState extends State<_ScrollToTopButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_isHovered ? 0.2 : 0.1),
                blurRadius: _isHovered ? 12 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.arrow_upward,
            color: Colors.black87,
            size: _isHovered ? 26 : 24,
          ),
        ),
      ),
    );
  }
}

/// ✨ Skeleton Loading Widget with Shimmer Effect
/// Hiển thị skeleton chớp nhoáng trong quá trình load
class _SkeletonShimmer extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const _SkeletonShimmer({
    required this.width,
    required this.height,
    this.borderRadius = 4,
  });

  @override
  State<_SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<_SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [
                Color(0xFFE0E0E0),
                Color(0xFFF5F5F5),
                Color(0xFFE0E0E0),
              ],
              stops: [
                _shimmerController.value - 0.3,
                _shimmerController.value,
                _shimmerController.value + 0.3,
              ].map((stop) => stop.clamp(0.0, 1.0)).toList(),
            ),
          ),
        );
      },
    );
  }
}
