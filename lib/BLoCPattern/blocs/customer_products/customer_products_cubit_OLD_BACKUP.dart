// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:green_connect/BLoCPattern/core/repositories/products/customer_product_repository.dart';
// import 'customer_products_state.dart';

// /// 📦 Customer Products Cubit - Quản lý sản phẩm cho customer với SWR Pattern
// ///
// /// Xử lý 4 loại sản phẩm PUBLIC (không cần auth):
// /// - Latest (Mới nhất)
// /// - Best Selling (Bán chạy)
// /// - Flash Sale (Khuyến mãi)
// /// - Featured (Nổi bật)
// ///
// /// Strategy: SWR (Stale-While-Revalidate)
// /// 1. Emit cache data ngay lập tức (isFromCache=true)
// /// 2. Gọi API trong background
// /// 3. So sánh data mới với cache
// /// 4. Nếu khác → emit data mới (isFromCache=false)
// class CustomerProductsCubit extends Cubit<CustomerProductsState> {
//   final CustomerProductRepository _repository;

//   CustomerProductsCubit({required CustomerProductRepository repository})
//     : _repository = repository,
//       super(CustomerProductsInitial());

//   // ============================================
//   // 📦 LOAD LATEST PRODUCTS (Sản phẩm mới nhất)
//   // ============================================

//   Future<void> loadLatestProducts({
//     required int page,
//     required int size,
//   }) async {
//     print(
//       '📦 [CustomerProductsCubit] loadLatestProducts: page=$page, size=$size',
//     );

//     // Emit loading nếu chưa có data
//     if (state is! CustomerProductsLoaded) {
//       emit(CustomerProductsLoading());
//     }

//     try {
//       await _repository.getLatestProductsWithSWR(
//         page: page,
//         size: size,
//         onDataReceived: (pageData, {required bool isFromCache}) {
//           print(
//             '📦 [CustomerProductsCubit] Received latest products: ${pageData.content.length} items (isFromCache: $isFromCache)',
//           );

//           emit(
//             CustomerProductsLoaded(
//               products: pageData.content,
//               currentPage: pageData.page,
//               totalPages: pageData.totalPages,
//               totalElements: pageData.totalElements,
//               pageSize: pageData.size,
//               hasNextPage: pageData.hasNext,
//               hasPreviousPage: pageData.hasPrevious,
//               isFromCache: isFromCache,
//               productType: 'latest',
//             ),
//           );
//         },
//       );
//     } catch (e) {
//       print('❌ [CustomerProductsCubit] loadLatestProducts error: $e');
//       emit(CustomerProductsError(e.toString()));
//     }
//   }

//   // ============================================
//   // 🔥 LOAD BEST SELLING PRODUCTS (Bán chạy)
//   // ============================================

//   Future<void> loadBestSellingProducts({
//     required int page,
//     required int size,
//   }) async {
//     print(
//       '🔥 [CustomerProductsCubit] loadBestSellingProducts: page=$page, size=$size',
//     );

//     if (state is! CustomerProductsLoaded) {
//       emit(CustomerProductsLoading());
//     }

//     try {
//       await _repository.getBestSellingProductsWithSWR(
//         page: page,
//         size: size,
//         onDataReceived: (pageData, {required bool isFromCache}) {
//           print(
//             '🔥 [CustomerProductsCubit] Received best-selling products: ${pageData.content.length} items (isFromCache: $isFromCache)',
//           );

//           emit(
//             CustomerProductsLoaded(
//               products: pageData.content,
//               currentPage: pageData.page,
//               totalPages: pageData.totalPages,
//               totalElements: pageData.totalElements,
//               pageSize: pageData.size,
//               hasNextPage: pageData.hasNext,
//               hasPreviousPage: pageData.hasPrevious,
//               isFromCache: isFromCache,
//               productType: 'best-selling',
//             ),
//           );
//         },
//       );
//     } catch (e) {
//       print('❌ [CustomerProductsCubit] loadBestSellingProducts error: $e');
//       emit(CustomerProductsError(e.toString()));
//     }
//   }

//   // ============================================
//   // ⚡ LOAD FLASH SALE PRODUCTS (Khuyến mãi)
//   // ============================================

//   Future<void> loadFlashSaleProducts({
//     required int page,
//     required int size,
//   }) async {
//     print(
//       '⚡ [CustomerProductsCubit] loadFlashSaleProducts: page=$page, size=$size',
//     );

//     if (state is! CustomerProductsLoaded) {
//       emit(CustomerProductsLoading());
//     }

//     try {
//       await _repository.getFlashSaleProductsWithSWR(
//         page: page,
//         size: size,
//         onDataReceived: (pageData, {required bool isFromCache}) {
//           print(
//             '⚡ [CustomerProductsCubit] Received flash-sale products: ${pageData.content.length} items (isFromCache: $isFromCache)',
//           );

//           emit(
//             CustomerProductsLoaded(
//               products: pageData.content,
//               currentPage: pageData.page,
//               totalPages: pageData.totalPages,
//               totalElements: pageData.totalElements,
//               pageSize: pageData.size,
//               hasNextPage: pageData.hasNext,
//               hasPreviousPage: pageData.hasPrevious,
//               isFromCache: isFromCache,
//               productType: 'flash-sale',
//             ),
//           );
//         },
//       );
//     } catch (e) {
//       print('❌ [CustomerProductsCubit] loadFlashSaleProducts error: $e');
//       emit(CustomerProductsError(e.toString()));
//     }
//   }

//   // ============================================
//   // ⭐ LOAD FEATURED PRODUCTS (Nổi bật)
//   // ============================================

//   Future<void> loadFeaturedProducts({
//     required int page,
//     required int size,
//   }) async {
//     print(
//       '⭐ [CustomerProductsCubit] loadFeaturedProducts: page=$page, size=$size',
//     );

//     if (state is! CustomerProductsLoaded) {
//       emit(CustomerProductsLoading());
//     }

//     try {
//       await _repository.getFeaturedProductsWithSWR(
//         page: page,
//         size: size,
//         onDataReceived: (pageData, {required bool isFromCache}) {
//           print(
//             '⭐ [CustomerProductsCubit] Received featured products: ${pageData.content.length} items (isFromCache: $isFromCache)',
//           );

//           emit(
//             CustomerProductsLoaded(
//               products: pageData.content,
//               currentPage: pageData.page,
//               totalPages: pageData.totalPages,
//               totalElements: pageData.totalElements,
//               pageSize: pageData.size,
//               hasNextPage: pageData.hasNext,
//               hasPreviousPage: pageData.hasPrevious,
//               isFromCache: isFromCache,
//               productType: 'featured',
//             ),
//           );
//         },
//       );
//     } catch (e) {
//       print('❌ [CustomerProductsCubit] loadFeaturedProducts error: $e');
//       emit(CustomerProductsError(e.toString()));
//     }
//   }

//   // ============================================
//   // 🗑️ CLEAR CACHE
//   // ============================================

//   Future<void> clearCache() async {
//     print('[CustomerProductsCubit] clearCache');
//     try {
//       await _repository.clearCache();
//       print('[CustomerProductsCubit] All customer product cache cleared');
//     } catch (e) {
//       print('[CustomerProductsCubit] clearCache error: $e');
//     }
//   }

//   Future<void> clearCacheForType(String productType) async {
//     print('[CustomerProductsCubit] clearCacheForType: $productType');
//     try {
//       await _repository.clearCacheForType(productType);
//       print('[CustomerProductsCubit] Cache cleared for type: $productType');
//     } catch (e) {
//       print('[CustomerProductsCubit] clearCacheForType error: $e');
//     }
//   }

//   // ============================================
//   // 💖 WISHLIST MANAGEMENT WITH BROADCAST
//   // ============================================

//   /// Toggle wishlist và broadcast state update đến UI
//   Future<void> toggleWishlist(String productId) async {
//     try {
//       final isNowWishlisted = await _repository.toggleWishlist(productId);
//       print(
//         '[CustomerProductsCubit] 💖 Toggle wishlist: $productId → $isNowWishlisted',
//       );

//       // Broadcast state update để UI tự động refresh
//       _broadcastCurrentState();
//     } catch (e) {
//       print('[CustomerProductsCubit] ❌ Toggle wishlist error: $e');
//     }
//   }

//   /// Add product to wishlist
//   Future<void> addToWishlist(String productId) async {
//     try {
//       await _repository.addToWishlist(productId);
//       print('[CustomerProductsCubit] ➕ Added to wishlist: $productId');
//       _broadcastCurrentState();
//     } catch (e) {
//       print('[CustomerProductsCubit] ❌ Add to wishlist error: $e');
//     }
//   }

//   /// Remove product from wishlist
//   Future<void> removeFromWishlist(String productId) async {
//     try {
//       await _repository.removeFromWishlist(productId);
//       print('[CustomerProductsCubit] ➖ Removed from wishlist: $productId');
//       _broadcastCurrentState();
//     } catch (e) {
//       print('[CustomerProductsCubit] ❌ Remove from wishlist error: $e');
//     }
//   }

//   /// Check if product is wishlisted
//   bool isWishlisted(String productId) {
//     return _repository.isWishlisted(productId);
//   }

//   /// Get all wishlisted product IDs
//   Set<String> getWishlistIds() {
//     return _repository.getWishlistIds();
//   }

//   /// Clear all wishlist
//   Future<void> clearWishlist() async {
//     try {
//       await _repository.clearWishlist();
//       print('[CustomerProductsCubit] 🗑️ Cleared all wishlist');
//       _broadcastCurrentState();
//     } catch (e) {
//       print('[CustomerProductsCubit] ❌ Clear wishlist error: $e');
//     }
//   }

//   /// Broadcast current state để trigger UI rebuild
//   void _broadcastCurrentState() {
//     final currentState = state;
//     if (currentState is CustomerProductsLoaded) {
//       // Re-emit state với cùng data để trigger BlocBuilder rebuild
//       emit(
//         CustomerProductsLoaded(
//           products: currentState.products,
//           currentPage: currentState.currentPage,
//           totalPages: currentState.totalPages,
//           totalElements: currentState.totalElements,
//           pageSize: currentState.pageSize,
//           hasNextPage: currentState.hasNextPage,
//           hasPreviousPage: currentState.hasPreviousPage,
//           isFromCache: currentState.isFromCache,
//           productType: currentState.productType,
//         ),
//       );
//       print(
//         '[CustomerProductsCubit] 📡 Broadcasted state update for wishlist change',
//       );
//     }
//   }
// }
