// lib/features/14_Campaigns&DetailProduct/screen/CampaignsScreen.dart
// ✅ REFACTORED: Universal Product Filter Page - Supports ALL filter types
// Nhận params từ constructor (giống CategoriesScreen) và sử dụng CampaignProductCubit với cache

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/14_Find/widget/FindNavbar.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/widget/SectionCampaign.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/widget/SortProductCampaign.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/cubit/campaign_product_cubit.dart';
import 'package:green_connect/features/14_Campaigns&DetailProduct/cubit/campaign_product_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/filter_products_request.dart';
import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/suppliers_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';
import 'package:green_connect/BLoCPattern/core/utils/error_message_extractor.dart';

/// 🎯 Universal Product Filter Screen - Handles ALL product listing scenarios:
/// - isNew=true → Latest Products (sort hidden)
/// - isBestSeller=true → Best Selling (sort hidden)
/// - isOnSale=true → Flash Sale (sort shown)
/// - isFeatured=true → Featured (sort hidden)
/// - isHighRating=true → Top Rated (sort hidden)
/// - slug=<campaign-slug> → Campaign Products (sort shown)
class CampaignsScreen extends StatefulWidget {
  final String? title;
  final bool? isNew;
  final bool? isBestSeller;
  final bool? isOnSale;
  final bool? isFeatured;
  final bool? isHighRating;
  final String? campaignSlug;

  const CampaignsScreen({
    Key? key,
    this.title,
    this.isNew,
    this.isBestSeller,
    this.isOnSale,
    this.isFeatured,
    this.isHighRating,
    this.campaignSlug,
  }) : super(key: key);

  @override
  State<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends State<CampaignsScreen> {
  late String _title;
  final ScrollController _scrollController = ScrollController();
  late final SuppliersCubit _suppliersCubit;
  late final CategoriesRepository _categoriesRepo;
  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  // ✅ Global cubit - sẽ được khởi tạo trong didChangeDependencies
  CampaignProductCubit? _cubit;

  SortOptionCampaign _currentSort = SortOptionCampaign.newest;
  bool _showScrollToTop = false;
  bool _shouldScrollToTopAfterLoad = false;

  List<SupplierModel> _availableSuppliers = [];
  List<CategoryModel> _availableCategories = [];

  // ✅ Flag để đánh dấu đã load suppliers/categories (tránh load lại)
  bool _suppliersLoaded = false;
  bool _categoriesLoaded = false;

  // Filter state
  bool _showCategory = true;
  bool _showSort = true;
  bool _priceExpanded = true;
  bool _categoryExpanded = true;
  bool _supplierExpanded = true;
  String? _selectedPrice;
  Set<String> _selectedCategories = {};
  Set<String> _selectedSuppliers = {};

  @override
  void initState() {
    super.initState();
    _title = widget.title ?? 'Sản phẩm';
    _suppliersCubit = SuppliersCubit(repository: SuppliersRepositoryImpl());
    _categoriesRepo = CategoriesRepositoryImpl(
      apiClient: ApiClient(),
      cacheManager: CacheManager(),
      authCache: AuthCacheService(),
    );
    _scrollController.addListener(_onScroll);

    // ✅ Determine UI config (show/hide sort) dựa trên widget props
    _determineUIConfig();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ✅ Khởi tạo global cubit (chỉ lần đầu)
    if (_cubit == null) {
      _cubit = context.read<CampaignProductCubit>();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _cubit != null) {
          final screenWidth = MediaQuery.of(context).size.width;
          _cubit!.setPageSizeFromScreenWidth(screenWidth);

          // ✅ Load suppliers cho dropdown filter (chỉ lần đầu)
          _loadSuppliers();

          // ✅ Load categories cho dropdown filter (chỉ lần đầu)
          _loadCategories();

          // ✅ Load sản phẩm với filter ban đầu
          final initialFilter = _buildFilterRequest();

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

  /// ✅ Determine UI config (sort visibility) dựa trên campaign type
  void _determineUIConfig() {
    if (widget.isNew == true) {
      _showSort = false;
    } else if (widget.isBestSeller == true) {
      _showSort = false;
    } else if (widget.isOnSale == true) {
      _showSort = true;
    } else if (widget.isFeatured == true) {
      _showSort = false;
    } else if (widget.isHighRating == true) {
      _showSort = false;
    } else if (widget.campaignSlug != null && widget.campaignSlug!.isNotEmpty) {
      _showSort = true;
    } else {
      _showSort = true;
    }
  }

  // ✅ Load suppliers từ API (sử dụng endpoint PUBLIC) - chỉ load 1 lần
  Future<void> _loadSuppliers() async {
    if (_suppliersLoaded) return; // ✅ Đã load rồi thì không load lại

    try {
      print('📦 [CampaignsScreen] Loading suppliers from PUBLIC API...');

      // ✅ Gọi hàm PUBLIC - không cần token
      final suppliers = await _suppliersCubit.getAllSuppliersPublic();

      if (mounted) {
        setState(() {
          _availableSuppliers = suppliers;
          _suppliersLoaded = true;
          print('✅ [CampaignsScreen] Loaded ${suppliers.length} suppliers');
        });
      }
    } catch (e) {
      print('⚠️ [CampaignsScreen] Error loading suppliers: $e');
      // Không hiển thị error cho user vì đây chỉ là filter dropdown
    }
  }

  // ✅ Load categories từ API - chỉ load 1 lần
  Future<void> _loadCategories() async {
    if (_categoriesLoaded) return; // ✅ Đã load rồi thì không load lại

    try {
      print('📦 [CampaignsScreen] Loading categories from API...');

      final categories = await _categoriesRepo.getActiveCategories(
        onDataReceived: (data, {required bool isFromCache}) {
          if (mounted) {
            setState(() {
              _availableCategories = data;
              _categoriesLoaded = true;
            });
          }
        },
      );
      if (mounted) {
        setState(() {
          _availableCategories = categories;
          _categoriesLoaded = true;
          print('✅ [CampaignsScreen] Loaded ${categories.length} categories');
        });
      }
    } catch (e) {
      print('⚠️ [CampaignsScreen] Error loading categories: $e');
    }
  }

  void _checkAndLoadMoreIfNeeded() {
    if (!mounted || !_scrollController.hasClients || _cubit == null) return;

    final currentState = _cubit!.state;
    if (currentState is CampaignProductLoaded &&
        currentState.hasNextPage &&
        !currentState.isLoadingMore) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.offset;

      if (maxScroll <= 0 || maxScroll - currentScroll <= 400) {
        _loadMoreProducts();
      }
    }
  }

  // ✅ Load more products using CampaignProductCubit
  void _loadMoreProducts() {
    if (_cubit == null) return;

    final currentState = _cubit!.state;
    if (currentState is! CampaignProductLoaded) return;
    if (!currentState.hasNextPage) return;
    if (currentState.isLoadingMore) return;

    print('📄 [CampaignsScreen] Loading more products...');
    // ✅ Truyền filter từ UI (widget params + UI state) để đảm bảo key đồng bộ
    final currentFilter = _buildFilterRequest();
    _cubit!.fetchProducts(filter: currentFilter, isLoadMore: true);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    if (_shouldScrollToTopAfterLoad &&
        !_scrollController.position.isScrollingNotifier.value) {
      _shouldScrollToTopAfterLoad = false;
      _scrollController.jumpTo(0);
      return;
    }

    if (currentScroll > 300 && !_showScrollToTop) {
      setState(() => _showScrollToTop = true);
    } else if (currentScroll <= 300 && _showScrollToTop) {
      setState(() => _showScrollToTop = false);
    }

    // ✅ Auto load more when scrolling near bottom
    if (_cubit != null) {
      final currentState = _cubit!.state;
      if (currentState is CampaignProductLoaded && currentState.hasNextPage) {
        final distance = maxScroll - currentScroll;
        if (maxScroll <= 0 || distance <= 400) {
          _loadMoreProducts();
        }
      }
    }
  }

  void _onPriceExpandedChanged(bool expanded) =>
      setState(() => _priceExpanded = expanded);
  void _onCategoryExpandedChanged(bool expanded) =>
      setState(() => _categoryExpanded = expanded);
  void _onSupplierExpandedChanged(bool expanded) =>
      setState(() => _supplierExpanded = expanded);
  void _onPriceChanged(String? price) => setState(() => _selectedPrice = price);
  void _onCategoriesChanged(Set<String> categories) =>
      setState(() => _selectedCategories = categories);
  void _onSuppliersChanged(Set<String> suppliers) =>
      setState(() => _selectedSuppliers = suppliers);

  void _onResetFilters() {
    if (_cubit == null) return;

    // ✅ Reset tất cả filter phụ về mặc định
    setState(() {
      _selectedPrice = null;
      _selectedCategories.clear();
      _selectedSuppliers.clear();
      _currentSort = SortOptionCampaign.newest;
      _shouldScrollToTopAfterLoad = true;
    });

    // ✅ Tạo filter CHỈ với thông tin danh mục từ URL + sort NEWEST
    // KHÔNG có filter phụ (price, category, supplier)
    final resetFilter = FilterProductsRequest(
      priceRange: null, // Reset
      categoryIds: null, // Reset
      supplierIds: null, // Reset
      sortBy: 'NEWEST', // Reset về mặc định
      // ✅ GIỮ NGUYÊN thông tin danh mục từ URL
      campaignSlug: widget.campaignSlug,
      isNew: widget.isNew == true ? true : null,
      isBestSeller: widget.isBestSeller == true ? true : null,
      isOnSale: widget.isOnSale == true ? true : null,
      isFeatured: widget.isFeatured == true ? true : null,
      isHighRating: widget.isHighRating == true ? true : null,
    );

    print(
      '🔄 [CampaignsScreen] Reset filters -> Key sẽ là: ${widget.isNew == true
          ? "isNew"
          : widget.isBestSeller == true
          ? "isBestSeller"
          : widget.campaignSlug ?? "normal"}|sort:NEWEST',
    );

    // ✅ Gọi fetchProducts với filter đã reset
    // Cubit sẽ tạo key mới (vd: "isNew|sort:NEWEST") và check cache
    _cubit!.fetchProducts(filter: resetFilter);

    // ✅ Scroll lên đầu
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  // ✅ Build filter request with all current selections
  FilterProductsRequest _buildFilterRequest() {
    // Parse price range to enum value
    String? priceRangeValue;
    if (_selectedPrice != null && _selectedPrice != 'Tất cả') {
      if (_selectedPrice == 'Dưới 100.000đ') {
        priceRangeValue = 'UNDER_100K';
      } else if (_selectedPrice == '100.000đ - 200.000đ') {
        priceRangeValue = 'FROM_100K_TO_200K';
      } else if (_selectedPrice == '200.000đ - 500.000đ') {
        priceRangeValue = 'FROM_200K_TO_500K';
      } else if (_selectedPrice == '500.000đ - 1.000.000đ') {
        priceRangeValue = 'FROM_500K_TO_1M';
      } else if (_selectedPrice == '1.000.000đ - 3.000.000đ') {
        priceRangeValue = 'FROM_1M_TO_3M';
      } else if (_selectedPrice == 'Trên 3.000.000đ') {
        priceRangeValue = 'OVER_3M';
      }
    }

    // ✅ Convert SortOptionCampaign to backend enum value
    String? sortByValue;
    switch (_currentSort) {
      case SortOptionCampaign.priceAsc:
        sortByValue = 'PRICE_ASC';
        break;
      case SortOptionCampaign.priceDesc:
        sortByValue = 'PRICE_DESC';
        break;
      case SortOptionCampaign.nameAsc:
        sortByValue = 'NAME_ASC';
        break;
      case SortOptionCampaign.nameDesc:
        sortByValue = 'NAME_DESC';
        break;
      case SortOptionCampaign.newest:
        sortByValue = 'NEWEST';
        break;
      case SortOptionCampaign.oldest:
        sortByValue = 'OLDEST';
        break;
      case SortOptionCampaign.ratingHigh:
        sortByValue = 'RATING_DESC';
        break;
      case SortOptionCampaign.ratingLow:
        sortByValue = 'RATING_ASC';
        break;
    }

    return FilterProductsRequest(
      priceRange: priceRangeValue,
      categoryIds: _selectedCategories.isNotEmpty
          ? _selectedCategories.toList()
          : null,
      supplierIds: _selectedSuppliers.isNotEmpty
          ? _selectedSuppliers.toList()
          : null,
      sortBy: sortByValue,
      // ✅ CRITICAL: Lấy từ widget props (không parse lại từ URL)
      campaignSlug: widget.campaignSlug,
      isNew: widget.isNew == true ? true : null,
      isBestSeller: widget.isBestSeller == true ? true : null,
      isOnSale: widget.isOnSale == true ? true : null,
      isFeatured: widget.isFeatured == true ? true : null,
      isHighRating: widget.isHighRating == true ? true : null,
    );
  }

  // ✅ Apply filters and reload products
  void _applyFilters() {
    if (_cubit == null) return;

    setState(() {
      // ✅ Đánh dấu cần scroll sau khi load xong
      _shouldScrollToTopAfterLoad = true;
    });

    // ✅ Tạo filter request mới
    final newFilter = _buildFilterRequest();

    _cubit!.applyFilter(newFilter);
  }

  void _onSortChanged(SortOptionCampaign sort) {
    if (_cubit == null) return;
    setState(() => _currentSort = sort);
    // ✅ Truyền filter từ UI để Cubit tạo key chính xác
    final baseFilter = _buildFilterRequest();
    _cubit!.changeSortType(_sortOptionToString(sort), baseFilter);
  }

  // ✅ Convert SortOptionCampaign to String for cubit
  String _sortOptionToString(SortOptionCampaign sort) {
    switch (sort) {
      case SortOptionCampaign.priceAsc:
        return 'PRICE_ASC';
      case SortOptionCampaign.priceDesc:
        return 'PRICE_DESC';
      case SortOptionCampaign.nameAsc:
        return 'NAME_ASC';
      case SortOptionCampaign.nameDesc:
        return 'NAME_DESC';
      case SortOptionCampaign.newest:
        return 'NEWEST';
      case SortOptionCampaign.oldest:
        return 'OLDEST';
      case SortOptionCampaign.ratingHigh:
        return 'RATING_DESC';
      case SortOptionCampaign.ratingLow:
        return 'RATING_ASC';
    }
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
  void didUpdateWidget(CampaignsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ✅ KIỂM TRA SỰ THAY ĐỔI URL (PARAMS)
    // Nếu URL thay đổi -> Buộc phải gọi lại API/Cache với Key mới
    final paramsChanged =
        oldWidget.isNew != widget.isNew ||
        oldWidget.isBestSeller != widget.isBestSeller ||
        oldWidget.isOnSale != widget.isOnSale ||
        oldWidget.isFeatured != widget.isFeatured ||
        oldWidget.isHighRating != widget.isHighRating ||
        oldWidget.campaignSlug != widget.campaignSlug ||
        oldWidget.title != widget.title;

    if (paramsChanged && _cubit != null) {
      print(
        '🔄 [CampaignsScreen] URL Params Changed -> Reloading with new key',
      );

      // 1. Update title
      _title = widget.title ?? 'Sản phẩm';

      // 2. Reset UI cục bộ khi chuyển danh mục chính
      setState(() {
        // Reset sort về mặc định khi đổi campaign
        _currentSort = SortOptionCampaign.newest;
        _selectedCategories.clear();
        _selectedSuppliers.clear();
        _selectedPrice = null;
        // Cập nhật lại việc hiện/ẩn nút sort
        _determineUIConfig();
      });

      // 3. TẠO FILTER MỚI TỪ URL MỚI (widget params đã được cập nhật)
      final newFilter = _buildFilterRequest();

      // 4. GỌI CUBIT: Cubit sẽ tự generate key từ newFilter -> Check Cache -> Emit
      _cubit!.fetchProducts(filter: newFilter);

      // 5. Scroll lên đầu
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _suppliersCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Dùng global cubit từ context, không cần BlocProvider.value
    return BlocListener<CampaignProductCubit, CampaignProductState>(
      // ✅ Lắng nghe cả load lần đầu VÀ loadMore VÀ restore cache
      listenWhen: (previous, current) {
        // Trường hợp 1: Load lần đầu (Loading → Loaded)
        if (previous is CampaignProductLoading &&
            current is CampaignProductLoaded) {
          return true;
        }
        // Trường hợp 2: LoadMore xong (isLoadingMore: true → false)
        if (previous is CampaignProductLoaded &&
            current is CampaignProductLoaded &&
            previous.isLoadingMore &&
            !current.isLoadingMore) {
          return true;
        }
        // Trường hợp 3: Restore từ cache (isFromCache = true)
        if (current is CampaignProductLoaded && current.isFromCache) {
          return true;
        }
        return false;
      },
      listener: (context, state) {
        // ✅ Sau khi load xong, kiểm tra xem màn hình đã đầy chưa
        if (state is CampaignProductLoaded) {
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
        searchQuery: null,
        child: Stack(
          children: [
            PageStorage(
              bucket: _pageStorageBucket,
              child: BlocBuilder<CampaignProductCubit, CampaignProductState>(
                builder: (context, state) {
                  // ✅ Lấy wishlist IDs từ FavoritesCubit
                  final favoritesCubit = context.read<FavoritesCubit>();
                  final favoritesState = favoritesCubit.state;
                  final wishlistedIds = favoritesState is FavoritesLoaded
                      ? favoritesState.favoriteProductIds
                      : <String>{};

                  // ✅ LUÔN HIỂN THỊ SectionCampaign (filter UI)
                  // Phần skeleton loading CHỈ hiện trong SectionProductCampaign
                  return SectionCampaign(
                    title: _title,
                    currentSort: _currentSort,
                    onSortChanged: _onSortChanged,
                    scrollController: _scrollController,
                    wishlistedProductIds: wishlistedIds,
                    onWishlistTap: _toggleWishlist,
                    showCategory: _showCategory,
                    showSort: _showSort,
                    totalCount: state is CampaignProductLoaded
                        ? state.totalElements
                        : 0,
                    priceExpanded: _priceExpanded,
                    categoryExpanded: _categoryExpanded,
                    supplierExpanded: _supplierExpanded,
                    selectedDeliveryTypes: const {},
                    selectedProductTypes: const {},
                    selectedPrice: _selectedPrice,
                    selectedCategories: _selectedCategories,
                    selectedSuppliers: _selectedSuppliers,
                    availableCategories: _availableCategories,
                    availableSuppliers: _availableSuppliers,
                    onPriceExpandedChanged: _onPriceExpandedChanged,
                    onCategoryExpandedChanged: _onCategoryExpandedChanged,
                    onSupplierExpandedChanged: _onSupplierExpandedChanged,
                    onDeliveryTypesChanged: (_) {},
                    onProductTypesChanged: (_) {},
                    onPriceChanged: _onPriceChanged,
                    onCategoriesChanged: _onCategoriesChanged,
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

class _ScrollToTopButtonState extends State<_ScrollToTopButton> {
  bool _isHovered = false;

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
