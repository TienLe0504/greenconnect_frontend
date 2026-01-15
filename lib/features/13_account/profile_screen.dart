// lib/features/13_account/13_account.dart (hoặc tên file tương ứng của bạn)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/12_main_layout/info_layout.dart';
import 'package:green_connect/features/13_account/profile_cubit.dart';
import 'package:green_connect/features/13_account/Profile/profile_combination.dart';
// 🔔 NotificationCubit đã được cung cấp global trong BLoCProvidersWrapper
// Không cần tạo mới ở đây

class ProfileScreen extends StatelessWidget {
  final int initialTabIndex;

  const ProfileScreen({Key? key, this.initialTabIndex = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 🔔 NotificationCubit đã được cung cấp global trong BLoCProvidersWrapper
    // Không cần BlocProvider cho NotificationCubit
    return BlocProvider(
      create: (context) =>
          ProfileCubit()..loadCategories(initialTabIndex: initialTabIndex),
      child: InfoLayout(
        showCategories: true,
        enableCategoryMouseDrag: true,
        showDrawerIcon: false,
        disableScroll:
            true, // Tắt scroll của InfoLayout, để ProfileCombination tự quản lý
        // ✅ SỬA Ở ĐÂY: Truyền initialTabIndex vào ProfileCombination
        child: ProfileCombination(initialTabIndex: initialTabIndex),
      ),
    );
  }
}
