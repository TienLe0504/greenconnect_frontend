// // web_entrypoint.dart - Entry point riêng cho Web platform
// // File này được sử dụng thay vì main.dart khi chạy trên web
// // Để sử dụng: flutter run -t lib/web_entrypoint.dart

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/date_symbol_data_local.dart';
// import 'package:url_strategy/url_strategy.dart';
// import 'package:green_connect/config/router/app_router.dart';
// import 'package:green_connect/data/repositories/auth_repository_impl.dart';
// import 'package:green_connect/domain/repositories/auth_repository.dart';
// import 'package:green_connect/features/0_auth/cubit/auth_cubit.dart';
// import 'package:green_connect/features/9_Navbar/navbar/sidebar_bloc.dart';
// import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
// import 'package:green_connect/domain/entities/user.dart';
// import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository_impl.dart';
// import 'package:green_connect/BLoCPattern/blocs/sidebar_categories/sidebar_categories_cubit.dart';

// Future<void> initAppWeb() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   // ✅ CỰC QUAN TRỌNG: Sử dụng setPathUrlStrategy thay vì setHashUrlStrategy
//   // Điều này loại bỏ dấu # từ URL
//   // Trước: http://localhost:8080/#/checkout
//   // Sau:  http://localhost:8080/checkout
//   setPathUrlStrategy();

//   // ✅ Khởi tạo localization
//   await initializeDateFormatting('vi_VN', null);

//   print('🌐 Web Platform initialized - URL Strategy configured');
// }

// void main() async {
//   await initAppWeb();
//   runApp(const MyWebApp());
// }

// class MyWebApp extends StatelessWidget {
//   const MyWebApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MultiRepositoryProvider(
//       providers: [
//         RepositoryProvider<AuthRepository>(create: (_) => AuthRepositoryImpl()),
//         RepositoryProvider<CategoriesRepository>(
//           create: (_) => CategoriesRepositoryImpl(apiClient: ApiClient()),
//         ),
//       ],
//       child: MultiBlocProvider(
//         providers: [
//           BlocProvider<AuthCubit>(
//             create: (context) => AuthCubit(context.read<AuthRepository>()),
//           ),
//           BlocProvider<SidebarBloc>(create: (context) => SidebarBloc()),
//           BlocProvider<UserProfileCubit>(
//             create: (context) => UserProfileCubit(),
//           ),
//           BlocProvider<SidebarCategoriesCubit>(
//             create: (context) => SidebarCategoriesCubit(
//               repository: context.read<CategoriesRepository>(),
//             ),
//           ),
//         ],
//         child: _AppInitializer(
//           child: MaterialApp(
//             title: 'Green Connect',
//             debugShowCheckedModeBanner: false,
//             theme: ThemeData(
//               colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
//               useMaterial3: true,
//             ),
//             initialRoute: '/',
//             onGenerateRoute: AppRouter.onGenerateRoute,
//           ),
//         ),
//       ),
//     );
//   }
// }

// /// Widget để khởi tạo UserProfileCubit ngay khi app start
// class _AppInitializer extends StatefulWidget {
//   final Widget child;

//   const _AppInitializer({required this.child});

//   @override
//   State<_AppInitializer> createState() => _AppInitializerState();
// }

// class _AppInitializerState extends State<_AppInitializer> {
//   @override
//   void initState() {
//     super.initState();

//     // Load user profile ngay khi app khởi động
//     // WidgetsBinding.instance.addPostFrameCallback((_) {
//     //   final testUser = User(
//     //     id: '13',
//     //     email: 'user@example.com',
//     //     fullName: 'Nguyễn Văn A',
//     //     phoneNumber: '091345678',
//     //     avatarUrl: null,
//     //   );
//     //   context.read<UserProfileCubit>().loadUserProfile(testUser);
//     //   print('🚀 [WebAppInitializer] Loaded test user profile at app start');
//     // });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return widget.child;
//   }
// }
