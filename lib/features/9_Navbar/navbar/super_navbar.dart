// // lib/features/9_Navbar/navbar/super_navbar.dart
// import 'package:flutter/material.dart';
// import 'package:green_connect/core/utils/device_utils.dart';
// import 'package:green_connect/features/9_Navbar/navbar/layout/header_desktop.dart';
// import 'package:green_connect/features/9_Navbar/navbar/layout/header_tablet.dart';
// import 'package:green_connect/features/9_Navbar/navbar/layout/header_mobile.dart';
// import 'package:green_connect/features/9_Navbar/navbar/layout/header_mobile_platform.dart';
// import 'package:green_connect/features/9_Navbar/navbar/layout/bottom_navigation.dart';
// import 'package:green_connect/features/9_Navbar/navbar/sidebar_desktop.dart';
// import 'package:green_connect/features/9_Navbar/navbar/sidebar_mobile.dart';

// class MainLayout extends StatefulWidget {
//   final Widget body;
//   const MainLayout({super.key, required this.body});
//   static const ScrollController? scrollcontroller = null;

//   @override
//   State<MainLayout> createState() => _MainLayoutState();
// }

// class _MainLayoutState extends State<MainLayout> {
//   // State chung cho search controller
//   final TextEditingController _searchController = TextEditingController();

//   // State cho bottom navigation (chỉ dùng cho mobile platform)
//   int _currentBottomNavIndex = 0;

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // ✅ Logic trực tiếp, rõ ràng - tương tự home_screen.dart
//     final bool isMobilePlatform = DeviceUtils.isMobilePlatform;
//     final double screenWidth = MediaQuery.of(context).size.width;

//     if (isMobilePlatform) {
//       debugPrint('✅ [RENDER] HeaderMobilePlatform + BottomNavigationWidget');
//       return _buildMobilePlatformLayout();
//     }
//     return _buildMobilePlatformLayout();
//     // else {
//     //   // 2️⃣ Nếu screen < 700px (responsive web mobile) → HeaderMobile + Drawer
//     //   if (screenWidth < 700) {
//     //     debugPrint(
//     //       '✅ [RENDER] HeaderMobile + Drawer (Web Mobile - width $screenWidth)',
//     //     );
//     //     return _buildWebMobileLayout();
//     //   }
//     //   // 3️⃣ Nếu screen 700-1200px (tablet) → HeaderTablet + Drawer
//     //   else if (screenWidth < 1200) {
//     //     debugPrint(
//     //       '✅ [RENDER] HeaderTablet + Drawer (Tablet - width $screenWidth)',
//     //     );
//     //     return _buildTabletLayout();
//     //   }
//     //   // 4️⃣ Nếu screen >= 1200px (desktop) → HeaderDesktop + SidebarDesktop fixed
//     //   else {
//     //     debugPrint(
//     //       '✅ [RENDER] HeaderDesktop + SidebarDesktop (Desktop - width $screenWidth)',
//     //     );
//     //     return _buildDesktopLayout();
//     //   }
//     // }
//   }

//   /// 🎯 Mobile Platform Layout (Android/iOS native app)
//   /// - Header: HeaderMobilePlatform (no drawer, logo + location + cart)
//   /// - Navigation: BottomNavigationWidget (4 tabs)
//   /// - Body: Scrollable content
//   Widget _buildMobilePlatformLayout() {
//     return Scaffold(
//       body: Column(
//         children: [
//           HeaderMobilePlatform(searchController: _searchController),
//           Expanded(child: SingleChildScrollView(child: widget.body)),
//         ],
//       ),
//       bottomNavigationBar: BottomNavigationWidget(
//         currentIndex: _currentBottomNavIndex,
//         onTap: (index) {
//           setState(() {
//             _currentBottomNavIndex = index;
//           });
//           // TODO: Navigate to different screens based on index
//           // 0: Trang chủ (home), 1: Khám phá (explore),
//           // 2: Thông báo (notifications), 3: Tài khoản (account)
//           debugPrint('🔀 Bottom nav tapped: $index');
//         },
//       ),
//     );
//   }

//   /// 📱 Web Mobile Layout (Responsive view, width < 700px)
//   /// - Header: HeaderMobile (with drawer button)
//   /// - Sidebar: Drawer + SidebarMobile
//   /// - Body: Scrollable content
//   Widget _buildWebMobileLayout() {
//     return Scaffold(
//       drawer: const Drawer(child: SidebarMobile()),
//       body: Column(
//         children: [
//           HeaderMobile(searchController: _searchController),
//           Expanded(child: SingleChildScrollView(child: widget.body)),
//         ],
//       ),
//     );
//   }

//   /// 📊 Tablet Layout (700px - 1200px)
//   /// - Header: HeaderTablet (with drawer button)
//   /// - Sidebar: Drawer + SidebarDesktop (width 280px)
//   /// - Body: Scrollable content
//   Widget _buildTabletLayout() {
//     return Scaffold(
//       drawer: Drawer(width: 280, child: const SidebarDesktop()),
//       body: Column(
//         children: [
//           HeaderTablet(searchController: _searchController),
//           Expanded(child: SingleChildScrollView(child: widget.body)),
//         ],
//       ),
//     );
//   }

//   /// 🖥️ Desktop Layout (width >= 1200px)
//   /// - Header: HeaderDesktop (no drawer)
//   /// - Sidebar: SidebarDesktop fixed on left (width 220px)
//   /// - Body: Scrollable content
//   Widget _buildDesktopLayout() {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Fixed sidebar on left
//           const SizedBox(width: 220, child: SidebarDesktop()),

//           // Main content area
//           Expanded(
//             child: Column(
//               children: [
//                 // Fixed header at top
//                 HeaderDesktop(searchController: _searchController),

//                 // Scrollable body
//                 Expanded(child: SingleChildScrollView(child: widget.body)),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
