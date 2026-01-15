// lib/features/9_Navbar/navbar/layout/header_mobile_platform.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/9_Navbar/navbar/GreenConnectLogo.dart';
// BỔ SUNG: Imports cho popup Lịch và Địa điểm
import 'package:green_connect/features/18_payment/widgets/AddressSelectionPopup.dart';
import 'package:green_connect/features/18_payment/widgets/delivery_date_picker.dart';

// BỔ SUNG: Import cho popup tìm kiếm
import 'package:green_connect/features/mobilePlaform/until/findpopup.dart';

// BỔ SUNG: Import CheckoutMobile
import 'package:green_connect/features/mobilePlaform/5_checkout/checkout_mobile.dart';

// ✅ Import CartCubit và CartState
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';

// ✅ Import Chat với admin
import 'package:green_connect/features/mobilePlaform/4_account/support/chat_online_mobile.dart';

// ✅ Import Auth
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/mobilePlaform/0_auth/screens/screen_auth_mobile.dart';

class HeaderMobilePlatform extends StatelessWidget
    implements PreferredSizeWidget {
  final TextEditingController searchController;
  final bool showBorder;
  // BỔ SUNG: Các tham số cho Lịch và Địa điểm
  final String? selectedAddress;
  final DateTime? selectedDate;
  final Function(String)? onAddressChanged;
  final Function(DateTime)? onDateChanged;

  const HeaderMobilePlatform({
    super.key,
    required this.searchController,
    required this.showBorder,
    // BỔ SUNG: Thêm vào constructor
    this.selectedAddress,
    this.selectedDate,
    this.onAddressChanged,
    this.onDateChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(110.0);

  // SỬA ĐỔI: Helper function cho ngày giao hàng (format ngắn)
  String _getShortDeliveryDateDisplay(DateTime date) {
    // Format: "T5 1/11"
    final days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    final dayShort = days[(date.weekday - 1) % 7]; // T2-CN
    return '$dayShort ${date.day}/${date.month}';
  }

  // Helper function: Giới hạn text tối đa 5 ký tự + "..."
  String _truncateText(String text, {int maxLength = 5}) {
    if (text.length > maxLength) {
      return '${text.substring(0, maxLength)}...';
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 255, 255, 255),
            border: Border(
              bottom: showBorder
                  ? const BorderSide(color: Color(0xFFE0E0E0), width: 1.0)
                  : BorderSide.none, // Ẩn border khi showBorder = false
            ),
          ),
          child: Column(
            children: [
              _buildTopRow(context),
              const SizedBox(height: 5.0),
              _buildSearchBar(context), // Truyền context vào
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopRow(BuildContext context) {
    // Lấy state
    final String currentAddress = selectedAddress ?? '94538 Fremont';
    final DateTime currentDate = selectedDate ?? DateTime.now();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center, // Căn giữa theo chiều dọc
      children: [
        // --- NHÓM BÊN TRÁI: LOGO + LỊCH ---
        Expanded(
          child: Row(
            mainAxisSize: MainAxisSize.min, // Giữ cho Row co lại
            children: [
              // SỬA ĐỔI: Giảm kích thước logo một chút
              Transform.scale(scale: 0.8, child: const GreenConnectLogo()),
              const SizedBox(width: 4),
              // Flexible(child: _buildDateWidget(context, currentDate)),
            ],
          ),
        ),

        // --- NHÓM BÊN PHẢI: ĐỊA ĐIỂM + GIỎ HÀNG ---
        Row(
          mainAxisSize: MainAxisSize.min, // Chỉ chiếm không gian cần thiết
          children: [
            //_buildAddressWidget(context, currentAddress),
            // 💬 Chat với admin (kiểm tra đăng nhập)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color.fromARGB(255, 228, 232, 255),
                  width: 1.4,
                ),
              ),
              child: IconButton(
                icon: const Icon(Icons.headset_mic_outlined, size: 22),
                color: const Color(0xFF263283),
                onPressed: () {
                  _navigateToChat(context);
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
            const SizedBox(width: 8),
            // ✅ Giỏ hàng với badge số lượng
            BlocBuilder<CartCubit, CartState>(
              builder: (context, state) {
                int cartItemCount = 0;
                if (state is CartLoaded) {
                  cartItemCount = state.cart.totalQuantity;
                }
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFFFF),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color.fromARGB(255, 228, 232, 255),
                          width: 1.4,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.shopping_cart_outlined,
                          size: 22,
                        ),
                        color: const Color(0xFF263283),
                        onPressed: () {
                          // Điều hướng đến trang giỏ hàng
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CheckoutMobile(),
                            ),
                          );
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                    // ✅ Badge số lượng
                    if (cartItemCount > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Center(
                            child: Text(
                              cartItemCount > 99
                                  ? '99+'
                                  : cartItemCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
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
            ),
          ],
        ),
      ],
    );
  }

  /// SỬA ĐỔI: Widget cho Lịch Giao Hàng (đồng bộ style)
  Widget _buildDateWidget(BuildContext context, DateTime currentDate) {
    const Color iconColor = Color.fromARGB(255, 39, 29, 146);
    const TextStyle textStyle = TextStyle(
      fontSize: 11,
      color: iconColor,
      fontWeight: FontWeight.bold,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => DeliveryDatePicker(
              selectedDate: currentDate,
              onDateSelected: (selectedDate) {
                // GỌI CALLBACK ĐÃ ĐƯỢC TRUYỀN TỪ PARENT
                onDateChanged?.call(selectedDate);
              },
            ),
          );
        },
        borderRadius: BorderRadius.circular(18), // Bo tròn
        child: Container(
          height: 38, // Đồng bộ chiều cao với widget địa điểm
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(18),
            // border: Border.all(
            //   color: const Color.fromARGB(255, 221, 221, 221), // Viền xám nhạt
            //   width: 1.0,
            // ),
          ),
          child: Row(
            // SỬA ĐỔI: Bỏ MainAxisSize.min để Row lấp đầy Flexible
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: iconColor,
              ),
              const SizedBox(width: 4),
              // SỬA ĐỔI: Bọc Text bằng Flexible để fix overflow
              Flexible(
                child: Text(
                  _getShortDeliveryDateDisplay(currentDate), // "T5 1/11"
                  style: textStyle,
                  overflow: TextOverflow.ellipsis, // Hiển thị "..."
                  softWrap: false, // Ngăn xuống dòng
                ),
              ),
              const Icon(Icons.arrow_drop_down, size: 16, color: iconColor),
            ],
          ),
        ),
      ),
    );
  }

  /// Widget cho Địa Điểm (gọn hơn)
  Widget _buildAddressWidget(BuildContext context, String currentAddress) {
    // Dùng currentAddress từ parameter, thay vì hardcode
    String city = currentAddress;
    const Color iconColor = Color.fromARGB(255, 39, 29, 146);
    const TextStyle textStyle = TextStyle(
      fontSize: 11,
      color: iconColor,
      fontWeight: FontWeight.bold,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AddressSelectionPopup(
              groupedAddresses: {
                'Địa chỉ giao hàng': [
                  '94538 Fremont',
                  '123 Nguyễn Hữu Cảnh, Quận 1, TP.HCM',
                  '456 Lê Lợi, Quận 3, TP.HCM',
                ],
              },
              currentAddress: currentAddress,
            ),
          ).then((value) {
            if (value != null) {
              // GỌI CALLBACK ĐÃ ĐƯỢC TRUYỀN TỪ PARENT
              onAddressChanged?.call(value);
            }
          });
        },
        borderRadius: BorderRadius.circular(18), // Bo tròn
        child: Container(
          height: 38, // SỬA ĐỔI: Đồng bộ 38px
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color.fromARGB(255, 221, 221, 221),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on, size: 16, color: iconColor),
              const SizedBox(width: 4),
              // SỬA ĐỔI: Giới hạn 5 ký tự + "..."
              Text(_truncateText(city, maxLength: 5), style: textStyle),
              const Icon(Icons.arrow_drop_down, size: 16, color: iconColor),
            ],
          ),
        ),
      ),
    );
  }

  /// 💬 Navigate đến Chat với admin - kiểm tra đăng nhập trước
  void _navigateToChat(BuildContext context) {
    try {
      final authState = context.read<AuthCubit>().state;

      if (authState is AuthAuthenticated) {
        // ✅ Đã đăng nhập → vào Chat với admin
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ChatOnlineMobile()),
        );
      } else {
        // ❌ Chưa đăng nhập → chuyển đến màn hình đăng nhập
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ScreenAuthMobile()),
        );
      }
    } catch (e) {
      // Fallback nếu không tìm thấy AuthCubit
      debugPrint('[HeaderMobile] AuthCubit not found: $e');
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ScreenAuthMobile()),
      );
    }
  }

  Widget _buildSearchBar(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Mở popup tìm kiếm với animation trượt từ dưới lên
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const FindPopup(
                  cartItemCount:
                      5, // TODO: Truyền số lượng giỏ hàng thực từ state
                ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return child; // Animation đã được xử lý trong FindPopup
                },
            opaque: false, // Cho phép hiển thị trong suốt
            fullscreenDialog: true, // Hiển thị fullscreen
          ),
        );
      },
      child: AbsorbPointer(
        // Ngăn không cho TextField nhận input
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08), // Màu của shadow
                blurRadius: 10.0, // Độ mờ
                offset: const Offset(0, 2), // Hướng đổ bóng (dịch xuống 2px)
              ),
            ],
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Icon(Icons.search, color: Color(0xFF757575), size: 20),
              ),
              Expanded(
                child: TextField(
                  controller: searchController,
                  enabled: false, // Vô hiệu hóa để không nhận input
                  textAlignVertical: TextAlignVertical.center,
                  decoration: const InputDecoration(
                    hintText: "Bạn đang tìm gì?",
                    hintStyle: TextStyle(
                      color: Color(0xFF757575),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Montserrat',
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 0),
                    isDense: true,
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
