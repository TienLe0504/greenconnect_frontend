// lib/features/mobilePlaform/4_account/my_list_mobile.dart/my_list_mobile.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_cubit.dart';
import 'package:green_connect/features/13_account/form_order/cubit/form_order_state.dart';
import 'package:green_connect/features/13_account/form_order/repositories/form_order_repository_impl.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderCard.dart';
import 'package:green_connect/features/13_account/form_order/widgets_order/OrderCardSkeleton.dart';
import 'package:green_connect/BLoCPattern/core/repositories/orders/order_repository_impl.dart';
import 'package:green_connect/features/13_account/Profile/form_save_product/cubit/saved_products_cubit.dart';
import 'package:green_connect/features/13_account/Profile/form_save_product/cubit/saved_products_state.dart';
import 'package:green_connect/features/mobilePlaform/15_product_detail/screens/product_detail_screen_mobile.dart';
import 'package:green_connect/features/mobilePlaform/4_account/order_mobile.dart/order_detail_mobile.dart';
import 'saved_item_card.dart';

/// Danh sách của tôi cho Mobile Platform
/// Tab 1: Món hàng đã lưu
/// Tab 2: Mua lại (các đơn hàng đã giao)
class MyListMobile extends StatefulWidget {
  final VoidCallback onClose;
  final String? initialTab; // 'saved' hoặc 'buyagain'

  const MyListMobile({super.key, required this.onClose, this.initialTab});

  @override
  State<MyListMobile> createState() => _MyListMobileState();
}

/// 💼 Wrapper to provide FormOrderCubit
/// Note: SavedProductsCubit is already provided by BLoCProvidersWrapper (global)
class MyListMobileWrapper extends StatelessWidget {
  final VoidCallback onClose;
  final String? initialTab;

  const MyListMobileWrapper({
    super.key,
    required this.onClose,
    this.initialTab,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Only provide FormOrderCubit (local to this screen)
      create: (context) => FormOrderCubit(
        repository: FormOrderRepositoryImpl(
          orderRepository: OrderRepositoryImpl(),
        ),
      ),
      child: MyListMobile(onClose: onClose, initialTab: initialTab),
    );
  }
}

class _MyListMobileState extends State<MyListMobile> {
  late String _selectedTab;
  late ScrollController _savedScrollController;
  late ScrollController _buyAgainScrollController;
  late FormOrderCubit _formOrderCubit; // Lưu cubit vào biến state

  final List<Map<String, dynamic>> _tabs = [
    {'id': 'saved', 'label': 'Món hàng đã lưu'},
    {'id': 'buyagain', 'label': 'Mua lại'},
  ];

  @override
  void initState() {
    super.initState();
    // ✅ Khởi tạo tab từ parameter hoặc mặc định 'saved'
    _selectedTab = widget.initialTab ?? 'saved';

    _savedScrollController = ScrollController();
    _buyAgainScrollController = ScrollController();

    // Lưu cubit từ context
    _formOrderCubit = context.read<FormOrderCubit>();

    // ✅ Load data tùy theo tab được chọn
    if (_selectedTab == 'saved') {
      _loadSavedItems();
    } else if (_selectedTab == 'buyagain') {
      _loadBuyAgainOrders();
    }

    // Lắng nghe scroll
    _savedScrollController.addListener(_onSavedScroll);
    _buyAgainScrollController.addListener(_onBuyAgainScroll);
  }

  @override
  void dispose() {
    _savedScrollController.removeListener(_onSavedScroll);
    _buyAgainScrollController.removeListener(_onBuyAgainScroll);
    _savedScrollController.dispose();
    _buyAgainScrollController.dispose();
    super.dispose();
  }

  void _loadSavedItems() {
    // 💖 Load saved products using SavedProductsCubit (SWR pattern)
    context.read<SavedProductsCubit>().loadSavedProducts();
  }

  void _loadBuyAgainOrders() {
    // 🛒 Load delivered orders for "Buy Again" tab
    _formOrderCubit.loadOrders(
      dateFilter: 'all',
      statusFilter: 'DA_GIAO',
      page: 0,
    );
  }

  void _onSavedScroll() {
    if (_isBottomSaved) {
      // 💖 Load more saved items
      context.read<SavedProductsCubit>().loadMoreSavedProducts();
    }
  }

  void _onBuyAgainScroll() {
    if (_isBottomBuyAgain) {
      _formOrderCubit.loadMoreOrders();
    }
  }

  bool get _isBottomSaved {
    if (!_savedScrollController.hasClients) return false;
    final maxScroll = _savedScrollController.position.maxScrollExtent;
    final currentScroll = _savedScrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  bool get _isBottomBuyAgain {
    if (!_buyAgainScrollController.hasClients) return false;
    final maxScroll = _buyAgainScrollController.position.maxScrollExtent;
    final currentScroll = _buyAgainScrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1951D2)),
          onPressed: onClose,
        ),
        title: const Text(
          'Danh sách của tôi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1951D2),
            fontFamily: 'Montserrat',
          ),
        ),
        centerTitle: true, // ✅ Căn giữa
      ),
      body: Column(
        children: [
          // Tabs (cuộn ngang)
          _buildTabs(),

          // Nội dung danh sách (scrollable)
          Expanded(
            child: IndexedStack(
              index: _selectedTab == 'saved' ? 0 : 1,
              children: [
                // Tab 1: Saved Items
                SingleChildScrollView(
                  controller: _savedScrollController,
                  child: _buildSavedContent(),
                ),
                // Tab 2: Buy Again
                SingleChildScrollView(
                  controller: _buyAgainScrollController,
                  child: _buildBuyAgainContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build Tabs
  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFECF0F9), // Background chung xám nhẹ
          borderRadius: BorderRadius.circular(30),
        ),
        padding: const EdgeInsets.all(4.0),
        child: Row(
          children: _tabs.map((tab) {
            final isSelected = _selectedTab == tab['id'];
            final tabIcon = tab['id'] == 'saved'
                ? Icons.bookmark_border
                : Icons.replay_outlined;
            final selectedTabIcon = tab['id'] == 'saved'
                ? Icons.bookmark
                : Icons.replay;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTab = tab['id'];
                  });
                  // Load đơn hàng đã giao nếu chuyển sang tab Mua lại
                  // if (tab['id'] == 'buyagain') {
                  //   _formOrderCubit.loadOrders(
                  //     dateFilter: 'all',
                  //     statusFilter: 'DA_GIAO',
                  //     page: 0,
                  //   );
                  // }

                  if (tab['id'] == 'buyagain') {
                    _loadBuyAgainOrders();
                  } else if (tab['id'] == 'saved') {
                    _loadSavedItems();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isSelected ? selectedTabIcon : tabIcon,
                        size: 18,
                        color: isSelected
                            ? const Color.fromARGB(255, 14, 63, 177)
                            : Colors.grey.shade700,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tab['label'],
                        style: TextStyle(
                          color: isSelected
                              ? const Color.fromARGB(255, 14, 63, 177)
                              : Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// 💖 Build Saved Items Content (SWR Pattern)
  Widget _buildSavedContent() {
    return BlocBuilder<SavedProductsCubit, SavedProductsState>(
      builder: (context, state) {
        // 📌 Loading state (show skeleton)
        if (state is SavedProductsLoading) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đang tải...',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(height: 12),
                // Skeleton cards
                ...List.generate(
                  5,
                  (index) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // 📌 Empty state
        if (state is SavedProductsEmpty) {
          return _buildEmptyState('Không có sản phẩm đã lưu');
        }

        // 📌 Error state
        if (state is SavedProductsError) {
          return Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              children: [
                const Icon(Icons.error_outline, size: 80, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                    fontFamily: 'Montserrat',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<SavedProductsCubit>().loadSavedProducts();
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        }

        // 📌 Loaded state
        if (state is SavedProductsLoaded) {
          final products = state.products;

          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Số lượng sản phẩm đã lưu
                Text(
                  '${products.length} sản phẩm',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(height: 12),

                // ✅ Danh sách sản phẩm đã lưu (real data from API)
                ...products.map(
                  (product) => SavedItemCard(
                    product: product,
                    onTap: () {
                      // ✅ Navigate to product detail screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProductDetailScreenMobile(productId: product.id),
                        ),
                      );
                    },
                  ),
                ),

                // Loading more indicator - Skeleton thay vì CircularProgressIndicator
                if (state.isLoadingMore)
                  ...List.generate(
                    3, // Show 3 skeleton cards when loading more
                    (index) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  /// Build Buy Again Content (Delivered Orders)
  Widget _buildBuyAgainContent() {
    // Load đơn hàng đã giao khi switch sang tab này
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selectedTab == 'buyagain') {
        final cubit = context.read<FormOrderCubit>();
        if (cubit.state is! FormOrderLoaded) {
          cubit.loadOrders(dateFilter: 'all', statusFilter: 'DA_GIAO', page: 0);
        }
      }
    });

    return BlocBuilder<FormOrderCubit, FormOrderState>(
      builder: (context, state) {
        if (state is FormOrderLoading) {
          // Skeleton loading
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                5,
                (index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: const OrderCardSkeleton(),
                ),
              ),
            ),
          );
        }

        // Khi loading more
        if (state is FormOrderLoadingMore) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hiển thị orders hiện tại
                ...state.currentOrders.map(
                  (order) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: OrderCard(
                      orderData: order,
                      onTap: () {
                        // TODO: Navigate to product detail or buy again
                      },
                    ),
                  ),
                ),
                // Skeleton ở dưới
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: const OrderCardSkeleton(),
                ),
              ],
            ),
          );
        }

        if (state is FormOrderLoaded) {
          if (state.orders.isEmpty) {
            return _buildEmptyState('Không có đơn hàng đã giao');
          }

          // Hiển thị danh sách orders đã giao
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${state.orders.length} đơn hàng',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(height: 12),
                ...state.orders.map(
                  (order) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: OrderCard(
                      orderData: order,
                      onTap: () {
                        // ✅ Navigate to order detail screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderDetailMobile(
                              orderId: order['id'] as String,
                              onClose: () => Navigator.pop(context),
                              scrollController: ScrollController(),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is FormOrderError) {
          return Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              children: [
                const Icon(Icons.error_outline, size: 80, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                    fontFamily: 'Montserrat',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  /// Empty State Widget
  Widget _buildEmptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: Colors.blue.shade700,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              // ✅ Navigate đến trang home
              Navigator.pop(context); // Đóng modal trước
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 25, 81, 210),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: const Text(
              'Bắt đầu Mua sắm',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
        ],
      ),
    );
  }

  void onClose() {
    Navigator.pop(context);
  }
}
