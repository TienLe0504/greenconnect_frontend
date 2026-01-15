// lib/features/14_Find/widget/FindNavbar.dart

import 'package:flutter/material.dart';
import 'package:green_connect/features/12_main_layout/main_layout.dart';

/// Widget wrapper để kết hợp MainLayout với nội dung tìm kiếm
/// Đảm bảo navbar và sidebar được hiển thị đúng cách
class FindNavbar extends StatelessWidget {
  final Widget child;
  final ScrollController? scrollController;
  final String? searchQuery; // ✅ Query để hiển thị trong search bar

  // GlobalKey để duy trì trạng thái Sort khi resize màn hình
  static final GlobalKey sortProductKey = GlobalKey();

  // GlobalKey để duy trì trạng thái Filter khi resize màn hình
  static final GlobalKey filterKey = GlobalKey();

  const FindNavbar({
    Key? key,
    required this.child,
    this.scrollController,
    this.searchQuery, // ✅ Nhận search query
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      scrollController: scrollController,
      showDrawerIcon: true,
      initialSearchQuery: searchQuery, // ✅ Truyền query xuống MainLayout
      child: child,
    );
  }
}
