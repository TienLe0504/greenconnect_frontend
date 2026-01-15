// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/10_Banner/widgets/discountbanner/DiscountBanner.dart';
import 'package:green_connect/features/10_Banner/widgets/affordablebanner/AffordableShoppingBanner.dart';
import 'package:green_connect/features/10_Banner/widgets/flash_sale_countdown.dart';
import 'package:green_connect/features/12_main_layout/main_layout.dart';
import 'package:green_connect/core/utils/device_utils.dart';
import 'package:green_connect/features/10_Banner/widgets/carousel/banner_carousel_widget.dart';
import 'package:green_connect/features/11_footer/Footer.dart';
import 'package:green_connect/features/2_products/widgets/SectionHorizontalPaginatedReview_Real.dart';
import 'package:green_connect/features/2_products/widgets/SectionHorizontalPaginated_Real.dart';
import 'package:green_connect/features/7_support_chat/widgets/chat_bubble_widget.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_state.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/utils/error_message_extractor.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/core/utils/auth_dialog_helper.dart';

/// ✅ HomeScreen - 100% Real API Data từ CustomerProductsCubit
/// KHÔNG dùng ProductSectionCubit - dùng trực tiếp CustomerProductsCubit

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  // ✅ PageStorageBucket để lưu scroll positions của tất cả ListView
  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  // ✅ ScrollController cho SingleChildScrollView để giữ vị trí scroll khi resize
  final ScrollController _mainScrollController = ScrollController();

  @override
  bool get wantKeepAlive => true; // ✅ Giữ state khi resize/rebuild

  // 📜 ScrollControllers cho 5 horizontal sections (Real API data only)
  late final ScrollController _latestScrollController;
  late final ScrollController _bestSellingScrollController;
  late final ScrollController _flashSaleScrollController;
  late final ScrollController _featuredScrollController;
  late final ScrollController
  _topRatedReviewsScrollController; // ✅ New controller

  // 🎯 Product data maps - Lưu trữ data từ CustomerProductsCubit
  final Map<String, List<Product>> _productsData = {
    'latest': [],
    'best-selling': [],
    'flash-sale': [],
    'featured': [],
    'top-rated-reviews': [], // ✅ Thêm type mới
  };

  // 🎯 Loading states per product type
  final Map<String, bool> _loadingStates = {
    'latest': false,
    'best-selling': false,
    'flash-sale': false,
    'featured': false,
    'top-rated-reviews': false, // ✅ Thêm type mới
  };

  // 🎯 Has more data flags per product type
  final Map<String, bool> _hasMoreData = {
    'latest': false,
    'best-selling': false,
    'flash-sale': false,
    'featured': false,
    'top-rated-reviews': false, // ✅ Thêm type mới
  };

  @override
  void initState() {
    super.initState();
    print('[HomeScreen] 🚀 INITSTATE CALLED');

    // 📜 Initialize scroll controllers
    _latestScrollController = ScrollController();
    _bestSellingScrollController = ScrollController();
    _flashSaleScrollController = ScrollController();
    _featuredScrollController = ScrollController();
    _topRatedReviewsScrollController =
        ScrollController(); // ✅ Initialize new controller

    // ✅ CRITICAL: Sync cached data FIRST before loading new data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final customerProductsCubit = context.read<CustomerProductsCubit>();
      final productsState = customerProductsCubit.state;

      // ✅ If Cubit has cached data, sync it immediately
      if (productsState is CustomerProductsLoaded) {
        print('[HomeScreen] 🔄 Syncing cached data from Cubit on init...');
        _syncProductsFromCubit(customerProductsCubit);
      }
    });

    // ✅ Load data từ CustomerProductsCubit
    _loadDataIfNeeded();

    print('[HomeScreen] 🏠 HomeScreen initialized with CustomerProductsCubit');
  }

  // 🎯 Helper: Load data only if cache is empty (Go Router navigation optimization)
  // ✅ SWR Pattern: NEVER clear cache, just check state and load if needed
  void _loadDataIfNeeded() {
    print('[HomeScreen] 🔄 _loadDataIfNeeded() called');

    final customerProductsCubit = context.read<CustomerProductsCubit>();

    // 🎨 Check campaigns cache
    final campaignsCubit = context.read<CampaignsCubit>();
    final campaignsState = campaignsCubit.state;
    if (campaignsState is! BannerCampaignsLoaded ||
        campaignsState.campaigns.isEmpty) {
      print('[HomeScreen] 📡 Loading campaigns (no cache or empty)');
      campaignsCubit.loadBannerCampaigns();
    } else {
      print(
        '[HomeScreen] ⚡ Using cached campaigns (${campaignsState.campaigns.length} items)',
      );
    }

    // 📦 Load Bulk Purchase campaign cho AffordableShoppingBanner
    if (campaignsCubit.bulkPurchaseCampaign == null) {
      print('[HomeScreen] 📦 Loading bulk purchase campaign');
      campaignsCubit.loadBulkPurchaseCampaign();
    } else {
      print('[HomeScreen] ⚡ Using cached bulk purchase campaign');
    }

    // ✅ ALWAYS sync cache first to restore local state
    print('[HomeScreen] 🔄 Syncing ALL cached products from Cubit...');
    _syncProductsFromCubit(customerProductsCubit);

    // 🛍️ Check if we need to load fresh data
    final productTypes = [
      'latest',
      'best-selling',
      'flash-sale',
      'featured',
      'top-rated-reviews',
    ];
    bool needsLoading = false;

    for (final type in productTypes) {
      final products = customerProductsCubit.getProductsByType(type);
      if (products.isEmpty) {
        needsLoading = true;
        break;
      }
    }

    if (needsLoading) {
      print('[HomeScreen] 📡 Loading products (triggering SWR load)');

      // ✅ Just trigger load - SWR will emit cached data first, then revalidate
      customerProductsCubit.loadLatestProducts(page: 0, size: 10);
      customerProductsCubit.loadBestSellingProducts(page: 0, size: 10);
      customerProductsCubit.loadFlashSaleProducts(page: 0, size: 10);
      customerProductsCubit.loadFeaturedProducts(page: 0, size: 10);
      customerProductsCubit.loadTopRatedWithReviewsProducts(page: 0, size: 10);
    } else {
      print('[HomeScreen] ⚡ Using ALL cached products from Cubit');
    }
  }

  // ✅ NEW: Sync products từ Cubit state vào local _productsData map
  void _syncProductsFromCubit(CustomerProductsCubit cubit) {
    // Lấy tất cả products của từng type từ Cubit
    final productTypes = [
      'latest',
      'best-selling',
      'flash-sale',
      'featured',
      'top-rated-reviews',
    ];

    for (final type in productTypes) {
      final products = cubit.getProductsByType(type);
      if (products.isNotEmpty) {
        setState(() {
          // ✅ Cast to List<ProductResponse> before converting
          _productsData[type] = _convertProductResponses(
            products.cast<ProductResponse>(),
          );
          _hasMoreData[type] = cubit.hasMoreData(type);
          _loadingStates[type] = false;
        });
        print('[HomeScreen] 🔄 Synced $type: ${products.length} items');
      }
    }
  }

  @override
  void dispose() {
    _mainScrollController.dispose();
    _latestScrollController.dispose();
    _bestSellingScrollController.dispose();
    _flashSaleScrollController.dispose();
    _featuredScrollController.dispose();
    _topRatedReviewsScrollController.dispose(); // ✅ Dispose new controller
    super.dispose();
  }

  // 💖 Toggle wishlist - Delegated to FavoritesCubit (global state)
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

  // 🔄 Convert ProductResponse → Product entity (inline converter)
  List<Product> _convertProductResponses(List<ProductResponse> responses) {
    return responses.map((response) {
      // Get default variant or first variant
      final defaultVariant = response.variants.firstWhere(
        (v) => v.isDefault,
        orElse: () => response.variants.isNotEmpty
            ? response.variants.first
            : ProductVariantInfo(
                id: '',
                name: 'Default',
                price: 0,
                stockQuantity: 0,
                unit: 'piece',
              ),
      );

      return Product(
        id: response.id,
        name: response.name,
        description: response.description ?? '',
        slug: response.slug,
        categoryId: response.category?.id ?? '',
        categoryName: response.category?.name ?? '',
        supplierId: response.supplier?.id ?? '',
        supplierName: response.supplier?.name ?? '',
        isActive: response.isActive,
        isFeatured: response.isFeatured,
        averageRating: response.averageRating,
        reviewCount: response.reviewCount,
        sellNumber: response.sellNumber, // ⚡ Map sellNumber từ ProductResponse
        mainImageUrl:
            response.mainImageUrl ??
            (response.images.isNotEmpty
                ? response.images.first.mediaUrl
                : null),
        createdAt: response.createdAt ?? DateTime.now(),
        updatedAt: response.updatedAt ?? DateTime.now(),
        variantId: defaultVariant.id,
        variantName: defaultVariant.name,
        sku: defaultVariant.sku,
        price: defaultVariant.price,
        discountPercentage: defaultVariant.discountPercentage,
        stockQuantity: defaultVariant.stockQuantity,
        unit: defaultVariant.unit,
        variantIsActive: defaultVariant.isActive,
        imageUrls: response.images.map((img) => img.mediaUrl).toList(),
        topReview: response.topReview, // ✅ Pass review data
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    super.build(
      context,
    ); // ✅ BẮT BUỘC gọi khi dùng AutomaticKeepAliveClientMixin
    print('[HomeScreen] 🏠 BUILD CALLED'); // ✅ DEBUG: Track builds

    final isDesktop = DeviceUtils.isDesktop(context);
    final isTablet = DeviceUtils.isTablet(context);

    // Padding riêng cho từng device
    final double horizontalPadding;
    final double verticalPadding;
    final double spacingBetweenBanners;
    if (isDesktop) {
      horizontalPadding = 30.0;
      verticalPadding = 2.0;
      spacingBetweenBanners = 12.0;
    } else if (isTablet) {
      horizontalPadding = 16.0;
      verticalPadding = 12.0;
      spacingBetweenBanners = 16.0;
    } else {
      // Mobile
      horizontalPadding = 16.0;
      verticalPadding = 0.0;
      spacingBetweenBanners = 8.0;
    }

    // ✅ Use BlocListener to update local state maps
    return BlocListener<CustomerProductsCubit, CustomerProductsState>(
      listener: (context, state) {
        if (state is CustomerProductsLoaded) {
          setState(() {
            // ✅ Update products data
            _productsData[state.productType] = _convertProductResponses(
              state.products,
            );
            // ✅ Update has more data flag
            _hasMoreData[state.productType] = state.hasNextPage;
            // ✅ Update loading state
            _loadingStates[state.productType] = false;
          });

          // ✅ DEBUG: Verify data source
          print('🔍 [HomeScreen] ${state.productType} updated:');
          print('   - currentPage: ${state.currentPage}');
          print(
            '   - products count: ${_productsData[state.productType]!.length}',
          );
          print('   - hasNextPage: ${state.hasNextPage}');
          print('   - isFromCache: ${state.isFromCache}');

          // ✅ DEBUG: Print first 3 product names to verify real API data
          if (_productsData[state.productType]!.isNotEmpty) {
            print('   - First 3 products:');
            final products = _productsData[state.productType]!;
            for (
              var i = 0;
              i < (products.length > 3 ? 3 : products.length);
              i++
            ) {
              print('$i. ${products[i].name} (ID: ${products[i].id})');
            }
          }
        }
      },
      child: RepaintBoundary(
        // ✅ Isolate HomeScreen content từ MainLayout rebuilds
        child: MainLayout(
          scrollController:
              _mainScrollController, // ✅ Truyền controller vào MainLayout
          child: Container(
            color:
                Colors.white, // ✅ Background màu trắng cho toàn bộ home screen
            child: Stack(
              children: [
                // 📄 Main Content
                PageStorage(
                  bucket: _pageStorageBucket, // ✅ Lưu trữ scroll positions
                  child: SingleChildScrollView(
                    key: const PageStorageKey<String>(
                      'home_main_scroll',
                    ), // ✅ Key để lưu scroll position
                    controller:
                        _mainScrollController, // ✅ Controller để giữ vị trí scroll
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: verticalPadding,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 🎨 Banner Carousel - Dùng CampaignsCubit thay vì Provider
                          BannerCarouselWidget(
                            height: isDesktop ? 300 : (isTablet ? 250 : 200),
                            spacing: spacingBetweenBanners,
                          ),

                          const SizedBox(height: 2),
                          DiscountBanner(
                            padding: const EdgeInsets.symmetric(
                              // horizontal: horizontalPadding,
                              vertical: 12.0,
                            ),
                            margin: const EdgeInsets.symmetric(horizontal: 0.0),
                            onTap: () {
                              // ✅ Kiểm tra auth trước khi navigate
                              final authState = context.read<AuthCubit>().state;
                              if (authState is AuthAuthenticated) {
                                // Đã đăng nhập → navigate đến profile/vouchers
                                context.go('/profile/vouchers');
                              } else {
                                // Chưa đăng nhập → hiển thị popup auth
                                AuthDialogHelper.showAuthDialog(context);
                              }
                            },
                          ),
                          const SizedBox(height: 4),

                          // Affordable Shopping Banner - Navigate to Bulk Purchase campaign
                          AffordableShoppingBanner(
                            imageUrl:
                                'https://img06.weeecdn.com/mkt/banner/898/509/5FED335D4AF7CE1E.png!c0x680_q80.auto',
                            padding: const EdgeInsets.symmetric(
                              // horizontal: horizontalPadding,
                              vertical: 12.0,
                            ),
                            onTap: () {
                              // 📦 Navigate to bulk purchase campaign products
                              final bulkCampaign = context
                                  .read<CampaignsCubit>()
                                  .bulkPurchaseCampaign;
                              if (bulkCampaign != null) {
                                context.go(
                                  '/products/filter?slug=${Uri.encodeComponent(bulkCampaign.slug)}&title=${Uri.encodeComponent(bulkCampaign.campaignName)}',
                                );
                              } else {
                                // Fallback nếu chưa load được campaign
                                print(
                                  '[HomeScreen] ⚠️ Bulk purchase campaign not loaded yet',
                                );
                                // Load lại và navigate
                                context
                                    .read<CampaignsCubit>()
                                    .loadBulkPurchaseCampaign();
                              }
                            },
                          ),
                          const SizedBox(height: 33),

                          // 📦 Sản Phẩm Mới Nhất - Real API Data
                          _LatestProductsSection(
                            key: const ValueKey('latest_products'),
                            products: _productsData['latest'] ?? [],
                            isLoading: _loadingStates['latest'] ?? false,
                            hasMoreData: _hasMoreData['latest'] ?? false,
                            onWishlistTap: (p) => _toggleWishlist(p.id),
                            scrollController: _latestScrollController,
                          ),
                          const SizedBox(height: 38),

                          // 🔥 Sản Phẩm Bán Chạy - Real API Data
                          _BestSellingProductsSection(
                            key: const ValueKey('best_selling_products'),
                            products: _productsData['best-selling'] ?? [],
                            isLoading: _loadingStates['best-selling'] ?? false,
                            hasMoreData: _hasMoreData['best-selling'] ?? false,
                            onWishlistTap: (p) => _toggleWishlist(p.id),
                            scrollController: _bestSellingScrollController,
                          ),
                          const SizedBox(height: 38),

                          // ⚡ Sản Phẩm Flash Sale - Real API Data
                          _FlashSaleProductsSection(
                            key: const ValueKey('flash_sale_products'),
                            products: _productsData['flash-sale'] ?? [],
                            isLoading: _loadingStates['flash-sale'] ?? false,
                            hasMoreData: _hasMoreData['flash-sale'] ?? false,
                            onWishlistTap: (p) => _toggleWishlist(p.id),
                            scrollController: _flashSaleScrollController,
                          ),
                          const SizedBox(height: 38),

                          // ⭐ Sản Phẩm Nổi Bật - Real API Data
                          _FeaturedProductsSection(
                            key: const ValueKey('featured_products'),
                            products: _productsData['featured'] ?? [],
                            isLoading: _loadingStates['featured'] ?? false,
                            hasMoreData: _hasMoreData['featured'] ?? false,
                            onWishlistTap: (p) => _toggleWishlist(p.id),
                            scrollController: _featuredScrollController,
                          ),
                          const SizedBox(height: 38),

                          // 🌟 Sản Phẩm Đánh Giá Cao - Real API Data with Reviews
                          _TopRatedProductsSection(
                            key: const ValueKey('top_rated_products'),
                            products: _productsData['top-rated-reviews'] ?? [],
                            isLoading:
                                _loadingStates['top-rated-reviews'] ?? false,
                            hasMoreData:
                                _hasMoreData['top-rated-reviews'] ?? false,
                            onWishlistTap: (p) => _toggleWishlist(p.id),
                            scrollController:
                                _topRatedReviewsScrollController, // ✅ Dedicated controller with scroll buttons
                          ),
                          const SizedBox(height: 48),

                          // ✅ Footer (No more mock data sections)
                          const Footer(),
                        ],
                      ),
                    ),
                  ),
                ),
                // 🔵 Chat Bubble Widget
                const ChatBubbleWidget(),
              ],
            ),
          ),
        ), // ✅ Close RepaintBoundary
      ), // ✅ Close MainLayout
    ); // ✅ Close BlocListener
  }
}

// ✅ Wrapper widget cho Latest Products - Nhận trực tiếp props
class _LatestProductsSection extends StatefulWidget {
  final List<Product> products;
  final bool isLoading;
  final bool hasMoreData;
  final Function(Product) onWishlistTap;
  final ScrollController scrollController;

  const _LatestProductsSection({
    Key? key,
    required this.products,
    required this.isLoading,
    required this.hasMoreData,
    required this.onWishlistTap,
    required this.scrollController,
  }) : super(key: key);

  @override
  State<_LatestProductsSection> createState() => _LatestProductsSectionState();
}

class _LatestProductsSectionState extends State<_LatestProductsSection> {
  bool _isLoadingMore = false;

  void _loadMoreProducts() {
    if (_isLoadingMore || !widget.hasMoreData) return;

    setState(() => _isLoadingMore = true);

    // ✅ Get current page from CustomerProductsCubit (real API source)
    final cubit = context.read<CustomerProductsCubit>();
    final currentPage = cubit.getCurrentPage('latest');

    print('🔄 [_LatestProductsSection] Loading page ${currentPage + 1}');

    // ✅ Load next page from real API
    cubit
        .loadLatestProducts(page: currentPage + 1, size: 10)
        .then((_) {
          if (!mounted) return;
          setState(() => _isLoadingMore = false);
        })
        .catchError((_) {
          if (mounted) {
            setState(() => _isLoadingMore = false);
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    // 💖 Không cần wishlistedProductIds nữa - ProductCard tự đọc từ FavoritesCubit
    return SectionHorizontalPaginated(
      title: "Sản Phẩm Mới Nhất",
      products: widget.products,
      isLoading: widget.isLoading,
      isLoadingMore: _isLoadingMore,
      hasMoreData: widget.hasMoreData,
      wishlistedProductIds:
          {}, // 💖 Truyền rỗng, ProductCard sẽ dùng FavoritesCubit
      onWishlistTap: widget.onWishlistTap,
      onSeeAllTap: () {
        context.go('/products/filter?isNew=true&title=Sản phẩm mới nhất');
      },
      scrollController: widget.scrollController,
      onLoadMore: _loadMoreProducts,
    );
  }
}

// ✅ Wrapper widget cho Best-Selling Products
class _BestSellingProductsSection extends StatefulWidget {
  final List<Product> products;
  final bool isLoading;
  final bool hasMoreData;
  final Function(Product) onWishlistTap;
  final ScrollController scrollController;

  const _BestSellingProductsSection({
    Key? key,
    required this.products,
    required this.isLoading,
    required this.hasMoreData,
    required this.onWishlistTap,
    required this.scrollController,
  }) : super(key: key);

  @override
  State<_BestSellingProductsSection> createState() =>
      _BestSellingProductsSectionState();
}

class _BestSellingProductsSectionState
    extends State<_BestSellingProductsSection> {
  bool _isLoadingMore = false;

  void _loadMoreProducts() {
    if (_isLoadingMore || !widget.hasMoreData) return;

    setState(() => _isLoadingMore = true);

    final cubit = context.read<CustomerProductsCubit>();
    final currentPage = cubit.getCurrentPage('best-selling');

    cubit
        .loadBestSellingProducts(page: currentPage + 1, size: 10)
        .then((_) {
          if (!mounted) return;
          setState(() => _isLoadingMore = false);
        })
        .catchError((_) {
          if (mounted) setState(() => _isLoadingMore = false);
        });
  }

  @override
  Widget build(BuildContext context) {
    // 💖 Không cần wishlistedProductIds nữa - ProductCard tự đọc từ FavoritesCubit
    return SectionHorizontalPaginated(
      title: "Sản Phẩm Bán Chạy",
      products: widget.products,
      isLoading: widget.isLoading,
      isLoadingMore: _isLoadingMore,
      hasMoreData: widget.hasMoreData,
      wishlistedProductIds:
          {}, // 💖 Truyền rỗng, ProductCard sẽ dùng FavoritesCubit
      onWishlistTap: widget.onWishlistTap,
      onSeeAllTap: () {
        context.go(
          '/products/filter?isBestSeller=true&title=Sản phẩm bán chạy',
        );
      },
      scrollController: widget.scrollController,
      onLoadMore: _loadMoreProducts,
    );
  }
}

// ✅ Wrapper widget cho Flash Sale Products
class _FlashSaleProductsSection extends StatefulWidget {
  final List<Product> products;
  final bool isLoading;
  final bool hasMoreData;
  final Function(Product) onWishlistTap;
  final ScrollController scrollController;

  const _FlashSaleProductsSection({
    Key? key,
    required this.products,
    required this.isLoading,
    required this.hasMoreData,
    required this.onWishlistTap,
    required this.scrollController,
  }) : super(key: key);

  @override
  State<_FlashSaleProductsSection> createState() =>
      _FlashSaleProductsSectionState();
}

class _FlashSaleProductsSectionState extends State<_FlashSaleProductsSection> {
  bool _isLoadingMore = false;

  void _loadMoreProducts() {
    if (_isLoadingMore || !widget.hasMoreData) return;

    setState(() => _isLoadingMore = true);

    final cubit = context.read<CustomerProductsCubit>();
    final currentPage = cubit.getCurrentPage('flash-sale');

    cubit
        .loadFlashSaleProducts(page: currentPage + 1, size: 10)
        .then((_) {
          if (!mounted) return;
          setState(() => _isLoadingMore = false);
        })
        .catchError((_) {
          if (mounted) setState(() => _isLoadingMore = false);
        });
  }

  @override
  Widget build(BuildContext context) {
    // 💖 Không cần wishlistedProductIds nữa - ProductCard tự đọc từ FavoritesCubit
    return SectionHorizontalPaginated(
      title: "Sản Phẩm Khuyến Mãi",
      products: widget.products,
      isLoading: widget.isLoading,
      isLoadingMore: _isLoadingMore,
      hasMoreData: widget.hasMoreData,
      wishlistedProductIds:
          {}, // 💖 Truyền rỗng, ProductCard sẽ dùng FavoritesCubit
      onWishlistTap: widget.onWishlistTap,
      onSeeAllTap: () {
        context.go('/products/filter?isOnSale=true&title=Sản phẩm khuyến mãi');
      },
      scrollController: widget.scrollController,
      countdownWidget: const FlashSaleCountdown(
        duration: Duration(hours: 2, minutes: 29, seconds: 46),
      ),
      onLoadMore: _loadMoreProducts,
    );
  }
}

// ✅ Wrapper widget cho Featured Products
class _FeaturedProductsSection extends StatefulWidget {
  final List<Product> products;
  final bool isLoading;
  final bool hasMoreData;
  final Function(Product) onWishlistTap;
  final ScrollController scrollController;

  const _FeaturedProductsSection({
    Key? key,
    required this.products,
    required this.isLoading,
    required this.hasMoreData,
    required this.onWishlistTap,
    required this.scrollController,
  }) : super(key: key);

  @override
  State<_FeaturedProductsSection> createState() =>
      _FeaturedProductsSectionState();
}

class _FeaturedProductsSectionState extends State<_FeaturedProductsSection> {
  bool _isLoadingMore = false;

  void _loadMoreProducts() {
    if (_isLoadingMore || !widget.hasMoreData) return;

    setState(() => _isLoadingMore = true);

    final cubit = context.read<CustomerProductsCubit>();
    final currentPage = cubit.getCurrentPage('featured');

    cubit
        .loadFeaturedProducts(page: currentPage + 1, size: 10)
        .then((_) {
          if (!mounted) return;
          setState(() => _isLoadingMore = false);
        })
        .catchError((_) {
          if (mounted) setState(() => _isLoadingMore = false);
        });
  }

  @override
  Widget build(BuildContext context) {
    // 💖 Không cần wishlistedProductIds nữa - ProductCard tự đọc từ FavoritesCubit
    return SectionHorizontalPaginated(
      title: "Sản Phẩm Nổi Bật",
      products: widget.products,
      isLoading: widget.isLoading,
      isLoadingMore: _isLoadingMore,
      hasMoreData: widget.hasMoreData,
      wishlistedProductIds:
          {}, // 💖 Truyền rỗng, ProductCard sẽ dùng FavoritesCubit
      onWishlistTap: widget.onWishlistTap,
      onSeeAllTap: () {
        context.go('/products/filter?isFeatured=true&title=Sản phẩm nổi bật');
      },
      scrollController: widget.scrollController,
      onLoadMore: _loadMoreProducts,
    );
  }
}

// ✅ Wrapper widget cho Top Rated Products with Reviews
class _TopRatedProductsSection extends StatefulWidget {
  final List<Product> products;
  final bool isLoading;
  final bool hasMoreData;
  final Function(Product) onWishlistTap;
  final ScrollController scrollController;

  const _TopRatedProductsSection({
    Key? key,
    required this.products,
    required this.isLoading,
    required this.hasMoreData,
    required this.onWishlistTap,
    required this.scrollController,
  }) : super(key: key);

  @override
  State<_TopRatedProductsSection> createState() =>
      _TopRatedProductsSectionState();
}

class _TopRatedProductsSectionState extends State<_TopRatedProductsSection> {
  bool _isLoadingMore = false;

  void _loadMoreProducts() {
    if (_isLoadingMore || !widget.hasMoreData) return;

    setState(() => _isLoadingMore = true);

    final cubit = context.read<CustomerProductsCubit>();
    final currentPage = cubit.getCurrentPage('top-rated-reviews');

    cubit
        .loadTopRatedWithReviewsProducts(page: currentPage + 1, size: 10)
        .then((_) {
          if (!mounted) return;
          setState(() => _isLoadingMore = false);
        })
        .catchError((_) {
          if (mounted) setState(() => _isLoadingMore = false);
        });
  }

  @override
  Widget build(BuildContext context) {
    // 💖 Không cần wishlistedProductIds nữa - ProductCard tự đọc từ FavoritesCubit
    return SectionHorizontalPaginatedReview(
      title: "Sản Phẩm Đánh Giá Cao",
      products: widget.products,
      isLoading: widget.isLoading,
      isLoadingMore: _isLoadingMore,
      hasMoreData: widget.hasMoreData,
      wishlistedProductIds:
          {}, // 💖 Truyền rỗng, ProductCard sẽ dùng FavoritesCubit
      onWishlistTap: widget.onWishlistTap,
      onProductTap: (product) {
        // ✅ Navigate to product detail page
        context.push('/product-detail/${product.id}');
      },
      onSeeAllTap: () {
        context.go(
          '/products/filter?isHighRating=true&title=Sản phẩm đánh giá cao',
        );
      },
      scrollController: widget.scrollController,
      onLoadMore: _loadMoreProducts,
    );
  }
}
