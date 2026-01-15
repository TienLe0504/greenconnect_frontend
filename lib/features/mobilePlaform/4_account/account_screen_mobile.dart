// lib/features/13_account/layout/account_screen_mobile.dart
// (Bạn có thể điều chỉnh đường dẫn file này cho phù hợp)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/mobilePlaform/2_header/account_header_mobile.dart';

// Import các file layout
import 'package:green_connect/features/mobilePlaform/2_header/mobile_scafold.dart';
import 'package:green_connect/features/9_Navbar/navbar/layout/bottom_navigation.dart';

// Import các file logic và widget từ project
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_state.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_cubit.dart';
import 'package:green_connect/features/13_account/form_order/repositories/form_order_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/orders/order_repository_impl.dart';
import 'package:green_connect/core/widgets/unified_user_avatar_widget.dart';
import 'package:green_connect/features/mobilePlaform/4_account/order_mobile.dart/order_body_mobile.dart';
import 'package:green_connect/features/mobilePlaform/4_account/save_buyagain/save_buy.dart';
import 'package:green_connect/features/mobilePlaform/4_account/discount/discount_mobile.dart';
import 'package:green_connect/features/mobilePlaform/4_account/point/point_mobile.dart';
import 'package:green_connect/features/mobilePlaform/4_account/setting/setting_mobile.dart';
import 'package:green_connect/features/mobilePlaform/4_account/support/support_mobile.dart';
import 'package:green_connect/features/mobilePlaform/0_auth/screens/screen_auth_mobile.dart';
import 'package:green_connect/features/mobilePlaform/1_home/screens/home_screen_mobile.dart';
import 'package:green_connect/features/0_auth/helpers/role_checker.dart';

class AccountScreenMobile extends StatelessWidget {
  const AccountScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ Chỉ cung cấp FormOrderCubit - UserProfileCubit đã có trong bloc_providers.dart
    return BlocProvider(
      create: (context) => FormOrderCubit(
        repository: FormOrderRepositoryImpl(
          orderRepository: OrderRepositoryImpl(),
        ),
      ),
      child: const _AccountScreenMobileContent(),
    );
  }
}

class _AccountScreenMobileContent extends StatefulWidget {
  const _AccountScreenMobileContent();

  @override
  State<_AccountScreenMobileContent> createState() =>
      _AccountScreenMobileContentState();
}

class _AccountScreenMobileContentState
    extends State<_AccountScreenMobileContent> {
  final ScrollController _scrollController = ScrollController();
  bool _showBorder = false;
  int _currentBottomNavIndex = 3; // Tài khoản = 3

  @override
  void initState() {
    super.initState();
    // Lắng nghe scroll để bật/tắt border
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final showBorder = _scrollController.offset > 10.0;
    if (_showBorder != showBorder) {
      setState(() {
        _showBorder = showBorder;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MobileScaffold(
      appBar: AccountHeaderMobile(showBorder: _showBorder),

      // ✅ Đơn giản: chỉ truyền index
      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: _currentBottomNavIndex,
        onTap: (index) {
          setState(() => _currentBottomNavIndex = index);
        },
      ),

      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          // ✅ KIỂM TRA VAI TRÒ: Chỉ hiển thị nội dung nếu là CUSTOMER
          if (!RoleChecker.isCustomer(authState)) {
            return _buildUnauthenticatedUI(context);
          }

          // Nếu đã đăng nhập, hiển thị UI bình thường
          return Container(
            // SỬA ĐỔI: Nền gradient (giống ảnh)
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Colors.white,
                  const Color(0xFFF5F6F8).withOpacity(0.7), // Màu xám xanh nhạt
                  const Color(0xFFF5F6F8),
                ],
                stops: const [0.0, 0.2, 0.8, 1.0],
              ),
            ),
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  // Khoảng đệm để nội dung bắt đầu bên dưới AppBar
                  SizedBox(
                    height: kToolbarHeight + MediaQuery.of(context).padding.top,
                  ),

                  // --- 1. Phần Thông tin User ---
                  _buildUserInfoSection(context),

                  // --- 2. Phần Đơn hàng ---
                  _buildOrderSection(context),

                  // --- 3. Menu chính ---
                  _buildPrimaryMenu(context),

                  // --- 4. Menu Cài đặt & Hỗ trợ ---
                  _buildSecondaryMenu(context),

                  // SỬA ĐỔI: Tách ID và Đăng xuất thành 2 card
                  // --- 5. ID ---
                  _buildInfoMenu(context),

                  // --- 6. Đăng xuất ---
                  _buildLogoutMenu(context),

                  const SizedBox(height: 100), // Khoảng trống dưới cùng
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // == CÁC WIDGET BUILD HELPER ==

  /// 1. Widget Thông tin User
  Widget _buildUserInfoSection(BuildContext context) {
    // SỬA ĐỔI: Thêm khoảng cách (vertical: 8.0)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16.0),
      child: BlocBuilder<UserProfileCubit, UserProfileState>(
        builder: (context, profileState) {
          if (profileState is! UserProfileLoaded) {
            // Hiển thị skeleton loading
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 120, height: 24, color: Colors.grey[200]),
                    const SizedBox(height: 8),
                    Container(width: 150, height: 16, color: Colors.grey[200]),
                  ],
                ),
                CircleAvatar(radius: 28, backgroundColor: Colors.grey[200]),
              ],
            );
          }
          // Hiển thị khi đã load
          final displayName = profileState.user.fullName;
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  const SizedBox(height: 4),
                  // TODO: Thay "Bronze Rewards" bằng rank thực tế
                  Row(
                    children: [
                      Text(
                        'Bronze Rewards',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.orange[700],
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 12,
                        color: Colors.orange[700],
                      ),
                    ],
                  ),
                ],
              ),
              // ✅ Dùng UnifiedUserAvatarWidget thay vì UserAvatarWidget
              const UnifiedUserAvatarWidget(radius: 28),
            ],
          );
        },
      ),
    );
  }

  /// 2. Widget Đơn hàng
  Widget _buildOrderSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8.0),
      child: Container(
        decoration: _cardDecoration(),
        child: Column(
          children: [
            _buildMenuItem(
              context,
              icon: Icons.list_alt_rounded, // Icon từ code cũ
              title: 'Đơn hàng của tôi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const OrderScreenMobile(),
                  ),
                );
              },
            ),
            // SỬA ĐỔI: Divider mỏng hơn
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: Colors.grey[200],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildOrderStatusIcon(
                    icon: Icons.pending_actions_outlined,
                    label: 'Đang chờ',
                  ),
                  _buildOrderStatusIcon(
                    icon: Icons.inventory_2_outlined,
                    label: 'Chưa giao',
                  ),
                  _buildOrderStatusIcon(
                    icon: Icons.local_shipping_outlined,
                    label: 'Đã giao',
                  ),
                  _buildOrderStatusIcon(
                    icon: Icons.chat_outlined,
                    label: 'Sẽ nhận xét',
                  ),
                  _buildOrderStatusIcon(
                    icon: Icons.assignment_return_outlined,
                    label: 'Hoàn trả',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3. Menu Chính (Lưu, Mua lại, Điểm, Giảm giá)
  Widget _buildPrimaryMenu(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8.0),
      child: Container(
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildMenuItem(
                    context,
                    icon: Icons.favorite_border_rounded, // Icon từ code cũ
                    title: 'Món hàng đã lưu',
                    onTap: () {
                      // ✅ Navigate to MyListMobile with 'saved' tab
                      final cubit = context.read<FormOrderCubit>();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BlocProvider.value(
                            value: cubit,
                            child: MyListMobile(
                              onClose: () => Navigator.pop(context),
                              initialTab: 'saved', // ✅ Open 'saved' tab
                            ),
                          ),
                        ),
                      );
                    },
                    showArrow: false, // Ẩn mũi tên
                  ),
                ),
                // SỬA ĐỔI: Divider mỏng
                Container(
                  height: 40,
                  width: 1,
                  color: Colors.grey[200],
                ), // Vạch ngăn
                Expanded(
                  child: _buildMenuItem(
                    context,
                    icon: Icons.replay_rounded, // Icon từ code cũ
                    title: 'Mua lại',
                    onTap: () {
                      // ✅ Navigate to MyListMobile with 'buyagain' tab
                      final cubit = context.read<FormOrderCubit>();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BlocProvider.value(
                            value: cubit,
                            child: MyListMobile(
                              onClose: () => Navigator.pop(context),
                              initialTab: 'buyagain', // ✅ Open 'buyagain' tab
                            ),
                          ),
                        ),
                      );
                    },
                    showArrow: false, // Ẩn mũi tên
                  ),
                ),
              ],
            ),
            // SỬA ĐỔI: Divider mỏng
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: Colors.grey[200],
            ),
            _buildMenuItem(
              context,
              icon: Icons.star_border_rounded, // Icon từ code cũ
              title: 'Điểm GreenConnect!',
              onTap: () {
                debugPrint('Điều hướng đến Điểm');
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const PointMobile()),
                );
              },
            ),
            // SỬA ĐỔI: Divider mỏng
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: Colors.grey[200],
            ),
            _buildMenuItem(
              context,
              icon: Icons.local_offer_outlined, // Icon từ code cũ
              title: 'Phiếu giảm giá',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DiscountMobile(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 4. Menu Cài đặt & Hỗ trợ
  Widget _buildSecondaryMenu(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8.0),
      child: Container(
        decoration: _cardDecoration(),
        child: Column(
          children: [
            _buildMenuItem(
              context,
              icon: Icons.settings_outlined,
              title: 'Cài đặt',
              onTap: () {
                // ✅ DÙNG BlocProvider.value để share cùng UserProfileCubit instance
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BlocProvider.value(
                      value: context.read<UserProfileCubit>(),
                      child: const SettingMobile(),
                    ),
                  ),
                );
              },
            ),
            // SỬA ĐỔI: Divider mỏng
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: Colors.grey[200],
            ),
            _buildMenuItem(
              context,
              icon: Icons.help_outline_rounded, // Icon từ code cũ
              title: 'Trung tâm hỗ trợ',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SupportMobile(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 5. Menu ID (Tách riêng)
  Widget _buildInfoMenu(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8.0),
      child: Container(
        decoration: _cardDecoration(),
        child: BlocBuilder<UserProfileCubit, UserProfileState>(
          builder: (context, profileState) {
            String userCode = '...';
            if (profileState is UserProfileLoaded) {
              final code = profileState.user.userCode;
              userCode = code?.toString() ?? profileState.user.id;
            }
            return _buildMenuItem(
              context,
              icon: Icons.person_outline,
              title: 'ID: $userCode',
              showArrow: false, // Ẩn mũi tên
              onTap: () {},
            );
          },
        ),
      ),
    );
  }

  /// 6. Nút Đăng xuất (Tách riêng)
  Widget _buildLogoutMenu(BuildContext context) {
    return Padding(
      // SỬA ĐỔI: Thêm khoảng cách trên
      padding: const EdgeInsets.fromLTRB(0, 8.0, 0, 8.0),
      child: Container(
        decoration: _cardDecoration(), // Dùng chung style card
        child: InkWell(
          onTap: () async {
            // ✅ Hiển thị dialog xác nhận
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Xác nhận đăng xuất'),
                content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Hủy'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text(
                      'Đăng xuất',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );

            // ✅ Nếu xác nhận, thực hiện đăng xuất
            if (confirm == true && context.mounted) {
              await context.read<AuthCubit>().logout();

              // ✅ Điều hướng về trang chủ (giống bottom nav)
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreenMobile()),
                );
              }
            }
          },
          borderRadius: BorderRadius.circular(0),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: const Center(
              child: Text(
                'Đăng xuất',
                style: TextStyle(
                  fontSize: 15,
                  // SỬA ĐỔI: Màu chữ giống ảnh
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Helper chung để tạo một hàng menu
  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool showArrow = true,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey[700], size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Montserrat',
                ),
              ),
            ),
            if (showArrow)
              Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  /// Helper cho các icon trạng thái đơn hàng
  Widget _buildOrderStatusIcon({
    required IconData icon,
    required String label,
  }) {
    return InkWell(
      onTap: () {
        // ✅ Điều hướng đến trang Đơn hàng của tôi
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const OrderScreenMobile()),
        );
      },
      borderRadius: BorderRadius.circular(0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          children: [
            Icon(icon, color: Colors.grey[700], size: 26),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[700],
                fontFamily: 'Montserrat',
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper cho viền và bo góc của các card
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(0),
      // SỬA ĐỔI: Shadow tinh tế hơn
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04), // Rất mờ
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  /// UI hiển thị khi chưa đăng nhập
  Widget _buildUnauthenticatedUI(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            Colors.white,
            const Color(0xFFF5F6F8).withOpacity(0.7),
            const Color(0xFFF5F6F8),
          ],
          stops: const [0.0, 0.2, 0.8, 1.0],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: kToolbarHeight + MediaQuery.of(context).padding.top,
                ),
                // Icon hoặc hình ảnh
                Icon(Icons.person_outline, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 24),

                // Tiêu đề
                Text(
                  'Vui lòng đăng nhập',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontFamily: 'Montserrat',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Mô tả
                Text(
                  'Bạn cần đăng nhập hoặc tạo tài khoản để truy cập các tính năng này',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontFamily: 'Montserrat',
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 36),

                // Nút Đăng nhập / Đăng ký
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // ✅ Điều hướng đến màn hình đăng nhập/đăng ký mobile
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ScreenAuthMobile(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0074E9),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Đăng nhập / Đăng ký',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
