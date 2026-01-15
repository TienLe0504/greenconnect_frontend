import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/mobilePlaform/14_find/widget/FindMobileSection.dart';
import 'package:green_connect/features/mobilePlaform/14_find/widget/NavberFindMobile.dart';
import 'package:green_connect/features/mobilePlaform/15_categories/widget/FilterMobile.dart';
import 'package:green_connect/features/mobilePlaform/2_header/mobile_scafold.dart';
import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_cubit.dart';
import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_state.dart';
import 'package:green_connect/data/models/enums/product_sort_type.dart';
import 'package:green_connect/data/models/enums/price_range.dart';
import 'package:green_connect/data/repositories/elasticsearch/request_response/es_product_filter_request.dart'
    as es_filter;
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/category/category_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_bloc.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_event.dart';

class FindScreenMobile extends StatefulWidget {
  final String searchQuery; // Query từ popup

  const FindScreenMobile({Key? key, this.searchQuery = ''}) : super(key: key);

  @override
  State<FindScreenMobile> createState() => _FindScreenMobileState();
}

class _FindScreenMobileState extends State<FindScreenMobile> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // ✅ Filter state giống web
  ProductSortType _currentSort = ProductSortType.NEWEST;
  PriceRange? _selectedPriceRange;
  Set<String> _selectedSuppliers = {};
  Set<String> _selectedCategories = {}; // ✅ Multi-select categories cho Find

  // ✅ Categories và Suppliers từ API
  List<CategoryModel> _categories = [];
  List<SupplierModel> _availableSuppliers = [];

  // ✅ Sử dụng ElasticsearchSearchCubit
  late final ElasticsearchSearchCubit _searchCubit;

  @override
  void initState() {
    super.initState();

    // ✅ Reset sidebar selection khi vào trang Find (bỏ màu xanh chọn)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SidebarBloc>().add(const ResetSidebarSelection());
      }
    });

    // Set search query từ popup
    _searchController.text = widget.searchQuery;

    // ✅ Khởi tạo ElasticsearchSearchCubit với page size 20 (6 initial + load more)
    _searchCubit = ElasticsearchSearchCubit();

    // Load categories và suppliers
    _loadCategories();
    _loadSuppliers();

    // ✅ Load products sau khi build xong
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // Set page size dựa trên screen width
        final screenWidth = MediaQuery.of(context).size.width;
        _searchCubit.setPageSizeFromScreenWidth(screenWidth);

        // Load products với keyword
        _loadProducts();
      }
    });

    // ✅ Scroll listener để load more
    _scrollController.addListener(_onScroll);
  }

  // ✅ Load categories từ API
  void _loadCategories() async {
    try {
      context.read<CategoriesCubit>().loadActiveCategories();

      // Listen to state changes
      final subscription = context.read<CategoriesCubit>().stream.listen((
        state,
      ) {
        if (mounted && state is CategoriesLoaded) {
          setState(() {
            _categories = state.categories;
          });
        }
      });

      // Cancel subscription when done
      Future.delayed(const Duration(seconds: 1), () => subscription.cancel());
    } catch (e) {
      debugPrint('❌ Load categories error: $e');
    }
  }

  // ✅ Load suppliers từ PUBLIC API
  void _loadSuppliers() async {
    try {
      final suppliers = await context
          .read<SuppliersCubit>()
          .getAllSuppliersPublic();

      if (mounted) {
        setState(() {
          _availableSuppliers = suppliers;
        });
      }
    } catch (e) {
      debugPrint('❌ Load suppliers error: $e');
    }
  }

  // ✅ Load products với advanced search
  void _loadProducts() {
    // Convert enums to ES enums
    final esPriceRange = _selectedPriceRange != null
        ? es_filter.PriceRange.values.firstWhere(
            (e) => e.name == _selectedPriceRange!.name,
            orElse: () => es_filter.PriceRange.ALL,
          )
        : null;

    final esSortType = es_filter.ProductSortType.values.firstWhere(
      (e) => e.name == _currentSort.name,
      orElse: () => es_filter.ProductSortType.NEWEST,
    );

    final filter = es_filter.EsProductFilterRequest(
      keyword: widget.searchQuery.isNotEmpty ? widget.searchQuery : null,
      categoryIds: _selectedCategories.toList(),
      supplierIds: _selectedSuppliers.toList(),
      priceRange: esPriceRange,
      sortBy: esSortType,
    );

    _searchCubit.advancedSearch(filter: filter, isLoadMore: false);
  }

  // ✅ Scroll listener để load more
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      final state = _searchCubit.state;
      if (state is ElasticsearchSearchLoaded &&
          state.hasNextPage &&
          !state.isLoadingMore) {
        // Convert enums to ES enums
        final esPriceRange = _selectedPriceRange != null
            ? es_filter.PriceRange.values.firstWhere(
                (e) => e.name == _selectedPriceRange!.name,
                orElse: () => es_filter.PriceRange.ALL,
              )
            : null;

        final esSortType = es_filter.ProductSortType.values.firstWhere(
          (e) => e.name == _currentSort.name,
          orElse: () => es_filter.ProductSortType.NEWEST,
        );

        final filter = es_filter.EsProductFilterRequest(
          keyword: widget.searchQuery.isNotEmpty ? widget.searchQuery : null,
          categoryIds: _selectedCategories.toList(),
          supplierIds: _selectedSuppliers.toList(),
          priceRange: esPriceRange,
          sortBy: esSortType,
        );

        _searchCubit.advancedSearch(filter: filter, isLoadMore: true);
      }
    }
  }

  /// 🔄 Pull-to-Refresh: Reload search results
  Future<void> _onRefresh() async {
    print('🔄 [FindScreenMobile] Pull-to-refresh triggered');

    try {
      // ✅ Reload categories và suppliers
      _loadCategories();
      _loadSuppliers();

      // ✅ Reload search results với filter hiện tại
      _loadProducts();

      print('✅ [FindScreenMobile] Refresh completed successfully');
    } catch (e) {
      print('❌ [FindScreenMobile] Error during refresh: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _searchCubit,
      child: MobileScaffold(
        appBar: NavbarFindMobile(
          searchController: _searchController,
          searchQuery: widget.searchQuery,
          onBackPressed: () {
            Navigator.of(context).pop(); // Quay về trang trước
          },
          onFilterPressed: () {
            FilterMobile.show(
              context,
              selectedSortOption: _currentSort,
              selectedSuppliers: _selectedSuppliers,
              selectedPriceRange: _selectedPriceRange,
              availableSuppliers: _availableSuppliers,
              selectedCategory: null, // Find không dùng single category
              selectedCategories: _selectedCategories, // ✅ Multi-select
              availableCategories: _categories, // ✅ Danh sách categories
              showCategoryFilter: true, // ✅ Hiển thị category filter
              scrollController: _scrollController,
              onSortOptionChanged: (value) {
                setState(() => _currentSort = value);
              },
              onSuppliersChanged: (value) {
                setState(() => _selectedSuppliers = value);
              },
              onPriceRangeChanged: (value) {
                setState(() => _selectedPriceRange = value);
              },
              onCategoriesChanged: (value) {
                // ✅ NEW callback
                setState(() => _selectedCategories = value);
              },
              onApplyFilters: () {
                _loadProducts();
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                );
              },
              onResetFilters: () {
                setState(() {
                  _currentSort = ProductSortType.NEWEST;
                  _selectedSuppliers.clear();
                  _selectedPriceRange = null;
                  _selectedCategories.clear();
                });
                _loadProducts();
              },
            );
          },
        ),
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          color: const Color(0xFF263283),
          backgroundColor: Colors.white,
          strokeWidth: 2.5,
          child: FindMobileSection(
            scrollController: _scrollController,
            searchQuery: widget.searchQuery,
          ),
        ),
      ),
    );
  }
}
