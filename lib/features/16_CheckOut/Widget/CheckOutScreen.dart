// lib/features/16_CheckOut/Widget/CheckOutScreen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:green_connect/features/16_CheckOut/Widget/NavbarCheckOut.dart';
import 'package:green_connect/features/12_main_layout/info_layout.dart';
import 'package:green_connect/features/13_account/profile_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/cart/cart_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/cart/request_response/cart_response.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/customer_products/customer_products_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/auth/auth_notifier.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'dart:async';

// Model cho Cart Item
class CartItem {
  final String id; // Cart item ID
  final String?
  variantId; // Product variant ID (UUID) - ⭐ Required for order creation
  final String name;
  final String imageUrl;
  final double originalPrice;
  final double? discountPrice;
  final String unit; // "2/kg", "1 can", etc.
  int quantity;
  bool isSelected;
  final int? minPurchase; // Minimum purchase quantity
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

class CheckOutScreen extends StatefulWidget {
  const CheckOutScreen({Key? key}) : super(key: key);

  @override
  State<CheckOutScreen> createState() => _CheckOutScreenState();
}

class _CheckOutScreenState extends State<CheckOutScreen> {
  // ✅ ScrollController để giữ vị trí scroll - không cần mainScrollController vì InfoLayout tự quản lý
  final ScrollController _listScrollController = ScrollController();

  // ✅ ScrollController cho Suggested Products (scroll ngang)
  final ScrollController _suggestedProductsScrollController =
      ScrollController();

  // ✅ PageStorageBucket để lưu scroll positions
  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  // ✅ PageStorageKey duy nhất cho vertical scroll (dùng chung cho desktop và mobile)
  static const PageStorageKey<String> _verticalScrollKey =
      PageStorageKey<String>('checkout_vertical_scroll');

  // ✅ TextEditingController cho search bar (InfoLayout yêu cầu)
  final TextEditingController _searchController = TextEditingController();

  // ✅ State quản lý cart items
  late List<CartItem> _cartItems;
  bool _selectAll = false;
  bool _isLoading = true; // ✅ Thêm loading state
  StreamSubscription<CartState>? _cartStateSubscription;

  // ⭐ GLOBAL DEBOUNCE + BATCH UPDATE
  Timer? _globalDebounceTimer; // Single timer for entire screen
  final Map<String, int> _pendingCartUpdates =
      {}; // Pending updates (itemId -> quantity)
  bool _isBatchUpdating = false; // Track if batch update is in progress

  // ✅ State quản lý wishlist cho suggested products
  final Set<String> _wishlistedIds = {};

  // ✅ Suggested products data (lưu trực tiếp thay vì qua cubit)
  List<Product> _suggestedProducts = [];
  bool _isSuggestedLoading = true;
  bool _isSuggestedLoadingMore = false;
  bool _suggestedHasMoreData = false;

  // ✅ CustomerProductsCubit - đặt ở widget cao nhất để không bị recreate
  late final CustomerProductsCubit _customerProductsCubit;
  String _currentProductType = 'best-selling'; // Track loại sản phẩm hiện tại
  StreamSubscription<CustomerProductsState>? _customerProductsSubscription;

  @override
  void initState() {
    super.initState();
    _cartItems = [];

    // ✅ Khởi tạo CustomerProductsCubit ở widget cao nhất
    _customerProductsCubit = CustomerProductsCubit(
      repository: CustomerProductRepositoryImpl(),
    );

    // ✅ Listen CustomerProductsCubit và sync vào state
    _customerProductsSubscription = _customerProductsCubit.stream.listen(
      _onCustomerProductsStateChanged,
    );

    // ✅ Load suggested products ngay lập tức
    _loadSuggestedProducts();

    // ✅ Load cart data từ backend với SWR
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCartWithSWR();
    });
  }

  // ✅ Load suggested products - luôn đảm bảo có sản phẩm hiển thị
  Future<void> _loadSuggestedProducts() async {
    final isAuthenticated = AuthNotifier.instance.isAuthenticated;

    if (isAuthenticated) {
      // 🔐 User đã đăng nhập → Kiểm tra role
      final authCubit = context.read<AuthCubit>();
      final authState = authCubit.state;

      if (authState is AuthAuthenticated &&
          authState.user.primaryRole == 'CUSTOMER') {
        // ✅ Là CUSTOMER → Load personal recommendations
        print(
          '🎯 [CheckOutScreen] User is CUSTOMER → Loading personal recommendations...',
        );
        _currentProductType = 'personal-recommendations';

        try {
          await _customerProductsCubit.loadPersonalRecommendations(
            page: 0,
            size: 15,
          );

          // Check kết quả
          final state = _customerProductsCubit.state;
          if (state is CustomerProductsLoaded && state.products.isEmpty) {
            // Empty → Fallback
            print(
              '⚠️ [CheckOutScreen] Personal recommendations empty → Fallback to best-selling',
            );
            _currentProductType = 'best-selling';
            await _customerProductsCubit.loadBestSellingProducts(
              page: 0,
              size: 10,
            );
          } else if (state is CustomerProductsError) {
            // Error → Fallback
            print(
              '⚠️ [CheckOutScreen] Personal recommendations error → Fallback to best-selling',
            );
            _currentProductType = 'best-selling';
            await _customerProductsCubit.loadBestSellingProducts(
              page: 0,
              size: 10,
            );
          }
        } catch (e) {
          // Exception → Fallback
          print(
            '⚠️ [CheckOutScreen] Personal recommendations exception: $e → Fallback to best-selling',
          );
          _currentProductType = 'best-selling';
          await _customerProductsCubit.loadBestSellingProducts(
            page: 0,
            size: 10,
          );
        }
      } else {
        // ⛔ Không phải CUSTOMER (ADMIN, STAFF, etc.) → Load best-selling
        print(
          '🎯 [CheckOutScreen] User is NOT CUSTOMER → Loading best-selling products...',
        );
        _currentProductType = 'best-selling';
        await _customerProductsCubit.loadBestSellingProducts(page: 0, size: 10);
      }
    } else {
      // 🚫 User chưa đăng nhập → Load best-selling ngay
      print(
        '🎯 [CheckOutScreen] User NOT authenticated → Loading best-selling products...',
      );
      _currentProductType = 'best-selling';
      await _customerProductsCubit.loadBestSellingProducts(page: 0, size: 6);
    }
  }

  // ✅ Handle CustomerProductsState changes - sync vào local state
  void _onCustomerProductsStateChanged(CustomerProductsState state) {
    if (!mounted) return;

    if (state is CustomerProductsLoaded) {
      // ✅ CHỈ xử lý state đúng productType hiện tại
      // Tránh lẫn lộn khi có fallback từ personal-recommendations sang best-selling
      if (state.productType != _currentProductType) {
        print(
          '⚠️ [CheckOutScreen] Ignoring state for ${state.productType}, current is $_currentProductType',
        );
        return;
      }

      // ✅ Convert và lưu vào local state
      final products = state.products
          .map((item) => _convertToProductEntity(item))
          .toList();

      print(
        '✅ [CheckOutScreen] Syncing ${products.length} products (${state.productType}) to UI',
      );
      print('   - state.hasNextPage: ${state.hasNextPage}');
      print(
        '   - cubit.hasMoreData(${state.productType}): ${_customerProductsCubit.hasMoreData(state.productType)}',
      );

      setState(() {
        // ✅ Luôn replace vì cubit đã accumulated sẵn
        _suggestedProducts = products;
        _suggestedHasMoreData = state.hasNextPage;
        _isSuggestedLoading = false;
        _isSuggestedLoadingMore = false;
      });

      print(
        '   - After setState: _suggestedHasMoreData = $_suggestedHasMoreData',
      );
    } else if (state is CustomerProductsLoading) {
      // Loading state
      if (_suggestedProducts.isEmpty) {
        setState(() => _isSuggestedLoading = true);
      }
    } else if (state is CustomerProductsError) {
      print('❌ [CheckOutScreen] CustomerProducts error: ${state.message}');
      // Nếu lỗi và chưa có data, thử load best-selling
      if (_suggestedProducts.isEmpty && _currentProductType != 'best-selling') {
        _currentProductType = 'best-selling';
        _customerProductsCubit.loadBestSellingProducts(page: 0, size: 10);
      }
      setState(() {
        _isSuggestedLoading = false;
        _isSuggestedLoadingMore = false;
      });
    }
  }

  // ✅ Load more suggested products
  void _loadMoreSuggestedProducts() {
    print('🔍 [CheckOutScreen] _loadMoreSuggestedProducts called!');
    print('   - _isSuggestedLoadingMore: $_isSuggestedLoadingMore');
    print('   - _currentProductType: $_currentProductType');
    print(
      '   - cubit.hasMoreData($_currentProductType): ${_customerProductsCubit.hasMoreData(_currentProductType)}',
    );
    print('   - _suggestedHasMoreData (local): $_suggestedHasMoreData');

    if (_isSuggestedLoadingMore) {
      print('🛑 [CheckOutScreen] Already loading more, skip');
      return;
    }

    // ✅ Kiểm tra hasMoreData theo productType hiện tại
    if (!_customerProductsCubit.hasMoreData(_currentProductType)) {
      print('🛑 [CheckOutScreen] No more data for $_currentProductType');
      return;
    }

    // ✅ Lấy currentPage theo productType
    final currentPage = _customerProductsCubit.getCurrentPage(
      _currentProductType,
    );
    print('   - currentPage: $currentPage');

    setState(() => _isSuggestedLoadingMore = true);

    print(
      '🔄 [CheckOutScreen] Loading more $_currentProductType - Page ${currentPage + 1}',
    );

    if (_currentProductType == 'personal-recommendations') {
      _customerProductsCubit.loadPersonalRecommendations(
        page: currentPage + 1,
        size: 6,
      );
    } else {
      _customerProductsCubit.loadBestSellingProducts(
        page: currentPage + 1,
        size: 6,
      );
    }
  }

  // ✅ Convert ProductResponse sang Product entity
  Product _convertToProductEntity(ProductResponse response) {
    final defaultVariant = response.variants.isNotEmpty
        ? response.variants.first
        : null;

    if (defaultVariant == null) {
      throw Exception('Product ${response.id} has no variants');
    }

    return Product(
      id: response.id,
      name: response.name,
      description: response.description ?? '',
      slug: response.slug,
      categoryId: response.category?.id ?? '',
      categoryName: response.category?.name ?? '',
      supplierId: response.supplier?.id ?? '',
      supplierName: response.supplier?.name ?? '',
      isActive: response.isActive,
      isFeatured: response.isFeatured,
      averageRating: response.averageRating,
      reviewCount: response.reviewCount,
      sellNumber: response.sellNumber,
      mainImageUrl: response.mainImageUrl,
      createdAt: response.createdAt ?? DateTime.now(),
      updatedAt: response.updatedAt ?? DateTime.now(),
      variantId: defaultVariant.id,
      variantName: defaultVariant.name,
      sku: defaultVariant.sku,
      price: defaultVariant.price,
      discountPercentage: defaultVariant.discountPercentage,
      stockQuantity: defaultVariant.stockQuantity,
      unit: defaultVariant.unit,
      variantIsActive: defaultVariant.isActive,
      imageUrls: response.images.map((img) => img.mediaUrl).toList(),
      topReview: response.topReview,
    );
  }

  // ✅ Load cart với SWR pattern
  void _loadCartWithSWR() {
    final cartCubit = context.read<CartCubit>();

    // ✅ QUAN TRỌNG: Kiểm tra state hiện tại NGAY LẬP TỨC
    // Stream chỉ nhận state MỚI, không nhận state hiện có
    print(
      '🛒 [CheckOutScreen] Initial cart state: ${cartCubit.state.runtimeType}',
    );
    _handleCartState(cartCubit.state);

    // Listen to cart state changes (cho các state TƯƠNG LAI)
    _cartStateSubscription = cartCubit.stream.listen((state) {
      if (!mounted) return;
      print('🛒 [CheckOutScreen] Cart state changed: ${state.runtimeType}');
      _handleCartState(state);
    });

    // Load cart
    cartCubit.loadCart();
  }

  // ✅ Xử lý CartState - dùng chung cho cả state hiện tại và stream
  void _handleCartState(CartState state) {
    print(
      '🛒 [CheckOutScreen] Handling state: ${state.runtimeType}, current _isLoading: $_isLoading',
    );

    if (state is CartLoaded) {
      print(
        '🛒 [CheckOutScreen] CartLoaded with ${state.cart.items.length} items',
      );
      setState(() {
        final newItems = _mapCartResponseToItems(state.cart);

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
              '[CheckOutScreen] 🛡️ Anti-jump: ${newItem.name} - Server: ${newItem.quantity}, Local: $pendingQuantity → Keep LOCAL',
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
        // Preserve selection state
        _selectAll =
            _cartItems.isNotEmpty &&
            _cartItems.every((item) => item.isSelected);
      });
    } else if (state is CartEmpty || state is CartUnauthenticated) {
      // ✅ Chưa đăng nhập hoặc giỏ hàng trống → tắt loading, hiển thị trang trống
      print(
        '🛒 [CheckOutScreen] CartEmpty/CartUnauthenticated → setting _isLoading = false',
      );
      setState(() {
        _cartItems = [];
        _isLoading = false;
        _selectAll = false;
      });
    } else if (state is CartLoading) {
      // Chỉ hiện loading nếu chưa có data
      print(
        '🛒 [CheckOutScreen] CartLoading, _cartItems.isEmpty: ${_cartItems.isEmpty}',
      );
      if (_cartItems.isEmpty) {
        setState(() {
          _isLoading = true;
        });
      }
    } else if (state is CartError) {
      print('🛒 [CheckOutScreen] CartError: ${state.message}');
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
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
    } else if (state is CartInitial) {
      // ✅ State ban đầu - giữ loading để đợi load
      print(
        '🛒 [CheckOutScreen] CartInitial → keeping loading, waiting for loadCart()',
      );
      // Không làm gì, đợi loadCart() được gọi
    } else {
      // ✅ Các state khác (CartAdding, CartUpdating, etc.) - không thay đổi loading
      print(
        '🛒 [CheckOutScreen] Other state: ${state.runtimeType} → no loading change',
      );
    }
  }

  // ✅ Map CartResponse từ backend sang CartItem model
  List<CartItem> _mapCartResponseToItems(CartResponse cartResponse) {
    return cartResponse.items.map((item) {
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
            item.productVariant.id, // ⭐ Product variant UUID for order creation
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

  @override
  void dispose() {
    // ⚠️ CRITICAL: Cancel subscriptions FIRST to prevent setState after dispose
    _cartStateSubscription?.cancel();
    _customerProductsSubscription?.cancel();

    // 🔥 BATCH UPDATE: Gửi pending updates trước khi dispose
    if (_pendingCartUpdates.isNotEmpty) {
      print(
        '[CheckOutScreen] 🚀 Fire-and-Forget: Sending ${_pendingCartUpdates.length} pending updates',
      );
      context.read<CartCubit>().batchUpdateCartItems(_pendingCartUpdates);
    }

    // ⭐ Cancel global timer
    _globalDebounceTimer?.cancel();
    _pendingCartUpdates.clear();

    _listScrollController.dispose();
    _suggestedProductsScrollController.dispose();
    _searchController.dispose();
    _customerProductsCubit.close();
    super.dispose();
  }

  // ✅ Tính toán tổng tiền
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

  // ✅ Toggle select all
  void _handleSelectAll(bool? value) {
    setState(() {
      _selectAll = value ?? false;
      for (var item in _cartItems) {
        item.isSelected = _selectAll;
      }
    });
  }

  // ✅ Toggle single item
  void _handleToggleItem(String itemId) {
    setState(() {
      final item = _cartItems.firstWhere((item) => item.id == itemId);
      item.isSelected = !item.isSelected;

      // Update selectAll state
      _selectAll = _cartItems.every((item) => item.isSelected);
    });
  }

  // ✅ Update quantity with Optimistic UI + Debounce
  void _handleUpdateQuantity(String itemId, int newQuantity) async {
    if (newQuantity <= 0) return;

    final item = _cartItems.firstWhere((item) => item.id == itemId);

    // ⭐ HARD CHECK: Không cho vượt quá stock
    if (newQuantity > item.stockQuantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Không đủ hàng trong kho',
            style: const TextStyle(
              color: Color(0xFF1A237E),
              fontWeight: FontWeight.w600,
              fontFamily: 'Montserrat',
            ),
          ),
          backgroundColor: Colors.white,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          elevation: 3,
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
      '[CheckOutScreen] 📝 Pending: ${item.name} -> $newQuantity (Total pending: ${_pendingCartUpdates.length})',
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
      '[CheckOutScreen] 🚀 Batch updating ${_pendingCartUpdates.length} items: $_pendingCartUpdates',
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
        print('[CheckOutScreen] ✅ Batch update sent (Fire-and-Forget)');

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
              style: const TextStyle(
                color: Color(0xFF1A237E),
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
    }
  }

  // ✅ Delete item
  void _handleDeleteItem(String itemId) async {
    // Gọi backend để xóa - UI sẽ tự động update qua CartState listener
    try {
      await context.read<CartCubit>().removeItem(itemId);
    } catch (e) {
      // Error handled by CartCubit state listener
    }
  }

  // ✅ Delete all selected items (Batch delete)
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

  // ✅ Checkout
  void _handleCheckout() {
    final selectedItems = _cartItems.where((item) => item.isSelected).toList();
    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn sản phẩm để thanh toán')),
      );
      return;
    }

    // 📋 Debug log: Check selected items before navigation
    print(
      '\n🛒 [CheckOut] Navigating to payment with ${selectedItems.length} items:',
    );
    for (final item in selectedItems) {
      print('  - ${item.name}');
      print('    • id: ${item.id}');
      print('    • variantId: ${item.variantId ?? "NULL"} ⚠️');
      print('    • quantity: ${item.quantity}');
      print('    • price: ${item.finalPrice}');
    }

    // ✅ Navigate tới payment screen với dữ liệu sản phẩm qua extra
    context.goNamed('payment', extra: selectedItems);
  }

  // ✅ Toggle wishlist cho suggested products
  void _toggleSuggestedProductWishlist(String productId) {
    setState(() {
      if (_wishlistedIds.contains(productId)) {
        _wishlistedIds.remove(productId);
      } else {
        _wishlistedIds.add(productId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Xác định title động dựa trên loại sản phẩm
    final suggestedTitle = _currentProductType == 'personal-recommendations'
        ? 'Gợi Ý Cho Bạn'
        : 'Sản Phẩm Bán Chạy';

    return BlocProvider(
      create: (context) => ProfileCubit()..loadCategories(),
      child: InfoLayout(
        showCategories: true, // ✅ Hiển thị categories như ProfileScreen
        enableCategoryMouseDrag: true, // ✅ Enable mouse drag
        showDrawerIcon: false, // ✅ Không hiển thị drawer icon
        disableScroll:
            true, // ✅ Tắt scroll của InfoLayout, NavbarCheckOut tự quản lý
        searchController: _searchController, // Truyền search controller
        child: PageStorage(
          bucket: _pageStorageBucket,
          child: NavbarCheckOut(
            // ✅ Truyền toàn bộ state và handlers xuống NavbarCheckOut
            cartItems: _cartItems,
            selectAll: _selectAll,
            onSelectAll: _handleSelectAll,
            onToggleItem: _handleToggleItem,
            onUpdateQuantity: _handleUpdateQuantity,
            onDeleteItem: _handleDeleteItem,
            onDeleteAllSelected: _handleDeleteAllSelected,
            onCheckout: _handleCheckout,
            listScrollController: _listScrollController,
            isLoading: _isLoading, // ✅ Pass loading state
            // Calculations
            selectedItemsTotal: _selectedItemsTotal,
            selectedItemsOriginalTotal: _selectedItemsOriginalTotal,
            selectedItemsDiscount: _selectedItemsDiscount,
            selectedItemsCount: _selectedItemsCount,
            totalItemsCount: _cartItems.length, // ✅ Tổng số sản phẩm
            // Wishlist for suggested products
            wishlistedProductIds: _wishlistedIds,
            onToggleSuggestedProductWishlist: _toggleSuggestedProductWishlist,
            // Scroll controller cho suggested products
            suggestedProductsScrollController:
                _suggestedProductsScrollController,
            // ✅ Suggested products data
            suggestedProducts: _suggestedProducts,
            isSuggestedLoading: _isSuggestedLoading,
            isSuggestedLoadingMore: _isSuggestedLoadingMore,
            suggestedHasMoreData: _suggestedHasMoreData,
            // ✅ Load more suggested products callback
            onLoadMoreSuggested: _loadMoreSuggestedProducts,
            // ✅ Title động
            suggestedTitle: suggestedTitle,
            // ✅ PageStorageKey duy nhất cho vertical scroll
            verticalScrollKey: _verticalScrollKey,
          ),
        ),
      ),
    );
  }
}
