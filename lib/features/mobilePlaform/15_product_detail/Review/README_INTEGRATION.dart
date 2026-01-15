/// HƯỚNG DẪN TÍCH HỢP REVIEW SCREEN VÀO PRODUCT DETAIL
/// 
/// 1. Import các file cần thiết vào product_detail_screen_mobile.dart:
/// 
/// import 'package:green_connect/features/mobilePlaform/15_product_detail/Review/product_review_screen_Mobile.dart';
/// 
/// 2. Trong widget ProductDetailReviewMobile, thay đổi onViewAllPressed:
/// 
/// ProductDetailReviewMobile(
///   averageRating: reviewState.averageRating,
///   totalReviews: reviewState.totalReviews,
///   reviews: reviewState.reviews.take(3).toList(),
///   onViewAllPressed: () {
///     // Navigate đến màn hình review
///     Navigator.of(context).push(
///       MaterialPageRoute(
///         builder: (context) => ProductReviewScreenMobile(
///           productId: widget.productId,
///           totalReviews: reviewState.totalReviews,
///           averageRating: reviewState.averageRating,
///         ),
///       ),
///     );
///   },
/// )
/// 
/// 3. Cấu trúc file đã tạo:
/// 
/// ├── NavbarReviewMobile.dart          // Navbar với filter tabs
/// ├── ReviewSectionMobile.dart         // Section chứa list reviews
/// ├── ReviewDetailMobile.dart          // Chi tiết từng review item
/// └── product_review_screen_Mobile.dart // Main screen
/// 
/// 4. Tính năng đã implement:
/// 
/// ✅ Navbar với nút back và title "Đánh giá (số lượng)"
/// ✅ Filter tabs: Tất cả, Sao tăng, Sao giảm, Có bình luận, Có ảnh/video
/// ✅ Infinite scroll - load thêm khi scroll xuống cuối
/// ✅ Scroll về đầu khi thay đổi filter
/// ✅ Hiển thị avatar, tên, rating, comment (không giới hạn dòng)
/// ✅ Hiển thị ảnh và video (tối đa 3 ảnh + 1 video)
/// ✅ Hiển thị thời gian đánh giá
/// ✅ Loading indicator khi tải thêm reviews
/// ✅ Empty state khi không có reviews
/// ✅ UI theo Montserrat font và màu sắc của app
/// 
/// 5. Mock data:
/// 
/// - File product_review_screen_Mobile.dart đã có sẵn mock data
/// - Có thể thay thế bằng API call thực tế trong hàm _loadReviews()
/// 
/// 6. Customization:
/// 
/// - Thay đổi màu sắc trong các file nếu cần
/// - Điều chỉnh pageSize trong product_review_screen_Mobile.dart
/// - Thêm video thumbnail thật trong ReviewDetailMobile.dart
