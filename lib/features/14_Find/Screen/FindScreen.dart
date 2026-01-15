import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_cubit.dart';
import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_state.dart';
import 'package:green_connect/features/14_Find/widget/FindNavbar.dart';
import 'package:green_connect/features/14_Find/widget/SectionFind.dart';
import 'package:green_connect/features/14_Find/widget/SortProduct.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/core/utils/error_message_extractor.dart';
import 'package:green_connect/data/repositories/elasticsearch/request_response/es_product_filter_request.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_bloc.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_event.dart';

class FindScreen extends StatefulWidget {
  final String? searchQuery;
  final String?
  timestamp; // ✅ Thêm timestamp để force rebuild khi search với keyword giống nhau

  const FindScreen({Key? key, this.searchQuery, this.timestamp})
    : super(key: key);

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> {
  final ScrollController _scrollController = ScrollController();
  late final ElasticsearchSearchCubit _searchCubit;
  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  SortOption _currentSort = SortOption.newest;
  bool _showScrollToTop = false;

  // ✅ Flag để đánh dấu cần scroll lên đầu sau khi load xong
  bool _shouldScrollToTopAfterLoad = false;

  // === FILTER STATE ===
  bool _priceExpanded = true;
  bool _categoryExpanded = true;
  bool _supplierExpanded = true;
  Set<String> _selectedDeliveryTypes = {};
  Set<String> _selectedProductTypes = {};
  String? _selectedPrice;
  Set<String> _selectedMadeIn = {};
  Set<String> _selectedSuppliers = {};
  Set<String> _selectedCategories = {}; // ✅ NEW: Category filter
  final Set<String> _wishlistedIds = {};

  @override
  void initState() {
    super.initState();
    _searchCubit = ElasticsearchSearchCubit();
    _scrollController.addListener(_onScroll);

    // ✅ Reset sidebar selection khi vào trang Find (bỏ màu xanh chọn)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SidebarBloc>().add(const ResetSidebarSelection());
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final screenWidth = MediaQuery.of(context).size.width;
        _searchCubit.setPageSizeFromScreenWidth(screenWidth);

        // ✅ Load initial search với keyword từ widget.searchQuery (source of truth)
        final searchQuery = widget.searchQuery ?? '';
        _searchCubit
            .basicSearch(keyword: searchQuery.isEmpty ? null : searchQuery)
            .then((_) {
              WidgetsBinding.instance.addPostFrameCallback((__) {
                _checkAndLoadMoreIfNeeded();
              });
            });
      }
    });
  }

  /// ✅ Lắng nghe thay đổi search query từ URL (khi user tìm kiếm mới từ search bar)
  @override
  void didUpdateWidget(FindScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ✅ Reload nếu search query HOẶC timestamp thay đổi
    // Timestamp thay đổi = user bấm search với keyword giống nhau
    if (widget.searchQuery != oldWidget.searchQuery ||
        widget.timestamp != oldWidget.timestamp) {
      // ✅ Reset filters và reload search
      setState(() {
        _selectedDeliveryTypes.clear();
        _selectedProductTypes.clear();
        _selectedPrice = null;
        _selectedMadeIn.clear();
        _selectedSuppliers.clear();
        _selectedCategories.clear();
        _shouldScrollToTopAfterLoad = true;
      });

      // ✅ Trigger tìm kiếm mới với keyword từ widget.searchQuery (source of truth)
      final searchQuery = widget.searchQuery ?? '';
      _searchCubit.basicSearch(
        keyword: searchQuery.isEmpty ? null : searchQuery,
      );
    }
  }

  /// ✅ Kiểm tra và tự động load thêm nếu màn hình chưa đầy
  void _checkAndLoadMoreIfNeeded() {
    if (!mounted || !_scrollController.hasClients) return;

    final currentState = _searchCubit.state;
    if (currentState is ElasticsearchSearchLoaded &&
        !currentState.isLoadingMore &&
        currentState.hasNextPage) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.offset;

      print(
        '🔍 [FindScreen] Check load more: maxScroll=$maxScroll, currentScroll=$currentScroll, distance=${maxScroll - currentScroll}',
      );

      // Nếu màn hình chưa đầy hoặc đang ở cuối
      if (maxScroll <= 0 || maxScroll - currentScroll <= 400) {
        print('✅ [FindScreen] Auto load more triggered');
        _searchCubit.advancedSearch(
          filter: currentState.currentFilter,
          isLoadMore: true,
        );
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
    final currentState = _searchCubit.state;
    if (currentState is ElasticsearchSearchLoaded &&
        !currentState.isLoadingMore &&
        currentState.hasNextPage) {
      final distance = maxScroll - currentScroll;
      // ✅ Load khi còn 400px hoặc khi maxScroll <= 0 (màn hình chưa đầy)
      if (maxScroll <= 0 || distance <= 400) {
        print(
          '📜 [FindScreen] Scroll load more: distance=$distance, trigger load',
        );
        _searchCubit.advancedSearch(
          filter: currentState.currentFilter,
          isLoadMore: true,
        );
      }
    }
  }

  // === FILTER CALLBACKS ===
  void _onPriceExpandedChanged(bool expanded) =>
      setState(() => _priceExpanded = expanded);
  void _onCategoryExpandedChanged(bool expanded) =>
      setState(() => _categoryExpanded = expanded);
  void _onSupplierExpandedChanged(bool expanded) =>
      setState(() => _supplierExpanded = expanded);
  void _onDeliveryTypesChanged(Set<String> types) =>
      setState(() => _selectedDeliveryTypes = types);
  void _onProductTypesChanged(Set<String> types) =>
      setState(() => _selectedProductTypes = types);
  void _onPriceChanged(String? price) => setState(() => _selectedPrice = price);
  void _onMadeInChanged(Set<String> madeIn) =>
      setState(() => _selectedMadeIn = madeIn);
  void _onSuppliersChanged(Set<String> suppliers) =>
      setState(() => _selectedSuppliers = suppliers);
  void _onCategoriesChanged(Set<String> categories) =>
      setState(() => _selectedCategories = categories);

  void _onResetFilters() {
    setState(() {
      _selectedDeliveryTypes.clear();
      _selectedProductTypes.clear();
      _selectedPrice = null;
      _selectedMadeIn.clear();
      _selectedSuppliers.clear();
      _selectedCategories.clear();
      _currentSort = SortOption.newest; // ✅ Reset sort về mới nhất
      // ✅ Đánh dấu cần scroll sau khi load xong
      _shouldScrollToTopAfterLoad = true;
    });
    // ✅ Reset về basic search với keyword từ widget.searchQuery (source of truth)
    final searchQuery = widget.searchQuery ?? '';
    _searchCubit.basicSearch(keyword: searchQuery.isEmpty ? null : searchQuery);
  }

  void _applyFilters() {
    setState(() {
      // ✅ Đánh dấu cần scroll sau khi load xong
      _shouldScrollToTopAfterLoad = true;
    });

    // ✅ Build filter request với keyword từ widget.searchQuery (source of truth)
    final searchQuery = widget.searchQuery ?? '';
    final filter = EsProductFilterRequest(
      keyword: searchQuery.isEmpty ? null : searchQuery,
      categoryIds: _selectedCategories.isNotEmpty
          ? _selectedCategories.toList()
          : null,
      supplierIds: _selectedSuppliers.isNotEmpty
          ? _selectedSuppliers.toList()
          : null,
      priceRange: _convertPriceRangeToPriceRange(_selectedPrice),
      sortBy: _convertSortToProductSortType(_currentSort),
    );

    print('🔍 [FindScreen] Apply filters: $filter');
    _searchCubit.advancedSearch(filter: filter);
  }

  /// ✅ Convert UI price range → Backend PriceRange enum
  PriceRange? _convertPriceRangeToPriceRange(String? priceRange) {
    if (priceRange == null) return null;
    switch (priceRange) {
      case 'Tất cả':
        return PriceRange.ALL;
      case 'Dưới 100.000đ':
        return PriceRange.UNDER_100K;
      case '100.000đ - 200.000đ':
        return PriceRange.FROM_100K_TO_200K;
      case '200.000đ - 500.000đ':
        return PriceRange.FROM_200K_TO_500K;
      case '500.000đ - 1.000.000đ':
        return PriceRange.FROM_500K_TO_1M;
      case '1.000.000đ - 3.000.000đ':
        return PriceRange.FROM_1M_TO_3M;
      case 'Trên 3.000.000đ':
        return PriceRange.OVER_3M;
      default:
        return null;
    }
  }

  /// ✅ Convert UI SortOption → Backend ProductSortType enum
  ProductSortType? _convertSortToProductSortType(SortOption sort) {
    switch (sort) {
      case SortOption.priceAsc:
        return ProductSortType.PRICE_ASC;
      case SortOption.priceDesc:
        return ProductSortType.PRICE_DESC;
      case SortOption.nameAsc:
        return ProductSortType.NAME_ASC;
      case SortOption.nameDesc:
        return ProductSortType.NAME_DESC;
      case SortOption.newest:
        return ProductSortType.NEWEST;
      case SortOption.oldest:
        return ProductSortType.OLDEST;
      case SortOption.ratingHigh:
        return ProductSortType.RATING_DESC;
      case SortOption.ratingLow:
        return ProductSortType.RATING_ASC;
    }
  }

  void _onSortChanged(SortOption sort) {
    setState(() => _currentSort = sort);
    // ✅ Apply sort immediately
    _applyFilters();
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
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _searchCubit,
      child: BlocListener<ElasticsearchSearchCubit, ElasticsearchSearchState>(
        // ✅ FIX: Lắng nghe cả load lần đầu VÀ loadMore VÀ restore cache
        listenWhen: (previous, current) {
          // Trường hợp 1: Load lần đầu (Loading → Loaded)
          if (previous is ElasticsearchSearchLoading &&
              current is ElasticsearchSearchLoaded) {
            return true;
          }
          // Trường hợp 2: LoadMore xong (isLoadingMore: true → false)
          if (previous is ElasticsearchSearchLoaded &&
              current is ElasticsearchSearchLoaded &&
              previous.isLoadingMore &&
              !current.isLoadingMore) {
            return true;
          }
          // Trường hợp 3: Restore từ cache (isFromCache = true)
          if (current is ElasticsearchSearchLoaded && current.isFromCache) {
            return true;
          }
          return false;
        },
        listener: (context, state) {
          // ✅ Sau khi load xong, kiểm tra xem màn hình đã đầy chưa
          if (state is ElasticsearchSearchLoaded) {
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
          searchQuery: widget
              .searchQuery, // ✅ Truyền thẳng từ widget prop (source of truth)
          child: Stack(
            children: [
              PageStorage(
                bucket: _pageStorageBucket,
                child: SectionFind(
                  searchQuery:
                      widget.searchQuery ??
                      '', // ✅ Truyền thẳng từ widget prop (source of truth)
                  showCategory: true,
                  currentSort: _currentSort,
                  onSortChanged: _onSortChanged,
                  scrollController: _scrollController,
                  wishlistedProductIds: _wishlistedIds,
                  onWishlistTap: _toggleWishlist,
                  // Pass state & callbacks
                  priceExpanded: _priceExpanded,
                  categoryExpanded: _categoryExpanded,
                  supplierExpanded: _supplierExpanded,
                  selectedDeliveryTypes: _selectedDeliveryTypes,
                  selectedProductTypes: _selectedProductTypes,
                  selectedPrice: _selectedPrice,
                  selectedMadeIn: _selectedMadeIn,
                  selectedSuppliers: _selectedSuppliers,
                  selectedCategories: _selectedCategories,
                  onPriceExpandedChanged: _onPriceExpandedChanged,
                  onCategoryExpandedChanged: _onCategoryExpandedChanged,
                  onSupplierExpandedChanged: _onSupplierExpandedChanged,
                  onDeliveryTypesChanged: _onDeliveryTypesChanged,
                  onProductTypesChanged: _onProductTypesChanged,
                  onPriceChanged: _onPriceChanged,
                  onMadeInChanged: _onMadeInChanged,
                  onSuppliersChanged: _onSuppliersChanged,
                  onCategoriesChanged: _onCategoriesChanged,
                  onResetFilters: _onResetFilters,
                  onApplyFilters: _applyFilters,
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
