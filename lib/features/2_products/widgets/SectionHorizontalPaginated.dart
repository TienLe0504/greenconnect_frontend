// // lib/presentation/product_sections/section_2_horizontal_paginated.dart

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:green_connect/core/utils/device_utils.dart';
// import 'package:green_connect/domain/entities/product_entity.dart';
// import 'package:green_connect/features/2_products/widgets/HorizontalOneRowPaginated.dart';
// import 'package:green_connect/features/2_products/widgets/ProductCard.dart';
// import 'package:green_connect/features/2_products/widgets/LoadingProductCard.dart';

// import 'package:green_connect/presentation/product_section/cubit/product_section_cubit.dart';
// import 'package:green_connect/presentation/product_section/cubit/product_section_state.dart';

// class SectionHorizontalPaginated extends StatelessWidget {
//   final String title;
//   final Set<String> wishlistedProductIds;
//   final Function(Product) onWishlistTap;
//   final VoidCallback? onSeeAllTap; // ✅ Callback cho nút "Xem tất cả"
//   final Widget? countdownWidget; // ✅ Widget countdown tùy chọn
//   final VoidCallback? onLoadMore; // ✅ Callback khi scroll đến cuối để load thêm

//   const SectionHorizontalPaginated({
//     super.key,
//     required this.title,
//     required this.wishlistedProductIds,
//     required this.onWishlistTap,
//     this.onSeeAllTap, // ✅ Optional callback
//     this.countdownWidget, // ✅ Optional countdown
//     this.onLoadMore, // ✅ Optional load more
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.white, // ✅ Background màu trắng cho section
//       child: BlocBuilder<ProductSectionCubit, ProductSectionState>(
//         builder: (context, state) {
//           if (state is ProductSectionLoading ||
//               state is ProductSectionInitial) {
//             // ✅ Hiển thị loading skeleton thay vì CircularProgressIndicator
//             return _buildLoadingSkeleton(context);
//           }

//           if (state is ProductSectionError) {
//             return SizedBox(
//               height: 400,
//               child: Center(child: Text('Error: ${state.message}')),
//             );
//           }

//           if (state is ProductSectionLoaded) {
//             if (state.products.isEmpty) {
//               return const SizedBox.shrink();
//             }

//             return _Section2Content(
//               title: title,
//               products: state.products,
//               isLoadingMore: state.isLoadingMore,
//               hasMoreData: state.hasMoreData, // ✅ Dùng hasMoreData từ state
//               wishlistedProductIds: wishlistedProductIds,
//               onWishlistTap: onWishlistTap,
//               onSeeAllTap: onSeeAllTap, // ✅ Truyền onSeeAllTap xuống
//               countdownWidget: countdownWidget, // ✅ Truyền countdown xuống
//               onLoadMore: onLoadMore, // ✅ Truyền onLoadMore xuống
//             );
//           }

//           return const SizedBox.shrink();
//         },
//       ),
//     );
//   }

//   /// ✅ Widget hiển thị skeleton loading
//   Widget _buildLoadingSkeleton(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isMobile = screenWidth < 600;
//     final spacing = isMobile ? 8.0 : (screenWidth < 1100 ? 12.0 : 16.0);

//     // Xác định số skeleton cards hiển thị
//     int skeletonCount;
//     if (screenWidth < 600) {
//       skeletonCount = 2; // Mobile
//     } else if (screenWidth < 900) {
//       skeletonCount = 3; // Tablet nhỏ
//     } else if (screenWidth < 1200) {
//       skeletonCount = 4; // Tablet lớn
//     } else {
//       skeletonCount = 6; // Desktop
//     }

//     // Xác định card size
//     final cardSize = context.isMobilePlatform
//         ? ProductCardSize.small
//         : (screenWidth < 600 ? ProductCardSize.medium : ProductCardSize.large);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Header với title
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 0),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               // Skeleton title
//               Container(
//                 width: 150,
//                 height: 24,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFE0E0E0),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//               ),
//               // Skeleton "Xem tất cả"
//               Container(
//                 width: 100,
//                 height: 32,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFE0E0E0),
//                   borderRadius: BorderRadius.circular(50),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 12),

//         // Danh sách skeleton cards
//         SizedBox(
//           height: cardSize == ProductCardSize.small
//               ? 250
//               : (cardSize == ProductCardSize.medium ? 310 : 370),
//           child: ListView.builder(
//             scrollDirection: Axis.horizontal,
//             padding: const EdgeInsets.symmetric(horizontal: 0),
//             itemCount: skeletonCount,
//             itemBuilder: (context, index) {
//               return Padding(
//                 padding: EdgeInsets.only(
//                   right: index < skeletonCount - 1 ? spacing : 0,
//                   top: 8,
//                   bottom: 8,
//                 ),
//                 child: LoadingProductCard(size: cardSize),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _Section2Content extends StatefulWidget {
//   final String title;
//   final List<Product> products;
//   final bool isLoadingMore;
//   final bool hasMoreData; // ✅ Có còn data để load không
//   final Set<String> wishlistedProductIds;
//   final Function(Product) onWishlistTap;
//   final VoidCallback? onSeeAllTap; // ✅ Callback xem tất cả
//   final Widget? countdownWidget; // ✅ Widget countdown
//   final VoidCallback? onLoadMore; // ✅ Callback load more

//   const _Section2Content({
//     required this.title,
//     required this.products,
//     required this.isLoadingMore,
//     required this.hasMoreData, // ✅ Required
//     required this.wishlistedProductIds,
//     required this.onWishlistTap,
//     this.onSeeAllTap, // ✅ Optional callback xem tất cả
//     this.countdownWidget, // ✅ Optional countdown
//     this.onLoadMore, // ✅ Optional load more
//   });

//   @override
//   State<_Section2Content> createState() => _Section2ContentState();
// }

// class _Section2ContentState extends State<_Section2Content>
//     with AutomaticKeepAliveClientMixin {
//   late final ScrollController _scrollController = ScrollController();
//   int _previousProductCount = 0; // ✅ Track số lượng products trước đó

//   @override
//   bool get wantKeepAlive => true; // ✅ Giữ state khi rebuild

//   @override
//   void initState() {
//     super.initState();
//     _previousProductCount = widget.products.length;
//   }

//   @override
//   void didUpdateWidget(covariant _Section2Content oldWidget) {
//     super.didUpdateWidget(oldWidget);

//     // ✅ Nếu có products mới được append → auto scroll một chút để show
//     if (widget.products.length > _previousProductCount &&
//         _scrollController.hasClients) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (_scrollController.hasClients) {
//           _scrollController.animateTo(
//             _scrollController.position.maxScrollExtent,
//             duration: const Duration(milliseconds: 300),
//             curve: Curves.easeInOutCubic,
//           );
//         }
//       });
//     }
//     _previousProductCount = widget.products.length;
//   }

//   @override
//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }

//   void _loadMoreProducts() {
//     // ✅ Nếu có custom onLoadMore callback (từ home_screen), dùng nó
//     if (widget.onLoadMore != null) {
//       widget.onLoadMore!();
//     } else {
//       // ✅ Fallback: dùng ProductSectionCubit (cho mock data)
//       context.read<ProductSectionCubit>().loadMoreProducts();
//     }
//   }

//   ProductCardSize _getCardSize(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;

//     // ✅ Nếu là mobile platform, luôn dùng small để vừa 2 sản phẩm căn tràn
//     if (context.isMobilePlatform) {
//       return ProductCardSize.small;
//     }

//     // Tablet/Desktop dùng logic cũ
//     if (screenWidth < 600) return ProductCardSize.medium;
//     return ProductCardSize.large;
//   }

//   @override
//   Widget build(BuildContext context) {
//     super.build(
//       context,
//     ); // ✅ BẮT BUỘC gọi khi dùng AutomaticKeepAliveClientMixin

//     // ✅ DEBUG LOG
//     print('🔍 [_Section2Content] build: ${widget.title}');
//     print('   - products count: ${widget.products.length}');
//     print('   - hasMoreData: ${widget.hasMoreData}');
//     print('   - isLoadingMore: ${widget.isLoadingMore}');

//     return HorizontalOneRowPaginated(
//       title: widget.title,
//       products: widget.products,
//       cardSize: _getCardSize(context),
//       scrollController: _scrollController,
//       isLoadingMore: widget.isLoadingMore,
//       hasMoreData: widget.hasMoreData, // ✅ Truyền hasMoreData
//       onLoadMore: _loadMoreProducts,
//       wishlistedProductIds: widget.wishlistedProductIds,
//       onWishlistTap: widget.onWishlistTap,
//       onSeeAllTap: widget.onSeeAllTap, // ✅ Truyền callback xem tất cả
//       countdownWidget: widget.countdownWidget, // ✅ Truyền countdown xuống
//     );
//   }
// }
