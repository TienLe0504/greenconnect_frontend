// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:green_connect/features/13_account/Profile/profile_combination.dart';
// import 'package:green_connect/features/1_home/screens/home_screen.dart';
// import 'package:green_connect/features/14_Find/Screen/FindScreen.dart';
// import 'package:green_connect/features/15_Page_categories.dart/screen/CategoriesScreen.dart';
// import 'package:green_connect/features/15_ProductDetail/ProductDetailScreen.dart';
// import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
// import 'package:green_connect/features/18_payment/screens/payment_screen.dart';

// class WebRouterNew {
//   // ✅ Ánh xạ giữa tên tab và index trong ProfileCombination
//   static const Map<String, int> profileTabMap = {
//     'orders': 0,
//     'saved': 1,
//     'buy-again': 2,
//     'points': 3,
//     'vouchers': 4,
//     'settings': 5,
//     'support': 6,
//   };

//   static final GoRouter router = GoRouter(
//     initialLocation: '/',
//     routes: [
//       // 🏠 Home route
//       GoRoute(
//         path: '/',
//         name: 'home',
//         builder: (context, state) => const HomeScreen(),
//       ),

//       // 🔍 Find route
//       GoRoute(
//         path: '/find',
//         name: 'find',
//         builder: (context, state) {
//           final query = state.uri.queryParameters['q'] ?? '';
//           return FindScreen(searchQuery: query);
//         },
//       ),

//       // 📦 Category route
//       GoRoute(
//         path: '/category',
//         name: 'category',
//         builder: (context, state) {
//           final categoryName = state.uri.queryParameters['name'];
//           return CategoriesScreen(categoryName: categoryName);
//         },
//       ),

//       // 🖼️ Product detail route
//       GoRoute(
//         path: '/product/:id',
//         name: 'product-detail',
//         builder: (context, state) {
//           final productId = state.pathParameters['id'] ?? '';
//           return ProductDetailScreen(productId: productId);
//         },
//       ),

//       // 🛒 Checkout route
//       GoRoute(
//         path: '/checkout',
//         name: 'checkout',
//         builder: (context, state) => const CheckOutScreen(),
//       ),

//       // 💳 Payment route
//       GoRoute(
//         path: '/payment',
//         name: 'payment',
//         builder: (context, state) {
//           final cartItems = state.extra as List<dynamic>? ?? [];
//           return PaymentScreen(cartItems: cartItems);
//         },
//       ),

//       // 👤 Profile route với nested tabs
//       GoRoute(
//         path: '/profile/:tab',
//         name: 'profile',
//         builder: (context, state) {
//           final tab = state.pathParameters['tab'] ?? 'settings';
//           final tabIndex =
//               profileTabMap[tab] ?? 5; // Default to settings (index 5)
//           return ProfileCombination(initialTabIndex: tabIndex);
//         },
//       ),

//       // 🏠 Default profile (redirect to settings)
//       GoRoute(
//         path: '/profile',
//         redirect: (context, state) => '/profile/settings',
//       ),
//     ],

//     errorBuilder: (context, state) => Scaffold(
//       body: Center(child: Text('404 - Page not found: ${state.uri}')),
//     ),
//   );
// }
