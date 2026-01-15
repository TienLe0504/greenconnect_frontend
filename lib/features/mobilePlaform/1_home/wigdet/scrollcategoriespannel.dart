import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/mobilePlaform/15_categories/screens/categories_screen_mobile.dart'
    as categories_screen;
import '../cubit/category_cubit.dart';
import '../cubit/category_state.dart';
import '../models/category_item.dart';
import 'category_card.dart';
import 'category_skeleton.dart';

/// Widget scroll ngang categories với 2 hàng
/// Auto-scroll: trái → phải → trái liên tục
/// Animation khi đụng phần tử cuối
/// Người dùng có thể scroll thủ công và tự động tiếp tục theo hướng vuốt
class ScrollCategoriesPanel extends StatefulWidget {
  final ScrollController? parentScrollController;
  final bool showSkeleton; // ✅ Thêm param để hiển thị skeleton

  const ScrollCategoriesPanel({
    Key? key,
    this.parentScrollController,
    this.showSkeleton = false, // ✅ Mặc định không hiển thị
  }) : super(key: key);

  @override
  State<ScrollCategoriesPanel> createState() => _ScrollCategoriesPanelState();
}

class _ScrollCategoriesPanelState extends State<ScrollCategoriesPanel> {
  late ScrollController _scrollController;
  Timer? _autoScrollTimer;
  bool _isScrollingRight = true; // Direction: true = right, false = left
  bool _isUserScrolling = false; // Người dùng đang scroll
  double _lastScrollPosition = 0.0; // Vị trí scroll cuối cùng

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Lắng nghe sự kiện scroll để phát hiện người dùng scroll
    _scrollController.addListener(_handleScrollUpdate);

    // Start auto-scroll after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.removeListener(_handleScrollUpdate);
    _scrollController.dispose();
    super.dispose();
  }

  /// Xử lý khi người dùng scroll
  void _handleScrollUpdate() {
    if (!_scrollController.hasClients) return;

    final currentPosition = _scrollController.offset;

    // Phát hiện hướng scroll của người dùng
    if (_isUserScrolling) {
      if (currentPosition > _lastScrollPosition) {
        // Đang scroll sang phải
        _isScrollingRight = true;
      } else if (currentPosition < _lastScrollPosition) {
        // Đang scroll sang trái
        _isScrollingRight = false;
      }
    }

    _lastScrollPosition = currentPosition;
  }

  /// Bắt đầu auto-scroll animation
  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 50), (
      timer,
    ) {
      if (!_scrollController.hasClients) return;

      // Nếu người dùng đang scroll thì không tự động scroll
      if (_isUserScrolling) return;

      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.offset;

      // Scroll speed (pixels per tick)
      const scrollSpeed = 1;

      if (_isScrollingRight) {
        // Scroll to right
        if (currentScroll >= maxScroll - 1) {
          // Reached end, reverse direction
          _isScrollingRight = false;
        } else {
          _scrollController.jumpTo(currentScroll + scrollSpeed);
        }
      } else {
        // Scroll to left
        if (currentScroll <= 1) {
          // Reached start, reverse direction
          _isScrollingRight = true;
        } else {
          _scrollController.jumpTo(currentScroll - scrollSpeed);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Nếu showSkeleton = true, hiển thị skeleton loading
    if (widget.showSkeleton) {
      return _buildSkeletonView();
    }

    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (context, state) {
        if (state is CategoryLoading) {
          return _buildSkeletonView(); // ✅ Hiển thị skeleton khi đang load
        }

        if (state is CategoryError) {
          return SizedBox(
            height: 114,
            child: Center(
              child: Text(
                'Error: ${state.message}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        if (state is CategoryLoaded) {
          final categories = state.categories;

          // Chia thành 2 hàng - đảm bảo số lượng bằng nhau
          final halfLength = (categories.length / 2).ceil();
          final row1 = categories.take(halfLength).toList();
          final row2 = categories.skip(halfLength).toList();

          return Container(
            height: 114,
            color: Colors.white, // Màu nền của panel

            child: NotificationListener<ScrollNotification>(
              onNotification: (scrollNotification) {
                // Phát hiện khi người dùng bắt đầu scroll
                if (scrollNotification is ScrollStartNotification) {
                  setState(() {
                    _isUserScrolling = true;
                  });
                }
                // Phát hiện khi người dùng buông tay
                else if (scrollNotification is ScrollEndNotification) {
                  setState(() {
                    _isUserScrolling = false;
                  });

                  // Kiểm tra nếu đã đụng biên thì đảo chiều
                  if (_scrollController.hasClients) {
                    final maxScroll =
                        _scrollController.position.maxScrollExtent;
                    final currentScroll = _scrollController.offset;

                    if (currentScroll >= maxScroll - 1) {
                      _isScrollingRight = false;
                    } else if (currentScroll <= 1) {
                      _isScrollingRight = true;
                    }
                  }
                }
                return false;
              },
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                physics:
                    const BouncingScrollPhysics(), // Cho phép scroll thủ công
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // Căn trái đều
                  children: [
                    const SizedBox(height: 8),
                    // Hàng 1
                    _buildRow(row1),
                    // const SizedBox(height: 8),
                    // Hàng 2
                    _buildRow(row2),
                  ],
                ),
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  /// ✅ Widget skeleton loading với 2 hàng
  Widget _buildSkeletonView() {
    return Container(
      height: 114,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Hàng 1 - Skeleton
          _buildSkeletonRow(),
          // Hàng 2 - Skeleton
          _buildSkeletonRow(),
        ],
      ),
    );
  }

  /// ✅ Tạo một hàng skeleton với 6 card
  Widget _buildSkeletonRow() {
    return SizedBox(
      height: 52.8,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 13),
          ...List.generate(6, (index) {
            return const Padding(
              padding: EdgeInsets.only(right: 9),
              child: CategorySkeleton(),
            );
          }),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildRow(List<CategoryItem> items) {
    return SizedBox(
      height: 52.8,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // Căn đều từ trên
        children: [
          const SizedBox(width: 16),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(right: 9),
              child: CategoryCard(
                item: item,
                onTap: () {
                  // ✅ Navigate to CategoriesScreenMobile với đúng categoryId
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          categories_screen.CategoriesScreenMobile(
                            categoryName: item.name,
                            categoryId: item.id,
                          ),
                    ),
                  );
                },
              ),
            );
          }).toList(),
          const SizedBox(width: 16),
        ],
      ),
    );
  }
}
