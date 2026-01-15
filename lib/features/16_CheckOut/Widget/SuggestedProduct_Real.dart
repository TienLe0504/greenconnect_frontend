// // lib/features/16_CheckOut/Widget/SuggestedProducts.dart

// import 'package:flutter/material.dart';
// import 'package:green_connect/features/2_products/widgets/SectionHorizontalPaginated_Real.dart';

// /// Widget hiển thị sản phẩm gợi ý trong checkout
// class SuggestedProducts extends StatelessWidget {
//   final Set<String> wishlistedProductIds;
//   final Function(String) onWishlistTap;

//   const SuggestedProducts({
//     Key? key,
//     required this.wishlistedProductIds,
//     required this.onWishlistTap,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     // ✅ PageStorageKey để tự động lưu vị trí scroll ngang khi resize
//     return Container(
//       key: const PageStorageKey('checkout_suggested_products_horizontal'),
//       color: Colors.white,
//       child: SectionHorizontalPaginated(
//         title: "Sản Phẩm Gợi Ý",
//         products: const [], // ✅ TODO: Load suggested products from API
//         wishlistedProductIds: wishlistedProductIds,
//         onWishlistTap: (product) => onWishlistTap(product.id),
//         onSeeAllTap: () {
//           debugPrint('👀 Xem tất cả Sản Phẩm Gợi Ý');
//         },
//       ),
//     );
//   }
// }
