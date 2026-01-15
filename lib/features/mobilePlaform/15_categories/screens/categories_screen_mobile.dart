// Categories Screen cho Mobile Platform
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/bottom_navigation.dart';
import 'package:green_connect/features/mobilePlaform/5_checkout/checkout_mobile.dart';
import 'package:green_connect/features/mobilePlaform/15_categories/widget/CategoriesMobileSection.dart';
import 'package:green_connect/features/mobilePlaform/15_categories/widget/FilterMobile.dart';
import 'package:green_connect/features/mobilePlaform/15_categories/widget/NavberCatogoriesMobile.dart';
import 'package:green_connect/features/mobilePlaform/2_header/mobile_scafold.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_cubit.dart';
import 'package:green_connect/features/15_Page_categories.dart/cubit/product_category_state.dart';
import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/category/category_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/data/models/enums/product_sort_type.dart';
import 'package:green_connect/data/models/enums/price_range.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_state.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/filter_products_request.dart';

/// 🎯 Enum để phân biệt 3 loại danh mục
enum CategoryType {
  special, // 5 danh mục đặc biệt (Mới nhất, Bán chạy, ...)
  banner, // Danh mục từ banner
  regular, // Danh mục gốc từ API
}

/// 🎯 Model đại diện cho 1 danh mục (có thể là special/banner/regular)
class CategoryItem {
  final String id; // ID hoặc slug
  final String displayName; // Tên hiển thị
  final CategoryType type; // Loại danh mục

  CategoryItem({
    required this.id,
    required this.displayName,
    required this.type,
  });
}

class CategoriesScreenMobile extends StatefulWidget {
  final String? categoryName;
  final String? categoryId;

  const CategoriesScreenMobile({Key? key, this.categoryName, this.categoryId})
    : super(key: key);

  @override
  State<CategoriesScreenMobile> createState() => _CategoriesScreenMobileState();
}

class _CategoriesScreenMobileState extends State<CategoriesScreenMobile> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ScrollController _navbarCategoryScrollController = ScrollController();

  ProductCategoryCubit?
  _cubit; // Luồng 2: cho danh mục gốc (nullable, lazy init từ context)
  CustomerProductsCubit?
  _customerCubit; // Luồng 1: cho special + banner (nullable, khởi tạo sau)

  bool _showScrollToTop = false;
  int _currentBottomNavIndex = 1;

  // ✅ Filter state giống web
  ProductSortType _currentSort = ProductSortType.NEWEST;
  PriceRange? _selectedPriceRange;
  Set<String> _selectedSuppliers = {};

  // ✅ Danh sách danh mục hợp nhất (5 special + banner + regular)
  List<CategoryItem> _allCategories = [];
  CategoryItem? _selectedCategory;
  List<CategoryModel> _regularCategoriesFromAPI = [];

  // ✅ Suppliers từ PUBLIC API
  List<SupplierModel> _availableSuppliers = [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // ✅ Load data sau khi build
    SchedulerBinding.instance.addPostFrameCallback((_) {
      // ✅ Khởi tạo cả 2 cubit từ context (global providers)
      _cubit = context
          .read<ProductCategoryCubit>(); // Luồng 2: từ global provider
      _customerCubit = context
          .read<CustomerProductsCubit>(); // Luồng 1: từ global provider

      // ✅ Set page size dựa trên screen width cho cả 2 cubit
      final screenWidth = MediaQuery.of(context).size.width;
      _cubit?.setPageSizeFromScreenWidth(screenWidth);
      _customerCubit?.setPageSizeFromScreenWidth(screenWidth);

      _loadSuppliersPublic();
      _loadCategories();
      _loadCampaigns(); // ✅ Load campaigns để lấy danh mục banner
    });
  }

  // ✅ Load suppliers từ PUBLIC API (không cần token)
  Future<void> _loadSuppliersPublic() async {
    try {
      final suppliers = await context
          .read<SuppliersCubit>()
          .getAllSuppliersPublic();
      setState(() {
        _availableSuppliers = suppliers;
      });
      print('✅ Loaded ${suppliers.length} suppliers from PUBLIC API');
    } catch (e) {
      print('❌ Failed to load public suppliers: $e');
    }
  }

  // ✅ Load categories từ API
  Future<void> _loadCategories() async {
    try {
      context.read<CategoriesCubit>().loadActiveCategories();
    } catch (e) {
      print('❌ Failed to load categories: $e');
    }
  }

  // ✅ Load campaigns để lấy banner
  Future<void> _loadCampaigns() async {
    try {
      final campaignsState = context.read<CampaignsCubit>().state;
      if (campaignsState is! BannerCampaignsLoaded ||
          campaignsState.campaigns.isEmpty) {
        context.read<CampaignsCubit>().loadBannerCampaigns();
      }
    } catch (e) {
      print('❌ Failed to load campaigns: $e');
    }
  }

  // ✅ Xây dựng danh sách danh mục hợp nhất: 5 special + banner + regular
  void _buildMergedCategories() {
    final List<CategoryItem> merged = [];

    // 1. Thêm 5 danh mục đặc biệt - "Sản phẩm khuyến mãi" ở đầu
    merged.add(
      CategoryItem(
        id: 'promotion',
        displayName: 'Sản phẩm khuyến mãi',
        type: CategoryType.special,
      ),
    );
    merged.add(
      CategoryItem(
        id: 'latest',
        displayName: 'Sản phẩm mới nhất',
        type: CategoryType.special,
      ),
    );
    merged.add(
      CategoryItem(
        id: 'featured',
        displayName: 'Sản phẩm nổi bật',
        type: CategoryType.special,
      ),
    );
    merged.add(
      CategoryItem(
        id: 'best-selling',
        displayName: 'Sản phẩm bán chạy',
        type: CategoryType.special,
      ),
    );
    merged.add(
      CategoryItem(
        id: 'top-rated',
        displayName: 'Sản phẩm đánh giá cao',
        type: CategoryType.special,
      ),
    );

    // 2. Thêm danh mục từ banner
    final campaignsState = context.read<CampaignsCubit>().state;
    if (campaignsState is BannerCampaignsLoaded) {
      for (final campaign in campaignsState.campaigns) {
        merged.add(
          CategoryItem(
            id: campaign.slug,
            displayName: campaign.campaignName,
            type: CategoryType.banner,
          ),
        );
      }
    }

    // 3. Thêm danh mục gốc từ API
    for (final category in _regularCategoriesFromAPI) {
      merged.add(
        CategoryItem(
          id: category.id,
          displayName: category.name,
          type: CategoryType.regular,
        ),
      );
    }

    setState(() {
      _allCategories = merged;

      // ✅ Ưu tiên chọn theo categoryId từ params (banner click), fallback về promotion
      if (_selectedCategory == null && merged.isNotEmpty) {
        // Nếu có categoryId từ widget params (từ banner), tìm theo đó
        if (widget.categoryId != null) {
          _selectedCategory = merged.firstWhere(
            (cat) => cat.id == widget.categoryId,
            orElse: () => merged.firstWhere(
              (cat) => cat.id == 'promotion',
              orElse: () => merged.first,
            ),
          );
        } else {
          // Mặc định chọn "Sản phẩm khuyến mãi" nếu không có categoryId
          _selectedCategory = merged.firstWhere(
            (cat) => cat.id == 'promotion',
            orElse: () => merged.first,
          );
        }
        _loadProductsForCategory(_selectedCategory!);

        // ✅ Auto scroll đến danh mục được chọn trong navbar
        SchedulerBinding.instance.addPostFrameCallback((_) {
          _scrollToSelectedCategory();
        });
      }
    });
  }

  // ✅ Auto scroll đến danh mục được chọn trong navbar horizontal
  void _scrollToSelectedCategory() {
    if (_selectedCategory == null) {
      return;
    }

    // ✅ Delay một chút để đảm bảo navbar đã được render
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted || !_navbarCategoryScrollController.hasClients) {
        return;
      }

      final selectedIndex = _allCategories.indexWhere(
        (cat) => cat.id == _selectedCategory!.id,
      );

      if (selectedIndex == -1) return;

      // ✅ Tính toán vị trí scroll dựa trên chiều rộng động của text
      const double horizontalPadding = 16.0; // padding trong Container
      const double spacing = 8.0; // padding bên phải mỗi chip

      // ✅ Tính toán động chiều rộng của từng category dựa trên text
      double accumulatedWidth = 0.0;
      final TextStyle categoryTextStyle = const TextStyle(
        fontFamily: 'Montserrat',
        fontSize: 14,
        fontWeight: FontWeight.w600,
      );

      for (int i = 0; i < selectedIndex; i++) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: _allCategories[i].displayName,
            style: categoryTextStyle,
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        // Tổng width = text width + horizontal padding (16*2) + spacing bên phải
        accumulatedWidth +=
            textPainter.width + (horizontalPadding * 2) + spacing;
      }

      // Tính width của category được chọn
      final selectedTextPainter = TextPainter(
        text: TextSpan(
          text: _selectedCategory!.displayName,
          style: categoryTextStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final selectedItemWidth =
          selectedTextPainter.width + (horizontalPadding * 2);

      // Lấy width của viewport
      final double viewportWidth = MediaQuery.of(context).size.width;

      // Tính toán offset để center category được chọn
      final double targetOffset =
          accumulatedWidth - (viewportWidth / 2) + (selectedItemWidth / 2);

      // Clamp để không scroll quá biên
      final double maxScroll =
          _navbarCategoryScrollController.position.maxScrollExtent;
      final double finalOffset = targetOffset.clamp(0.0, maxScroll);

      // Scroll smooth đến vị trí danh mục
      _navbarCategoryScrollController.animateTo(
        finalOffset,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  // ✅ Load products cho danh mục được chọn - PHÂN LUỒNG 2 ENDPOINT
  void _loadProductsForCategory(
    CategoryItem category, {
    bool isApplyingFilter = false,
  }) {
    if (category.type == CategoryType.regular) {
      // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      // 🔵 LUỒNG 2: Danh mục gốc - Dùng ProductCategoryCubit (searchProducts)
      // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      final screenWidth = MediaQuery.of(context).size.width;
      _cubit?.setPageSizeFromScreenWidth(screenWidth);

      final filter = ProductFilterRequest(
        categoryId: category.id, // categoryId từ API
        sortBy: _currentSort.apiValue,
        minPrice: _selectedPriceRange?.minPrice,
        maxPrice: _selectedPriceRange?.maxPrice,
        supplierIds: _selectedSuppliers.isNotEmpty
            ? _selectedSuppliers.toList()
            : null,
      );

      // ✅ Logic phân biệt giống Luồng 1:
      // - isApplyingFilter = false: Load tab tĩnh → SWR (hiện cache nhanh)
      // - isApplyingFilter = true: Apply Filter → NO CACHE (hiện skeleton, gọi API mới)
      _cubit?.fetchProducts(
        filter: filter,
        isLoadMore: false,
        forceLoading:
            isApplyingFilter, // ✅ Force skeleton + skip cache khi apply filter
      );
    } else {
      // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      // 🟢 LUỒNG 1: Special/Banner - Dùng CustomerProductsCubit (filterProductsWithSWR)
      // ✅ SWR cho tab tĩnh (Latest, Best Seller...) - hiện cache nhanh
      // ❌ NO CACHE khi Apply Filter - luôn hiện skeleton và gọi API mới
      // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      final filter = FilterProductsRequest(
        isNew: category.id == 'latest',
        isBestSeller: category.id == 'best-selling',
        isOnSale: category.id == 'promotion',
        isFeatured: category.id == 'featured',
        isHighRating: category.id == 'top-rated',
        campaignSlug: category.type == CategoryType.banner ? category.id : null,
        // Thêm filter params nếu có
        priceRange: _selectedPriceRange?.apiValue,
        supplierIds: _selectedSuppliers.isNotEmpty
            ? _selectedSuppliers.toList()
            : null,
        sortBy: _currentSort.apiValue,
        page: 0,
        size: 8, // ✅ Sẽ được tính toán lại bởi setPageSizeFromScreenWidth
      );

      // ✅ Logic phân biệt:
      // - isApplyingFilter = false: Load tab tĩnh → SWR (hiện cache nhanh)
      // - isApplyingFilter = true: Apply Filter → NO CACHE (hiện skeleton, gọi API mới)
      _customerCubit?.filterProducts(
        request: filter,
        isLoadMore: false,
        forceLoading:
            isApplyingFilter, // ✅ Force skeleton + skip cache khi apply filter
      );
    }
  }

  // ✅ Helper để tạo filter request cho LUỒNG 2 (danh mục gốc)
  ProductFilterRequest _createFilterForRegular() {
    if (_selectedCategory == null ||
        _selectedCategory!.type != CategoryType.regular) {
      throw Exception('_createFilterForRegular chỉ dùng cho danh mục gốc');
    }
    return ProductFilterRequest(
      categoryId: _selectedCategory!.id,
      sortBy: _currentSort.apiValue,
      minPrice: _selectedPriceRange?.minPrice,
      maxPrice: _selectedPriceRange?.maxPrice,
      supplierIds: _selectedSuppliers.isNotEmpty
          ? _selectedSuppliers.toList()
          : null,
    );
  }

  // ✅ Helper để tạo filter request cho LUỒNG 1 (special + banner)
  FilterProductsRequest _createFilterForSpecialOrBanner(int page) {
    if (_selectedCategory == null) {
      throw Exception('_selectedCategory is null');
    }
    return FilterProductsRequest(
      isNew: _selectedCategory!.id == 'latest',
      isBestSeller: _selectedCategory!.id == 'best-selling',
      isOnSale: _selectedCategory!.id == 'promotion',
      isFeatured: _selectedCategory!.id == 'featured',
      isHighRating: _selectedCategory!.id == 'top-rated',
      campaignSlug: _selectedCategory!.type == CategoryType.banner
          ? _selectedCategory!.id
          : null,
      priceRange: _selectedPriceRange?.apiValue,
      supplierIds: _selectedSuppliers.isNotEmpty
          ? _selectedSuppliers.toList()
          : null,
      sortBy: _currentSort.apiValue,
      page: page,
      size: 8,
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final currentScroll = _scrollController.offset;
    if (currentScroll > 300 && !_showScrollToTop) {
      setState(() => _showScrollToTop = true);
    } else if (currentScroll <= 300 && _showScrollToTop) {
      setState(() => _showScrollToTop = false);
    }

    // ✅ Load more khi scroll gần cuối
    if (currentScroll >= _scrollController.position.maxScrollExtent - 100) {
      if (_selectedCategory == null) return;

      if (_selectedCategory!.type == CategoryType.regular) {
        // LUỒNG 2: Load more cho danh mục gốc
        if (_cubit != null) {
          final state = _cubit!.state;
          if (state is ProductCategoryLoaded &&
              !state.isLoadingMore &&
              state.hasNextPage) {
            final filter = _createFilterForRegular();
            _cubit!.fetchProducts(filter: filter, isLoadMore: true);
          }
        }
      } else {
        // LUỒNG 1: Load more cho special/banner
        if (_customerCubit != null) {
          final state = _customerCubit!.state;
          if (state is CustomerProductsLoaded &&
              !state.isLoadingMore &&
              state.hasNextPage) {
            final filter = _createFilterForSpecialOrBanner(
              state.currentPage + 1,
            );
            _customerCubit!.filterProducts(
              request: filter,
              isLoadMore: true, // ✅ Thêm isLoadMore parameter
            );
          }
        }
      }
    }
  }

  void _onCategorySelected(CategoryItem category) {
    if (_selectedCategory?.id == category.id) return;

    // ✅ RACE CONDITION FIX: Cancel pending refresh trước khi chuyển tab
    // Điều này sẽ invalidate tất cả requests đang chờ từ tab cũ
    _cubit?.cancelPendingRefresh();
    _customerCubit?.cancelPendingRefresh();
    print(
      '🚫 [CategoriesScreenMobile] Cancelled pending refresh khi chuyển từ ${_selectedCategory?.id} → ${category.id}',
    );

    setState(() {
      _selectedCategory = category;
      // ✅ Reset filters khi đổi danh mục
      _currentSort = ProductSortType.NEWEST;
      _selectedPriceRange = null;
      _selectedSuppliers.clear();
    });

    _loadProductsForCategory(category);

    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _resetFilters() {
    setState(() {
      _currentSort = ProductSortType.NEWEST;
      _selectedPriceRange = null;
      _selectedSuppliers.clear();
    });
    if (_selectedCategory != null) {
      // ✅ Pass isApplyingFilter=true để hiện skeleton khi reset
      _loadProductsForCategory(_selectedCategory!, isApplyingFilter: true);
    }
  }

  // ✅ Pull-to-Refresh: Giữ nguyên màn hình + giữ filter + chỉ gọi API mới
  Future<void> _onRefresh() async {
    if (_selectedCategory == null) return;

    print(
      '🔄 [CategoriesScreenMobile] Pull-to-refresh: category=${_selectedCategory!.id}, type=${_selectedCategory!.type}',
    );

    if (_selectedCategory!.type == CategoryType.regular) {
      // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      // 🔵 LUỒNG 2: Danh mục gốc - Dùng ProductCategoryCubit
      // ✅ GIỮ filter hiện tại + KHÔNG emit Loading + gọi API mới
      // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      final filter = _createFilterForRegular();
      await _cubit?.fetchProducts(
        filter: filter,
        isLoadMore: false,
        isRefreshing: true, // ✅ Giữ UI + skip cache
      );
    } else {
      // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      // 🟢 LUỒNG 1: Special/Banner - Dùng CustomerProductsCubit
      // ✅ GIỮ filter hiện tại + KHÔNG emit Loading + gọi API mới
      // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      final filter = _createFilterForSpecialOrBanner(0);
      await _customerCubit?.filterProducts(
        request: filter,
        isLoadMore: false,
        isRefreshing: true, // ✅ Giữ UI + skip cache
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _navbarCategoryScrollController.dispose();
    // ✅ KHÔNG close cubit vì nó là global singleton (tồn tại suốt lifecycle app)
    // _cubit.close(); // ❌ Removed - causes cache reset
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Listen cả CategoriesCubit và CampaignsCubit để build merged list
    return MultiBlocListener(
      listeners: [
        BlocListener<CategoriesCubit, CategoriesState>(
          listener: (context, state) {
            if (state is CategoriesLoaded && state.categories.isNotEmpty) {
              setState(() {
                _regularCategoriesFromAPI = state.categories;
              });
              _buildMergedCategories();
            }
          },
        ),
        BlocListener<CampaignsCubit, CampaignsState>(
          listener: (context, state) {
            if (state is BannerCampaignsLoaded && state.campaigns.isNotEmpty) {
              _buildMergedCategories();
            }
          },
        ),
      ],
      // <<<<<<< HEAD
      child: _cubit != null
          ? BlocProvider.value(
              value: _cubit!,
              child: MobileScaffold(
                appBar: NavbarCategoriesMobile(
                  searchController: _searchController,
                  // ✅ ẨN nút lọc cho 4 danh mục đặc biệt (trừ "Khuyến mãi")
                  showFilterButton:
                      _selectedCategory == null ||
                      !(_selectedCategory!.type == CategoryType.special &&
                          [
                            'latest',
                            'best-selling',
                            'featured',
                            'top-rated',
                          ].contains(_selectedCategory!.id)),
                  onFilterPressed: () {
                    // ✅ Sử dụng suppliers đã load từ PUBLIC API
                    FilterMobile.show(
                      context,
                      selectedSortOption: _currentSort,
                      selectedSuppliers: _selectedSuppliers,
                      selectedPriceRange: _selectedPriceRange,
                      availableSuppliers: _availableSuppliers,
                      scrollController: _scrollController,
                      onSortOptionChanged: (sort) {
                        setState(() => _currentSort = sort);
                      },
                      onSuppliersChanged: (suppliers) {
                        setState(() => _selectedSuppliers = suppliers);
                      },
                      onPriceRangeChanged: (priceRange) {
                        setState(() => _selectedPriceRange = priceRange);
                      },
                      onApplyFilters: () {
                        if (_selectedCategory != null) {
                          // ✅ Pass isApplyingFilter=true để hiện skeleton khi apply filter
                          _loadProductsForCategory(
                            _selectedCategory!,
                            isApplyingFilter: true,
                          );
                        }
                      },
                      onResetFilters: _resetFilters,
                    );
                  },
                  onCartPressed: () {
                    // TODO: Navigate to cart
                  },
                  showCategoryScroll: true,
                  categories: _allCategories.map((c) => c.displayName).toList(),
                  selectedCategory: _selectedCategory?.displayName ?? '',
                  onCategorySelected: (categoryName) {
                    final category = _allCategories.firstWhere(
                      (c) => c.displayName == categoryName,
                      orElse: () => _allCategories.first,
                    );
                    _onCategorySelected(category);
                  },
                  categoryScrollController: _navbarCategoryScrollController,
                  cartItemCount: 0,
                  // =======
                  //       child: BlocProvider.value(
                  //         value: _cubit,
                  //         child: MobileScaffold(
                  //           appBar: NavbarCategoriesMobile(
                  //             searchController: _searchController,
                  //             // ✅ ẨN nút lọc cho 4 danh mục đặc biệt (trừ "Khuyến mãi")
                  //             showFilterButton:
                  //                 _selectedCategory == null ||
                  //                 !(_selectedCategory!.type == CategoryType.special &&
                  //                     [
                  //                       'latest',
                  //                       'best-selling',
                  //                       'featured',
                  //                       'top-rated',
                  //                     ].contains(_selectedCategory!.id)),
                  //             onFilterPressed: () {
                  //               // ✅ Sử dụng suppliers đã load từ PUBLIC API
                  //               FilterMobile.show(
                  //                 context,
                  //                 selectedSortOption: _currentSort,
                  //                 selectedSuppliers: _selectedSuppliers,
                  //                 selectedPriceRange: _selectedPriceRange,
                  //                 availableSuppliers: _availableSuppliers,
                  //                 scrollController: _scrollController,
                  //                 onSortOptionChanged: (sort) {
                  //                   setState(() => _currentSort = sort);
                  //                 },
                  //                 onSuppliersChanged: (suppliers) {
                  //                   setState(() => _selectedSuppliers = suppliers);
                  //                 },
                  //                 onPriceRangeChanged: (priceRange) {
                  //                   setState(() => _selectedPriceRange = priceRange);
                  //                 },
                  //                 onApplyFilters: () {
                  //                   if (_selectedCategory != null) {
                  //                     _loadProductsForCategory(_selectedCategory!);
                  //                   }
                  //                 },
                  //                 onResetFilters: _resetFilters,
                  //               );
                  //             },
                  //             onCartPressed: () {
                  //               Navigator.push(
                  //                 context,
                  //                 MaterialPageRoute(builder: (context) => const CheckoutMobile()),
                  //               );
                  //             },
                  //             showCategoryScroll: true,
                  //             categories: _allCategories.map((c) => c.displayName).toList(),
                  //             selectedCategory: _selectedCategory?.displayName ?? '',
                  //             onCategorySelected: (categoryName) {
                  //               final category = _allCategories.firstWhere(
                  //                 (c) => c.displayName == categoryName,
                  //                 orElse: () => _allCategories.first,
                  //               );
                  //               _onCategorySelected(category);
                  //             },
                  //             categoryScrollController: _navbarCategoryScrollController,
                  //             cartItemCount: 0,
                  //           ),

                  //           bottomNavigationBar: BottomNavigationWidget(
                  //             currentIndex: _currentBottomNavIndex,
                  //             onTap: (index) {
                  //               setState(() => _currentBottomNavIndex = index);
                  //             },
                  //           ),

                  //           body: Stack(
                  //             children: [
                  //               Container(
                  //                 color: Colors.white,
                  //                 child: Column(
                  //                   children: [
                  //                     SizedBox(
                  //                       height:
                  //                           MediaQuery.of(context).padding.top +
                  //                           kToolbarHeight +
                  //                           44,
                  //                     ),
                  //                     Expanded(
                  //                       child: CategoriesMobileSection(
                  //                         scrollController: _scrollController,
                  //                         selectedCategory: _selectedCategory,
                  //                         onAddToCart: (product) {
                  //                           // TODO: Add to cart logic
                  //                           debugPrint('🛒 Add to cart: ${product.name}');
                  //                         },
                  //                       ),
                  //                     ),
                  //                   ],
                  // >>>>>>> origin/main
                ),
                bottomNavigationBar: BottomNavigationWidget(
                  currentIndex: _currentBottomNavIndex,
                  onTap: (index) {
                    setState(() => _currentBottomNavIndex = index);
                  },
                ),
                body: Stack(
                  children: [
                    Container(
                      color: Colors.white,
                      child: Column(
                        children: [
                          SizedBox(
                            height:
                                MediaQuery.of(context).padding.top +
                                kToolbarHeight +
                                44,
                          ),
                          Expanded(
                            child: CategoriesMobileSection(
                              scrollController: _scrollController,
                              selectedCategory: _selectedCategory,
                              onAddToCart: (product) {
                                // TODO: Add to cart logic
                                debugPrint('🛒 Add to cart: ${product.name}');
                              },
                              onRefresh:
                                  _onRefresh, // ✅ Pull-to-refresh callback
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Scroll to top button
                    if (_showScrollToTop)
                      Positioned(
                        bottom: 20 + 56 + MediaQuery.of(context).padding.bottom,
                        right: 16,
                        child: AnimatedOpacity(
                          opacity: _showScrollToTop ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color.fromARGB(255, 228, 232, 255),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color.fromARGB(
                                    255,
                                    230,
                                    231,
                                    240,
                                  ).withOpacity(0.1),
                                  blurRadius: 6,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: InkWell(
                              onTap: () {
                                _scrollController.animateTo(
                                  0,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              customBorder: const CircleBorder(),
                              child: Container(
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.expand_less,
                                  color: Color(0xFF263283),
                                  size: 33,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            )
          : const Center(
              child: CircularProgressIndicator(),
            ), // ✅ Fallback nếu _cubit chưa init
    );
  }
}
