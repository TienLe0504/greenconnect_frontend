import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/core/utils/device_utils.dart';
import 'package:green_connect/features/12_main_layout/layout_constants.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/header_desktop.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/header_tablet.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/header_mobile.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/header_mobile_platform.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/bottom_navigation.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_desktop.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_mobile.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_item_model.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_service.dart';
import 'package:green_connect/BLoCPattern/blocs/sidebar_categories/sidebar_categories_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/sidebar_categories/sidebar_categories_state.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';

// Enum để quản lý các loại layout một cách rõ ràng
enum LayoutType { mobilePlatform, webMobile, tablet, desktop }

class MainLayout extends StatefulWidget {
  final Widget child;
  final bool showDrawerIcon; // Biến để ẩn/hiện drawer icon
  final ScrollController?
  scrollController; // ✅ Optional ScrollController từ parent
  final String? initialSearchQuery; // ✅ Query ban đầu để set vào search bar

  const MainLayout({
    super.key,
    required this.child,
    this.showDrawerIcon = true, // Mặc định hiển thị
    this.scrollController, // ✅ Nhận ScrollController từ parent
    this.initialSearchQuery, // ✅ Nhận search query từ parent
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final bool isMobilePlatform = DeviceUtils.isMobilePlatform;
  int _currentBottomNavIndex = 0;

  // ✅ State management for address and delivery date
  late String _selectedAddress;
  late DateTime _selectedDate;

  // ✅ Search history state - khởi tạo từ cha
  late List<String> _searchHistory;

  // Biến để lưu lại loại layout của frame trước đó, dùng để phát hiện thay đổi
  LayoutType? _previousLayoutType;

  @override
  void initState() {
    super.initState();

    // ✅ Initialize address and date state từ constants
    _selectedAddress = LayoutConstants.defaultAddress;
    _selectedDate = LayoutConstants.getDefaultDate();

    // ✅ Initialize search history - giữ persistent qua responsive
    _searchHistory = LayoutConstants.getDefaultSearchHistory();

    // ✅ Set initial search query nếu có
    if (widget.initialSearchQuery != null &&
        widget.initialSearchQuery!.isNotEmpty) {
      _searchController.text = widget.initialSearchQuery!;
    }

    // ✅ CRITICAL: Load campaigns in MainLayout để đảm bảo luôn có sẵn khi F5 ở bất kỳ trang nào
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final campaignsCubit = context.read<CampaignsCubit>();
      final campaignsState = campaignsCubit.state;

      // Load banner campaigns nếu chưa có
      if (campaignsState is! BannerCampaignsLoaded ||
          campaignsState.campaigns.isEmpty) {
        campaignsCubit.loadBannerCampaigns();
      }

      // Load bulk purchase campaign nếu chưa có
      if (campaignsCubit.bulkPurchaseCampaign == null) {
        campaignsCubit.loadBulkPurchaseCampaign();
      }
    });
  }

  /// ✅ Cập nhật search controller khi initialSearchQuery thay đổi
  @override
  void didUpdateWidget(MainLayout oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ✅ Nếu search query từ URL thay đổi, cập nhật search controller
    if (widget.initialSearchQuery != oldWidget.initialSearchQuery) {
      if (widget.initialSearchQuery != null &&
          widget.initialSearchQuery!.isNotEmpty) {
        _searchController.text = widget.initialSearchQuery!;
      } else {
        _searchController.clear();
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Xác định loại layout hiện tại dựa trên platform và chiều rộng màn hình.
  LayoutType _getLayoutType(double screenWidth) {
    if (isMobilePlatform) return LayoutType.mobilePlatform;
    if (screenWidth >= 1200) return LayoutType.desktop;
    if (screenWidth >= 700) return LayoutType.tablet;
    return LayoutType.webMobile;
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final currentLayoutType = _getLayoutType(screenWidth);

    // --- LOGIC TỰ ĐỘNG ĐÓNG DRAWER KHI RESIZE ---
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isDrawerOpen = _scaffoldKey.currentState?.isDrawerOpen ?? false;
      final didChangeToDesktop =
          currentLayoutType == LayoutType.desktop &&
          _previousLayoutType != LayoutType.desktop;

      if (didChangeToDesktop && isDrawerOpen) {
        // Sử dụng closeDrawer() để Scaffold tự quản lý việc đóng lại một cách an toàn.
        _scaffoldKey.currentState?.closeDrawer();
      }
      _previousLayoutType = currentLayoutType;
    });

    // ✅ Get categories from SidebarCategoriesCubit (SWR cache)
    return BlocBuilder<SidebarCategoriesCubit, SidebarCategoriesState>(
      builder: (context, categoriesState) {
        // Convert API data to SidebarItemModel using Adapter Pattern
        final List<SidebarItemModel> categoryItems;

        if (categoriesState is SidebarCategoriesLoaded) {
          // ✅ Use real API data from cache/API
          categoryItems = SidebarService.convertCategoriesToSidebarItems(
            categoriesState.categories,
          );
        } else {
          // Fallback to hardcoded data while loading/error
          categoryItems = SidebarService.getScrollableCategoryItems();
        }

        return _buildScaffold(
          context,
          screenWidth,
          currentLayoutType,
          categoryItems,
        );
      },
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    double screenWidth,
    LayoutType currentLayoutType,
    List<SidebarItemModel> categoryItems,
  ) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      // --- SCAFFOLD DUY NHẤT, MỌI LOGIC NẰM TRONG NÓ ---
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.white,

        // 1. QUYẾT ĐỊNH APPBAR
        appBar: isMobilePlatform
            ? HeaderMobilePlatform(searchController: _searchController)
            : screenWidth >= 1200
            ? null // Desktop không có AppBar
            : screenWidth >= 700
            ? HeaderTablet(
                searchController: _searchController,
                showDrawerIcon: widget.showDrawerIcon,
                cartItems: const [],
                selectedAddress: _selectedAddress,
                selectedDate: _selectedDate,
                onAddressChanged: (newAddress) {
                  setState(() => _selectedAddress = newAddress);
                },
                onDateChanged: (newDate) {
                  setState(() => _selectedDate = newDate);
                },
                searchHistory: _searchHistory,
                onAddSearchHistory: (query) {
                  setState(() {
                    if (!_searchHistory.contains(query)) {
                      _searchHistory.insert(0, query);
                    }
                  });
                },
                onRemoveSearchHistory: (query) {
                  setState(() => _searchHistory.remove(query));
                },
                onClearSearchHistory: () {
                  setState(() => _searchHistory.clear());
                },
              )
            : HeaderMobile(
                searchController: _searchController,
                showDrawerIcon: widget.showDrawerIcon,
                searchHistory: _searchHistory,
                onAddSearchHistory: (query) {
                  setState(() {
                    if (!_searchHistory.contains(query)) {
                      _searchHistory.insert(0, query);
                    }
                  });
                },
                onRemoveSearchHistory: (query) {
                  setState(() => _searchHistory.remove(query));
                },
                onClearSearchHistory: () {
                  setState(() => _searchHistory.clear());
                },
              ),

        // 2. QUYẾT ĐỊNH DRAWER
        drawer: (!isMobilePlatform && screenWidth < 1200)
            ? Drawer(
                width: 250,
                child: screenWidth < 700
                    ? SidebarMobile(
                        categoryItems: categoryItems,
                        selectedAddress: _selectedAddress,
                        selectedDate: _selectedDate,
                        onAddressChanged: (newAddress) {
                          setState(() => _selectedAddress = newAddress);
                        },
                        onDateChanged: (newDate) {
                          setState(() => _selectedDate = newDate);
                        },
                      )
                    : SidebarDesktop(
                        categoryItems: categoryItems,
                        selectedAddress: _selectedAddress,
                        selectedDate: _selectedDate,
                        onAddressChanged: (newAddress) {
                          setState(() => _selectedAddress = newAddress);
                        },
                        onDateChanged: (newDate) {
                          setState(() => _selectedDate = newDate);
                        },
                      ),
              )
            : null,

        // 3. QUYẾT ĐỊNH BODY - ✅ LUÔN DÙNG ROW ĐỂ GIỮ WIDGET TREE STRUCTURE
        body: !isMobilePlatform
            ? Row(
                children: [
                  // ✅ Sidebar: width = 0 (mobile/tablet) hoặc 220 (desktop)
                  AnimatedContainer(
                    duration: Duration.zero, // No animation to prevent jank
                    width: screenWidth >= 1200 ? 220 : 0,
                    child: screenWidth >= 1200
                        ? SidebarDesktop(
                            categoryItems: categoryItems,
                            selectedAddress: _selectedAddress,
                            selectedDate: _selectedDate,
                            onAddressChanged: (newAddress) {
                              setState(() => _selectedAddress = newAddress);
                            },
                            onDateChanged: (newDate) {
                              setState(() => _selectedDate = newDate);
                            },
                          )
                        : const SizedBox.shrink(), // ✅ Placeholder khi không hiển thị
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        // ✅ Header Desktop: height = 0 (mobile/tablet) hoặc auto (desktop)
                        if (screenWidth >= 1200)
                          HeaderDesktop(
                            searchController: _searchController,
                            showLogo: false,
                            selectedAddress: _selectedAddress,
                            selectedDate: _selectedDate,
                            onAddressChanged: (newAddress) {
                              setState(() => _selectedAddress = newAddress);
                            },
                            onDateChanged: (newDate) {
                              setState(() => _selectedDate = newDate);
                            },
                            searchHistory: _searchHistory,
                            onAddSearchHistory: (query) {
                              setState(() {
                                if (!_searchHistory.contains(query)) {
                                  _searchHistory.insert(0, query);
                                }
                              });
                            },
                            onRemoveSearchHistory: (query) {
                              setState(() => _searchHistory.remove(query));
                            },
                            onClearSearchHistory: () {
                              setState(() => _searchHistory.clear());
                            },
                          ),
                        // ✅ WIDGET.CHILD LUÔN Ở CÙNG VỊ TRÍ: Row -> Expanded -> Column -> Expanded
                        Expanded(child: widget.child),
                      ],
                    ),
                  ),
                ],
              )
            // Mobile platform: giữ nguyên
            : widget.child,

        // 4. QUYẾT ĐỊNH BOTTOM NAVIGATION BAR
        bottomNavigationBar: isMobilePlatform
            ? BottomNavigationWidget(
                currentIndex: _currentBottomNavIndex,
                onTap: (index) =>
                    setState(() => _currentBottomNavIndex = index),
              )
            : null,

        // Các thuộc tính chung khác
        drawerScrimColor: Colors.black.withOpacity(0.5),
        drawerEnableOpenDragGesture: !isMobilePlatform && screenWidth < 1200,
        extendBodyBehindAppBar: isMobilePlatform,
        extendBody: isMobilePlatform,
      ),
    );
  }
}
