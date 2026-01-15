import 'package:flutter/material.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/header_desktop.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/header_tablet.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/header_mobile.dart';
import 'package:green_connect/features/13_account/category_bar.dart';

class HeaderWithCategories extends StatelessWidget {
  final TextEditingController searchController;
  final ScrollController scrollController;
  final bool enableCategoryMouseDrag; // Tham số mới

  const HeaderWithCategories({
    Key? key,
    required this.searchController,
    required this.scrollController,
    this.enableCategoryMouseDrag = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Cache screenWidth từ constraints thay vì MediaQuery
        final double screenWidth = constraints.maxWidth;

        Widget headerWidget;
        if (screenWidth < 700) {
          headerWidget = HeaderMobile(
            searchController: searchController,
            showDrawerIcon: false,
          );
        } else if (screenWidth < 1200) {
          headerWidget = HeaderTablet(
            searchController: searchController,
            showDrawerIcon: false,
          );
        } else {
          headerWidget = HeaderDesktop(
            searchController: searchController,
            showLogo: true,
          );
        }

        return Column(
          children: [
            headerWidget,
            CategoryBar(
              scrollController: scrollController,
              // Truyền tham số xuống CategoryBar
              enableMouseDrag: enableCategoryMouseDrag,
            ),
          ],
        );
      },
    );
  }
}
