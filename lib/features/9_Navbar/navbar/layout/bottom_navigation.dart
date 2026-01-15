// lib/features/9_Navbar/navbar/layout/bottom_navigation.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/mobilePlaform/1_home/screens/home_screen_mobile.dart';
import 'package:green_connect/features/mobilePlaform/15_categories/screens/categories_screen_mobile.dart';
import 'package:green_connect/features/mobilePlaform/4_account/account_screen_mobile.dart';
import 'package:green_connect/features/mobilePlaform/7_notify/notify_mobile.dart';
import 'package:green_connect/features/mobilePlaform/0_auth/screens/screen_auth_mobile.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/mobilePlaform/7_notify/widgets/mobile_notification_bell.dart';
import 'package:green_connect/features/mobilePlaform/17_ChatAI/chat_ai_screen.dart';
import 'package:green_connect/features/22_chat_with_ai/cubit/ai_chat_cubit.dart';
import 'package:green_connect/features/22_chat_with_ai/request/chat_ai_responsitory_impl.dart';

/// Bottom Navigation Bar cho mobile platform với 4 tabs
class BottomNavigationWidget extends StatelessWidget {
  final int currentIndex;
  final Function(int)? onTap; // ✅ Optional callback

  const BottomNavigationWidget({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  // ✅ Logic navigation tập trung tại đây
  void _handleNavigation(BuildContext context, int index) {
    // Không navigate nếu đã ở trang hiện tại
    if (index == currentIndex) return;

    // ✅ Navigate dựa trên index
    switch (index) {
      case 0:
        // Trang chủ
        onTap?.call(index);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreenMobile()),
        );
        break;
      case 1:
        // Khám phá/Categories
        onTap?.call(index);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const CategoriesScreenMobile()),
        );
        break;
      case 2:
        // Thông báo - Kiểm tra đăng nhập trước
        _navigateToNotifications(context, index);
        break;
      case 3:
        // Tài khoản
        onTap?.call(index);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AccountScreenMobile()),
        );
        break;
    }
  }

  /// 🤖 Navigate đến Chat AI - kiểm tra đăng nhập trước (không có index)
  void _navigateToChatAI(BuildContext context) {
    try {
      final authState = context.read<AuthCubit>().state;

      if (authState is AuthAuthenticated) {
        // ✅ Đã đăng nhập → KHÔNG update index (Chat AI là màn hình riêng, không phải tab)
        // Push màn hình Chat AI (có back button riêng)
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => AiChatCubit(repository: AiChatRepositoryImpl()),
              child: const ChatAiScreen(),
            ),
          ),
        );
      } else {
        // ❌ Chưa đăng nhập → KHÔNG update index, chuyển đến màn hình đăng nhập
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ScreenAuthMobile()),
        );
      }
    } catch (e) {
      // Fallback nếu không tìm thấy AuthCubit
      debugPrint('[BottomNav] AuthCubit not found: $e');
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ScreenAuthMobile()),
      );
    }
  }

  /// 🔔 Navigate đến Thông báo - kiểm tra đăng nhập trước
  void _navigateToNotifications(BuildContext context, int index) {
    try {
      final authState = context.read<AuthCubit>().state;

      if (authState is AuthAuthenticated) {
        // ✅ Đã đăng nhập → update index và vào trang thông báo
        onTap?.call(index);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const NotifyMobileScreen()),
        );
      } else {
        // ❌ Chưa đăng nhập → KHÔNG update index, chuyển đến màn hình đăng nhập
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ScreenAuthMobile()),
        );
      }
    } catch (e) {
      // Fallback nếu không tìm thấy AuthCubit
      debugPrint('[BottomNav] AuthCubit not found: $e');
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ScreenAuthMobile()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // Màu nền trắng sẽ extend qua SafeArea (home indicator, navigation bar)
      color: Colors.white,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top:
              false, // Chỉ add safe area bottom (cho home indicator, nav buttons)
          child: Container(
            height: 56, // Giảm từ 60 → 56 để fit với padding
            padding: const EdgeInsets.only(
              left: 8,
              right: 8,
              top: 4, // Giảm từ 8 → 4
              bottom: 4, // Giảm từ 8 → 4
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context,
                  index: 0,
                  icon: Icons.store_outlined,
                  activeIcon: Icons.store,
                  label: 'Trang chủ',
                ),
                _buildNavItem(
                  context,
                  index: 1,
                  icon: Icons.search_outlined,
                  activeIcon: Icons.search,
                  label: 'Khám phá',
                ),
                // 🤖 Chat AI button (không phải tab, không có index)
                _buildChatAiButton(context),
                // ✅ Tab Thông báo với MobileNotificationBell (FCM + badge)
                _buildNotificationNavItem(context),
                _buildNavItem(
                  context,
                  index: 3,
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: 'Tài khoản',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, { // ✅ Thêm context
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    bool showBadge = false,
  }) {
    final bool isActive = currentIndex == index;
    final Color activeColor = const Color.fromARGB(255, 39, 29, 146);
    final Color inactiveColor = const Color(0xFF757575);

    return Expanded(
      child: InkWell(
        onTap: () => _handleNavigation(context, index), // ✅ Gọi hàm navigation
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2), // Giảm từ 4 → 2
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon với badge (nếu có)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    isActive ? activeIcon : icon,
                    size: 22, // Giảm từ 24 → 22
                    color: isActive ? activeColor : inactiveColor,
                  ),
                  // Badge (chấm đỏ) cho notifications
                  if (showBadge && !isActive)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2), // Giảm từ 4 → 2
              // Label
              Text(
                label,
                style: TextStyle(
                  fontSize: 10, // Giảm từ 11 → 10
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? activeColor : inactiveColor,
                  height: 1.0,
                  fontFamily: 'Montserrat',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🤖 Build Chat AI button (không phải tab, không có index)
  Widget _buildChatAiButton(BuildContext context) {
    const Color inactiveColor = Color(0xFF757575);

    return Expanded(
      child: InkWell(
        onTap: () => _navigateToChatAI(context),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.smart_toy_outlined, size: 22, color: inactiveColor),
              const SizedBox(height: 2),
              Text(
                'Trợ lý ảo',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: inactiveColor,
                  height: 1.0,
                  fontFamily: 'Montserrat',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔔 Build notification nav item với MobileNotificationBell (FCM + badge động)
  Widget _buildNotificationNavItem(BuildContext context) {
    final bool isActive = currentIndex == 2;
    const Color activeColor = Color.fromARGB(255, 39, 29, 146);
    const Color inactiveColor = Color(0xFF757575);

    return Expanded(
      child: InkWell(
        onTap: () => _handleNavigation(context, 2),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🔔 MobileNotificationBell với FCM listener + badge động
              MobileNotificationBell(
                iconSize: 22,
                icon: Icons.notifications_outlined,
                activeIcon: Icons.notifications,
                isActive: isActive,
                activeColor: activeColor,
                inactiveColor: inactiveColor,
              ),
              const SizedBox(height: 2),
              // Label
              Text(
                'Thông báo',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? activeColor : inactiveColor,
                  height: 1.0,
                  fontFamily: 'Montserrat',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
