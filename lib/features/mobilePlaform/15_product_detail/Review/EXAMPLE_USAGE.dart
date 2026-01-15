// import 'package:flutter/material.dart';
// import 'package:green_connect/domain/entities/review_entity.dart';
// import 'package:green_connect/features/mobilePlaform/15_product_detail/widget/productDetailReviewMobile.dart';
// import 'package:green_connect/features/mobilePlaform/15_product_detail/Review/product_review_screen_Mobile.dart';

// /// EXAMPLE: Cách sử dụng trong Product Detail Screen
// ///
// /// Thêm vào phần build của ProductDetailScreenMobile:

// class ExampleUsageInProductDetail extends StatelessWidget {
//   final String productId;

//   const ExampleUsageInProductDetail({Key? key, required this.productId})
//     : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     // Mock data - thay bằng data thật từ ReviewCubit
//     final double averageRating = 4.8;
//     final int totalReviews = 456;
//     final List<Review> top3Reviews = [
//       Review(
//         id: '1',
//         userId: 'user1',
//         userName: 'Nguyễn Văn A',
//         userAvatar: 'https://i.pravatar.cc/150?img=1',
//         rating: 5.0,
//         comment: 'Sản phẩm rất tốt, tươi ngon!',
//         mediaUrls: [
//           'https://via.placeholder.com/300',
//           'https://via.placeholder.com/300',
//         ],
//         createdAt: DateTime.now().subtract(const Duration(days: 1)),
//       ),
//       Review(
//         id: '2',
//         userId: 'user2',
//         userName: 'Trần Thị B',
//         userAvatar: 'https://i.pravatar.cc/150?img=2',
//         rating: 4.5,
//         comment: 'Giao hàng nhanh, đóng gói cẩn thận',
//         mediaUrls: [],
//         createdAt: DateTime.now().subtract(const Duration(days: 2)),
//       ),
//       Review(
//         id: '3',
//         userId: 'user3',
//         userName: 'Lê Văn C',
//         userAvatar: 'https://i.pravatar.cc/150?img=3',
//         rating: 5.0,
//         comment: 'Chất lượng tuyệt vời, sẽ mua lại!',
//         mediaUrls: [
//           'https://via.placeholder.com/300',
//           'https://via.placeholder.com/300',
//           'https://via.placeholder.com/300',
//           'https://www.example.com/video.mp4', // Video
//         ],
//         createdAt: DateTime.now().subtract(const Duration(days: 3)),
//       ),
//     ];

//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           // ... Các widget khác của product detail ...

//           // ✅ Review section
//           ProductDetailReviewMobile(
//             averageRating: averageRating,
//             totalReviews: totalReviews,
//             reviews: top3Reviews,
//             onViewAllPressed: () {
//               // ✅ Navigate đến màn hình review đầy đủ
//               Navigator.of(context).push(
//                 MaterialPageRoute(
//                   builder: (context) => ProductReviewScreenMobile(
//                     productId: productId,
//                     totalReviews: totalReviews,
//                     averageRating: averageRating,
//                   ),
//                 ),
//               );
//             },
//           ),

//           // ... Các widget khác ...
//         ],
//       ),
//     );
//   }
// }

// /// EXAMPLE 2: Integrate với BLoC/Cubit
// ///
// /// BlocBuilder<ReviewCubit, ReviewState>(
// ///   builder: (context, reviewState) {
// ///     if (reviewState is ReviewLoaded) {
// ///       return ProductDetailReviewMobile(
// ///         averageRating: reviewState.averageRating,
// ///         totalReviews: reviewState.totalReviews,
// ///         reviews: reviewState.reviews.take(3).toList(),
// ///         onViewAllPressed: () {
// ///           Navigator.of(context).push(
// ///             MaterialPageRoute(
// ///               builder: (context) => ProductReviewScreenMobile(
// ///                 productId: widget.productId,
// ///                 totalReviews: reviewState.totalReviews,
// ///                 averageRating: reviewState.averageRating,
// ///               ),
// ///             ),
// ///           );
// ///         },
// ///       );
// ///     }
// ///     return const SizedBox.shrink();
// ///   },
// /// )
