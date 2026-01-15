// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_cubit.dart';
// import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_state.dart';
// import 'package:green_connect/features/14_Find/widget/FindNavbar.dart';
// import 'package:green_connect/features/14_Find/widget/SectionFind.dart';
// import 'package:green_connect/features/14_Find/widget/SortProduct.dart';
// import 'package:green_connect/data/repositories/elasticsearch/request_response/es_product_filter_request.dart';

// class FindScreen extends StatefulWidget {
//   final String? searchQuery;

//   const FindScreen({Key? key, this.searchQuery}) : super(key: key);

//   @override
//   State<FindScreen> createState() => _FindScreenState();
// }

// class _FindScreenState extends State<FindScreen> {
//   late String _searchQuery;
//   final ScrollController _scrollController = ScrollController();
//   late final ElasticsearchSearchCubit _searchCubit;
//   final PageStorageBucket _pageStorageBucket = PageStorageBucket();

//   SortOption _currentSort = SortOption.newest;
//   bool _showScrollToTop = false;
//   bool _shouldScrollToTopAfterLoad = false;

//   // === FILTER STATE ===
//   bool _priceExpanded = true;
//   bool _madeInExpanded = true;
//   bool _supplierExpanded = true;
//   Set<String> _selectedDeliveryTypes = {};
//   Set<String> _selectedProductTypes = {};
//   String? _selectedPrice;
//   Set<String> _selectedMadeIn = {};
//   Set<String> _selectedSuppliers = {};
//   Set<String> _selectedCategories = {};
//   final Set<String> _wishlistedIds = {};

//   @override
//   void initState() {
//     super.initState();
//     _searchQuery = widget.searchQuery ?? '';
//     _searchCubit = ElasticsearchSearchCubit();
//     _scrollController.addListener(_onScroll);

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted) {
//         final screenWidth = MediaQuery.of(context).size.width;
//         _searchCubit.setPageSizeFromScreenWidth(screenWidth);

//         // ✅ Load initial search với keyword
//         _searchCubit
//             .basicSearch(keyword: _searchQuery.isEmpty ? null : _searchQuery)
//             .then((_) {
//               WidgetsBinding.instance.addPostFrameCallback((__) {
//                 _checkAndLoadMoreIfNeeded();
//               });
//             });
//       }
//     });
//   }

//   void _checkAndLoadMoreIfNeeded() {
//     if (!mounted || !_scrollController.hasClients) return;

//     final currentState = _searchCubit.state;
//     if (currentState is ElasticsearchSearchLoaded &&
//         !currentState.isLoadingMore &&
//         currentState.hasNextPage) {
//       final maxScroll = _scrollController.position.maxScrollExtent;
//       final currentScroll = _scrollController.offset;

//       if (maxScroll <= 0 || maxScroll - currentScroll <= 400) {
//         _searchCubit.advancedSearch(
//           filter: currentState.currentFilter,
//           isLoadMore: true,
//         );
//       }
//     }
//   }

//   void _onScroll() {
//     if (!_scrollController.hasClients) return;

//     final maxScroll = _scrollController.position.maxScrollExtent;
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

//     final currentState = _searchCubit.state;
//     if (currentState is ElasticsearchSearchLoaded &&
//         !currentState.isLoadingMore &&
//         currentState.hasNextPage) {
//       if (maxScroll <= 0 || maxScroll - currentScroll <= 400) {
//         _searchCubit.advancedSearch(
//           filter: currentState.currentFilter,
//           isLoadMore: true,
//         );
//       }
//     }
//   }

//   // === FILTER CALLBACKS ===
//   void _onPriceExpandedChanged(bool expanded) =>
//       setState(() => _priceExpanded = expanded);
//   void _onMadeInExpandedChanged(bool expanded) =>
//       setState(() => _madeInExpanded = expanded);
//   void _onSupplierExpandedChanged(bool expanded) =>
//       setState(() => _supplierExpanded = expanded);
//   void _onDeliveryTypesChanged(Set<String> types) =>
//       setState(() => _selectedDeliveryTypes = types);
//   void _onProductTypesChanged(Set<String> types) =>
//       setState(() => _selectedProductTypes = types);
//   void _onPriceChanged(String? price) => setState(() => _selectedPrice = price);
//   void _onMadeInChanged(Set<String> madeIn) =>
//       setState(() => _selectedMadeIn = madeIn);
//   void _onSuppliersChanged(Set<String> suppliers) =>
//       setState(() => _selectedSuppliers = suppliers);
//   void _onCategoriesChanged(Set<String> categories) =>
//       setState(() => _selectedCategories = categories);

//   void _onResetFilters() {
//     setState(() {
//       _selectedDeliveryTypes.clear();
//       _selectedProductTypes.clear();
//       _selectedPrice = null;
//       _selectedMadeIn.clear();
//       _selectedSuppliers.clear();
//       _selectedCategories.clear();
//       _shouldScrollToTopAfterLoad = true;
//     });
//     // ✅ Reset về basic search với keyword only
//     _searchCubit.basicSearch(
//       keyword: _searchQuery.isEmpty ? null : _searchQuery,
//     );
//   }

//   void _applyFilters() {
//     setState(() {
//       _shouldScrollToTopAfterLoad = true;
//     });

//     // ✅ Build filter request
//     final filter = EsProductFilterRequest(
//       keyword: _searchQuery.isEmpty ? null : _searchQuery,
//       categoryIds: _selectedCategories.isNotEmpty
//           ? _selectedCategories.toList()
//           : null,
//       supplierIds: _selectedSuppliers.isNotEmpty
//           ? _selectedSuppliers.toList()
//           : null,
//       priceRange: _convertPriceRangeToPriceRange(_selectedPrice),
//       sortBy: _convertSortToProductSortType(_currentSort),
//     );

//     print('🔍 [FindScreen] Apply filters: $filter');
//     _searchCubit.advancedSearch(filter: filter);
//   }

//   /// ✅ Convert UI price range → Backend PriceRange enum
//   PriceRange? _convertPriceRangeToPriceRange(String? priceRange) {
//     if (priceRange == null) return null;
//     switch (priceRange) {
//       case 'Tất cả':
//         return PriceRange.ALL;
//       case 'Dưới 100.000đ':
//         return PriceRange.UNDER_100K;
//       case '100.000đ - 200.000đ':
//         return PriceRange.FROM_100K_TO_200K;
//       case '200.000đ - 500.000đ':
//         return PriceRange.FROM_200K_TO_500K;
//       case '500.000đ - 1.000.000đ':
//         return PriceRange.FROM_500K_TO_1M;
//       case '1.000.000đ - 3.000.000đ':
//         return PriceRange.FROM_1M_TO_3M;
//       case 'Trên 3.000.000đ':
//         return PriceRange.OVER_3M;
//       default:
//         return null;
//     }
//   }

//   /// ✅ Convert UI SortOption → Backend ProductSortType enum
//   ProductSortType? _convertSortToProductSortType(SortOption sort) {
//     switch (sort) {
//       case SortOption.priceAsc:
//         return ProductSortType.PRICE_ASC;
//       case SortOption.priceDesc:
//         return ProductSortType.PRICE_DESC;
//       case SortOption.nameAsc:
//         return ProductSortType.NAME_ASC;
//       case SortOption.nameDesc:
//         return ProductSortType.NAME_DESC;
//       case SortOption.newest:
//         return ProductSortType.NEWEST;
//       case SortOption.oldest:
//         return ProductSortType.OLDEST;
//       case SortOption.ratingHigh:
//         return ProductSortType.RATING_DESC;
//       case SortOption.ratingLow:
//         return ProductSortType.RATING_ASC;
//     }
//   }

//   void _onSortChanged(SortOption sort) {
//     setState(() => _currentSort = sort);
//     // ✅ Apply sort immediately
//     _applyFilters();
//   }

//   void _toggleWishlist(String productId) {
//     setState(() {
//       if (_wishlistedIds.contains(productId)) {
//         _wishlistedIds.remove(productId);
//       } else {
//         _wishlistedIds.add(productId);
//       }
//     });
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
//     _searchCubit.close();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider.value(
//       value: _searchCubit,
//       child: BlocListener<ElasticsearchSearchCubit, ElasticsearchSearchState>(
//         listenWhen: (previous, current) {
//           if (previous is ElasticsearchSearchLoading &&
//               current is ElasticsearchSearchLoaded) {
//             return true;
//           }
//           if (previous is ElasticsearchSearchLoaded &&
//               current is ElasticsearchSearchLoaded &&
//               !previous.isLoadingMore &&
//               current.isLoadingMore) {
//             return true;
//           }
//           return false;
//         },
//         listener: (context, state) {
//           if (state is ElasticsearchSearchLoaded) {
//             WidgetsBinding.instance.addPostFrameCallback((_) {
//               _checkAndLoadMoreIfNeeded();
//             });
//           }
//         },
//         child: PageStorage(
//           bucket: _pageStorageBucket,
//           child: FindNavbar(
//             scrollController: _scrollController,
//             searchQuery: _searchQuery,
//             child: Stack(
//               children: [
//                 SectionFind(
//                   searchQuery: _searchQuery,
//                   showCategory: true,
//                   currentSort: _currentSort,
//                   onSortChanged: _onSortChanged,
//                   scrollController: _scrollController,
//                   wishlistedProductIds: _wishlistedIds,
//                   onWishlistTap: _toggleWishlist,
//                   priceExpanded: _priceExpanded,
//                   madeInExpanded: _madeInExpanded,
//                   supplierExpanded: _supplierExpanded,
//                   selectedDeliveryTypes: _selectedDeliveryTypes,
//                   selectedProductTypes: _selectedProductTypes,
//                   selectedPrice: _selectedPrice,
//                   selectedMadeIn: _selectedMadeIn,
//                   selectedSuppliers: _selectedSuppliers,
//                   selectedCategories: _selectedCategories,
//                   onPriceExpandedChanged: _onPriceExpandedChanged,
//                   onMadeInExpandedChanged: _onMadeInExpandedChanged,
//                   onSupplierExpandedChanged: _onSupplierExpandedChanged,
//                   onDeliveryTypesChanged: _onDeliveryTypesChanged,
//                   onProductTypesChanged: _onProductTypesChanged,
//                   onPriceChanged: _onPriceChanged,
//                   onMadeInChanged: _onMadeInChanged,
//                   onSuppliersChanged: _onSuppliersChanged,
//                   onCategoriesChanged: _onCategoriesChanged,
//                   onResetFilters: _onResetFilters,
//                   onApplyFilters: _applyFilters,
//                 ),
//                 if (_showScrollToTop)
//                   Positioned(
//                     right: 24,
//                     bottom: 24,
//                     child: _ScrollToTopButton(onTap: _scrollToTop),
//                   ),
//               ],
//             ),
//           ),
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
//       child: AnimatedScale(
//         scale: _isHovered ? 1.1 : 1.0,
//         duration: const Duration(milliseconds: 200),
//         child: Material(
//           elevation: _isHovered ? 8 : 4,
//           shape: const CircleBorder(),
//           color: Colors.green,
//           child: InkWell(
//             onTap: widget.onTap,
//             customBorder: const CircleBorder(),
//             child: const SizedBox(
//               width: 56,
//               height: 56,
//               child: Icon(Icons.arrow_upward, color: Colors.white, size: 24),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
