// lib/features/9_Navbar/navbar/layout/header_mobile.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/0_auth/hover_popup.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/0_auth/popup_Info.dart';
import 'package:green_connect/features/9_Navbar/navbar/GreenConnectLogo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/0_auth/screens/layout/popup_auth.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/features/9_Navbar/navbar/widgets/search_bar_simple.dart';

import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_state.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/features/20_Notify/widgets/customer_notification_bell.dart';
import 'package:green_connect/features/0_auth/helpers/role_checker.dart';
import 'package:green_connect/core/widgets/unified_user_avatar_widget.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';

// BỔ SUNG "implements PreferredSizeWidget"
class HeaderMobile extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController searchController;
  final bool showDrawerIcon; // Biến để ẩn/hiện icon drawer
  final List<CartItem> cartItems; // ✅ Danh sách cart items từ state management
  final List<String>? searchHistory;
  final Function(String)? onAddSearchHistory;
  final Function(String)? onRemoveSearchHistory;
  final Function()? onClearSearchHistory;

  const HeaderMobile({
    super.key,
    required this.searchController,
    this.showDrawerIcon = true, // Mặc định hiển thị
    this.cartItems = const [], // Mặc định rỗng
    this.searchHistory,
    this.onAddSearchHistory,
    this.onRemoveSearchHistory,
    this.onClearSearchHistory,
  });

  // BỔ SUNG HÀM NÀY ĐỂ CUNG CẤP CHIỀU CAO CHO APPBAR
  @override
  Size get preferredSize => const Size.fromHeight(114.0); // Điều chỉnh chiều cao nếu cần

  @override
  Widget build(BuildContext context) {
    // Toàn bộ code gốc của bạn được giữ nguyên
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 255, 255, 255),
        border: Border(
          bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
        ),
      ),
      child: Column(
        children: [
          _buildTopRow(context),
          const SizedBox(height: 5.0),
          _buildSearchBar(context),
        ],
      ),
    );
  }

  Widget _buildTopRow(BuildContext context) {
    return Row(
      children: [
        // Drawer icon - ẩn nếu showDrawerIcon = false
        if (showDrawerIcon)
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, size: 24, color: Colors.black87),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),
          ),
        if (showDrawerIcon) const SizedBox(width: 8),
        const GreenConnectLogo(),
        const Spacer(),
        BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            // ✅ KIỂM TRA VAI TRÒ: Chỉ hiển thị thông tin nếu là CUSTOMER
            final isCustomer = RoleChecker.isCustomer(authState);

            if (isCustomer) {
              // ✅ HIỂN THỊ THÔNG TIN NGƯỜI DÙNG KHI ĐÃ ĐĂNG NHẬP VÀ LÀ CUSTOMER
              return BlocBuilder<ProfileCubit, ProfileState>(
                // ✅ CHỈ REBUILD KHI CÓ DỮ LIỆU MỚI (tránh flash)
                buildWhen: (previous, current) => current is ProfileLoaded,
                builder: (context, profileState) {
                  // ✅ Hiển thị skeleton nếu chưa load
                  if (profileState is! ProfileLoaded) {
                    return Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade200,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 80,
                          height: 16,
                          color: Colors.grey.shade200,
                        ),
                      ],
                    );
                  }

                  return HoverPopup(
                    offsetX: -10,
                    popup: const PopupInfo(),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          // ✅ Navigate to profile orders tab when clicking avatar
                          context.go('/profile/orders');
                        },
                        borderRadius: BorderRadius.circular(6),
                        hoverColor: Colors.grey.shade100,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ✅ Unified Avatar Widget (Cloudinary + Cache)
                              const UnifiedUserAvatarWidget(radius: 15),
                              const SizedBox(width: 4),
                              // Icon dropdown
                              Icon(
                                Icons.expand_more,
                                size: 18,
                                color: Colors.grey.shade600,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            } else {
              // ❌ HIỂN THỊ NÚT ĐĂNG NHẬP KHI CHƯA ĐĂNG NHẬP
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    final authCubit = context.read<AuthCubit>();
                    showDialog(
                      context: context,
                      builder: (ctx) => BlocProvider.value(
                        value: authCubit,
                        child: const PopupAuth(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(6),
                  hoverColor: Colors.grey.shade100,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.account_circle,
                          size: 25,
                          color: Colors.black87,
                        ),
                        SizedBox(width: 6),
                        Text(
                          "Đăng nhập / Đăng kí",
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
          },
        ),
        const SizedBox(width: 5),

        // ✅ Icon thông báo với Popup + FCM listener + Bell animation (✅ Chỉ hiển với CUSTOMER)
        BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            final isCustomer = RoleChecker.isCustomer(authState);
            if (!isCustomer) return const SizedBox.shrink();

            return const CustomerNotificationBell(
              popupOffsetX: -55,
              popupOffsetY: 8,
              iconSize: 25,
            );
          },
        ),
        const SizedBox(width: 12),

        /// ✅ Icon giỏ hàng với nền xanh dương hình tròn và badge số lượng
        _buildCartIcon(context),
      ],
    );
  }

  /// Widget icon giỏ hàng với nền xanh dương hình tròn và badge
  Widget _buildCartIcon(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        int totalItemCount = 0;
        if (state is CartLoaded) {
          totalItemCount = state.cart.totalQuantity;
        }

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Nút tròn xanh dương với icon giỏ hàng
            InkWell(
              onTap: () => context.go('/checkout'),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color.fromARGB(255, 39, 29, 146),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  size: 22,
                  color: Colors.white,
                ),
              ),
            ),

            // Badge số lượng
            if (totalItemCount > 0)
              Positioned(
                right: -6,
                top: -6,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade500,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.shade500.withOpacity(0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      totalItemCount > 99 ? '99+' : '$totalItemCount',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontFamily: 'Montserrat',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return SearchBarSimple(
      controller: searchController,
      onSearch: (query) {
        // ✅ Thêm timestamp để force reload khi search với keyword giống nhau
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        context.go('/find?q=$query&t=$timestamp');
      },
    );
  }
}
