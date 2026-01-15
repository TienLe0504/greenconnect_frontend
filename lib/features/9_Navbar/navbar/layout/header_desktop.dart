// lib/widgets/header/header_desktop.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/0_auth/hover_popup.dart';
import 'package:green_connect/features/0_auth/popup_Info.dart';
import 'package:green_connect/features/0_auth/screens/layout/popup_auth.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/9_Navbar/navbar/GreenConnectLogo.dart';
import 'package:green_connect/features/9_Navbar/navbar/widgets/search_bar_simple.dart';
import 'package:green_connect/features/18_payment/widgets/AddressSelectionPopup.dart';
import 'package:green_connect/features/18_payment/widgets/delivery_date_picker.dart';

import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_state.dart';
import 'package:green_connect/features/19_popup_checkout/index.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/features/20_Notify/widgets/customer_notification_bell.dart';
import 'package:green_connect/features/0_auth/helpers/role_checker.dart';
import 'package:green_connect/core/widgets/unified_user_avatar_widget.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_bloc.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_event.dart';

class HeaderDesktop extends StatefulWidget {
  final TextEditingController searchController;
  final bool showLogo;
  final String? selectedAddress;
  final DateTime? selectedDate;
  final Function(String)? onAddressChanged;
  final Function(DateTime)? onDateChanged;
  final List<CartItem> cartItems;
  final List<String>? searchHistory;
  final Function(String)? onAddSearchHistory;
  final Function(String)? onRemoveSearchHistory;
  final Function()? onClearSearchHistory;

  const HeaderDesktop({
    super.key,
    required this.searchController,
    this.showLogo = true,
    this.selectedAddress,
    this.selectedDate,
    this.onAddressChanged,
    this.onDateChanged,
    this.cartItems = const [],
    this.searchHistory,
    this.onAddSearchHistory,
    this.onRemoveSearchHistory,
    this.onClearSearchHistory,
  });

  @override
  State<HeaderDesktop> createState() => _HeaderDesktopState();
}

class _HeaderDesktopState extends State<HeaderDesktop> {
  late String _selectedAddress;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedAddress = widget.selectedAddress ?? '94538 Fremont';
    _selectedDate = widget.selectedDate ?? DateTime.now();
  }

  @override
  void didUpdateWidget(HeaderDesktop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedAddress != null &&
        widget.selectedAddress != _selectedAddress) {
      _selectedAddress = widget.selectedAddress!;
    }
    if (widget.selectedDate != null && widget.selectedDate != _selectedDate) {
      _selectedDate = widget.selectedDate!;
    }
  }

  String _formatShortAddress(String address) {
    if (address.length > 18) {
      return '${address.substring(0, 15)}...';
    }
    return address;
  }

  String _getDeliveryDateDisplay() {
    final days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    final dayShort = days[(_selectedDate.weekday - 1) % 7];
    final dayNum = _selectedDate.day.toString().padLeft(2, '0');
    final month = _selectedDate.month.toString().padLeft(2, '0');
    return '$dayShort $dayNum/$month';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 255, 255, 255),
        border: Border(
          bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
        ),
      ),
      child: Column(
        children: [
          // HÀNG TRÊN: Tìm kiếm, Đăng nhập, Giỏ hàng, Địa chỉ
          _buildTopRow(context),
          const SizedBox(height: 5.0),
          // HÀNG DƯỚI: Các link điều hướng (Global+, Hàng mới...)
          _buildBottomRow(),
        ],
      ),
    );
  }

  Widget _buildTopRow(BuildContext context) {
    return Row(
      children: [
        // Logo bên trái với spacing bằng sidebar (220px) - chỉ hiển thị nếu showLogo = true
        if (widget.showLogo)
          SizedBox(
            width: 220,
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: GreenConnectLogo(showLogo: widget.showLogo),
            ),
          ),
        // Thanh tìm kiếm với độ rộng cố định
        Expanded(
          child: SearchBarSimple(
            controller: widget.searchController,
            onSearch: (query) {
              // ✅ Thêm timestamp để force reload khi search với keyword giống nhau
              final timestamp = DateTime.now().millisecondsSinceEpoch;
              context.go('/find?q=$query&t=$timestamp');
            },
          ),
        ),
        const SizedBox(width: 160),
        // Nếu đã đăng nhập: hiện thông tin người dùng (như ảnh)
        // Nếu chưa: hiện nút Đăng nhập / Đăng kí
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

                  // Dữ liệu từ ProfileLoaded state
                  final profile = profileState.profile;
                  final displayName = profile.fullName ?? profile.email;

                  return HoverPopup(
                    offsetX: -40,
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
                              const UnifiedUserAvatarWidget(radius: 13),
                              const SizedBox(width: 8),
                              // Tên người dùng
                              Text(
                                displayName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Montserrat',
                                ),
                              ),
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

        const SizedBox(width: 16),

        // ✅ Icon thông báo với Popup + FCM listener + Bell animation (✅ Chỉ hiển với CUSTOMER)
        BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            final isCustomer = RoleChecker.isCustomer(authState);
            if (!isCustomer) return const SizedBox.shrink();

            return const CustomerNotificationBell(
              popupOffsetX: -120,
              popupOffsetY: 8,
              iconSize: 25,
            );
          },
        ),

        const SizedBox(width: 16),

        // ✅ Giỏ hàng với hover effect và số lượng
        const CheckoutCartButton(),
      ],
    );
  }

  Widget _buildBottomRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Các link điều hướng với hover xám
        Row(
          children: [
            _buildNavLink(
              "Bán chạy",
              onTap: () {
                context.read<SidebarBloc>().add(const ResetSidebarSelection());
                context.go(
                  '/products/filter?isBestSeller=true&title=Sản phẩm bán chạy',
                );
              },
            ),
            _buildNavLink(
              "Nổi bật",
              onTap: () {
                context.read<SidebarBloc>().add(
                  const SelectSidebarItem('Nổi bật'),
                );
                context.go(
                  '/products/filter?isFeatured=true&title=Sản phẩm nổi bật',
                );
              },
            ),
            _buildNavLink(
              "mới nhất",
              onTap: () {
                context.read<SidebarBloc>().add(const ResetSidebarSelection());
                context.go(
                  '/products/filter?isNew=true&title=Sản phẩm mới nhất',
                );
              },
            ),
            _buildNavLink(
              "Khuyến mãi",
              onTap: () {
                context.read<SidebarBloc>().add(
                  const SelectSidebarItem('Khuyến mãi'),
                );
                context.go(
                  '/products/filter?isOnSale=true&title=Sản phẩm khuyến mãi',
                );
              },
            ),
            _buildNavLink(
              "Miễn phí vận chuyển cho đơn hàng trong bán kính 5km",
              color: const Color.fromARGB(255, 246, 92, 149),
            ),
          ],
        ),
        // Thông tin giao hàng với hover
        // Row(
        //   children: [
        //     // ✅ Địa điểm
        //     Material(
        //       color: Colors.transparent,
        //       child: InkWell(
        //         onTap: () {
        //           showDialog(
        //             context: context,
        //             builder: (context) => AddressSelectionPopup(
        //               groupedAddresses: {
        //                 'Địa chỉ giao hàng': [
        //                   '94538 Fremont',
        //                   '123 Nguyễn Hữu Cảnh, Quận 1, TP.HCM',
        //                   '456 Lê Lợi, Quận 3, TP.HCM',
        //                 ],
        //               },
        //               currentAddress: _selectedAddress,
        //             ),
        //           ).then((value) {
        //             if (value != null) {
        //               setState(() {
        //                 _selectedAddress = value;
        //               });
        //               widget.onAddressChanged?.call(value);
        //             }
        //           });
        //         },
        //         borderRadius: BorderRadius.circular(6),
        //         hoverColor: Colors.grey.shade100,
        //         child: Padding(
        //           padding: const EdgeInsets.symmetric(
        //             horizontal: 6,
        //             vertical: 4,
        //           ),
        //           child: Row(
        //             mainAxisSize: MainAxisSize.min,
        //             children: [
        //               const Icon(
        //                 Icons.location_on_outlined,
        //                 size: 18,
        //                 color: Colors.black87,
        //                 // fontWeight: FontWeight.w700,
        //               ),
        //               const SizedBox(width: 4),
        //               SizedBox(
        //                 width: 100,
        //                 child: Text(
        //                   _formatShortAddress(_selectedAddress),
        //                   style: const TextStyle(
        //                     fontSize: 12,
        //                     color: Colors.black87,
        //                     fontWeight: FontWeight.w700,
        //                     fontFamily: 'Montserrat',
        //                   ),
        //                   overflow: TextOverflow.ellipsis,
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //       ),
        //     ),
        //     const SizedBox(width: 8),
        //     // ✅ Ngày giao
        //     Material(
        //       color: Colors.transparent,
        //       child: InkWell(
        //         onTap: () {
        //           showDialog(
        //             context: context,
        //             builder: (context) => DeliveryDatePicker(
        //               selectedDate: _selectedDate,
        //               onDateSelected: (selectedDate) {
        //                 setState(() {
        //                   _selectedDate = selectedDate;
        //                 });
        //                 widget.onDateChanged?.call(selectedDate);
        //               },
        //             ),
        //           );
        //         },
        //         borderRadius: BorderRadius.circular(6),
        //         hoverColor: Colors.grey.shade100,
        //         child: Padding(
        //           padding: const EdgeInsets.symmetric(
        //             horizontal: 6,
        //             vertical: 4,
        //           ),
        //           child: Row(
        //             mainAxisSize: MainAxisSize.min,
        //             children: [
        //               const Icon(
        //                 Icons.calendar_today,
        //                 size: 18,
        //                 color: Colors.black87,
        //                 // fontWeight: FontWeight.w700,
        //               ),
        //               const SizedBox(width: 4),
        //               Text(
        //                 _getDeliveryDateDisplay(),
        //                 style: const TextStyle(
        //                   fontSize: 12,
        //                   color: Colors.black87,
        //                   fontWeight: FontWeight.w700,
        //                   fontFamily: 'Montserrat',
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //       ),
        //     ),
        //   ],
        // ),
      ],
    );
  }

  Widget _buildNavLink(String text, {Color? color, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(right: 20.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          hoverColor: Colors.grey.shade100,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700, // In đậm hơn
                color: color ?? Colors.black87,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
