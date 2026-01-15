# 📱 HỆ THỐNG REVIEW SẢN PHẨM - MOBILE PLATFORM

## 📁 Cấu trúc file đã tạo

```
lib/features/mobilePlaform/15_product_detail/Review/
├── NavbarReviewMobile.dart              ✅ Navbar với filter tabs
├── ReviewDetailMobile.dart              ✅ Chi tiết từng review item
├── ReviewSectionMobile.dart             ✅ Section chứa list reviews
├── product_review_screen_Mobile.dart    ✅ Main screen
├── EXAMPLE_USAGE.dart                   📚 Ví dụ cách sử dụng
└── README_INTEGRATION.dart              📚 Hướng dẫn tích hợp
```

## ✨ Tính năng đã implement

### 1️⃣ **NavbarReviewMobile** (`NavbarReviewMobile.dart`)
- ✅ Nút back < ở bên trái
- ✅ Title "Đánh giá (số lượng)" ở giữa
- ✅ Filter tabs scroll ngang:
  - Tất cả
  - ⭐ Tăng dần
  - ⭐ Giảm dần
  - Có bình luận
  - Có ảnh/video
- ✅ Active state cho filter đang chọn
- ✅ Dính với nút back và title

### 2️⃣ **ReviewDetailMobile** (`ReviewDetailMobile.dart`)
- ✅ Layout: Avatar trái - Content phải
- ✅ Hiển thị:
  - Avatar người dùng
  - Tên người dùng
  - Rating sao
  - Bình luận (không giới hạn số dòng)
  - Ảnh và video (tối đa 3 ảnh + 1 video)
  - Thời gian đánh giá (dd/MM/yyyy HH:mm)
- ✅ Grid layout cho media:
  - Nếu có nhiều hơn 2 items → Wrap (xuống hàng tự động)
  - Nếu 1-2 items → Row (1 hàng)
- ✅ Video có icon play overlay
- ✅ Border bottom giữa các review

### 3️⃣ **ReviewSectionMobile** (`ReviewSectionMobile.dart`)
- ✅ Infinite scroll - load đến đâu hiện đến đó
- ✅ Listener scroll để detect khi cần load more
- ✅ Loading indicator khi đang tải thêm
- ✅ Empty state khi không có review
- ✅ Tự động load more khi scroll gần cuối (200px)

### 4️⃣ **ProductReviewScreenMobile** (`product_review_screen_Mobile.dart`)
- ✅ Main screen kết hợp tất cả components
- ✅ State management:
  - Selected filter
  - Reviews list
  - Loading state
  - Pagination state
- ✅ Logic filter:
  - Khi thay đổi filter → scroll về đầu
  - Reset data và load lại
- ✅ Mock data function (có thể thay bằng API)
- ✅ Sử dụng MobileScaffold
- ✅ Không có bottom navigation bar

## 🎨 UI/UX Features

### Màu sắc
- Primary: `Color(0xFF263283)` (Navy blue)
- Secondary: `Color(0xFF00B9F2)` (Light blue)
- Text: `Color(0xFF212121)`, `Color(0xFF424242)`, `Color(0xFF757575)`
- Border: `Color(0xFFE0E0E0)`
- Background: `Colors.white`, `Color(0xFFF5F5F5)`
- Rating: `Color(0xFFFFA500)` (Orange)

### Font
- Font family: `Montserrat`
- Weights: 400 (regular), 500 (medium), 600 (semibold), 700 (bold)

### Spacing
- Padding container: 16px
- Spacing giữa elements: 8-12px
- Avatar radius: 24px
- Media item size: 80x80px

## 🔗 Tích hợp vào Product Detail

### Bước 1: Import
```dart
import 'package:green_connect/features/mobilePlaform/15_product_detail/Review/product_review_screen_Mobile.dart';
```

### Bước 2: Thêm vào onViewAllPressed
```dart
ProductDetailReviewMobile(
  averageRating: reviewState.averageRating,
  totalReviews: reviewState.totalReviews,
  reviews: reviewState.reviews.take(3).toList(),
  onViewAllPressed: () {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProductReviewScreenMobile(
          productId: widget.productId,
          totalReviews: reviewState.totalReviews,
          averageRating: reviewState.averageRating,
        ),
      ),
    );
  },
)
```

## 🔄 Luồng hoạt động

```
ProductDetailScreen
    ↓ (Bấm "Xem tất cả")
ProductReviewScreenMobile
    ├── NavbarReviewMobile (Filter tabs)
    └── ReviewSectionMobile
            └── ReviewDetailMobile (×N items)
                    ├── Avatar + Name
                    ├── Rating
                    ├── Comment
                    ├── Media Grid
                    └── Timestamp
    ↓ (Scroll xuống cuối)
Load more reviews
    ↓ (Bấm filter)
Reset + Scroll to top + Load lại
```

## 📊 Data Flow

1. **Initial Load**
   - Screen mount → Load page 0
   - Hiển thị 10 reviews đầu tiên

2. **Infinite Scroll**
   - User scroll → Detect position
   - Gần cuối (200px) → Load page tiếp theo
   - Append vào list hiện tại

3. **Filter Change**
   - User chọn filter mới
   - Scroll về top (animated)
   - Reset page = 0
   - Clear reviews list
   - Load lại với filter mới

## 🛠️ Customization

### Thay đổi số lượng reviews mỗi page
```dart
static const int _pageSize = 10; // Thay đổi số này
```

### Thay đổi khoảng cách trigger load more
```dart
if (widget.scrollController.position.pixels >=
    widget.scrollController.position.maxScrollExtent - 200) { // Thay 200
```

### Thêm API call thật
```dart
Future<void> _loadReviews({bool reset = false}) async {
  // Replace mock data với API call
  final response = await reviewRepository.getReviews(
    productId: widget.productId,
    page: _currentPage,
    pageSize: _pageSize,
    filter: _selectedFilter,
  );
  
  setState(() {
    _reviews.addAll(response.reviews);
    _currentPage++;
    _hasMore = response.hasMore;
    _isLoading = false;
  });
}
```

## ✅ Checklist hoàn thành

- ✅ Navbar với back button và title
- ✅ Filter tabs scroll ngang
- ✅ Infinite scroll load more
- ✅ Review item với đầy đủ thông tin
- ✅ Avatar + tên + rating + comment
- ✅ Media grid (ảnh + video)
- ✅ Timestamp đánh giá
- ✅ Empty state
- ✅ Loading indicator
- ✅ Scroll về top khi đổi filter
- ✅ Reset data khi đổi filter
- ✅ UI theo Montserrat font
- ✅ Màu sắc theo design system
- ✅ Không có bottom navigation
- ✅ Không có giỏ hàng button
- ✅ Mock data function
- ✅ Tích hợp với ProductDetailReviewMobile

## 📝 Notes

- Mock data giới hạn 4 pages (40 reviews) để test infinite scroll
- Video chỉ hiển thị icon play (chưa integrate video player)
- Có thể thêm video_thumbnail package để hiển thị thumbnail thật
- Filter logic có thể mở rộng thêm (theo rating cụ thể, theo ngày, etc.)

## 🚀 Next Steps

1. Integrate với API backend thật
2. Thêm video player khi tap vào video
3. Thêm image viewer khi tap vào ảnh
4. Thêm pull-to-refresh
5. Cache reviews đã load
6. Thêm error handling
7. Thêm retry khi load fail
