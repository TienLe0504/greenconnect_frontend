# Product Hint Feature

## 📋 Cấu trúc

```
lib/features/17_Product_hint/
├── cubit/
│   ├── product_hint_cubit.dart         # Logic load 25 sản phẩm
│   └── product_hint_state.dart         # States (Loading, Loaded, Error, Empty)
├── widgets/
│   ├── product_hint_section.dart       # UI Grid hiển thị sản phẩm + skeleton
│   └── product_hint_skeleton.dart      # Skeleton loading card
├── form_product_hint.dart              # Form wrapper với BlocProvider
└── README.md                           # File này
```

## ✨ Tính năng

✅ Load 25 sản phẩm gợi ý (không infinite scroll)
✅ Skeleton loading giống ảnh tham khảo
✅ Responsive grid (2-5 cột tùy theo screen width)
✅ Error state với nút retry
✅ Xuất hiện sau khi scroll hết lịch sử đơn hàng

## 📱 Sử dụng

### 1. Thêm vào Form History Order

```dart
// form_history_order.dart
import 'package:green_connect/features/17_Product_hint/form_product_hint.dart';

class _FormHistoryOrderView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        children: [
          // Danh sách đơn hàng...
          
          // Product Hint xuất hiện dưới
          const FormProductHint(),
        ],
      ),
    );
  }
}
```

### 2. Hoặc sử dụng trong Form Order

```dart
// form_order.dart
import 'package:green_connect/features/17_Product_hint/form_product_hint.dart';

// Thêm FormProductHint vào Stack hoặc Column
```

## 🎨 Skeleton Design

Skeleton bao gồm:
- Image placeholder (160px height)
- Title shimmer line
- Subtitle shimmer line (dòng 2)
- Price shimmer line

Shimmer effect tạo bằng LinearGradient để animation mượt mà.

## 🔧 Configuration

### Thay đổi số lượng sản phẩm

```dart
// product_hint_cubit.dart
static const int PRODUCT_HINT_LIMIT = 25; // ← Thay đổi số này
```

### Thay đổi số skeleton items

```dart
// product_hint_section.dart
itemCount: 6, // ← Thay đổi số này (mặc định 6)
```

## 📊 States

| State | Mô tả |
|-------|-------|
| `ProductHintInitial` | Khởi tạo ban đầu |
| `ProductHintLoading` | Đang load sản phẩm |
| `ProductHintLoaded` | Đã load xong (25 sản phẩm) |
| `ProductHintEmpty` | Không có sản phẩm nào |
| `ProductHintError` | Lỗi khi load |

## 🔄 Flow

```
1. FormProductHint init
   ↓
2. BlocProvider tạo ProductHintCubit
   ↓
3. ProductHintSection call cubit.loadProductHints()
   ↓
4. State: ProductHintLoading → Hiển thị skeleton
   ↓
5. Cubit load 25 sản phẩm từ MockProductRepository
   ↓
6. State: ProductHintLoaded → Hiển thị grid sản phẩm
```

## ✅ Checklist

- [x] Tạo ProductHintCubit (load 25 sản phẩm)
- [x] Tạo ProductHintState
- [x] Tạo ProductHintSkeleton widget
- [x] Tạo ProductHintSection widget (Grid + Error handling)
- [x] Tạo FormProductHint wrapper
- [x] Integrate vào FormHistoryOrder
- [ ] Test responsive grid (2-5 cột)
- [ ] Test error state
- [ ] Test skeleton animation

## 🐛 Troubleshooting

**Lỗi: `ProductHintCubit not found in context`**
→ Ensure FormProductHint wraps với `BlocProvider`

**Skeleton không animate**
→ Thêm animation controller nếu cần shimmer effect mượt hơn

**Sản phẩm không hiển thị**
→ Check MockProductRepository có return data không
