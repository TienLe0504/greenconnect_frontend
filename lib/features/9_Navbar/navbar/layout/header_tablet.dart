// lib/features/9_Navbar/navbar/layout/header_tablet.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/0_auth/hover_popup.dart';
import 'package:green_connect/features/0_auth/popup_Info.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/features/0_auth/screens/layout/popup_auth.dart';
import 'package:green_connect/features/9_Navbar/navbar/GreenConnectLogo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/19_popup_checkout/index.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/profile/profile_state.dart';
import 'package:green_connect/features/16_CheckOut/Widget/CheckOutScreen.dart';
import 'package:green_connect/features/18_payment/widgets/AddressSelectionPopup.dart';
import 'package:green_connect/features/18_payment/widgets/delivery_date_picker.dart';
import 'package:green_connect/features/9_Navbar/navbar/widgets/search_bar_simple.dart';
import 'package:green_connect/features/20_Notify/widgets/customer_notification_bell.dart';
import 'package:green_connect/features/0_auth/helpers/role_checker.dart';
import 'package:green_connect/core/widgets/unified_user_avatar_widget.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_bloc.dart';
import 'package:green_connect/features/9_Navbar/navbar/sidebar_event.dart';

class HeaderTablet extends StatefulWidget implements PreferredSizeWidget {
  final TextEditingController searchController;
  final bool showDrawerIcon;
  final List<CartItem> cartItems;
  final String? selectedAddress;
  final DateTime? selectedDate;
  final Function(String)? onAddressChanged;
  final Function(DateTime)? onDateChanged;
  final List<String>? searchHistory;
  final Function(String)? onAddSearchHistory;
  final Function(String)? onRemoveSearchHistory;
  final Function()? onClearSearchHistory;

  const HeaderTablet({
    super.key,
    required this.searchController,
    this.showDrawerIcon = true,
    this.cartItems = const [],
    this.selectedAddress,
    this.selectedDate,
    this.onAddressChanged,
    this.onDateChanged,
    this.searchHistory,
    this.onAddSearchHistory,
    this.onRemoveSearchHistory,
    this.onClearSearchHistory,
  });

  @override
  Size get preferredSize => const Size.fromHeight(110.0);

  @override
  State<HeaderTablet> createState() => _HeaderTabletState();
}

class _HeaderTabletState extends State<HeaderTablet> {
  late String _selectedAddress;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedAddress = widget.selectedAddress ?? '94538 Fremont';
    _selectedDate = widget.selectedDate ?? DateTime.now();
  }

  @override
  void didUpdateWidget(HeaderTablet oldWidget) {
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
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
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
          _buildBottomRow(),
        ],
      ),
    );
  }

  Widget _buildTopRow(BuildContext context) {
    return Row(
      children: [
        if (widget.showDrawerIcon)
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, size: 28, color: Colors.black87),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
        if (widget.showDrawerIcon) const SizedBox(width: 8),
        const GreenConnectLogo(),
        const SizedBox(width: 16),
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
        const SizedBox(width: 16),
        BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            // ✅ KIỂM TRA VAI TRÒ: Chỉ hiển thị thông tin nếu là CUSTOMER
            final isCustomer = RoleChecker.isCustomer(authState);

            if (isCustomer) {
              return BlocBuilder<ProfileCubit, ProfileState>(
                buildWhen: (previous, current) => current is ProfileLoaded,
                builder: (context, profileState) {
                  if (profileState is! ProfileLoaded) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    );
                  }

                  return HoverPopup(
                    offsetX: -100,
                    popup: const PopupInfo(),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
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
                              const SizedBox(width: 6),
                              Icon(
                                Icons.expand_more,
                                size: 20,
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
              // ❌ Chưa đăng nhập - Hiển thị nút đăng nhập
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext dialogContext) {
                        return const PopupAuth();
                      },
                    );
                  },
                  borderRadius: BorderRadius.circular(6),
                  hoverColor: Colors.grey.shade100,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text(
                      "Đăng nhập / Đăng kí",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        fontFamily: 'Montserrat',
                      ),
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
              popupOffsetX: -120,
              popupOffsetY: 8,
              iconSize: 25,
            );
          },
        ),
        const SizedBox(width: 16),
        const CheckoutCartButton(),
      ],
    );
  }

  Widget _buildBottomRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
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
              "Mới nhất",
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
          ],
        ),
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
        //                 'Đông Nam Bộ': [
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

  Widget _buildNavLink(String text, {VoidCallback? onTap}) {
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
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
