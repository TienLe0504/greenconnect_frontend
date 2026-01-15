// // lib/features/14_Campaigns&DetailProduct/screen/CampaignsScreen.dart
// // ✅ REFACTORED: Universal Product Filter Page - Supports ALL filter types

// import 'package:flutter/material.dart';
// import 'package:flutter/scheduler.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:green_connect/features/14_Find/widget/FindNavbar.dart';
// import 'package:green_connect/features/14_Campaigns&DetailProduct/widget/SectionCampaign.dart';
// import 'package:green_connect/features/14_Campaigns&DetailProduct/widget/SortProductCampaign.dart';
// import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_cubit.dart';
// import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_state.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/filter_products_request.dart';
// import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_cubit.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository_impl.dart';
// import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
// import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
// import 'package:green_connect/BLoCPattern/core/cache/services/auth_cache_service.dart';

// /// 🎯 Universal Product Filter Screen - Handles ALL product listing scenarios:
// ///
// /// **5 Special Categories from Home:**
// /// - isNew=true → Latest Products
// /// - isBestSeller=true → Best Selling Products
// /// - isOnSale=true → Flash Sale Products
// /// - isFeatured=true → Featured Products
// /// - isHighRating=true → Top Rated Products
// ///
// /// **Campaign Products from Banner:**
// /// - slug=<campaign-slug> → Products from specific campaign
// ///
// /// **Features:**
// /// - ✅ Conditional Sort Widget (hidden for Latest, Best-Selling, Featured, Top-Rated)
// /// - ✅ Full Filter Support (Price, Category, Supplier)
// /// - ✅ Load More Pagination
// /// - ✅ SWR Pattern for caching
// class CampaignsScreen extends StatefulWidget {
//   const CampaignsScreen({Key? key}) : super(key: key);

//   @override
//   State<CampaignsScreen> createState() => _CampaignsScreenState();
// }

// class _CampaignsScreenState extends State<CampaignsScreen> {
//   // ============================================
//   // STATE VARIABLES
//   // ============================================
//   String _title = 'Sản phẩm'; // ✅ Khởi tạo giá trị mặc định
//   String _productType = 'filter-generic'; // ✅ Khởi tạo giá trị mặc định

//   final ScrollController _scrollController = ScrollController();
//   late final SuppliersCubit _suppliersCubit;
//   late final CategoriesRepository _categoriesRepo;
//   final PageStorageBucket _pageStorageBucket = PageStorageBucket();

//   SortOptionCampaign _currentSort = SortOptionCampaign.newest;
//   bool _showScrollToTop = false;
//   bool _shouldScrollToTopAfterLoad = false;

//   List<SupplierModel> _availableSuppliers = [];
//   List<CategoryModel> _availableCategories = [];

//   // ============================================
//   // FILTER STATE
//   // ============================================
//   bool _showCategory = true; // Show category filter
//   bool _showSort = true; // Show sort dropdown - CONDITIONAL
//   bool _priceExpanded = true;
//   bool _categoryExpanded = true;
//   bool _supplierExpanded = true;
//   String? _selectedPrice;
//   Set<String> _selectedCategories = {};
//   Set<String> _selectedSuppliers = {};

//   // ============================================
//   // QUERY PARAMETERS (from URL)
//   // ============================================
//   bool? _isNew;
//   bool? _isBestSeller;
//   bool? _isOnSale;
//   bool? _isFeatured;
//   bool? _isHighRating;
//   String? _campaignSlug;

//   @override
//   void initState() {
//     super.initState();
//     _suppliersCubit = context.read<SuppliersCubit>();
//     _categoriesRepo = CategoriesRepositoryImpl(
//       apiClient: ApiClient(),
//       cacheManager: CacheManager(),
//       authCache: AuthCacheService(),
//     );
//     _scrollController.addListener(_onScroll);

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted) {
//         _parseQueryParams();
//         _determineProductTypeAndTitle();
//         _loadSuppliers();
//         _loadCategories();
//         _loadInitialProducts();
//       }
//     });
//   }

//   // ✅ Listen for URL changes when navigating within same route
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();

//     // Parse current URL params
//     final uri = GoRouterState.of(context).uri;
//     final params = uri.queryParameters;

//     // Check if URL params changed
//     final newIsNew = params['isNew'] == 'true';
//     final newIsBestSeller = params['isBestSeller'] == 'true';
//     final newIsOnSale = params['isOnSale'] == 'true';
//     final newIsFeatured = params['isFeatured'] == 'true';
//     final newIsHighRating = params['isHighRating'] == 'true';
//     final newSlug = params['slug'];

//     // Detect changes (skip on first build)
//     if (_isNew != null &&
//         (newIsNew != _isNew ||
//             newIsBestSeller != _isBestSeller ||
//             newIsOnSale != _isOnSale ||
//             newIsFeatured != _isFeatured ||
//             newIsHighRating != _isHighRating ||
//             newSlug != _campaignSlug)) {
//       print('🔄 [CampaignsScreen] URL params changed, reloading...');

//       // Reset filters
//       setState(() {
//         _selectedPrice = null;
//         _selectedCategories = {};
//         _selectedSuppliers = {};
//       });

//       // Re-parse and reload
//       _parseQueryParams();
//       _determineProductTypeAndTitle();
//       _loadInitialProducts();
//     }
//   }

//   // ============================================
//   // PARSE QUERY PARAMETERS FROM URL
//   // ============================================
//   void _parseQueryParams() {
//     final uri = GoRouterState.of(context).uri;
//     final params = uri.queryParameters;

//     _title = params['title'] ?? 'Sản phẩm';
//     _isNew = params['isNew'] == 'true';
//     _isBestSeller = params['isBestSeller'] == 'true';
//     _isOnSale = params['isOnSale'] == 'true';
//     _isFeatured = params['isFeatured'] == 'true';
//     _isHighRating = params['isHighRating'] == 'true';
//     _campaignSlug = params['slug'];

//     print('📋 [CampaignsScreen] Parsed params:');
//     print('   title: $_title');
//     print('   isNew: $_isNew');
//     print('   isBestSeller: $_isBestSeller');
//     print('   isOnSale: $_isOnSale');
//     print('   isFeatured: $_isFeatured');
//     print('   isHighRating: $_isHighRating');
//     print('   slug: $_campaignSlug');
//   }

//   // ============================================
//   // DETERMINE PRODUCT TYPE & CONFIGURE UI
//   // ============================================
//   void _determineProductTypeAndTitle() {
//     if (_isNew == true) {
//       _productType = 'latest';
//       _showSort = false; // ❌ Hide sort for Latest
//     } else if (_isBestSeller == true) {
//       _productType = 'best-selling';
//       _showSort = false; // ❌ Hide sort for Best-Selling
//     } else if (_isOnSale == true) {
//       _productType = 'flash-sale';
//       _showSort = true; // ✅ Show sort for Flash Sale
//     } else if (_isFeatured == true) {
//       _productType = 'featured';
//       _showSort = false; // ❌ Hide sort for Featured
//     } else if (_isHighRating == true) {
//       _productType = 'top-rated-reviews';
//       _showSort = false; // ❌ Hide sort for Top-Rated
//     } else if (_campaignSlug != null && _campaignSlug!.isNotEmpty) {
//       _productType = 'filter-campaign-$_campaignSlug';
//       _showSort = true; // ✅ Show sort for Campaign
//     } else {
//       _productType = 'filter-generic';
//       _showSort = true; // ✅ Show sort for generic filter
//     }

//     print(
//       '🎯 [CampaignsScreen] Product Type: $_productType, Show Sort: $_showSort',
//     );
//   }

//   // ============================================
//   // LOAD SUPPLIERS & CATEGORIES
//   // ============================================
//   Future<void> _loadSuppliers() async {
//     try {
//       final suppliers = await _suppliersCubit.getAllSuppliersPublic();
//       if (mounted) {
//         setState(() {
//           _availableSuppliers = suppliers;
//         });
//       }
//     } catch (e) {
//       debugPrint('⚠️ [CampaignsScreen] Error loading suppliers: $e');
//     }
//   }

//   Future<void> _loadCategories() async {
//     try {
//       final categories = await _categoriesRepo.getActiveCategories(
//         onDataReceived: (data, {required bool isFromCache}) {
//           if (mounted) {
//             setState(() {
//               _availableCategories = data;
//             });
//           }
//         },
//       );
//       if (mounted) {
//         setState(() {
//           _availableCategories = categories;
//         });
//       }
//     } catch (e) {
//       debugPrint('⚠️ [CampaignsScreen] Error loading categories: $e');
//     }
//   }

//   // ============================================
//   // LOAD INITIAL PRODUCTS
//   // ============================================
//   Future<void> _loadInitialProducts() async {
//     final cubit = context.read<CustomerProductsCubit>();

//     if (_isNew == true) {
//       cubit.loadLatestProducts(page: 0, size: 20);
//     } else if (_isBestSeller == true) {
//       cubit.loadBestSellingProducts(page: 0, size: 20);
//     } else if (_isOnSale == true) {
//       cubit.loadFlashSaleProducts(page: 0, size: 20);
//     } else if (_isFeatured == true) {
//       cubit.loadFeaturedProducts(page: 0, size: 20);
//     } else if (_isHighRating == true) {
//       cubit.loadTopRatedWithReviewsProducts(page: 0, size: 20);
//     } else {
//       // Campaign or generic filter
//       final filter = _buildFilterRequest(page: 0);
//       cubit.filterProducts(request: filter);
//     }
//   }

//   // ============================================
//   // BUILD FILTER REQUEST
//   // ============================================
//   FilterProductsRequest _buildFilterRequest({required int page}) {
//     // Parse price range to enum value
//     String? priceRangeValue;
//     if (_selectedPrice != null && _selectedPrice != 'Tất cả') {
//       if (_selectedPrice == 'Dưới 100.000đ') {
//         priceRangeValue = 'UNDER_100K';
//       } else if (_selectedPrice == '100.000đ - 200.000đ') {
//         priceRangeValue = 'FROM_100K_TO_200K';
//       } else if (_selectedPrice == '200.000đ - 500.000đ') {
//         priceRangeValue = 'FROM_200K_TO_500K';
//       } else if (_selectedPrice == '500.000đ - 1.000.000đ') {
//         priceRangeValue = 'FROM_500K_TO_1M';
//       } else if (_selectedPrice == '1.000.000đ - 3.000.000đ') {
//         priceRangeValue = 'FROM_1M_TO_3M';
//       } else if (_selectedPrice == 'Trên 3.000.000đ') {
//         priceRangeValue = 'OVER_3M'; // ✅ Backend enum value
//       }
//     }

//     // Convert SortOptionCampaign to backend enum value
//     String? sortByValue;
//     if (_showSort) {
//       switch (_currentSort) {
//         case SortOptionCampaign.priceAsc:
//           sortByValue = 'PRICE_ASC';
//           break;
//         case SortOptionCampaign.priceDesc:
//           sortByValue = 'PRICE_DESC';
//           break;
//         case SortOptionCampaign.nameAsc:
//           sortByValue = 'NAME_ASC';
//           break;
//         case SortOptionCampaign.nameDesc:
//           sortByValue = 'NAME_DESC';
//           break;
//         case SortOptionCampaign.newest:
//           sortByValue = 'NEWEST';
//           break;
//         case SortOptionCampaign.oldest:
//           sortByValue = 'OLDEST';
//           break;
//         case SortOptionCampaign.ratingHigh:
//           sortByValue = 'RATING_DESC';
//           break;
//         case SortOptionCampaign.ratingLow:
//           sortByValue = 'RATING_ASC';
//           break;
//       }
//     }

//     return FilterProductsRequest(
//       priceRange: priceRangeValue,
//       categoryIds: _selectedCategories.isNotEmpty
//           ? _selectedCategories.toList()
//           : null,
//       supplierIds: _selectedSuppliers.isNotEmpty
//           ? _selectedSuppliers.toList()
//           : null,
//       sortBy: sortByValue,
//       // Preserve initial filter params
//       campaignSlug: _campaignSlug,
//       isNew: _isNew,
//       isBestSeller: _isBestSeller,
//       isOnSale: _isOnSale,
//       isFeatured: _isFeatured,
//       isHighRating: _isHighRating,
//       page: page,
//       size: 20,
//     );
//   }

//   // ============================================
//   // SCROLL HANDLING
//   // ============================================
//   void _checkAndLoadMoreIfNeeded() {
//     if (!mounted || !_scrollController.hasClients) return;

//     final currentState = context.read<CustomerProductsCubit>().state;
//     if (currentState is CustomerProductsLoaded && currentState.hasNextPage) {
//       final maxScroll = _scrollController.position.maxScrollExtent;
//       final currentScroll = _scrollController.offset;

//       if (maxScroll <= 0 || maxScroll - currentScroll <= 400) {
//         _loadMoreProducts();
//       }
//     }
//   }

//   void _onScroll() {
//     if (!_scrollController.hasClients) return;

//     final currentScroll = _scrollController.offset;

//     if (_shouldScrollToTopAfterLoad &&
//         !_scrollController.position.isScrollingNotifier.value) {
//       _shouldScrollToTopAfterLoad = false;
//       _scrollController.jumpTo(0);
//       return;
//     }

//     if (currentScroll > 300 && !_showScrollToTop) {
//       setState(() => _showScrollToTop = true);
//     } else if (currentScroll <= 300 && _showScrollToTop) {
//       setState(() => _showScrollToTop = false);
//     }

//     // Load more check
//     final currentState = context.read<CustomerProductsCubit>().state;
//     if (currentState is CustomerProductsLoaded && currentState.hasNextPage) {
//       final maxScroll = _scrollController.position.maxScrollExtent;
//       final distance = maxScroll - currentScroll;
//       if (maxScroll <= 0 || distance <= 400) {
//         _loadMoreProducts();
//       }
//     }
//   }

//   void _loadMoreProducts() {
//     final cubit = context.read<CustomerProductsCubit>();
//     final currentState = cubit.state;

//     if (currentState is! CustomerProductsLoaded) return;
//     if (!currentState.hasNextPage) return;

//     final nextPage = currentState.currentPage + 1;

//     if (_isNew == true) {
//       cubit.loadLatestProducts(page: nextPage, size: 20);
//     } else if (_isBestSeller == true) {
//       cubit.loadBestSellingProducts(page: nextPage, size: 20);
//     } else if (_isOnSale == true) {
//       cubit.loadFlashSaleProducts(page: nextPage, size: 20);
//     } else if (_isFeatured == true) {
//       cubit.loadFeaturedProducts(page: nextPage, size: 20);
//     } else if (_isHighRating == true) {
//       cubit.loadTopRatedWithReviewsProducts(page: nextPage, size: 20);
//     } else {
//       final filter = _buildFilterRequest(page: nextPage);
//       cubit.filterProducts(request: filter);
//     }
//   }

//   // ============================================
//   // FILTER CALLBACKS
//   // ============================================
//   void _onPriceExpandedChanged(bool expanded) =>
//       setState(() => _priceExpanded = expanded);
//   void _onCategoryExpandedChanged(bool expanded) =>
//       setState(() => _categoryExpanded = expanded);
//   void _onSupplierExpandedChanged(bool expanded) =>
//       setState(() => _supplierExpanded = expanded);
//   void _onPriceChanged(String? price) => setState(() => _selectedPrice = price);
//   void _onCategoriesChanged(Set<String> categories) =>
//       setState(() => _selectedCategories = categories);
//   void _onSuppliersChanged(Set<String> suppliers) =>
//       setState(() => _selectedSuppliers = suppliers);

//   void _onResetFilters() {
//     setState(() {
//       _selectedPrice = null;
//       _selectedCategories.clear();
//       _selectedSuppliers.clear();
//       _currentSort = SortOptionCampaign.newest;
//       _shouldScrollToTopAfterLoad = true;
//     });
//     _applyFilters();
//   }

//   void _applyFilters() {
//     setState(() {
//       _shouldScrollToTopAfterLoad = true;
//     });

//     // For special categories, use their dedicated methods
//     if (_isNew == true) {
//       context.read<CustomerProductsCubit>().loadLatestProducts(
//         page: 0,
//         size: 20,
//       );
//     } else if (_isBestSeller == true) {
//       context.read<CustomerProductsCubit>().loadBestSellingProducts(
//         page: 0,
//         size: 20,
//       );
//     } else if (_isOnSale == true) {
//       // Flash Sale supports filter
//       final filter = _buildFilterRequest(page: 0);
//       context.read<CustomerProductsCubit>().filterProducts(request: filter);
//     } else if (_isFeatured == true) {
//       context.read<CustomerProductsCubit>().loadFeaturedProducts(
//         page: 0,
//         size: 20,
//       );
//     } else if (_isHighRating == true) {
//       context.read<CustomerProductsCubit>().loadTopRatedWithReviewsProducts(
//         page: 0,
//         size: 20,
//       );
//     } else {
//       // Campaign or generic filter
//       final filter = _buildFilterRequest(page: 0);
//       context.read<CustomerProductsCubit>().filterProducts(request: filter);
//     }
//   }

//   void _onSortChanged(SortOptionCampaign sort) {
//     setState(() => _currentSort = sort);
//     _applyFilters();
//   }

//   void _toggleWishlist(String productId) {
//     context.read<CustomerProductsCubit>().toggleWishlist(productId);
//   }

//   void _scrollToTop() {
//     _scrollController.animateTo(
//       0,
//       duration: const Duration(milliseconds: 500),
//       curve: Curves.easeInOut,
//     );
//   }

//   @override
//   void dispose() {
//     _scrollController.removeListener(_onScroll);
//     _scrollController.dispose();
//     _suppliersCubit.close();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<CustomerProductsCubit, CustomerProductsState>(
//       listenWhen: (previous, current) {
//         if (previous is CustomerProductsLoading &&
//             current is CustomerProductsLoaded) {
//           return true;
//         }
//         if (previous is CustomerProductsLoaded &&
//             current is CustomerProductsLoaded &&
//             previous.currentPage < current.currentPage) {
//           return true;
//         }
//         return false;
//       },
//       listener: (context, state) {
//         if (state is CustomerProductsLoaded) {
//           SchedulerBinding.instance.addPostFrameCallback((_) {
//             if (_shouldScrollToTopAfterLoad && _scrollController.hasClients) {
//               final position = _scrollController.position;
//               if (!position.isScrollingNotifier.value) {
//                 _shouldScrollToTopAfterLoad = false;
//                 _scrollController.jumpTo(0);
//               }
//             }
//             _checkAndLoadMoreIfNeeded();
//           });
//         }
//       },
//       child: FindNavbar(
//         scrollController: _scrollController,
//         searchQuery: null,
//         child: Stack(
//           children: [
//             PageStorage(
//               bucket: _pageStorageBucket,
//               child: BlocBuilder<CustomerProductsCubit, CustomerProductsState>(
//                 builder: (context, state) {
//                   if (state is CustomerProductsLoading) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   if (state is CustomerProductsError) {
//                     return Center(
//                       child: Padding(
//                         padding: const EdgeInsets.all(16.0),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Icon(
//                               Icons.error_outline,
//                               size: 48,
//                               color: Colors.red,
//                             ),
//                             const SizedBox(height: 16),
//                             Text(
//                               state.message,
//                               style: const TextStyle(color: Colors.red),
//                               textAlign: TextAlign.center,
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }

//                   if (state is CustomerProductsLoaded) {
//                     final wishlistedIds = context
//                         .read<CustomerProductsCubit>()
//                         .getWishlistIds();

//                     return SectionCampaign(
//                       title: _title,
//                       currentSort: _currentSort,
//                       onSortChanged: _onSortChanged,
//                       scrollController: _scrollController,
//                       wishlistedProductIds: wishlistedIds,
//                       onWishlistTap: _toggleWishlist,
//                       showCategory: _showCategory,
//                       showSort: _showSort, // ✅ CONDITIONAL SORT
//                       priceExpanded: _priceExpanded,
//                       categoryExpanded: _categoryExpanded,
//                       supplierExpanded: _supplierExpanded,
//                       selectedDeliveryTypes: const {},
//                       selectedProductTypes: const {},
//                       selectedPrice: _selectedPrice,
//                       selectedCategories: _selectedCategories,
//                       selectedSuppliers: _selectedSuppliers,
//                       availableCategories: _availableCategories,
//                       availableSuppliers: _availableSuppliers,
//                       onPriceExpandedChanged: _onPriceExpandedChanged,
//                       onCategoryExpandedChanged: _onCategoryExpandedChanged,
//                       onSupplierExpandedChanged: _onSupplierExpandedChanged,
//                       onDeliveryTypesChanged: (_) {},
//                       onProductTypesChanged: (_) {},
//                       onPriceChanged: _onPriceChanged,
//                       onCategoriesChanged: _onCategoriesChanged,
//                       onSuppliersChanged: _onSuppliersChanged,
//                       onResetFilters: _onResetFilters,
//                       onApplyFilters: _applyFilters,
//                     );
//                   }

//                   return const SizedBox.shrink();
//                 },
//               ),
//             ),
//             if (_showScrollToTop)
//               Positioned(
//                 right: 20,
//                 bottom: 20,
//                 child: _ScrollToTopButton(onTap: _scrollToTop),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _ScrollToTopButton extends StatefulWidget {
//   final VoidCallback onTap;
//   const _ScrollToTopButton({required this.onTap});

//   @override
//   State<_ScrollToTopButton> createState() => _ScrollToTopButtonState();
// }

// class _ScrollToTopButtonState extends State<_ScrollToTopButton> {
//   bool _isHovered = false;

//   @override
//   Widget build(BuildContext context) {
//     return MouseRegion(
//       onEnter: (_) => setState(() => _isHovered = true),
//       onExit: (_) => setState(() => _isHovered = false),
//       cursor: SystemMouseCursors.click,
//       child: GestureDetector(
//         onTap: widget.onTap,
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           width: 50,
//           height: 50,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             shape: BoxShape.circle,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(_isHovered ? 0.2 : 0.1),
//                 blurRadius: _isHovered ? 12 : 8,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Icon(
//             Icons.arrow_upward,
//             color: Colors.black87,
//             size: _isHovered ? 26 : 24,
//           ),
//         ),
//       ),
//     );
//   }
// }
