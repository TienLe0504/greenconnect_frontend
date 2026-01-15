import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/13_account/Profile/form_save_product/cubit/saved_products_cubit.dart';
import 'package:green_connect/features/13_account/Profile/form_save_product/cubit/saved_products_state.dart';
import 'package:green_connect/features/13_account/Profile/form_save_product/widgets/vertical_saved_products.dart';
import 'package:green_connect/core/signals/scroll_signal.dart';
import 'package:green_connect/features/11_footer/Footer.dart';

class FormSave extends StatefulWidget {
  // ✅ FIX: Thêm userId parameter
  final String? userId;

  const FormSave({Key? key, this.userId}) : super(key: key);

  @override
  State<FormSave> createState() => _FormSaveState();
}

class _FormSaveState extends State<FormSave> {
  late ScrollController _scrollController;
  late SavedProductsCubit _savedProductsCubit;
  late int _lastResetTime = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _savedProductsCubit = context.read<SavedProductsCubit>();

    // Listen signal reset scroll
    scrollSignal.addListener(_onScrollResetSignal);

    // ✅ Load sản phẩm đã lưu khi khởi tạo
    _savedProductsCubit.loadSavedProducts().then((_) {
      // ✅ Sau khi load xong lần đầu, trigger check xem màn hình đã đầy chưa
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAndLoadMoreIfNeeded();
      });
    });

    // ✅ Setup infinite scroll listener
    _scrollController.addListener(_onScroll);
  }

  void _onScrollResetSignal() {
    // Reset scroll khi signal phát
    if (scrollSignal.lastResetTime != _lastResetTime) {
      _lastResetTime = scrollSignal.lastResetTime;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
  }

  /// ✅ Kiểm tra và tự động load thêm nếu màn hình chưa đầy
  void _checkAndLoadMoreIfNeeded() {
    if (!mounted || !_scrollController.hasClients) return;

    final currentState = _savedProductsCubit.state;
    if (currentState is SavedProductsLoaded &&
        !currentState.isLoadingMore &&
        currentState.hasMoreData) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.offset;

      // ✅ Nếu màn hình chưa đầy hoặc đang ở cuối
      if (maxScroll <= 0 || maxScroll - currentScroll <= 400) {
        _savedProductsCubit.loadMoreSavedProducts();
      }
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    // ✅ Trigger load more khi scroll gần cuối
    final currentState = _savedProductsCubit.state;
    if (currentState is SavedProductsLoaded &&
        !currentState.isLoadingMore &&
        currentState.hasMoreData) {
      // ✅ Load khi còn 400px hoặc khi maxScroll <= 0 (màn hình chưa đầy)
      if (maxScroll <= 0 || maxScroll - currentScroll <= 400) {
        _savedProductsCubit.loadMoreSavedProducts();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Page size is fixed at 10 in SavedProductsCubit
    // No need to set from screen width anymore
  }

  @override
  void dispose() {
    scrollSignal.removeListener(_onScrollResetSignal);
    _scrollController.removeListener(_onScroll); // ✅ Gỡ listener
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // ✅ Listener 1: Tự động load more nếu màn hình chưa đầy
        BlocListener<SavedProductsCubit, SavedProductsState>(
          listenWhen: (previous, current) {
            // ✅ Lắng nghe: Loading → Loaded hoặc LoadMore xong
            if (previous is SavedProductsLoading &&
                current is SavedProductsLoaded) {
              return true;
            }
            if (previous is SavedProductsLoaded &&
                current is SavedProductsLoaded &&
                previous.isLoadingMore &&
                !current.isLoadingMore) {
              return true;
            }
            return false;
          },
          listener: (context, state) {
            // ✅ Sau khi load xong, kiểm tra xem màn hình đã đầy chưa
            if (state is SavedProductsLoaded) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _checkAndLoadMoreIfNeeded();
              });
            }
          },
        ),
        // ✅ Listener 2 đã bị loại bỏ vì SavedProductsCubit tự động sync qua stream listener
      ],
      child: BlocBuilder<SavedProductsCubit, SavedProductsState>(
        builder: (context, state) {
          return SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      const Text(
                        'Món hàng đã lưu',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildContent(state),
                    ],
                  ),
                ),
                const Footer(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(SavedProductsState state) {
    // 📌 Trạng thái đang loading lần đầu - Show skeleton grid
    if (state is SavedProductsLoading) {
      return VerticalSavedProducts(
        products: const [], // Empty list
        isLoadingMore: false,
        scrollController: _scrollController,
        showSkeletonOnly: true, // Show skeleton cards
        skeletonCount: 10, // Show 10 skeleton cards
      );
    }

    // 📌 Trạng thái lỗi
    if (state is SavedProductsError) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(state.message, style: const TextStyle(fontFamily: 'Montserrat')),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              _savedProductsCubit.loadSavedProducts();
            },
            child: const Text(
              'Thử lại',
              style: TextStyle(fontFamily: 'Montserrat'),
            ),
          ),
          const SizedBox(height: 60),
        ],
      );
    }

    // 📌 Trạng thái không có sản phẩm
    if (state is SavedProductsEmpty) {
      return _buildEmptyState();
    }

    // 📌 Trạng thái đã load xong
    if (state is SavedProductsLoaded) {
      return Column(
        children: [
          VerticalSavedProducts(
            products: state.products,
            isLoadingMore: state.isLoadingMore,
            scrollController: _scrollController,
            onProductTap: (product) {
              // 🔍 TODO: Navigate to product detail
              debugPrint('Tap on product: ${product.id}');
            },
          ),
        ],
      );
    }

    return _buildEmptyState();
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        // Hình minh họa
        Image.asset(
          'lib/Image/nosave.png',
          width: 260,
          height: 260,
          errorBuilder: (context, error, stackTrace) {
            // Fallback nếu chưa có hình
            return Icon(
              Icons.favorite_border_rounded,
              size: 120,
              color: Colors.blue.shade700,
            );
          },
        ),
        const SizedBox(height: 24),
        const Text(
          'Chưa có sản phẩm nào',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Hãy lưu những sản phẩm bạn yêu thích',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
            fontFamily: 'Montserrat',
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            // ✅ Navigate đến trang home
            context.go('/');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 25, 81, 210),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Bắt đầu Mua sắm',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Montserrat',
            ),
          ),
        ),
        const SizedBox(height: 60),
      ],
    );
  }
}
