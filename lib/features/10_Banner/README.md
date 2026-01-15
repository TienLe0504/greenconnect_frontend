# Banner Carousel - Hướng dẫn sử dụng

## Cấu trúc thư mục

```
lib/features/10_Banner/
├── models/
│   └── banner_carousel_data.dart       # Model dữ liệu banner
├── cubit/
│   ├── banner_carousel_cubit.dart      # Quản lý state chung
│   └── banner_carousel_state.dart      # Định nghĩa states
├── widgets/
│   ├── promotional_banner_carousel.dart # Widget carousel
│   ├── discount_notification_banner.dart
│   └── affordable_shopping_banner.dart
└── banner_exports.dart                  # Export tất cả
```

## Cách sử dụng

### 1. Wrap screen với BlocProvider

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/10_Banner/cubit/banner_carousel_cubit.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BannerCarouselCubit(),
      child: Scaffold(
        body: Column(
          children: [
            PromotionalBannerCarousel(),
          ],
        ),
      ),
    );
  }
}
```

### 2. Sử dụng banner mặc định

Widget sẽ tự động load banner mặc định từ `BannerCarouselData.defaultBanners`

### 3. Custom banner list

```dart
// Trong initState hoặc khi cần
context.read<BannerCarouselCubit>().loadBanners(
  customBanners: [
    BannerCarouselData(
      imageUrl: 'https://example.com/banner1.jpg',
      title: 'Banner Custom 1',
    ),
    BannerCarouselData(
      imageUrl: 'https://example.com/banner2.jpg',
      title: 'Banner Custom 2',
    ),
  ],
);
```

### 4. Thay đổi banner data

Chỉnh sửa file: `lib/features/10_Banner/models/banner_carousel_data.dart`

```dart
static const List<BannerCarouselData> defaultBanners = [
  BannerCarouselData(
    imageUrl: 'URL_CUA_BAN',
    title: 'TITLE_CUA_BAN',
  ),
  // Thêm banner khác...
];
```

## Tính năng

✅ **Infinite scroll** - Cuộn vô hạn không bị giật
✅ **Drag & Drop** - Kéo thả smooth
✅ **Button navigation** - Nút trái/phải
✅ **Responsive** - Tự động resize
✅ **State management** - Quản lý state tập trung với Cubit
✅ **Reusable** - Dùng ở nhiều màn hình khác nhau

## Lưu ý

- Widget chỉ hiển thị trên **Desktop** (theo DeviceType.desktop)
- Banner data được quản lý tập trung trong Cubit
- Có thể tùy chỉnh banner cho từng màn hình riêng bằng cách truyền `customBanners`
