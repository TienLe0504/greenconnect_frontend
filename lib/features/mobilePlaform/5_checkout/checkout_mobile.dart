import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/mobilePlaform/2_header/mobile_scafold.dart';
import 'package:green_connect/features/mobilePlaform/6_payment/payment_mobile.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository_impl.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/features/mobilePlaform/1_home/wigdet/product/ProductVerticalMobile.dart';
import 'dart:async';
import 'package:intl/intl.dart';

// ✅ Helper function format tiền Việt Nam
String formatVND(double amount) {
  final formatter = NumberFormat('#,##0', 'vi_VN');
  return '${formatter.format(amount)}đ';
}

// Model cho Cart Item
class CartItem {
  final String id; // Cart item ID
  final String?
  variantId; // Product variant ID (UUID) - Required for order creation
  final String name;
  final String imageUrl;
  final double originalPrice;
  final double? discountPrice;
  final String unit;
  int quantity;
  bool isSelected;
  final int? minPurchase;
  final int stockQuantity; // ⭐ Tồn kho từ backend

  CartItem({
    required this.id,
    this.variantId,
    required this.name,
    required this.imageUrl,
    required this.originalPrice,
    this.discountPrice,
    required this.unit,
    this.quantity = 1,
    this.isSelected = false,
    this.minPurchase,
    required this.stockQuantity,
  });

  double get finalPrice => discountPrice ?? originalPrice;
  double get totalPrice => finalPrice * quantity;
  double get totalOriginalPrice => originalPrice * quantity;
  double get totalDiscount => totalOriginalPrice - totalPrice;
}

class CheckoutMobile extends StatefulWidget {
  const CheckoutMobile({Key? key}) : super(key: key);

  @override
  State<CheckoutMobile> createState() => _CheckoutMobileState();
}

class _CheckoutMobileState extends State<CheckoutMobile> {
  final ScrollController _mainScrollController = ScrollController();
  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  // State quản lý cart items
  late List<CartItem> _cartItems;
  bool _selectAll = false;
  bool _isLoading = true;
  bool _showHeaderBorder = false;
  StreamSubscription<CartState>? _cartStateSubscription;

  // ⭐ GLOBAL DEBOUNCE + BATCH UPDATE
  Timer? _globalDebounceTimer; // Single timer for entire screen
  final Map<String, int> _pendingCartUpdates =
      {}; // Pending updates (itemId -> quantity)
  bool _isBatchUpdating = false; // Track if batch update is in progress

  // Cubit cho Suggested Products - Sử dụng CustomerProductsCubit
  late final CustomerProductsCubit _suggestedProductsCubit;
  String _suggestedTitle = 'Sản phẩm bán chạy'; // ✅ Default title

  @override
  void initState() {
    super.initState();
    _cartItems = [];

    // ✅ Khởi tạo CustomerProductsCubit với repository
    _suggestedProductsCubit = CustomerProductsCubit(
      repository: CustomerProductRepositoryImpl(),
    );

    // ✅ Load suggested products với logic check auth
    _loadSuggestedProducts();

    _mainScrollController.addListener(_onScroll);

    // ✅ Load cart data từ backend với SWR
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCartWithSWR();
    });

    // ✅ Lắng nghe AuthCubit để reload data khi login thành công
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthCubit>().stream.listen((authState) {
        if (authState is AuthAuthenticated || authState is AuthLoginSuccess) {
          // ✅ Reload suggested products (từ bán chạy → gợi ý)
          _loadSuggestedProducts();
        }
      });
    });
  }

  // ✅ Load suggested products với check auth và fallback (giống product_detail_screen_mobile.dart)
  Future<void> _loadSuggestedProducts() async {
    final authState = context.read<AuthCubit>().state;
    final isAuthenticated =
        authState is AuthAuthenticated || authState is AuthLoginSuccess;

    if (isAuthenticated) {
      // ✅ SET TITLE TRƯỚC - tránh delay hiển thị
      setState(() {
        _suggestedTitle = 'Có thể bạn sẽ thích';
      });

      // ✅ Clear cache của best-selling để tránh hiển thị data cũ
      await _suggestedProductsCubit.clearCacheForType('best-selling');

      // ✅ Đã đăng nhập → thử load personal recommendations
      try {
        await _suggestedProductsCubit.loadPersonalRecommendations(
          page: 0,
          size: 14,
        );

        // ✅ Kiểm tra nếu data null/empty → fallback sang best-selling
        await Future.delayed(const Duration(milliseconds: 500));
        final currentState = _suggestedProductsCubit.state;

        if (currentState is CustomerProductsLoaded) {
          if (currentState.products.isEmpty) {
            // ✅ Gợi ý null → fallback sang best-selling
            print(
              '🔄 Personal recommendations empty, fallback to best-selling',
            );
            await _suggestedProductsCubit.clearCacheForType(
              'personal-recommendations',
            );
            setState(() {
              _suggestedTitle = 'Sản phẩm bán chạy';
            });
            await _suggestedProductsCubit.loadBestSellingProducts(
              page: 0,
              size: 14,
            );
          }
        }
      } catch (e) {
        // ✅ Lỗi API gợi ý → fallback sang best-selling
        print('❌ Personal recommendations error: $e, fallback to best-selling');
        await _suggestedProductsCubit.clearCacheForType(
          'personal-recommendations',
        );
        setState(() {
          _suggestedTitle = 'Sản phẩm bán chạy';
        });
        await _suggestedProductsCubit.loadBestSellingProducts(
          page: 0,
          size: 14,
        );
      }
    } else {
      // ✅ SET TITLE TRƯỚC
      setState(() {
        _suggestedTitle = 'Sản phẩm bán chạy';
      });

      // ✅ Clear cache của personal-recommendations để tránh hiển thị data cũ
      await _suggestedProductsCubit.clearCacheForType(
        'personal-recommendations',
      );

      // ✅ Chưa đăng nhập → load best-selling
      await _suggestedProductsCubit.loadBestSellingProducts(page: 0, size: 14);
    }
  }

  void _onScroll() {
    final showBorder = _mainScrollController.offset > 10.0;
    if (_showHeaderBorder != showBorder) {
      setState(() {
        _showHeaderBorder = showBorder;
      });
    }

    // ✅ Handle load more suggested products
    // Tăng threshold lên 400px vì bottom bar cart rất cao (180px)
    // User cần scroll gần hơn mới trigger load more
    if (_mainScrollController.position.pixels >=
        _mainScrollController.position.maxScrollExtent - 400) {
      _loadMoreSuggestedProducts();
    }
  }

  // ✅ Load more suggested products (giữ nguyên loại đang load)
  void _loadMoreSuggestedProducts() {
    final state = _suggestedProductsCubit.state;
    if (state is! CustomerProductsLoaded) return;
    if (!state.hasNextPage) return;

    final nextPage = state.currentPage + 1;
    final productType = state.productType;

    // ✅ Load more theo đúng product type hiện tại
    if (productType == 'personal-recommendations') {
      _suggestedProductsCubit.loadPersonalRecommendations(
        page: nextPage,
        size: 8,
      );
    } else if (productType == 'best-selling') {
      _suggestedProductsCubit.loadBestSellingProducts(page: nextPage, size: 8);
    }
  }

  // ✅ Load cart với SWR pattern
  void _loadCartWithSWR() {
    // ✅ Kiểm tra authentication trước
    final authState = context.read<AuthCubit>().state;
    final isAuthenticated =
        authState is AuthAuthenticated || authState is AuthLoginSuccess;

    if (!isAuthenticated) {
      // ✅ Chưa đăng nhập - hiển thị giỏ hàng trống
      setState(() {
        _cartItems = [];
        _isLoading = false;
        _selectAll = false;
      });
      return;
    }

    final cartCubit = context.read<CartCubit>();

    // Listen to cart state changes
    _cartStateSubscription = cartCubit.stream.listen((state) {
      if (!mounted) return;

      if (state is CartLoaded) {
        setState(() {
          final newItems = _mapCartResponseToItems(state.cart.items);

          // ⭐ ANTI-JUMPING: Phớt lờ data từ server nếu item đang pending
          for (var newItem in newItems) {
            final existingItem = _cartItems.cast<CartItem?>().firstWhere(
              (item) => item?.id == newItem.id,
              orElse: () => null,
            );

            // Nếu item này đang pending update → tin tưởng local data
            if (_pendingCartUpdates.containsKey(newItem.id)) {
              final pendingQuantity = _pendingCartUpdates[newItem.id]!;
              print(
                '[CheckoutMobile] 🛡️ Anti-jump: ${newItem.name} - Server: ${newItem.quantity}, Local: $pendingQuantity → Keep LOCAL',
              );
              newItem.quantity = pendingQuantity;
            }

            // Preserve selection
            if (existingItem != null) {
              newItem.isSelected = existingItem.isSelected;
            }
          }

          _cartItems = newItems;
          _isLoading = false;
          _selectAll =
              _cartItems.isNotEmpty &&
              _cartItems.every((item) => item.isSelected);
        });
      } else if (state is CartEmpty || state is CartUnauthenticated) {
        setState(() {
          _cartItems = [];
          _isLoading = false;
          _selectAll = false;
        });
      } else if (state is CartLoading) {
        setState(() {
          _isLoading = true;
        });
      } else if (state is CartError) {
        setState(() {
          _isLoading = false;
        });
        // ⭐ Hiển thị error với style đẹp (trắng + chữ xanh đen)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              state.message,
              style: const TextStyle(
                color: Color(0xFF1A237E),
                fontWeight: FontWeight.w600,
                fontFamily: 'Montserrat',
              ),
            ),
            backgroundColor: Colors.white,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            margin: const EdgeInsets.all(16),
            elevation: 3,
          ),
        );
      }
    });

    // Load cart
    cartCubit.loadCart();
  }

  // ✅ Map CartResponse items sang CartItem model
  List<CartItem> _mapCartResponseToItems(List<dynamic> items) {
    return items.map((item) {
      // Find existing item to preserve selection state
      final existingItem = _cartItems.cast<CartItem?>().firstWhere(
        (existing) => existing?.id == item.id,
        orElse: () => null,
      );

      // ✅ Tên sản phẩm = Tên product + Tên variant
      final productName = item.productVariant.product.name;
      final variantName = item.productVariant.name;
      final fullName = '$productName - $variantName';

      return CartItem(
        id: item.id,
        variantId:
            item.productVariant.id, // ✅ Product variant UUID for order creation
        name: fullName,
        imageUrl: item.productVariant.mainImageUrl ?? '',
        originalPrice: item.productVariant.price,
        discountPrice: item.productVariant.discountedPrice,
        unit: item.productVariant.unit,
        quantity: item.quantity,
        isSelected: existingItem?.isSelected ?? false,
        minPurchase: null,
        stockQuantity: item.productVariant.stockQuantity, // ⭐ Lấy từ backend
      );
    }).toList();
  }

  double get _selectedItemsTotal {
    return _cartItems
        .where((item) => item.isSelected)
        .fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get _selectedItemsOriginalTotal {
    return _cartItems
        .where((item) => item.isSelected)
        .fold(0.0, (sum, item) => sum + item.totalOriginalPrice);
  }

  double get _selectedItemsDiscount {
    return _selectedItemsOriginalTotal - _selectedItemsTotal;
  }

  int get _selectedItemsCount {
    return _cartItems.where((item) => item.isSelected).length;
  }

  void _handleSelectAll(bool? value) {
    setState(() {
      _selectAll = value ?? false;
      for (var item in _cartItems) {
        item.isSelected = _selectAll;
      }
    });
  }

  void _handleToggleItem(String itemId) {
    setState(() {
      final item = _cartItems.firstWhere((item) => item.id == itemId);
      item.isSelected = !item.isSelected;
      _selectAll = _cartItems.every((item) => item.isSelected);
    });
  }

  void _handleUpdateQuantity(String itemId, int newQuantity) async {
    if (newQuantity <= 0) return;

    final item = _cartItems.firstWhere((item) => item.id == itemId);

    // ⭐ HARD CHECK: Không cho vượt quá stock
    if (newQuantity > item.stockQuantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Chỉ còn ${item.stockQuantity} sản phẩm trong kho',
            style: const TextStyle(color: Color(0xFF1A237E)),
          ),
          backgroundColor: Colors.white,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    // ⭐ OPTIMISTIC UI: Cập nhật ngay lập tức
    setState(() {
      item.quantity = newQuantity;
      _pendingCartUpdates[itemId] = newQuantity; // Add to pending list
    });

    print(
      '[CheckoutMobile] 📝 Pending: ${item.name} -> $newQuantity (Total pending: ${_pendingCartUpdates.length})',
    );

    // ⭐ GLOBAL DEBOUNCE: Hủy timer cũ, reset đồng hồ từ đầu
    _globalDebounceTimer?.cancel();
    _globalDebounceTimer = Timer(
      const Duration(milliseconds: 1000), // 1 giây
      () => _executeBatchUpdate(),
    );
  }

  /// 🚀 Execute batch update for all pending items
  Future<void> _executeBatchUpdate() async {
    if (_pendingCartUpdates.isEmpty || _isBatchUpdating) return;

    setState(() => _isBatchUpdating = true);

    print(
      '[CheckoutMobile] 🚀 Batch updating ${_pendingCartUpdates.length} items: $_pendingCartUpdates',
    );

    try {
      // Gửi batch update (Fire-and-Forget)
      context.read<CartCubit>().batchUpdateCartItems(_pendingCartUpdates);

      if (mounted) {
        setState(() {
          // Clear pending updates ngay sau khi gửi
          _pendingCartUpdates.clear();
          _isBatchUpdating = false;
        });
        print('[CheckoutMobile] ✅ Batch update sent (Fire-and-Forget)');

        // Reload cart sau 500ms để lấy data mới
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            context.read<CartCubit>().loadCart(silent: true);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isBatchUpdating = false);

        // Reload cart để lấy data đúng từ server
        context.read<CartCubit>().loadCart();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Lỗi cập nhật giỏ hàng: $e',
              style: const TextStyle(color: Color(0xFF1A237E)),
            ),
            backgroundColor: Colors.white,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _handleDeleteItem(String itemId) async {
    // ✅ Gọi backend để xóa - UI sẽ tự động update qua CartState listener
    try {
      await context.read<CartCubit>().removeItem(itemId);
    } catch (e) {
      // Error handled by CartCubit state listener
    }
  }

  void _handleDeleteAllSelected() async {
    // ✅ Lấy danh sách các item được chọn
    final selectedItemIds = _cartItems
        .where((item) => item.isSelected)
        .map((item) => item.id)
        .toList();

    if (selectedItemIds.isEmpty) {
      // ✅ Không có item nào được chọn
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn sản phẩm để xóa'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // ✅ Xóa nhiều items qua backend batch API - UI sẽ tự động update qua CartState listener
    try {
      await context.read<CartCubit>().removeItemsBatch(selectedItemIds);

      // ✅ Hiển thị thông báo thành công
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã xóa ${selectedItemIds.length} sản phẩm khỏi giỏ hàng',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Error handled by CartCubit state listener
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi xóa sản phẩm: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleCheckout() {
    final selectedItems = _cartItems.where((item) => item.isSelected).toList();
    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn sản phẩm để thanh toán')),
      );
      return;
    }

    // Chuyển sang payment screen với cart items
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          // ✅ Lấy loyaltyPoints từ AuthCubit
          final authState = context.read<AuthCubit>().state;
          int loyaltyPoints = 0;
          if (authState is AuthAuthenticated) {
            loyaltyPoints = authState.user.loyaltyPoints.toInt();
          }

          return PaymentMobile(
            cartItems: selectedItems,
            availablePoints: loyaltyPoints,
          );
        },
      ),
    );
  }

  // ✅ Pull-to-Refresh: Reload cart + suggested products (giữ nguyên UI)
  Future<void> _onRefresh() async {
    print('🔄 [CheckoutMobile] Pull-to-refresh: Reloading cart + suggestions');

    // ✅ Kiểm tra authentication
    final authState = context.read<AuthCubit>().state;
    final isAuthenticated =
        authState is AuthAuthenticated || authState is AuthLoginSuccess;

    // ✅ Reload cart với silent mode (không hiện loading, không hiện skeleton)
    if (isAuthenticated) {
      await context.read<CartCubit>().loadCart(silent: true);
    }

    // ✅ Reload suggested products với logic check auth
    await _loadSuggestedProducts();
  }

  @override
  void dispose() {
    // ⚠️ CRITICAL: Cancel subscription FIRST to prevent setState after dispose
    _cartStateSubscription?.cancel();

    // 🔥 BATCH UPDATE: Gửi pending updates trước khi dispose
    if (_pendingCartUpdates.isNotEmpty) {
      print(
        '[CheckoutMobile] 🚀 Fire-and-Forget: Sending ${_pendingCartUpdates.length} pending updates',
      );
      context.read<CartCubit>().batchUpdateCartItems(_pendingCartUpdates);
    }

    // ⭐ Cancel global timer
    _globalDebounceTimer?.cancel();
    _pendingCartUpdates.clear();

    _mainScrollController.removeListener(_onScroll);
    _mainScrollController.dispose();
    _suggestedProductsCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MobileScaffold(
      appBar: _buildAppBar(),
      bottomNavigationBar: null, // Bỏ bottom navbar trên checkout
      body: Stack(
        children: [
          Container(
            color: Colors.white,
            child: PageStorage(
              bucket: _pageStorageBucket,
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                color: const Color(0xFF1951D2),
                backgroundColor: Colors.white,
                displacement: 80.0, // ✅ Khoảng cách từ top để circle xuất hiện
                child: SingleChildScrollView(
                  key: const PageStorageKey<String>('checkout_scroll'),
                  controller: _mainScrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Khoảng đệm dưới header
                      SizedBox(
                        height:
                            kToolbarHeight + MediaQuery.of(context).padding.top,
                      ),

                      // Cart Items Section
                      if (_isLoading)
                        _buildCartLoadingSkeleton()
                      else if (_cartItems.isEmpty)
                        _buildEmptyCart()
                      else
                        _buildCartItemsList(),

                      // Suggested Products Section
                      const SizedBox(height: 24),
                      // ✅ Section gợi ý sản phẩm với CustomerProductsCubit
                      BlocProvider.value(
                        value: _suggestedProductsCubit,
                        child: Container(
                          color: Colors.white,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ✅ Tiêu đề với padding - động theo auth state
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Text(
                                  _suggestedTitle, // ✅ Tiêu đề động
                                  style: const TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // ✅ BlocBuilder với CustomerProductsCubit
                              BlocBuilder<
                                CustomerProductsCubit,
                                CustomerProductsState
                              >(
                                builder: (context, state) {
                                  // ✅ SWR: Hiển thị data ngay (cache hoặc fresh)
                                  if (state is CustomerProductsLoaded) {
                                    return Column(
                                      children: [
                                        _buildProductGrid(state.products),
                                        // ✅ Loading indicator khi đang load more (có hasNextPage)
                                        if (state.hasNextPage)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 20,
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                _buildLoadingDot(delay: 0),
                                                const SizedBox(width: 8),
                                                _buildLoadingDot(delay: 200),
                                              ],
                                            ),
                                          ),
                                      ],
                                    );
                                  }
                                  // ✅ Loading chỉ khi chưa có cache
                                  if (state is CustomerProductsLoading) {
                                    return _buildLoadingSkeleton();
                                  }
                                  // ✅ Error state
                                  if (state is CustomerProductsError) {
                                    return Center(
                                      child: Text(
                                        'Không thể tải sản phẩm',
                                        style: TextStyle(
                                          fontFamily: 'Montserrat',
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      // ✅ Khoảng trống cho sticky bottom bar (tăng lên vì bottom bar cart rất cao)
                      // Cart bottom bar ~ 180px, thêm buffer 80px
                      SizedBox(
                        height: _cartItems.isEmpty
                            ? 120 + MediaQuery.of(context).padding.bottom
                            : 260 + MediaQuery.of(context).padding.bottom,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Sticky Bottom Bar - Chỉ hiển thị khi có item
          if (_cartItems.isNotEmpty)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey[200]!)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Header: Chọn tất cả + Xóa tất cả
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _selectAll,
                            onChanged: _handleSelectAll,
                            activeColor: const Color(0xFF1951D2),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Chọn tất cả',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                          const Spacer(),
                          if (_selectedItemsCount > 0)
                            InkWell(
                              onTap: _handleDeleteAllSelected,
                              child: Text(
                                'Xóa (${_selectedItemsCount})',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: Colors.grey[200]),

                    // Summary
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 10.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tạm tính (${_selectedItemsCount})',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                              Text(
                                formatVND(_selectedItemsOriginalTotal),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                            ],
                          ),
                          if (_selectedItemsDiscount > 0) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Giảm giá',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                                Text(
                                  '-${formatVND(_selectedItemsDiscount)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 6),
                          Divider(height: 1, color: Colors.grey[200]),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Tổng cộng',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                              Text(
                                formatVND(_selectedItemsTotal),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1951D2),
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Checkout Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _handleCheckout,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0074E9),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Thanh toán',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontFamily: 'Montserrat',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF1951D2)),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Giỏ hàng của tôi',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1951D2),
          fontFamily: 'Montserrat',
        ),
      ),
      centerTitle: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          color: _showHeaderBorder
              ? const Color(0xFFE0E0E0)
              : Colors.transparent,
          height: 1,
        ),
      ),
    );
  }

  Widget _buildCartLoadingSkeleton() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: List.generate(
          3,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    // ✅ Kiểm tra authentication
    final authState = context.read<AuthCubit>().state;
    final isAuthenticated =
        authState is AuthAuthenticated || authState is AuthLoginSuccess;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 64.0, horizontal: 16.0),
        child: Column(
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              isAuthenticated ? 'Giỏ hàng trống' : 'Chưa đăng nhập',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
                fontFamily: 'Montserrat',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isAuthenticated
                  ? 'Thêm sản phẩm để tiếp tục mua sắm'
                  : 'Vui lòng đăng nhập để xem giỏ hàng',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
                fontFamily: 'Montserrat',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItemsList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: const Row(children: [Spacer(), SizedBox(width: 8)]),
        ),
        Divider(height: 1, color: Color(0xFFE0E0E0)),
        const SizedBox(height: 8),

        // Cart Items
        ..._cartItems.map((item) => _buildCartItemCard(item)),
      ],
    );
  }

  Widget _buildCartItemCard(CartItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[200]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Checkbox
              Checkbox(
                value: item.isSelected,
                onChanged: (_) => _handleToggleItem(item.id),
                activeColor: const Color(0xFF1951D2),
              ),
              const SizedBox(width: 8),

              // Product Image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: NetworkImage(item.imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.unit,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          formatVND(item.finalPrice),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1951D2),
                            fontFamily: 'Montserrat',
                          ),
                        ),
                        if (item.discountPrice != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            formatVND(item.originalPrice),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                              decoration: TextDecoration.lineThrough,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Quantity and Delete
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 28,
                                height: 28,
                                child: InkWell(
                                  onTap: () {
                                    // ✅ Nếu số lượng = 1 thì xóa item, ngược lại giảm số lượng
                                    if (item.quantity == 1) {
                                      _handleDeleteItem(item.id);
                                    } else {
                                      _handleUpdateQuantity(
                                        item.id,
                                        item.quantity - 1,
                                      );
                                    }
                                  },
                                  child: const Icon(
                                    Icons.remove,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 28,
                                child: Center(
                                  child: Text(
                                    '${item.quantity}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Montserrat',
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 28,
                                height: 28,
                                child: InkWell(
                                  // ⭐ Disable khi quantity >= stock
                                  onTap: item.quantity < item.stockQuantity
                                      ? () => _handleUpdateQuantity(
                                          item.id,
                                          item.quantity + 1,
                                        )
                                      : null,
                                  child: Icon(
                                    Icons.add,
                                    size: 16,
                                    // ⭐ Màu xám khi disabled
                                    color: item.quantity < item.stockQuantity
                                        ? const Color(0xFF1951D2)
                                        : Colors.grey[300],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () => _handleDeleteItem(item.id),
                          child: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Colors.red[400],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ Build product grid - Sử dụng ProductVerticalMobile có sẵn
  Widget _buildProductGrid(List<ProductResponse> products) {
    // ✅ Convert ProductResponse sang Product entity
    final productEntities = products
        .map((response) => _convertToProductEntity(response))
        .toList();

    // ✅ Gọi ProductVerticalMobile widget có sẵn
    return ProductVerticalMobile(
      products: productEntities,
      onAddToCart: (product) {
        debugPrint('🛒 Thêm vào giỏ: ${product.name}');
        // TODO: Implement add to cart
      },
    );
  }

  // ✅ Convert ProductResponse sang Product entity
  Product _convertToProductEntity(ProductResponse response) {
    final defaultVariant = response.variants.isNotEmpty
        ? response.variants.first
        : null;

    if (defaultVariant == null) {
      throw Exception('Product must have at least one variant');
    }

    return Product(
      id: response.id,
      name: response.name,
      variantId: defaultVariant.id,
      variantName: defaultVariant.name,
      slug: response.slug,
      description: response.description ?? '',
      categoryId: response.category?.id ?? '',
      categoryName: response.category?.name ?? 'Chưa phân loại',
      supplierId: response.supplier?.id ?? '',
      supplierName: response.supplier?.name ?? '',
      price: defaultVariant.price,
      discountPercentage: defaultVariant.discountPercentage,
      unit: defaultVariant.unit,
      stockQuantity: defaultVariant.stockQuantity,
      averageRating: response.averageRating,
      reviewCount: response.reviewCount,
      isFeatured: response.isFeatured,
      sellNumber: response.sellNumber,
      mainImageUrl: response.mainImageUrl,
      imageUrls: response.images.map((img) => img.mediaUrl).toList(),
      createdAt: response.createdAt ?? DateTime.now(),
      updatedAt: response.updatedAt ?? DateTime.now(),
    );
  }

  // ✅ Skeleton loading - Giữ layout giống ProductVerticalMobile
  Widget _buildLoadingSkeleton() {
    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, Color.fromARGB(255, 244, 245, 252)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.19],
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cột trái (3 items)
              Expanded(
                child: Column(
                  children: List.generate(
                    3,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12, right: 6),
                      child: Container(
                        height: 280,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Cột phải (3 items)
              Expanded(
                child: Column(
                  children: List.generate(
                    3,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12, left: 6),
                      child: Container(
                        height: 280,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // ✅ Loading indicator với animation
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLoadingDot(delay: 0),
              const SizedBox(width: 8),
              _buildLoadingDot(delay: 200),
            ],
          ),
        ),
      ],
    );
  }

  // ✅ Animated loading dot
  Widget _buildLoadingDot({required int delay}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return FutureBuilder(
          future: Future.delayed(Duration(milliseconds: delay)),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF2196F3),
                  shape: BoxShape.circle,
                ),
              );
            }
            return AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Color(0xFF2196F3).withOpacity(value),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      },
    );
  }
}
