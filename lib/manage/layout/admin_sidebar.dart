import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/manage/common/sidebar_scroll_service.dart';
import 'package:green_connect/manage/common/admin_green_connect_logo.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/core/auth/auth_notifier.dart';
import 'package:green_connect/BLoCPattern/core/auth/user_role.dart';

class AdminSidebar extends StatefulWidget {
  final String currentRoute;

  const AdminSidebar({Key? key, required this.currentRoute}) : super(key: key);

  @override
  State<AdminSidebar> createState() => _AdminSidebarState();
}

class _AdminSidebarState extends State<AdminSidebar> {
  // ✅ Tự quản lý ScrollController với initialScrollOffset từ Service
  late final ScrollController _scrollController;
  final SidebarScrollService _scrollService = SidebarScrollService();

  // Lấy user roles từ AuthNotifier
  List<String> get _userRoles => AuthNotifier.instance.userRoles;

  @override
  void initState() {
    super.initState();

    // ✅ Khởi tạo ScrollController với vị trí đã lưu từ Service
    final savedOffset = _scrollService.savedScrollOffset;
    _scrollController = ScrollController(initialScrollOffset: savedOffset);

    print('📜 [AdminSidebar] initState:');
    print('   - Controller hashCode: ${_scrollController.hashCode}');
    print('   - Initial scroll offset: $savedOffset');

    // ✅ Lắng nghe thay đổi từ AuthNotifier để rebuild sidebar
    AuthNotifier.instance.addListener(_onAuthChanged);
    print('🔔 [AdminSidebar] Listening to AuthNotifier changes');
  }

  @override
  void dispose() {
    // ✅ Lưu vị trí scroll cuối cùng trước khi dispose (fallback)
    if (_scrollController.hasClients) {
      _scrollService.saveScrollOffset(_scrollController.offset);
      print(
        '📜 [AdminSidebar] Saved scroll on dispose: ${_scrollController.offset}',
      );
    }

    // ✅ Dispose local ScrollController
    _scrollController.dispose();

    // ✅ Hủy listener
    AuthNotifier.instance.removeListener(_onAuthChanged);
    print('🔕 [AdminSidebar] Disposed controller and removed listener');
    super.dispose();
  }

  /// Callback khi AuthNotifier thay đổi
  void _onAuthChanged() {
    print('🔄 [AdminSidebar] Auth state changed, rebuilding sidebar...');
    print('   Roles: ${AuthNotifier.instance.userRoles}');
    setState(() {
      // Rebuild để cập nhật menu items theo roles mới
    });
  }

  // Danh sách menu items với quyền truy cập
  List<SidebarItem> get menuItems {
    final items = <SidebarItem>[];
    final roles = _userRoles;

    // Dashboard - chỉ ADMIN
    if (roles.contains(UserRole.admin)) {
      items.add(
        SidebarItem(
          icon: Icons.dashboard_outlined,
          label: 'Dashboard',
          route: '/manage/dashboard',
        ),
      );
    }

    // Quản lý Khách hàng - ADMIN, CUSTOMER_SUPPORT
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.customerSupport)) {
      items.add(
        SidebarItem(
          icon: Icons.people_outline,
          label: 'Quản lý Khách hàng',
          route: '/manage/customers',
        ),
      );
    }

    // Quản lý Nhân viên - chỉ ADMIN
    if (roles.contains(UserRole.admin)) {
      items.add(
        SidebarItem(
          icon: Icons.admin_panel_settings_outlined,
          label: 'Quản lý Nhân viên',
          route: '/manage/staff',
        ),
      );
    }

    // Sản phẩm - ADMIN, PRODUCT_MANAGER
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.productManager)) {
      items.add(
        SidebarItem(
          icon: Icons.shopping_bag_outlined,
          label: 'Sản phẩm',
          route: '/manage/products',
        ),
      );
    }

    // Đơn hàng - ADMIN, ORDER_MANAGER
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.orderManager)) {
      items.add(
        SidebarItem(
          icon: Icons.receipt_long_outlined,
          label: 'Đơn hàng',
          route: '/manage/orders',
        ),
      );
    }

    // Quản lý Đánh giá - ADMIN, CUSTOMER_SUPPORT
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.customerSupport)) {
      items.add(
        SidebarItem(
          icon: Icons.reviews_outlined,
          label: 'Quản lý Đánh giá',
          route: '/manage/reviews',
        ),
      );
    }

    // Yêu cầu hỗ trợ - ADMIN, CUSTOMER_SUPPORT
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.customerSupport)) {
      items.add(
        SidebarItem(
          icon: Icons.support_agent_outlined,
          label: 'Yêu cầu hỗ trợ',
          route: '/manage/requests',
        ),
      );
    }

    // Tin nhắn - ADMIN, CUSTOMER_SUPPORT
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.customerSupport)) {
      items.add(
        SidebarItem(
          icon: Icons.chat_bubble_outline,
          label: 'Tin nhắn',
          route: '/manage/messages',
        ),
      );
    }

    // Voucher - ADMIN, MARKETING_MANAGER
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.marketingManager)) {
      items.add(
        SidebarItem(
          icon: Icons.local_offer_outlined,
          label: 'Voucher',
          route: '/manage/vouchers',
        ),
      );
    }

    // Khuyến mãi - ADMIN, MARKETING_MANAGER
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.marketingManager)) {
      items.add(
        SidebarItem(
          icon: Icons.campaign_outlined,
          label: 'Khuyến mãi',
          route: '/manage/promotions',
        ),
      );
    }

    // Danh mục - ADMIN, PRODUCT_MANAGER
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.productManager)) {
      items.add(
        SidebarItem(
          icon: Icons.category_outlined,
          label: 'Danh mục',
          route: '/manage/categories',
        ),
      );
    }

    // Nhà cung cấp - ADMIN, PRODUCT_MANAGER
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.productManager)) {
      items.add(
        SidebarItem(
          icon: Icons.store_outlined,
          label: 'Nhà cung cấp',
          route: '/manage/suppliers',
        ),
      );
    }

    // Thông báo - ADMIN, CUSTOMER_SUPPORT
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.customerSupport)) {
      items.add(
        SidebarItem(
          icon: Icons.notifications_outlined,
          label: 'Thông báo',
          route: '/manage/notifications',
        ),
      );
    }

    // Báo cáo - ADMIN, CUSTOMER_SUPPORT
    if (roles.contains(UserRole.admin) ||
        roles.contains(UserRole.customerSupport)) {
      items.add(
        SidebarItem(
          icon: Icons.assessment_outlined,
          label: 'Báo cáo',
          route: '/manage/reports/new',
        ),
      );
    }

    // Báo cáo Phân tích Mới - ADMIN, CUSTOMER_SUPPORT
    // if (roles.contains(UserRole.admin) ||
    //     roles.contains(UserRole.customerSupport)) {
    //   items.add(
    //     SidebarItem(
    //       icon: Icons.analytics_outlined,
    //       label: 'Báo cáo Phân tích',
    //       route: '/manage/reports/new',
    //     ),
    //   );
    // }

    // Cài đặt - chỉ ADMIN
    if (roles.contains(UserRole.admin)) {
      items.add(
        SidebarItem(
          icon: Icons.settings_outlined,
          label: 'Cài đặt',
          route: '/manage/settings',
        ),
      );
    }

    // Hồ Sơ Của Tôi - tất cả người dùng
    items.add(
      SidebarItem(
        icon: Icons.account_circle_outlined,
        label: 'Hồ Sơ Của Tôi',
        route: '/manage/profile',
      ),
    );

    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      color: AdminColors.sidebarBg,
      child: Column(
        children: [
          // Logo & Title - ✅ Sử dụng AdminGreenConnectLogo (không có click/cursor)
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ Logo admin - KHÔNG có click và cursor pointer
                const AdminGreenConnectLogo(showLogo: true),
                const SizedBox(height: 12),
                // Admin Panel badge
                const Text(
                  'Admin Panel',
                  style: TextStyle(
                    color: AdminColors.sidebarText,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Menu Items - ✅ Sử dụng local ScrollController với physics
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  ...menuItems.map((item) => _buildMenuItem(item)).toList(),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Logout Button
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // ✅ Gọi AuthCubit để logout
                  context.read<AuthCubit>().logout();
                  print('🔓 Admin logged out from sidebar');
                  // GoRouter sẽ tự động redirect về /manage/login
                },
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Đăng xuất'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.error,
                  foregroundColor: AdminColors.textInverse,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(SidebarItem item) {
    // ✅ Highlight menu khi ở chính route đó hoặc ở nested route (vd: /manage/customers/123)
    final isActive = widget.currentRoute.startsWith(item.route);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            print('📜 [AdminSidebar] Menu clicked: ${item.label}');
            print('   - Current route: ${widget.currentRoute}');
            print('   - Target route: ${item.route}');

            // ✅ Lưu vị trí scroll TRƯỚC KHI navigate
            if (_scrollController.hasClients) {
              try {
                // Lưu offset hiện tại thông qua method của Service
                _scrollService.saveScrollOffset(_scrollController.offset);
                print(
                  '   - Saved scroll position: ${_scrollController.offset}',
                );
              } catch (e) {
                print('⚠️ [AdminSidebar] Error saving scroll: $e');
              }
            }

            // ✅ Navigation - Widget cũ sẽ dispose, widget mới sẽ init với saved offset
            try {
              context.go(item.route);
              print('✅ [AdminSidebar] Navigation triggered to ${item.route}');
            } catch (e) {
              print('❌ [AdminSidebar] Navigation error: $e');
            }
          },
          hoverColor: AdminColors.sidebarItemHover,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: isActive
                  ? AdminColors.sidebarItemActive.withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: isActive
                  ? Border(
                      left: BorderSide(color: AdminColors.primary, width: 4),
                    )
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  color: isActive
                      ? AdminColors.primary
                      : AdminColors.sidebarText,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: isActive
                          ? AdminColors.primary
                          : AdminColors.sidebarText,
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Model for sidebar menu item
class SidebarItem {
  final IconData icon;
  final String label;
  final String route;

  SidebarItem({required this.icon, required this.label, required this.route});
}
