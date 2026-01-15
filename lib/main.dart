// Điểm bắt đầu của ứng dụng, nơi khởi tạo DI và chạy widget App.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:url_strategy/url_strategy.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:green_connect/main_mobile.dart' as mobile;
import 'package:green_connect/main_web.dart' as web;
import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'firebase_options.dart';
// class MyHttpOverrides extends HttpOverrides {
//   @override
//   HttpClient createHttpClient(SecurityContext? context) {
//     return super.createHttpClient(context)
//       ..badCertificateCallback =
//           (X509Certificate cert, String host, int port) => true;
//   }
// }

// Future<bool> checkConnection() async {
//   final ConnectivityResult result = await Connectivity().checkConnectivity();
//   print("🌐 ConnectivityResult: $result");

//   if (result == ConnectivityResult.none) {
//     print("❌ Không có kết nối mạng (ConnectivityResult.none)");
//     return false;
//   }

//   final InternetConnectionChecker customChecker =
//       InternetConnectionChecker.createInstance(
//         checkTimeout: const Duration(milliseconds: 1000),
//       );

//   print("📡 Đang kiểm tra kết nối internet thực sự...");
//   final bool isConnected = await customChecker.hasConnection;

//   if (isConnected) {
//     print("✅ Đã kết nối mạng (InternetConnectionChecker)");
//   } else {
//     print("⚠️ Mất kết nối mạng hoặc kiểm tra timeout");
//   }
//   return isConnected;
// }

Future<void> initApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  setPathUrlStrategy();

  // ✅ Khởi tạo Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ✅ Khởi tạo CacheManager
  await CacheManager().init();
  print('📦 CacheManager initialized');

  // ✅ Khởi tạo localization
  await initializeDateFormatting('vi_VN', null);

  // ✅ Chỉ kiểm tra kết nối trên native platforms
  // if (!kIsWeb) {
  //   bool connectivityResult = await checkConnection();
  //   print(
  //     '📱 Device Platform. Online Status: $connectivityResult (Auto-login có thể được thực hiện ở đây)',
  //   );
  // } else {
  //   print('🌐 Web Platform - Connection check skipped');
  // }
}

void main() async {
  // if (!kIsWeb &&
  //     (Platform.isAndroid ||
  //         Platform.isIOS ||
  //         Platform.isLinux ||
  //         Platform.isMacOS ||
  //         Platform.isWindows)) {
  //   HttpOverrides.global = MyHttpOverrides();
  // }

  await initApp();
  // runApp(const MyApp());
  if (kIsWeb) {
    web.main();
  } else {
    mobile.main();
  }
}

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MultiRepositoryProvider(
//       providers: [
//         RepositoryProvider<AuthRepository>(create: (_) => AuthRepositoryImpl()),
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
//         ],
//         child: _AppInitializer(
//           child: MaterialApp(
//             title: 'Green Connect',
//             debugShowCheckedModeBanner: false,
//             theme: ThemeData(
//               colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
//               useMaterial3: true,
//             ),
//             initialRoute: AppRouter.home,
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
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final testUser = User(
//         id: '123',
//         email: 'user@example.com',
//         fullName: 'Nguyễn Văn A',
//         phoneNumber: '0912345678',
//         avatarUrl: null,
//       );
//       context.read<UserProfileCubit>().loadUserProfile(testUser);
//       print('🚀 [AppInitializer] Loaded test user profile at app start');
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return widget.child;
//   }
// }

// void main() {
//   if (kIsWeb) {
//     web.main();
//   } else {
//     mobile.main();
//   }
// }
