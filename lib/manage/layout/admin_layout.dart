import 'package:flutter/material.dart';
import 'package:green_connect/manage/layout/admin_sidebar.dart';
import 'package:green_connect/manage/layout/admin_top_bar.dart';
import 'package:green_connect/manage/common/admin_colors.dart';

class AdminLayout extends StatelessWidget {
  final String pageTitle;
  final String currentRoute;
  final Widget child;

  const AdminLayout({
    Key? key,
    required this.pageTitle,
    required this.currentRoute,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    if (isMobile) {
      // Mobile layout - Sidebar hidden, drawer instead
      return Scaffold(
        appBar: AppBar(
          title: Text(pageTitle),
          backgroundColor: AdminColors.white,
          foregroundColor: AdminColors.textPrimary,
          elevation: 1,
        ),
        drawer: Drawer(child: AdminSidebar(currentRoute: currentRoute)),
        body: Container(color: AdminColors.background, child: child),
      );
    }

    // Desktop layout
    return Scaffold(
      body: Container(
        color: AdminColors.background,
        child: Column(
          children: [
            // Top Bar
            AdminTopBar(pageTitle: pageTitle),

            // Content Area
            Expanded(
              child: Row(
                children: [
                  // Sidebar - ✅ Tự quản lý ScrollController bên trong
                  AdminSidebar(currentRoute: currentRoute),

                  // Main Content
                  Expanded(
                    child: Container(
                      color: AdminColors.background,
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
