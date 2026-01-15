import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/mobilePlaform/14_find/screens/find_screen_mobile.dart';
import 'package:green_connect/BLoCPattern/blocs/search_history/search_history_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/search_history/search_history_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';
import 'package:green_connect/features/mobilePlaform/5_checkout/checkout_mobile.dart';
import 'package:shimmer/shimmer.dart';

class FindPopup extends StatefulWidget {
  final int cartItemCount; // Số lượng sản phẩm trong giỏ hàng
  final bool isFromFindScreen; // Flag để biết có phải từ FindScreen không

  const FindPopup({
    super.key,
    this.cartItemCount = 0, // Mặc định là 0
    this.isFromFindScreen = false, // Mặc định là false
  });

  @override
  State<FindPopup> createState() => _FindPopupState();
}

class _FindPopupState extends State<FindPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchFocused = false;
  bool _isLoggedIn = false; // ✅ Track login status

  @override
  void initState() {
    super.initState();

    // Khởi tạo animation controller (giữ lại để tránh lỗi dispose)
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 50),
    );

    // Đặt animation ở trạng thái hoàn thành (hiện ra ngay lập tức)
    _animationController.value = 1.0;

    // Lắng nghe focus của thanh tìm kiếm
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearchFocused = _searchFocusNode.hasFocus;
      });
    });

    // Tự động focus vào thanh tìm kiếm khi popup hiện
    // ✅ Check login status và load search history
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();

      // Check if user is logged in
      final authState = context.read<AuthCubit>().state;
      setState(() {
        _isLoggedIn = authState is AuthAuthenticated;
      });

      // ✅ Load search history nếu đã đăng nhập
      if (_isLoggedIn) {
        context.read<SearchHistoryCubit>().loadRecentSearches();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // Hàm đóng popup (không có animation)
  void _closePopup() {
    Navigator.of(context).pop();
  }

  // ✅ Xóa toàn bộ lịch sử - Gọi Cubit
  void _clearHistory() {
    if (_isLoggedIn) {
      context.read<SearchHistoryCubit>().deleteAllSearchHistory();
    }
  }

  // ✅ Xóa một mục trong lịch sử - Gọi Cubit
  void _removeHistoryItem(String id) {
    if (_isLoggedIn) {
      context.read<SearchHistoryCubit>().deleteSearchHistory(id);
    }
  }

  // ✅ Lưu lịch sử khi tìm kiếm
  void _saveSearchHistory(String query) {
    if (_isLoggedIn && query.isNotEmpty) {
      context.read<SearchHistoryCubit>().saveSearchHistory(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return true; // Cho phép đóng trực tiếp
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          // top: false, // ✅ Màu trắng giống home_screen_mobile.dart
          // bottom:
          //     false, // ✅ Giống home_screen_mobile.dart và account_screen_mobile.dart
          child: Column(
            children: [
              // Header với nút back, thanh tìm kiếm và giỏ hàng
              _buildHeader(),
              const Divider(height: 1, color: Color(0xFFE0E0E0)),
              // Nội dung: Lịch sử tìm kiếm
              Expanded(child: _buildContent()),
            ],
          ),
        ),
      ),
    );
  }

  // Header: Nút back + Thanh tìm kiếm + Giỏ hàng
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          // Nút quay lại
          Container(
            width: 40,
            height: 40,
            // decoration: BoxDecoration(
            //   color: Colors.white,
            //   borderRadius: BorderRadius.circular(20),
            //   border: Border.all(
            //     color: const Color.fromARGB(255, 228, 232, 255),
            //     width: 1.5,
            //   ),
            // ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, size: 20),
              color: const Color.fromARGB(255, 39, 29, 146),
              onPressed: _closePopup,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),
          const SizedBox(width: 10),

          // Thanh tìm kiếm
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isSearchFocused
                      ? const Color.fromARGB(
                          255,
                          39,
                          29,
                          146,
                        ) // Viền xanh đậm khi focus
                      : const Color.fromARGB(255, 228, 232, 255),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(
                      Icons.search,
                      color: Color(0xFF757575),
                      size: 20,
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      textAlignVertical: TextAlignVertical.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w500,
                      ),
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
                      onSubmitted: (value) {
                        if (value.trim().isNotEmpty) {
                          // ✅ Lưu lịch sử tìm kiếm
                          _saveSearchHistory(value.trim());

                          final navigator = Navigator.of(context);

                          if (widget.isFromFindScreen) {
                            // Nếu từ FindScreen: pop popup + pop FindScreen cũ, rồi push FindScreen mới
                            navigator.pop(); // Pop popup
                            navigator.pop(); // Pop FindScreen cũ
                            navigator.push(
                              MaterialPageRoute(
                                settings: const RouteSettings(
                                  name: 'FindScreenMobile',
                                ),
                                builder: (context) =>
                                    FindScreenMobile(searchQuery: value.trim()),
                              ),
                            );
                          } else {
                            // Nếu không phải từ FindScreen: thay thế popup bằng FindScreen
                            navigator.pushReplacement(
                              MaterialPageRoute(
                                settings: const RouteSettings(
                                  name: 'FindScreenMobile',
                                ),
                                builder: (context) =>
                                    FindScreenMobile(searchQuery: value.trim()),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),

          // ✅ Giỏ hàng với badge số lượng từ CartCubit
          BlocBuilder<CartCubit, CartState>(
            builder: (context, cartState) {
              int cartItemCount = 0;
              if (cartState is CartLoaded) {
                cartItemCount = cartState.cart.totalQuantity;
              }

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color.fromARGB(255, 228, 232, 255),
                        width: 1.5,
                      ),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.shopping_cart_outlined, size: 20),
                      color: const Color.fromARGB(255, 39, 29, 146),
                      onPressed: () {
                        // ✅ Điều hướng đến giỏ hàng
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
                  // ✅ Badge hiển thị số lượng
                  if (cartItemCount > 0)
                    Positioned(
                      right: -2,
                      top: -2,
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
    );
  }

  // Nội dung: Lịch sử tìm kiếm
  Widget _buildContent() {
    // ✅ Nếu chưa đăng nhập, hiển thị thông báo
    if (!_isLoggedIn) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                'Đăng nhập để xem lịch sử tìm kiếm',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ✅ Đã đăng nhập: Hiển thị lịch sử từ Cubit
    return BlocBuilder<SearchHistoryCubit, SearchHistoryState>(
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header "Lịch sử tìm kiếm" + Icon thùng rác
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Lịch sử tìm kiếm',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF212121),
                    ),
                  ),
                  if (state is SearchHistoryLoaded && state.searches.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 22),
                      color: const Color(0xFF757575),
                      onPressed: _clearHistory,
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // ✅ Loading state
              if (state is SearchHistoryLoading) _buildLoadingSkeleton(),

              // ✅ Loaded state
              if (state is SearchHistoryLoaded) ...[
                if (state.searches.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Chưa có lịch sử tìm kiếm',
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.searches.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final search = state.searches[index];
                      return _buildHistoryItem(search.searchKeyword, search.id);
                    },
                  ),
              ],

              // ✅ Error state
              if (state is SearchHistoryError)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      state.message,
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 14,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ✅ Loading skeleton
  Widget _buildLoadingSkeleton() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        children: List.generate(3, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
          );
        }),
      ),
    );
  }

  // ✅ Widget cho mỗi mục lịch sử (nhận id thay vì index)
  Widget _buildHistoryItem(String text, String id) {
    return InkWell(
      onTap: () {
        // ✅ Lưu lịch sử khi chọn
        _saveSearchHistory(text);

        // Tìm kiếm với từ khóa trong lịch sử
        _searchController.text = text;

        final navigator = Navigator.of(context);

        if (widget.isFromFindScreen) {
          // Nếu từ FindScreen: pop popup + pop FindScreen cũ, rồi push FindScreen mới
          navigator.pop(); // Pop popup
          navigator.pop(); // Pop FindScreen cũ
          navigator.push(
            MaterialPageRoute(
              settings: const RouteSettings(name: 'FindScreenMobile'),
              builder: (context) => FindScreenMobile(searchQuery: text),
            ),
          );
        } else {
          // Nếu không phải từ FindScreen: thay thế popup bằng FindScreen
          navigator.pushReplacement(
            MaterialPageRoute(
              settings: const RouteSettings(name: 'FindScreenMobile'),
              builder: (context) => FindScreenMobile(searchQuery: text),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 248, 249, 255),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            // Icon lịch sử
            const Icon(Icons.history, size: 20, color: Color(0xFF757575)),
            const SizedBox(width: 12),
            // Text
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF212121),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // ✅ Nút xóa từng mục - Gọi Cubit với id
            IconButton(
              icon: const Icon(Icons.close, size: 18, color: Color(0xFF757575)),
              onPressed: () => _removeHistoryItem(id),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}
