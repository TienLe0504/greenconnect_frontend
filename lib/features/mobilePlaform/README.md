# 📱 Mobile Platform Structure

## 📁 Cấu Trúc Thư Mục Mobile

Tất cả screens mobile được tổ chức trong thư mục:
```
lib/features/mobilePlaform/
```

### 🗂️ Chi Tiết Cấu Trúc:

```
lib/features/mobilePlaform/
├── 0_auth/
│   └── screens/
│       └── screen_auth_mobile.dart          → Auth screen
│
├── 1_home/
│   └── screens/
│       └── home_screen_mobile.dart          → Home screen
│
├── 13_account/
│   └── screens/
│       └── profile_screen_mobile.dart       → Profile screen
│
├── 14_find/
│   └── screens/
│       └── find_screen_mobile.dart          → Search screen
│
├── 15_categories/
│   └── screens/
│       └── categories_screen_mobile.dart    → Categories screen
│
├── 15_product_detail/
│   └── screens/
│       └── product_detail_screen_mobile.dart → Product detail
│
├── 16_checkout/
│   └── screens/
│       └── checkout_screen_mobile.dart      → Checkout screen
│
└── common_mobile_widgets/                   → Widgets dùng chung cho mobile
```

---

## 🔗 Router Configuration

### Mobile Router Path:
```
lib/config/router/mobile_router.dart
```

### Import Structure:
```dart
import '../../features/mobilePlaform/0_auth/screens/screen_auth_mobile.dart';
import '../../features/mobilePlaform/1_home/screens/home_screen_mobile.dart';
import '../../features/mobilePlaform/13_account/screens/profile_screen_mobile.dart';
import '../../features/mobilePlaform/14_find/screens/find_screen_mobile.dart';
import '../../features/mobilePlaform/15_categories/screens/categories_screen_mobile.dart';
import '../../features/mobilePlaform/15_product_detail/screens/product_detail_screen_mobile.dart';
import '../../features/mobilePlaform/16_checkout/screens/checkout_screen_mobile.dart';
```

---

## 🎯 Triết Lý Thiết Kế

### 1. **Tập Trung Mobile**
- Tất cả mobile screens ở một nơi: `mobilePlaform/`
- Dễ tìm kiếm và quản lý
- Tách biệt rõ ràng với web

### 2. **Tái Sử Dụng Code**
- Mỗi file mobile screen là **export** từ implementation gốc
- Không duplicate code
- Dễ maintain

### 3. **Cấu Trúc Đồng Nhất**
- Mỗi feature có thư mục `screens/`
- Có thể mở rộng thêm `widgets/`, `blocs/` nếu cần
- Nhất quán với cấu trúc web

---

## 📝 Ví Dụ: Screen Mobile

### File: `mobilePlaform/0_auth/screens/screen_auth_mobile.dart`
```dart
// Auth Screen cho Mobile Platform
export 'package:green_connect/features/0_auth/MobilePlatform/screen_auth.dart';
```

→ Export screen có sẵn, không duplicate code

### File: `mobilePlaform/1_home/screens/home_screen_mobile.dart`
```dart
// Home Screen cho Mobile Platform
export 'package:green_connect/features/1_home/mobile/home_screen_mobile.dart';
```

→ Export implementation từ feature gốc

---

## 🚀 Cách Thêm Screen Mobile Mới

### Bước 1: Tạo thư mục
```
mobilePlaform/
└── <feature_number>_<feature_name>/
    └── screens/
```

### Bước 2: Tạo screen file
```dart
// mobilePlaform/<feature>/screens/<screen>_mobile.dart
export 'package:green_connect/features/<feature>/<screen>.dart';
```

### Bước 3: Import vào mobile_router.dart
```dart
import '../../features/mobilePlaform/<feature>/screens/<screen>_mobile.dart';
```

### Bước 4: Thêm route
```dart
case '/<route>':
  return MaterialPageRoute(
    builder: (_) => const <ScreenName>(),
    settings: settings,
  );
```

---

## ✅ Lợi Ích

1. ✅ **Tổ chức tốt**: Tất cả mobile screens ở một nơi
2. ✅ **Không duplicate**: Export từ implementation gốc
3. ✅ **Dễ mở rộng**: Thêm widgets/blocs riêng cho mobile nếu cần
4. ✅ **Tách biệt rõ ràng**: Mobile vs Web
5. ✅ **Maintain dễ**: Cấu trúc đồng nhất

---

## 📊 So Sánh Cấu Trúc

### Web Screens:
```
features/
├── 0_auth/
│   └── screens/
│       └── screen_auth.dart
└── 1_home/
    └── screens/
        └── home_screen.dart
```

### Mobile Screens:
```
features/mobilePlaform/
├── 0_auth/
│   └── screens/
│       └── screen_auth_mobile.dart (export từ web)
└── 1_home/
    └── screens/
        └── home_screen_mobile.dart (export từ implementation)
```

---

**Cấu trúc đã hoàn chỉnh!** ✅
