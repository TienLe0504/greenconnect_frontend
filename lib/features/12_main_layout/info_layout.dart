// lib/features/12_main_layout/info_layout.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/header_desktop.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/header_tablet.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/header_mobile.dart';
import 'package:green_connect/features/13_account/header_with_categories.dart';

class InfoLayout extends StatefulWidget {
  final Widget child;
  final bool showCategories;
  final TextEditingController? searchController;
  final bool enableCategoryMouseDrag;
  final bool showDrawerIcon; // Biến để ẩn/hiện drawer icon
  final bool disableScroll; // Tắt scroll cho các trang tự quản lý scroll

  const InfoLayout({
    super.key,
    required this.child,
    this.showCategories = true,
    this.searchController,
    this.enableCategoryMouseDrag = false,
    this.showDrawerIcon = false, // Mặc định là hiển thị
    this.disableScroll = false, // Mặc định là có scroll
  });

  @override
  State<InfoLayout> createState() => _InfoLayoutState();
}

class _InfoLayoutState extends State<InfoLayout> {
  late TextEditingController _searchController;
  late ScrollController _categoryScrollController;

  // ✅ State management for address and delivery date
  late String _selectedAddress;
  late DateTime _selectedDate;

  // ✅ Search history state - khởi tạo từ cha
  late List<String> _searchHistory;

  @override
  void initState() {
    super.initState();
    _searchController = widget.searchController ?? TextEditingController();
    _categoryScrollController = ScrollController();

    // ✅ Initialize address and date state
    _selectedAddress = '94538 Fremont';
    _selectedDate = DateTime.now();

    // ✅ Initialize search history
    _searchHistory = ['thịt bò', 'khô bò'];
  }

  @override
  void dispose() {
    if (widget.searchController == null) {
      _searchController.dispose();
    }
    _categoryScrollController.dispose();
    super.dispose();
  }

  /// Hàm helper để chọn Header phù hợp
  Widget _buildResponsiveHeader(double screenWidth) {
    if (widget.showCategories) {
      return HeaderWithCategories(
        searchController: _searchController,
        scrollController: _categoryScrollController,
        enableCategoryMouseDrag: widget.enableCategoryMouseDrag,
      );
    }

    if (screenWidth < 700) {
      return HeaderMobile(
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
      );
    } else if (screenWidth < 1200) {
      return HeaderTablet(
        searchController: _searchController,
        showDrawerIcon: widget.showDrawerIcon,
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
      );
    } else {
      return HeaderDesktop(
        searchController: _searchController,
        showLogo: true,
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
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            _buildResponsiveHeader(screenWidth),
            Expanded(
              child: widget.disableScroll
                  ? widget
                        .child // Không scroll, để child tự quản lý
                  : SingleChildScrollView(
                      child: widget.child,
                    ), // Scroll bình thường
            ),
          ],
        ),
      ),
    );
  }
}
