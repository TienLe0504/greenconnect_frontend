# Quản lý Đánh giá Sản phẩm (Reviews Management)

## 📁 Cấu trúc thư mục

```
lib/manage/reviews/
├── models/
│   └── review_model_test.dart    # Dữ liệu giả cho testing
├── screens/
│   └── admin_review_screen.dart  # Giao diện quản lý đánh giá
└── README.md                      # File này
```

## 🚀 Tính năng đã hoàn thành

### 1. Dữ liệu giả (review_model_test.dart)
- ✅ Model `ProductReview` với đầy đủ thông tin đánh giá
- ✅ Model `ProductInfo` cho thông tin sản phẩm
- ✅ Model `CustomerInfo` cho thông tin khách hàng
- ✅ Enum `ReplyStatus` (REPLIED, NOT_REPLIED)
- ✅ Hàm `generateTestReviews(int count)` tạo dữ liệu ngẫu nhiên
- ✅ 50 đánh giá mẫu với rating 1-5 sao, comment, hình ảnh

### 2. Giao diện quản lý (admin_review_screen.dart)
- ✅ **Responsive Design**: 
  - Desktop (≥1100px): Hiển thị dạng table với 4 cột
  - Mobile (<1100px): Hiển thị dạng card list
  
- ✅ **Bộ lọc**:
  - Tìm kiếm theo tên sản phẩm, khách hàng, mã đơn
  - Lọc theo trạng thái phản hồi (Đã trả lời / Chưa trả lời)
  - Lọc theo số sao (1-5 sao)
  - Nút xóa bộ lọc

- ✅ **Chức năng phản hồi**:
  - Dialog phản hồi đánh giá
  - Chỉnh sửa phản hồi đã gửi
  - Hiển thị thời gian phản hồi

- ✅ **Hiển thị thông tin**:
  - Hình ảnh sản phẩm
  - Tên sản phẩm + biến thể (màu, size)
  - Rating dạng 5 sao
  - Bình luận của khách hàng
  - Avatar + tên khách hàng
  - Thời gian đánh giá
  - Phản hồi của shop (nếu có)

## 🔌 Tích hợp vào hệ thống

### 1. Sidebar Menu
File: `lib/manage/layout/admin_sidebar.dart`

Đã thêm mục menu mới:
```dart
SidebarItem(
  icon: Icons.reviews_outlined,
  label: 'Quản lý Đánh giá',
  route: '/manage/reviews',
),
```

### 2. Router
File: `lib/config/router/web_router.dart`

Đã thêm route:
```dart
GoRoute(
  path: '/manage/reviews',
  name: 'admin-reviews',
  builder: (context, state) => const AdminReviewScreen(),
),
```

## 📦 Dependencies cần thiết

Đảm bảo có các package sau trong `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  go_router: ^14.0.0
  google_fonts: ^6.1.0
  intl: ^0.19.0
  uuid: ^4.5.1  # ⚠️ CẦN CÀI ĐẶT THÊM
```

### Cài đặt package uuid:
```bash
flutter pub add uuid
```

## 🎨 Bảng màu sử dụng

```dart
primary: #2196F3    // Xanh chủ đạo
background: #FAFAFA // Nền nhạt
white: #FFFFFF      // Trắng
border: #E0E0E0     // Viền xám nhạt
textPrimary: #000000    // Text chính
textSecondary: #666666  // Text phụ
warning: #FF9800    // Vàng (cho sao)
success: #4CAF50    // Xanh lá
error: #F44336      // Đỏ
```

## 🔧 Cách sử dụng

### 1. Truy cập trang quản lý
- Vào admin panel: `/manage/dashboard`
- Click menu "Quản lý Đánh giá" hoặc truy cập: `/manage/reviews`

### 2. Tìm kiếm và lọc
- Gõ từ khóa vào ô tìm kiếm
- Chọn trạng thái phản hồi từ dropdown
- Chọn số sao từ dropdown
- Click "Xóa bộ lọc" để reset

### 3. Phản hồi đánh giá
- Click nút "Trả lời" hoặc "Sửa"
- Nhập nội dung phản hồi
- Click "Gửi"

### 4. Xem đơn hàng
- Click "Xem đơn hàng" để mở chi tiết đơn (TODO)

## 📊 Dữ liệu mẫu

File `review_model_test.dart` tạo 50 đánh giá giả với:
- 4 sản phẩm mẫu (Áo, Quần, Giày, Balo)
- 3 khách hàng mẫu
- Rating ngẫu nhiên 1-5 sao
- Comment ngẫu nhiên (hoặc null)
- Hình ảnh ngẫu nhiên từ picsum.photos
- Thời gian trong 30 ngày gần đây
- ~50% đánh giá đã có phản hồi

## 🚧 TODO / Cải tiến

- [ ] Thêm phân trang (pagination)
- [ ] Link "Xem đơn hàng" đến trang chi tiết đơn hàng
- [ ] Hiển thị hình ảnh đính kèm từ khách hàng
- [ ] Thêm filter theo khoảng thời gian
- [ ] Export dữ liệu đánh giá
- [ ] Thống kê tổng quan (rating trung bình, tỷ lệ phản hồi)
- [ ] Xóa đánh giá vi phạm
- [ ] Pinned reviews (ghim đánh giá nổi bật)

## 🐛 Lưu ý

- Warnings không ảnh hưởng:
  - `Unused import 'go_router'` trong admin_review_screen.dart
  - `success color` chưa sử dụng
- Dữ liệu hiện tại là mock data, cần kết nối API thực tế
- Responsive breakpoint tại 1100px (có thể điều chỉnh)

## 📞 Hỗ trợ

Nếu gặp lỗi hoặc cần thêm tính năng, hãy liên hệ team phát triển.
