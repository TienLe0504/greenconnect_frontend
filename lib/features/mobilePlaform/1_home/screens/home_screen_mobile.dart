// lib/features/X_home/home_screen_mobile.dart (Bạn có thể cần điều chỉnh đường dẫn import)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// SỬA ĐỔI: Import file scaffold mới
import 'package:green_connect/features/10_Banner/widgets/carousel/banner_carousel_widget.dart';
// SỬA ĐỔI: Đảm bảo đường dẫn này đúng
import 'package:green_connect/features/mobilePlaform/2_header/mobile_scafold.dart';
// ✅ REMOVED: ProductSectionCubit được provide ở main_mobile.dart, không cần import
import '../cubit/category_cubit.dart';
import '../wigdet/scrollcategoriespannel.dart';
import '../wigdet/product/ProductMobileSection.dart';

// SỬA ĐỔI: Import 2 widget UI bạn muốn truyền vào
import 'package:green_connect/features/9_Navbar/navbar/layout/bottom_navigation.dart';
// SỬA ĐỔI: Đảm bảo đường dẫn này đúng
import 'package:green_connect/features/mobilePlaform/2_header/navbar_mobile_platform.dart';

// ✅ Import CampaignsCubit để load banner carousel
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
// ✅ Import CategoriesCubit để load regular categories
import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit.dart';
// ✅ Import NotificationCubit và AuthCubit để load notifications khi đăng nhập
import 'package:green_connect/BLoCPattern/blocs/notify/notify_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
// ✅ Import ProductSectionCubit để reload products khi refresh
import 'package:green_connect/presentation/product_section/cubit/product_section_cubit.dart';
// ✅ Import Shimmer cho skeleton overlay
import 'package:shimmer/shimmer.dart';

class HomeScreenMobile extends StatefulWidget {
  const HomeScreenMobile({Key? key}) : super(key: key);

  @override
  State<HomeScreenMobile> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreenMobile> {
  // ✅ REMOVED: ProductSectionCubit được provide ở tầng cao hơn (main_mobile.dart)
  // Không cần tạo local nữa để tránh flicker skeleton khi quay lại trang

  // Cubit cho categories scroll panel
  late final CategoryCubit _categoryCubit;

  // ✅ REMOVED: Không cần _bannerCubit local, dùng trực tiếp từ context

  // PageStorageBucket để lưu scroll positions
  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  // ScrollController cho SingleChildScrollView
  final ScrollController _mainScrollController = ScrollController();

  // Hiển thị nút scroll to top
  bool _showScrollToTop = false;

  // BỔ SUNG: Các controller và state mà MainLayout đã quản lý
  final TextEditingController _searchController = TextEditingController();
  int _currentBottomNavIndex = 0; // Trang chủ là 0
  bool _isScrolled = false;

  // BỔ SUNG: State cho địa chỉ và ngày
  late String _selectedAddress;
  late DateTime _selectedDate;

  bool _campaignsLoaded = false; // Flag để tránh load nhiều lần

  @override
  void initState() {
    super.initState();

    // ✅ ProductCubit sẽ được khởi tạo trong didChangeDependencies với repository từ context

    // BỔ SUNG: Khởi tạo giá trị mặc định cho địa chỉ và ngày
    _selectedAddress = '94538 Fremont'; // Giá trị mặc định
    _selectedDate = DateTime.now(); // Giá trị mặc định

    // Lắng nghe scroll để hiện/ẩn nút scroll to top và border
    _mainScrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ✅ ProductSectionCubit đã được provide ở main_mobile.dart
    // Không cần khởi tạo ở đây nữa → Tránh flicker skeleton khi quay lại trang

    // ✅ Khởi tạo CategoryCubit với dependencies từ context
    if (!_campaignsLoaded) {
      final categoriesCubit = context.read<CategoriesCubit>();
      final campaignsCubit = context.read<CampaignsCubit>();

      _categoryCubit = CategoryCubit(
        categoriesCubit: categoriesCubit,
        campaignsCubit: campaignsCubit,
      );

      // Load categories từ API
      categoriesCubit.loadActiveCategories();

      // Load banner campaigns
      campaignsCubit.loadBannerCampaigns();

      // Load merged categories cho scroll panel
      _categoryCubit.loadCategories();

      // 🔔 Load notifications nếu đã đăng nhập
      _loadNotificationsIfAuthenticated();

      _campaignsLoaded = true;
      print('🎨 [HomeScreenMobile] Loaded categories and campaigns');
    }
  }

  /// 🔔 Load notifications nếu user đã đăng nhập
  void _loadNotificationsIfAuthenticated() {
    try {
      final authState = context.read<AuthCubit>().state;
      if (authState is AuthAuthenticated) {
        context.read<NotificationCubit>().loadRecentCustomerNotifications();
        print(
          '🔔 [HomeScreenMobile] Loaded notifications for authenticated user',
        );
      }
    } catch (e) {
      print('⚠️ [HomeScreenMobile] Error loading notifications: $e');
    }
  }

  void _onScroll() {
    // Logic cho nút scroll to top
    final showButton = _mainScrollController.offset > 300;

    // Logic cho border (chỉ cần scroll một chút là hiện)
    final showBorder = _mainScrollController.offset > 10.0;

    // Chỉ setState nếu một trong hai trạng thái thay đổi
    if (_showScrollToTop != showButton || _isScrolled != showBorder) {
      setState(() {
        _showScrollToTop = showButton;
        _isScrolled = showBorder;
      });
    }
  }

  void _scrollToTop() {
    _mainScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  /// 🔄 Pull-to-Refresh: Reload tất cả dữ liệu (banner, categories, products)
  Future<void> _onRefresh() async {
    print('🔄 [HomeScreenMobile] Pull-to-refresh triggered');

    try {
      // ✅ BƯớc 1: Reload Banner Campaigns
      final campaignsCubit = context.read<CampaignsCubit>();
      await campaignsCubit.loadBannerCampaigns();
      print('✅ [Refresh] Banner campaigns reloaded');

      // ✅ BƯớc 2: Reload Categories (regular + campaigns)
      final categoriesCubit = context.read<CategoriesCubit>();
      await categoriesCubit.loadActiveCategories();
      await _categoryCubit.loadCategories(); // Reload merged categories
      print('✅ [Refresh] Categories reloaded');

      // ✅ BƯớc 3: Reload Products (sản phẩm mới, nổi bật, ...)
      final productSectionCubit = context.read<ProductSectionCubit>();
      productSectionCubit.loadProducts();
      print('✅ [Refresh] Products reloaded');

      // ✅ BƯớc 4: Reload Notifications nếu đã đăng nhập
      _loadNotificationsIfAuthenticated();

      print('✅ [HomeScreenMobile] Refresh completed successfully');
    } catch (e) {
      print('❌ [HomeScreenMobile] Error during refresh: $e');
    }
  }

  @override
  void dispose() {
    // ✅ ProductSectionCubit được manage bởi BlocProvider global, không cần close ở đây
    _categoryCubit
        .close(); // ✅ CategoryCubit được khởi tạo trong didChangeDependencies
    // ✅ Banner cubit được manage bởi BlocProvider global, không cần close ở đây
    _mainScrollController.removeListener(_onScroll);
    _mainScrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MobileScaffold(
      appBar: HeaderMobilePlatform(
        searchController: _searchController,
        showBorder: _isScrolled,

        // SỬA ĐỔI: Truyền state và callback vào header
        selectedAddress: _selectedAddress,
        selectedDate: _selectedDate,
        onAddressChanged: (newAddress) {
          setState(() {
            _selectedAddress = newAddress;
          });
          // TODO: Gọi API hoặc Cubit để lưu địa chỉ mới
        },
        onDateChanged: (newDate) {
          setState(() {
            _selectedDate = newDate;
          });
          // TODO: Gọi API hoặc Cubit để lưu ngày mới
        },
      ),

      // ✅ Đơn giản: chỉ truyền index và callback update state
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
            child: PageStorage(
              bucket: _pageStorageBucket,
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                color: const Color(0xFF263283),
                backgroundColor: Colors.white,
                strokeWidth: 2.5,
                // ✅ Displacement: khoảng cách từ top của widget đến spinner
                // Thêm offset để spinner không bị che bởi header
                displacement:
                    MediaQuery.of(context).padding.top + kToolbarHeight + 54,
                child: SingleChildScrollView(
                  key: const PageStorageKey<String>('home_main_scroll'),
                  controller: _mainScrollController,
                  physics:
                      const AlwaysScrollableScrollPhysics(), // ✅ Cho phép scroll ngầy cả khi content ngắn
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ✅ SizedBox này để đẩy content xuống dưới Header + search
                      SizedBox(
                        height:
                            MediaQuery.of(context).padding.top +
                            kToolbarHeight +
                            54, // (Giữ nguyên logic cũ của bạn)
                      ),

                      // ✅ Banner Section (nền trắng)
                      // ✅ Bây giờ BannerCarouselWidget tự load campaigns từ API
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, // (padding mobile)
                          vertical: 0.0,
                        ),
                        child: BannerCarouselWidget(
                          height: 230, // (height mobile)
                          spacing: 8.0,
                        ),
                      ),
                      const SizedBox(height: 5),

                      // ✅ Categories Scroll Panel (nền trắng)
                      Container(
                        color: Colors.white,
                        child: BlocProvider.value(
                          value: _categoryCubit,
                          child: ScrollCategoriesPanel(
                            parentScrollController: _mainScrollController,
                            showSkeleton:
                                false, // ✅ Skeleton sẽ tự động hiển thị khi CategoryLoading
                          ),
                        ),
                      ),

                      // ✅ Phần sản phẩm (nền xanh nhạt bắt đầu ở đây)
                      // const SizedBox(height: 8),

                      // ✅ Product Section với pagination
                      // BlocBuilder sẽ tự tìm ProductSectionCubit trong context từ main_mobile.dart
                      // Favorites được quản lý tự động bởi FavoritesCubit trong ProductCartMobile
                      ProductMobileSection(
                        onAddToCart: (product) {
                          debugPrint('🛒 Thêm vào giỏ: ${product.name}');
                          // TODO: Implement add to cart
                        },
                        scrollController: _mainScrollController,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ✅ Nút scroll to top (góc phải dưới)
          // ✅ Dịch lên để không bị che bởi bottom navigation bar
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
                    shape: BoxShape.circle, // Tương đương với CircleBorder
                    border: Border.all(
                      // Chuyển BorderSide vào đây
                      color: const Color.fromARGB(255, 228, 232, 255),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        // Dùng màu xanh dương nhạt và thêm độ trong suốt
                        color: const Color.fromARGB(
                          255,
                          230,
                          231,
                          240,
                        ).withOpacity(0.1),
                        blurRadius: 6, // Tăng độ mờ để tạo hiệu ứng tỏa ra
                        offset: const Offset(0, 4), // Bỏ offset để bóng tỏa đều
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: _scrollToTop,
                    customBorder:
                        const CircleBorder(), // Giữ lại để hiệu ứng ripple hình tròn
                    child: Container(
                      // Container con này có thể giữ nguyên hoặc bỏ đi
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
    );
  }
}
