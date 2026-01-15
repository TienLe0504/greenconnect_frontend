# Banner Carousel Widget

## Mô tả
Widget carousel banner tự động responsive cho các màn hình khác nhau (Desktop, Tablet, Mobile).

## Cấu trúc thư mục
```
lib/features/10_Banner/widgets/carousel/
├── banner_carousel_widget.dart      # Widget chính
├── banner_carousel_provider.dart    # Provider quản lý trạng thái
├── desktop_carousel.dart            # Layout cho desktop (3 banner)
├── mobile_tablet_carousel.dart      # Layout cho mobile/tablet (1 banner)
└── banner_image_item.dart          # Component hiển thị ảnh banner
```

## Tính năng

### Desktop
- Hiển thị **3 banner đồng thời**
- Scroll vô tận (infinite loop)
- Hiển thị nút điều hướng trái/phải khi hover
- Hỗ trợ drag để scroll
- Con trỏ chuột đổi thành bàn tay khi hover
- **Chỉ scroll bằng nút hoặc drag** (KHÔNG có auto-play)
- **Scroll từng item một** (không nhảy nhiều banner)

### Tablet & Mobile
- Hiển thị **1 banner tại một thời điểm**
- Scroll vô tận (infinite loop)
- Hiển thị indicator dots
- Hiển thị nút điều hướng trái/phải khi hover
- Hỗ trợ drag để scroll
- Con trỏ chuột đổi thành bàn tay khi hover
- **Chỉ scroll bằng nút hoặc drag** (KHÔNG có auto-play)
- **Scroll từng item một** (không nhảy nhiều banner)

## Quản lý trạng thái
`BannerCarouselProvider` quản lý:
- Index hiện tại của carousel
- Đồng bộ giữa các màn hình
- nextBanner() - chuyển đến banner tiếp theo (scroll 1 item)
- previousBanner() - quay lại banner trước đó (scroll 1 item)
- goToIndex(int) - chuyển đến index cụ thể

## Cách sử dụng

```dart
BannerCarouselWidget(
  bannerImageUrls: [
    'https://example.com/banner1.png',
    'https://example.com/banner2.png',
    'https://example.com/banner3.png',
    'https://example.com/banner4.png',
    'https://example.com/banner5.png',
  ],
  height: 300, // Chiều cao carousel (tuỳ chỉnh theo màn hình)
  spacing: 16.0, // Khoảng cách giữa các banner (chỉ cho desktop)
)
```

## Tích hợp vào HomeScreen

```dart
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MainLayout(
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: BannerCarouselWidget(
          bannerImageUrls: _bannerUrls,
          height: DeviceUtils.isDesktop(context) ? 300 : 200,
        ),
      ),
    );
  }
}
```

## Responsive Layout

Widget sử dụng `ResponsiveLayout` từ `lib/presentation/common_widgets/responsive_layout.dart`:
- **Desktop** (>= 1024px): `DesktopCarousel` - 3 banner
- **Tablet** (600px - 1023px): `MobileTabletCarousel` - 1 banner
- **Mobile** (< 600px): `MobileTabletCarousel` - 1 banner

## Scale & Kích thước

### Desktop
- Mỗi banner chiếm 1/3 màn hình (trừ spacing)
- `fit: BoxFit.cover` đảm bảo ảnh không bị méo
- Padding horizontal: 16px
- Spacing giữa các banner: 16px (tuỳ chỉnh)

### Mobile/Tablet
- Banner chiếm full width (trừ padding)
- `fit: BoxFit.cover` đảm bảo ảnh không bị méo
- Padding horizontal: 8px

## Điều khiển Scroll
- **KHÔNG có auto-play tự động**
- Chỉ scroll bằng:
  1. **Nút trái/phải** (hiện khi hover) - scroll đúng 1 item
  2. **Drag** bằng chuột/touch - snap về item gần nhất
- Mỗi lần scroll chỉ qua **1 item banner** (không nhảy nhiều)
- Banner phía sau được ẩn và đảm bảo kích thước đúng
- Infinite scroll với banner ảo (bắt đầu ở page 500000)
- Animation mượt mà 400ms với Curves.easeInOut
- PageScrollPhysics đảm bảo snap to page

## Xử lý lỗi
- Hiển thị loading indicator khi đang tải ảnh
- Hiển thị icon "broken_image" khi ảnh lỗi
- Background màu xám khi ảnh chưa load
