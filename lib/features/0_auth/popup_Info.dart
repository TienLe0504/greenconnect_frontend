import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_state.dart';
import 'package:green_connect/core/widgets/unified_user_avatar_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/0_auth/helpers/role_checker.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';

class PopupInfo extends StatelessWidget {
  const PopupInfo({super.key});

  @override
  Widget build(BuildContext context) {
    const double popupWidth = 340.0;

    return Card(
      color: Colors.white,
      elevation: 8.0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: SizedBox(
        width: popupWidth,
        // Giới hạn chiều cao và cho phép cuộn để tránh tràn màn hình
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxHeight: 550, // Chiều cao tối đa, bạn có thể điều chỉnh
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Phần 1: Thông tin User (giao diện mới)
                _buildUserInfoSection(),
                const SizedBox(height: 8),

                // Phần 3: Danh sách Menu (giữ nguyên các mục của bạn)
                _buildMenuItem(
                  context: context,
                  icon: Icons.list_alt_rounded,
                  title: 'Đơn hàng của bạn',
                  route: '/profile/orders',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons
                      .favorite_border_rounded, // Sử dụng icon này cho "Món hàng đã lưu"
                  title: 'Món hàng đã lưu',
                  route: '/profile/saved',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.replay_rounded,
                  title: 'Mua lại',
                  route: '/profile/buy-again',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.star_border_rounded,
                  title: 'Điểm GreenConnect!',
                  route: '/profile/points',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.local_offer_outlined,
                  title: 'Phiếu giảm giá',
                  route: '/profile/vouchers',
                ),
                const Divider(height: 16, indent: 20, endIndent: 20),
                _buildMenuItem(
                  context: context,
                  icon: Icons.settings_outlined,
                  title: 'Cài đặt',
                  route: '/profile/settings',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.help_outline_rounded,
                  title: 'Trung tâm hỗ trợ',
                  route: '/profile/support',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.notifications_none_outlined,
                  title: 'Thông báo',
                  route: '/profile/notifications',
                ),
                const Divider(height: 16, indent: 20, endIndent: 20),
                _buildMenuItem(
                  context: context,
                  icon: Icons.logout_rounded,
                  title: 'Đăng xuất',
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget con cho thông tin người dùng (Giao diện mới)
  Widget _buildUserInfoSection() {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        // ✅ KIỂM TRA VAI TRÒ: Chỉ hiển thị nếu là CUSTOMER
        if (!RoleChecker.isCustomer(authState)) {
          // Nếu là ADMIN hoặc chưa đăng nhập -> không hiển thị
          return const SizedBox.shrink();
        }

        return BlocBuilder<ProfileCubit, ProfileState>(
          // ✅ CHỈ REBUILD KHI CÓ DỮ LIỆU MỚI (tránh flash về default)
          buildWhen: (previous, current) => current is ProfileLoaded,
          builder: (context, profileState) {
            // ✅ Hiển thị skeleton nếu chưa load
            if (profileState is! ProfileLoaded) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 120,
                            height: 24,
                            color: Colors.grey.shade200,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 80,
                            height: 12,
                            color: Colors.grey.shade200,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.shade200,
                      ),
                    ),
                  ],
                ),
              );
            }

            // ✅ Dữ liệu từ ProfileLoaded state
            final profile = profileState.profile;
            String displayName = profile.fullName ?? profile.email;
            String userCode = profile.userCode?.toString() ?? 'N/A';

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  // Tên và thông tin hạng (đẩy sang trái)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 26,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Id: $userCode',
                          style: TextStyle(
                            color: Colors.blue.shade600,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Avatar
                  _buildAvatar(profile.avatarUrl),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAvatar(String? avatarUrl) {
    // ✅ Dùng UnifiedUserAvatarWidget với showOnlineIndicator
    return const UnifiedUserAvatarWidget(radius: 28, showOnlineIndicator: true);
  }

  // Widget helper để tạo một item trong menu (Giao diện mới)
  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? route,
    bool isHighlighted = false,
  }) {
    // Định nghĩa một màu xám chung để icon và chữ dùng chung
    final Color itemColor = Colors.grey.shade700;

    void _handleMenuTap() async {
      if (route != null) {
        // Điều hướng đến trang mong muốn
        context.go(route);
      } else if (title == 'Đăng xuất') {
        // ✅ Xử lý đăng xuất
        // AuthCubit.logout() sẽ:
        // 1. Gọi API /users/logout với refreshToken + fcmToken
        // 2. Xóa SecureStorage (tokens, FCM, user data)
        // 3. Xóa Hive cache (orders, cart, products, etc.)
        // 4. Disconnect WebSocket
        // 5. Firebase signOut
        // 6. Emit AuthUnauthenticated -> GoRouter redirect về "/"
        print('🚪 [PopupInfo] User clicked logout');
        context.read<AuthCubit>().logout();
      }
    }

    return Material(
      color: isHighlighted ? Colors.grey.shade100 : Colors.transparent,
      child: InkWell(
        onTap: _handleMenuTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Row(
            children: [
              Icon(
                icon,
                color: itemColor, // Dùng màu đã định nghĩa
                size: 22,
                weight: 700.0,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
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
