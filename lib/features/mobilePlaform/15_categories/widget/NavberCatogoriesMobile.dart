import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';
import 'package:green_connect/features/mobilePlaform/until/findpopup.dart';
import 'package:green_connect/features/mobilePlaform/5_checkout/checkout_mobile.dart';

class NavbarCategoriesMobile extends StatelessWidget
    implements PreferredSizeWidget {
  final TextEditingController searchController;
  final VoidCallback onFilterPressed;
  final VoidCallback onCartPressed;
  final bool showCategoryScroll;
  final List<String> categories;
  final String selectedCategory;
  final Function(String) onCategorySelected;
  final ScrollController categoryScrollController;
  final int cartItemCount;
  final bool showFilterButton; // ✅ Thêm parameter để ẩn/hiện nút lọc

  const NavbarCategoriesMobile({
    Key? key,
    required this.searchController,
    required this.onFilterPressed,
    required this.onCartPressed,
    required this.showCategoryScroll,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.categoryScrollController,
    this.cartItemCount = 0,
    this.showFilterButton = true, // ✅ Mặc định hiển thị
  }) : super(key: key);

  // ✅ Luôn thêm chiều cao cho category scroll (48px)
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 48);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
        child: Column(
          children: [
            // Search bar + Cart + Filter
            Container(
              height: kToolbarHeight,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  // Search bar
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        // Mở popup tìm kiếm
                        Navigator.of(context).push(
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    const FindPopup(),
                            transitionsBuilder:
                                (
                                  context,
                                  animation,
                                  secondaryAnimation,
                                  child,
                                ) {
                                  return child;
                                },
                            opaque: false,
                            fullscreenDialog: true,
                          ),
                        );
                      },
                      child: AbsorbPointer(
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(
                              color: const Color(0xFFE0E0E0),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 10.0,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: searchController,
                            enabled: false,
                            style: const TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Bạn đang tìm gì?',
                              hintStyle: const TextStyle(
                                fontFamily: 'Montserrat',
                                color: Color(0xFF757575),
                                fontSize: 14,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: Color(0xFF757575),
                                size: 20,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // ✅ Cart button với badge từ CartCubit
                  BlocBuilder<CartCubit, CartState>(
                    builder: (context, cartState) {
                      int cartItemCount = 0;
                      if (cartState is CartLoaded) {
                        cartItemCount = cartState.cart.totalQuantity;
                      }

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            onPressed: () {
                              // ✅ Navigate trực tiếp đến giỏ hàng (giống findpopup.dart)
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CheckoutMobile(),
                                ),
                              );
                              // Cũng gọi callback nếu cần xử lý thêm
                              onCartPressed();
                            },
                            icon: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color.fromARGB(
                                    255,
                                    228,
                                    232,
                                    255,
                                  ),
                                  width: 1.4,
                                ),
                              ),
                              child: const Icon(
                                Icons.shopping_cart_outlined,
                                color: Color(0xFF263283),
                                size: 22,
                              ),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          if (cartItemCount > 0)
                            Positioned(
                              right: -7,
                              top: -5,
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

                  const SizedBox(width: 4),

                  // Filter button - ✅ Ẩn/Hiện dựa vào showFilterButton
                  if (showFilterButton)
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 228, 232, 255),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: onFilterPressed,
                        icon: const Icon(Icons.tune),
                        color: const Color(0xFF263283),
                        iconSize: 24,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                ],
              ),
            ),

            // ✅ Category scroll - LUÔN HIỂN THỊ dính vào sau navbar
            Container(
              height: 48,
              color: Colors.white,
              padding: const EdgeInsets.only(bottom: 6),
              child: ListView.builder(
                controller: categoryScrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = category == selectedCategory;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => onCategorySelected(category),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF263283)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF263283)
                                : Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper class để lấy context
class NavigationService {
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
}
