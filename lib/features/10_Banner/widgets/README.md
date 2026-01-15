# Banner Carousel - Cấu trúc file

## Tổng quan
Hệ thống Banner Carousel responsive được tách thành nhiều file riêng biệt để dễ bảo trì và tái sử dụng.

## Cấu trúc thư mục

```
lib/features/10_Banner/widgets/
├── promotional_banner_carousel.dart    # File cũ - export ResponsiveBannerCarousel
├── responsive_banner_carousel.dart     # ★ Wrapper chính - quản lý state và logic chung
├── desktop_banner_carousel.dart        # Layout cho Desktop (3 banners)
├── tablet_banner_carousel.dart         # Layout cho Tablet (1 banner)
├── mobile_banner_carousel.dart         # Layout cho Mobile (1 banner)
└── shared/
    ├── banner_card.dart                # Card hiển thị banner - dùng chung
    └── navigation_button.dart          # Nút điều hướng - dùng chung
```

## Các file và chức năng

### 1. `responsive_banner_carousel.dart` ⭐ (File chính)
- **Chức năng**: Wrapper chính quản lý state và logic chung
- **Trách nhiệm**:
  - Quản lý ScrollController (chung cho tất cả layouts)
  - Quản lý state: `_currentIndex`, `_isDragging`, `_isAnimating`
  - Xử lý logic scroll: `_scrollLeft()`, `_scrollRight()`, `_scrollToIndex()`
  - Xử lý drag: `_onDragStart()`, `_onDragUpdate()`, `_onDragEnd()`
  - Xử lý infinite scroll: `_checkAndResetPosition()`
  - Lấy data từ BannerCarouselCubit
  - **Kiểm tra kích thước màn hình và chọn layout phù hợp**

- **Breakpoints**:
  - Desktop: >= 1024px → 3 banners
  - Tablet: >= 600px → 1 banner
  - Mobile: < 600px → 1 banner

- **Chiều cao carousel**:
  - Desktop: 280px
  - Tablet: 240px
  - Mobile: 200px

### 2. `desktop_banner_carousel.dart`
- **Khi nào sử dụng**: Màn hình >= 1024px
- **Hiển thị**: 3 banners cùng lúc
- **Tính năng đặc biệt**:
  - Nút điều hướng chỉ hiện khi hover chuột
  - Hỗ trợ MouseRegion để thay đổi cursor
  - Padding giữa các banner: 4px

### 3. `tablet_banner_carousel.dart`
- **Khi nào sử dụng**: Màn hình >= 600px và < 1024px
- **Hiển thị**: 1 banner đầy màn hình
- **Tính năng đặc biệt**:
  - Nút điều hướng chỉ hiện khi hover chuột
  - Hỗ trợ MouseRegion để thay đổi cursor
  - Padding giữa các banner: 8px

### 4. `mobile_banner_carousel.dart`
- **Khi nào sử dụng**: Màn hình < 600px
- **Hiển thị**: 1 banner đầy màn hình
- **Tính năng đặc biệt**:
  - Nút điều hướng luôn hiển thị (không cần hover)
  - Không có MouseRegion (mobile không có chuột)
  - Padding giữa các banner: 8px

### 5. `shared/banner_card.dart`
- **Chức năng**: Component hiển thị banner card
- **Dùng chung cho**: Desktop, Tablet, Mobile
- **Tính năng**:
  - Hiển thị ảnh banner với loading và error handling
  - Hiển thị title nếu có
  - Border radius: 12px

### 6. `shared/navigation_button.dart`
- **Chức năng**: Nút điều hướng trái/phải
- **Dùng chung cho**: Desktop, Tablet, Mobile
- **Thiết kế**:
  - Hình tròn, màu trắng với elevation
  - Kích thước: 48x48px
  - Icon color: #5D4037 (brown)

## Cách sử dụng trong Home

```dart
import 'package:green_connect/features/10_Banner/widgets/promotional_banner_carousel.dart';

// Trong widget Home
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Sử dụng ResponsiveBannerCarousel
          ResponsiveBannerCarousel(),
          // ... các widget khác
        ],
      ),
    );
  }
}
```

## Luồng hoạt động

1. **ResponsiveBannerCarousel** được gọi từ Home
2. Widget kiểm tra kích thước màn hình với `LayoutBuilder`
3. Dựa vào breakpoints, chọn layout phù hợp:
   - `>= 1024px`: DesktopBannerCarousel
   - `>= 600px`: TabletBannerCarousel
   - `< 600px`: MobileBannerCarousel
4. Truyền state và callbacks xuống layout tương ứng
5. Layout render với:
   - BannerCard (từ shared)
   - NavigationButton (từ shared)

## Đồng bộ khi resize màn hình

- Khi người dùng kéo/thả để thay đổi kích thước màn hình:
  1. `LayoutBuilder` tự động rebuild
  2. Tính lại `itemsPerView` và `carouselHeight`
  3. `WidgetsBinding.instance.addPostFrameCallback` đặt lại vị trí scroll
  4. Layout mới được render với state hiện tại được bảo toàn

## Infinite Scroll

- Banners được nhân bản thành 3 phần: `[banners, banners, banners]`
- Vị trí ban đầu: giữa (phần thứ 2)
- Khi scroll đến gần biên:
  - Nếu `currentIndex <= 1`: nhảy về phần thứ 2
  - Nếu `currentIndex >= length - 2`: nhảy về phần thứ 2
- Tạo hiệu ứng scroll vô hạn mượt mà

## Lưu ý kỹ thuật

### Tính toán itemWidth
```dart
final itemWidth = screenWidth / itemsPerView;
```

### Tính scroll position
```dart
final scrollPosition = currentIndex * itemWidth;
```

### Đảm bảo chỉ hiện đúng 1 banner (Mobile/Tablet)
- `itemWidth = screenWidth / 1` → mỗi banner chiếm toàn bộ chiều rộng
- Padding 8px để tạo khoảng cách, nhưng không làm lộ banner khác

### Đảm bảo hiện đúng 3 banners (Desktop)
- `itemWidth = screenWidth / 3` → mỗi banner chiếm 1/3 màn hình
- Padding 4px nhỏ hơn để tối ưu không gian

## Tương thích ngược

- File `promotional_banner_carousel.dart` vẫn tồn tại
- Export `ResponsiveBannerCarousel` để code cũ không bị lỗi
- Import như cũ vẫn hoạt động bình thường
