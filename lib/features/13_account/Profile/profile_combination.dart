// lib/features/13_account/Profile/profile_combination.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/form_order.dart';
import 'package:green_connect/features/13_account/profile_cubit.dart';
import 'package:green_connect/features/13_account/Profile/form_buy_again.dart';
import 'package:green_connect/features/13_account/Profile/form_discount.dart';
import 'package:green_connect/features/13_account/Profile/form_point.dart';
import 'package:green_connect/features/13_account/Profile/form_save.dart';
import 'package:green_connect/features/13_account/Profile/form_setting.dart';
import 'package:green_connect/features/13_account/Profile/form_support.dart';
import 'package:green_connect/features/13_account/Profile/form_notify.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_state.dart';
import 'package:green_connect/core/widgets/unified_user_avatar_widget.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';

class ProfileCombination extends StatefulWidget {
  final int initialTabIndex;

  const ProfileCombination({
    Key? key,
    this.initialTabIndex = 5, // Default to settings
  }) : super(key: key);

  @override
  State<ProfileCombination> createState() => _ProfileCombinationState();
}

class _ProfileCombinationState extends State<ProfileCombination> {
  late final List<Widget> _allForms = [
    // 0: Đơn hàng của bạn
    // SỬA ĐỔI: Đã gỡ bỏ Padding bọc bên ngoài FormOrderScreen
    const FormOrderScreen(),

    // 1: Món hàng đã lưu
    // SavedProductsCubit đã được provide ở BLoCProvidersWrapper
    // Không cần tạo mới, chỉ cần dùng FormSave trực tiếp
    const FormSave(),

    // 2: Mua lại
    const FormBuyAgain(),
    // 3: Điểm GreenConnect
    const FormPoint(),
    // 4: Phiếu giảm giá
    const FormDiscount(),
    // 5: Cài đặt
    const FormSetting(),
    // 6: Trung tâm hỗ trợ
    const FormSupport(),
    // 7: Thông báo
    const FormNotify(),
  ];

  // SỬA ĐỔI: Gỡ bỏ hàm _isFormOrderScreen vì không còn cần thiết
  // bool _isFormOrderScreen(int index) {
  //   return index == 0 || index == 1 || index == 2;
  // }

  int _lastSelectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileCubit>().selectCategory(widget.initialTabIndex);
        _lastSelectedIndex = widget.initialTabIndex;
      }
    });
  }

  @override
  void didUpdateWidget(covariant ProfileCombination oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTabIndex != oldWidget.initialTabIndex) {
      context.read<ProfileCubit>().selectCategory(widget.initialTabIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, profileState) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isMobile = screenWidth < 700;
        final isTablet = screenWidth >= 700 && screenWidth < 1200;

        if (profileState is ProfileLoaded) {
          if (profileState.selectedCategoryIndex != _lastSelectedIndex) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _lastSelectedIndex = profileState.selectedCategoryIndex;
              scrollSignal.resetScrollForTab(
                profileState.selectedCategoryIndex,
              );
            });
          }

          // ✅ FIX: Dùng BlocBuilder để đợi UserProfileCubit load xong
          // CRITICAL: Thêm buildWhen để KHÔNG rebuild khi đang upload avatar
          return BlocBuilder<UserProfileCubit, UserProfileState>(
            buildWhen: (previous, current) {
              // Không rebuild khi đang upload avatar (UserProfileUploading)
              // Avatar widget tự handle state này
              if (current is UserProfileUploading) {
                return false;
              }
              // Chỉ rebuild khi chuyển từ non-loaded sang loaded lần đầu
              if (previous is! UserProfileLoaded &&
                  current is UserProfileLoaded) {
                return true;
              }
              // Không rebuild cho các thay đổi khác (avatar, name, phone...)
              // Các widget con sẽ tự handle
              return false;
            },
            builder: (context, userProfileState) {
              // ⏳ Hiển thị loading nếu UserProfile chưa load xong
              // CRITICAL: Cũng check UserProfileUploading để không hiện loading
              if (userProfileState is! UserProfileLoaded &&
                  userProfileState is! UserProfileUploading) {
                return const Center(child: CircularProgressIndicator());
              }

              // Lấy user từ state (cả Loaded và Uploading đều có user)
              final user = userProfileState is UserProfileLoaded
                  ? userProfileState.user
                  : (userProfileState as UserProfileUploading).user;
              final String userId = user.id;

              // ✅ FIX: Tạo allForms với userId đã chắc chắn có
              final allForms = [
                // 0: Đơn hàng của bạn
                const FormOrderScreen(),
                // 1: Món hàng đã lưu - truyền userId
                FormSave(userId: userId),
                // 2: Mua lại
                const FormBuyAgain(),
                // 3: Điểm GreenConnect
                const FormPoint(),
                // 4: Phiếu giảm giá - truyền userId
                FormDiscount(userId: userId),
                // 5: Cài đặt
                const FormSetting(),
                // 6: Trung tâm hỗ trợ
                const FormSupport(),
                // 7: Thông báo
                const FormNotify(),
              ];

              return RepaintBoundary(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLeftSidebar(profileState, isMobile, isTablet),
                    Expanded(
                      child: IndexedStack(
                        index: profileState.selectedCategoryIndex,
                        children: allForms,
                      ),
                    ),
                  ],
                ),
              );
            },
          ); // Đóng BlocBuilder<UserProfileCubit>
        }

        if (profileState is ProfileError) {
          return Center(
            child: Text(
              'Lỗi: ${profileState.message}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        // Mặc định trả về một widget rỗng thay vì chỉ báo tải trang
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildLeftSidebar(ProfileLoaded state, bool isMobile, bool isTablet) {
    if (isMobile) {
      return const SizedBox.shrink();
    }
    final sidebarWidth = isTablet ? 280.0 : 300.0;
    return Container(
      width: sidebarWidth,
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildUserInfoSection(),
            const SizedBox(height: 8),
            _buildMenuItems(state),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfoSection() {
    return BlocBuilder<UserProfileCubit, UserProfileState>(
      buildWhen: (previous, current) => current is UserProfileLoaded,
      builder: (context, profileState) {
        if (profileState is! UserProfileLoaded) {
          // Hiển thị skeleton nhỏ cho phần user info trong khi chờ
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.shade200,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 120,
                        height: 18,
                        color: Colors.grey.shade200,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 80,
                        height: 13,
                        color: Colors.grey.shade200,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        final displayName = profileState.user.fullName;
        final userId = profileState.user.userCode;

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Row(
            children: [
              // ✅ Dùng UnifiedUserAvatarWidget thay vì UserAvatarWidget
              // Widget này tự động listen UserProfileCubit và load từ Cloudinary
              const UnifiedUserAvatarWidget(
                radius: 28,
                borderColor: Colors.grey,
                borderWidth: 1,
                showOnlineIndicator: true,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: ${userId ?? 'N/A'}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuItems(ProfileLoaded state) {
    final List<Map<String, dynamic>> fixedMenuItems = [
      {
        'icon': Icons.list_alt_rounded,
        'title': 'Đơn hàng của bạn',
        'formIndex': 0,
        'tabName': 'orders',
      },
      {
        'icon': Icons.favorite_border_rounded,
        'title': 'Món hàng đã lưu',
        'formIndex': 1,
        'tabName': 'saved',
      },
      {
        'icon': Icons.replay_rounded,
        'title': 'Mua lại',
        'formIndex': 2,
        'tabName': 'buy-again',
      },
      {
        'icon': Icons.star_border_rounded,
        'title': 'Điểm GreenConnect!',
        'formIndex': 3,
        'tabName': 'points',
      },
      {
        'icon': Icons.local_offer_outlined,
        'title': 'Phiếu giảm giá',
        'formIndex': 4,
        'tabName': 'vouchers',
      },
      {
        'icon': Icons.settings_outlined,
        'title': 'Cài đặt',
        'formIndex': 5,
        'tabName': 'settings',
      },
      {
        'icon': Icons.help_outline_rounded,
        'title': 'Trung tâm hỗ trợ',
        'formIndex': 6,
        'tabName': 'support',
      },
      {
        'icon': Icons.notifications_none_outlined,
        'title': 'Thông báo',
        'formIndex': 7,
        'tabName': 'notifications',
      },
    ];

    return Column(
      children: [
        Divider(height: 1, color: Colors.grey.shade300),
        ...List.generate(fixedMenuItems.length, (index) {
          final item = fixedMenuItems[index];
          final isSelected = state.selectedCategoryIndex == item['formIndex'];
          final tabName = item['tabName'] as String?;

          // Widget cho mục menu
          final menuItem = Material(
            color: isSelected ? Colors.blue.shade50 : Colors.transparent,
            child: InkWell(
              onTap: () {
                context.read<ProfileCubit>().selectCategory(
                  item['formIndex'] as int,
                );
                if (tabName != null) {
                  context.go('/profile/$tabName');
                }
              },
              hoverColor: Colors.blue.shade50,
              child: Padding(
                // SỬA ĐỔI: Giảm padding dọc để các mục gần nhau hơn
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 12.0, // Giảm từ 16.0
                ),
                child: Row(
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      color: isSelected
                          ? const Color.fromARGB(255, 14, 19, 146)
                          // SỬA ĐỔI: Làm cho icon chưa chọn tối hơn
                          : Colors.grey.shade800,
                      // SỬA ĐỔI: Giảm kích thước icon
                      size: 22, // Giảm từ 26
                      // SỬA ĐỔI: Giảm độ đậm của icon
                      weight: 400.0, // Giảm từ 700.0
                    ),
                    // SỬA ĐỔI: Giảm khoảng cách giữa icon và text
                    const SizedBox(width: 12), // Giảm từ 16
                    Expanded(
                      child: Text(
                        item['title'] as String,
                        style: TextStyle(
                          // SỬA ĐỔI: Giảm độ đậm của font
                          fontWeight: FontWeight.w600, // Giảm từ w700
                          // SỬA ĐỔI: Giảm kích thước font
                          fontSize: 14, // Giảm từ 16
                          color: isSelected
                              ? const Color.fromARGB(255, 14, 19, 146)
                              // SỬA ĐỔI: Làm cho text chưa chọn tối hơn
                              : Colors.grey.shade800,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

          // BỔ SUNG: Thêm Divider sau mục 'Mua lại' (index == 2)
          if (index == 2) {
            return Column(
              children: [
                menuItem,
                Divider(
                  height: 16,
                  indent: 20,
                  endIndent: 20,
                  color: Colors.grey.shade300,
                ),
              ],
            );
          }

          return menuItem;
        }),
        Divider(
          height: 16,
          indent: 20,
          endIndent: 20,
          color: Colors.grey.shade300,
        ),
        _buildMenuItem(
          context: context,
          icon: Icons.logout_rounded,
          title: 'Đăng xuất',
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
  }) {
    // SỬA ĐỔI: Làm cho text tối hơn
    final Color itemColor = Colors.grey.shade800; // Đổi từ shade700

    void _handleMenuTap() async {
      if (title == 'Đăng xuất') {
        // ✅ Xử lý đăng xuất
        // AuthCubit.logout() sẽ:
        // 1. Gọi API /users/logout với refreshToken + fcmToken
        // 2. Xóa SecureStorage (tokens, FCM, user data)
        // 3. Xóa Hive cache (orders, cart, products, notifications, etc.)
        // 4. Disconnect WebSocket
        // 5. Firebase signOut
        // 6. Emit AuthUnauthenticated -> GoRouter redirect về "/"
        print('🚪 [ProfileCombination] User clicked logout');
        context.read<AuthCubit>().logout();
      }
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _handleMenuTap,
        hoverColor: const Color(0xFFECF0F9),
        child: Padding(
          // SỬA ĐỔI: Giảm padding dọc
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Row(
            children: [
              // SỬA ĐỔI: Cập nhật icon size và weight
              Icon(
                icon,
                color: itemColor,
                size: 22,
                weight: 400.0,
              ), // Giảm từ 26/700
              // SỬA ĐỔI: Giảm khoảng cách
              const SizedBox(width: 12), // Giảm từ 16
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    // SỬA ĐỔI: Cập nhật font size và weight
                    fontWeight: FontWeight.w600, // Giảm từ w700
                    fontSize: 15, // Giảm từ 16
                    color: itemColor,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
