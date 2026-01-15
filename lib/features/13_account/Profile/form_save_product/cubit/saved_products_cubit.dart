// lib/features/13_account/Profile/form_save_product/cubit/saved_products_cubit.dart

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/favorites/favorites_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/domain/entities/product_entity.dart';
import 'saved_products_state.dart';

/// Cubit quản lý danh sách sản phẩm đã lưu
/// Hỗ trợ infinite scroll
/// 💖 Adapter Pattern: Wraps AuthCubit + Listens to FavoritesCubit
class SavedProductsCubit extends Cubit<SavedProductsState> {
  final AuthCubit _authCubit;
  final FavoritesCubit _favoritesCubit;
  StreamSubscription<FavoritesState>? _favoritesSubscription;

  int _pageSize; // ✅ Load more: 1 row (crossAxisCount items)
  int _initialPageSize; // ✅ Initial load: 2 rows (crossAxisCount * 2)
  int _currentPage = 1;

  SavedProductsCubit({
    required AuthCubit authCubit,
    required FavoritesCubit favoritesCubit,
  }) : _authCubit = authCubit,
       _favoritesCubit = favoritesCubit,
       // ✅ Khởi tạo với giá trị mặc định, sẽ được ghi đè bởi setPageSizeFromScreenWidth
       _pageSize = 5,
       _initialPageSize = 10,
       super(const SavedProductsInitial()) {
    // 💖 Listen to FavoritesCubit for real-time sync
    _favoritesSubscription = _favoritesCubit.stream.listen((favState) {
      print(
        '👂 [SavedProductsCubit] FavoritesCubit stream updated: ${favState.runtimeType}',
      );
      print('   Current SavedProductsCubit state: ${state.runtimeType}');

      if (favState is FavoritesLoaded && state is SavedProductsLoaded) {
        print(
          '✅ [SavedProductsCubit] Both states are Loaded, calling _syncWithFavorites',
        );
        _syncWithFavorites(favState.favoriteProductIds);
      } else {
        print('⚠️ [SavedProductsCubit] Conditions not met for sync');
        print('   FavoritesState is Loaded: ${favState is FavoritesLoaded}');
        print(
          '   SavedProductsState is Loaded: ${state is SavedProductsLoaded}',
        );
      }
    });
  }

  @override
  Future<void> close() {
    _favoritesSubscription?.cancel();
    return super.close();
  }

  /// ✅ Tính page size dựa trên screen width (giống FindProductsCubit)
  static int calculatePageSize(double screenWidth) {
    int crossAxisCount;
    if (screenWidth >= 1535) {
      crossAxisCount = 5;
    } else if (screenWidth >= 1510) {
      crossAxisCount = 5;
    } else if (screenWidth >= 1310) {
      crossAxisCount = 4;
    } else if (screenWidth >= 1200) {
      crossAxisCount = 4;
    } else if (screenWidth >= 1100) {
      crossAxisCount = 4;
    } else if (screenWidth >= 1000) {
      crossAxisCount = 4;
    } else if (screenWidth >= 571) {
      crossAxisCount = 3;
    } else {
      crossAxisCount = 2;
    }
    return crossAxisCount;
  }

  /// ✅ Set page size dựa trên screen width
  void setPageSizeFromScreenWidth(double screenWidth) {
    final crossAxisCount = calculatePageSize(screenWidth);
    // ✅ Set cho cả initial load (2 rows) và load more (1 row)
    _initialPageSize = crossAxisCount * 2; // 2 rows cho lần đầu
    _pageSize = crossAxisCount; // 1 row cho load more
  }

  /// Load sản phẩm đã lưu (TRUE SWR Pattern)
  ///
  /// **Flow**:
  /// 1. Check if current state has data (cache) → Keep showing it
  /// 2. If no cache → Emit Loading (skeleton)
  /// 3. Call API (always, even if has cache)
  /// 4. Compare API response with current data
  /// 5. Update ONLY if different
  Future<void> loadSavedProducts() async {
    _currentPage = 1;

    // 💖 Get userId from AuthCubit
    final userId = _authCubit.state is AuthAuthenticated
        ? (_authCubit.state as AuthAuthenticated).user.id
        : null;

    if (userId == null) {
      emit(const SavedProductsError('Vui lòng đăng nhập lại'));
      return;
    }

    // 🔍 Check if we have cached data (current state)
    final currentState = state;
    final hasCachedData = currentState is SavedProductsLoaded;

    // ✅ ONLY emit Loading if NO cache
    if (!hasCachedData) {
      emit(const SavedProductsLoading());
    }

    try {
      // 💖 Call API getFavoriteProducts (always, even if has cache)
      // Convert _currentPage (1-based) to page (0-based) for API
      final response = await _authCubit.getFavoriteProducts(
        userId: userId,
        page: _currentPage - 1, // API uses 0-based pagination
        size: _initialPageSize,
      );

      // Parse PageResponse structure: {data: {...}, code: 1000, message: '...'}
      final data = response['data'] as Map<String, dynamic>;
      final content =
          (data['content'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      final totalElements = data['totalElements'] as int? ?? 0;
      final totalPages = data['totalPages'] as int? ?? 0;

      // Convert to Product entities
      final products = content.map((json) {
        final productResponse = ProductResponse.fromJson(json);
        return _convertToProduct(productResponse);
      }).toList();

      // 🔍 Compare with current cache (if exists)
      if (currentState is SavedProductsLoaded) {
        final cachedProducts = currentState.products;
        final cachedIds = cachedProducts.map((p) => p.id).toSet();
        final apiIds = products.map((p) => p.id).toSet();

        // Check if data is identical
        if (cachedIds.length == apiIds.length &&
            cachedIds.containsAll(apiIds)) {
          // Data is SAME → Don't emit (keep current state, avoid rebuild)
          print('✅ [SavedProductsCubit] Cache is fresh, no update needed');
          return;
        } else {
          print('🔄 [SavedProductsCubit] Data changed, updating...');
        }
      }

      // 📦 Emit new data (either first load or cache outdated)
      if (products.isEmpty) {
        emit(const SavedProductsEmpty());
        return;
      }

      // 🔥 [FIX 1]: Tính toán lại _currentPage dựa trên tỷ lệ size
      // Nếu initial=10, page_size=5 -> Đã load tương đương 2 trang nhỏ.
      // _currentPage phải là 2 để lần tới ++ thành 3 (page index 2 -> offset 10)
      _currentPage = (_initialPageSize / _pageSize).ceil();

      emit(
        SavedProductsLoaded(
          products: products,
          hasMoreData: products.length == _initialPageSize,
          currentPage: _currentPage,
          isLoadingMore: false,
          totalElements: totalElements,
          totalPages: totalPages,
        ),
      );
    } catch (e) {
      // ⚠️ If has cache, keep showing it on error
      if (hasCachedData) {
        print('⚠️ [SavedProductsCubit] API error but keeping cached data');
        // Don't emit error, keep current cached state
        return;
      }

      emit(SavedProductsError(e.toString()));
    }
  }

  /// Load thêm sản phẩm khi scroll (infinite scroll)
  Future<void> loadMoreSavedProducts() async {
    final currentState = state;
    if (currentState is! SavedProductsLoaded) return;
    if (currentState.isLoadingMore || !currentState.hasMoreData) return;

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      _currentPage++;

      // 💖 Get userId from AuthCubit
      final userId = _authCubit.state is AuthAuthenticated
          ? (_authCubit.state as AuthAuthenticated).user.id
          : null;

      if (userId == null) {
        emit(currentState.copyWith(isLoadingMore: false, hasMoreData: false));
        return;
      }

      // 💖 Call API getFavoriteProducts for next page
      final response = await _authCubit.getFavoriteProducts(
        userId: userId,
        page: _currentPage - 1, // API uses 0-based pagination
        size: _pageSize,
      );

      // Parse PageResponse
      final data = response['data'] as Map<String, dynamic>;
      final content =
          (data['content'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      final totalElements = data['totalElements'] as int? ?? 0;
      final totalPages = data['totalPages'] as int? ?? 0;

      // Convert to Product entities
      final moreProducts = content.map((json) {
        final productResponse = ProductResponse.fromJson(json);
        return _convertToProduct(productResponse);
      }).toList();

      // 🔥 [FIX 2]: Lọc bỏ các sản phẩm đã có trong danh sách hiện tại
      // (Phòng trường hợp server thay đổi thứ tự hoặc tính toán sai offset)
      final currentIds = currentState.products.map((p) => p.id).toSet();
      final uniqueMoreProducts = moreProducts
          .where((p) => !currentIds.contains(p.id))
          .toList();

      emit(
        SavedProductsLoaded(
          // Chỉ nối những sản phẩm chưa tồn tại
          products: [...currentState.products, ...uniqueMoreProducts],
          // Check hasMore dựa trên raw list trả về từ API
          hasMoreData: moreProducts.length == _pageSize,
          currentPage: _currentPage,
          isLoadingMore: false,
          totalElements: totalElements,
          totalPages: totalPages,
        ),
      );
    } catch (e) {
      _currentPage--;
      emit(
        currentState.copyWith(isLoadingMore: false),
      ); // Bỏ hasMoreData: false để cho phép thử lại
    }
  }

  /// Refresh lại danh sách
  Future<void> refreshSavedProducts() async {
    await loadSavedProducts();
  }

  /// Xóa sản phẩm khỏi danh sách đã lưu
  Future<void> removeSavedProduct(String productId) async {
    final currentState = state;
    if (currentState is! SavedProductsLoaded) return;

    try {
      // 💖 Remove via FavoritesCubit (will trigger _syncWithFavorites via stream)
      await _favoritesCubit.toggleFavorite(productId);

      // State will be updated automatically via _syncWithFavorites listener
    } catch (e) {
      emit(SavedProductsError(e.toString()));
    }
  }

  /// 🔄 Sync với FavoritesCubit khi favorites thay đổi (real-time)
  void _syncWithFavorites(Set<String> favoriteIds) {
    final currentState = state;
    if (currentState is! SavedProductsLoaded) {
      print(
        '⚠️ [SavedProductsCubit._syncWithFavorites] State is not SavedProductsLoaded: ${currentState.runtimeType}',
      );
      return;
    }

    print('🔄 [SavedProductsCubit._syncWithFavorites] Syncing...');
    print('   Current products count: ${currentState.products.length}');
    print('   Favorite IDs count: ${favoriteIds.length}');
    print(
      '   Current product IDs: ${currentState.products.map((p) => p.id).toList()}',
    );
    print('   Favorite IDs: ${favoriteIds.toList()}');

    // Filter products that are still in favorites
    final syncedProducts = currentState.products
        .where((p) => favoriteIds.contains(p.id))
        .toList();

    print('   Synced products count: ${syncedProducts.length}');

    if (syncedProducts.length != currentState.products.length) {
      // Something changed!
      print(
        '✅ [SavedProductsCubit._syncWithFavorites] Products changed! Removing ${currentState.products.length - syncedProducts.length} items',
      );

      if (syncedProducts.isEmpty) {
        print(
          '📭 [SavedProductsCubit._syncWithFavorites] No products left, emitting Empty state',
        );
        emit(const SavedProductsEmpty());
      } else {
        print(
          '📦 [SavedProductsCubit._syncWithFavorites] Emitting new Loaded state with ${syncedProducts.length} products',
        );
        emit(
          SavedProductsLoaded(
            products: syncedProducts,
            hasMoreData: false, // After sync, disable load more
            currentPage: currentState.currentPage,
            isLoadingMore: false,
            totalElements: syncedProducts.length,
            totalPages: 1,
          ),
        );
      }
    } else {
      print('ℹ️ [SavedProductsCubit._syncWithFavorites] No changes detected');
    }
  }

  /// 🔄 Convert ProductResponse to Product entity
  Product _convertToProduct(ProductResponse response) {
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
      sellNumber: response.sellNumber, // ⚡ Map sellNumber từ ProductResponse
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
}
