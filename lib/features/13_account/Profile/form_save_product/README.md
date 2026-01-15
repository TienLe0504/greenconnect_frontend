# Hướng dẫn sử dụng SavedProductsCubit trong FormSave

## 📋 Cấu trúc thư mục tạo

```
lib/features/13_account/Profile/form_save_product/
├── cubit/
│   ├── saved_products_cubit.dart      (Quản lý state sản phẩm đã lưu)
│   └── saved_products_state.dart      (Định nghĩa các state)
└── widgets/
    └── vertical_saved_products.dart   (Widget hiển thị grid sản phẩm)
```

## 🎯 Cách sử dụng

### 1. Setup ở Screen chứa FormSave

```dart
// Trong profile_screen.dart hoặc nơi chứa FormSave
BlocProvider(
  create: (context) => SavedProductsCubit(),
  child: const FormSave(),
),
```

### 2. FormSave sẽ tự động:
- ✅ Load sản phẩm đã lưu khi khởi tạo
- ✅ Setup infinite scroll listener
- ✅ Tính toán page size dựa trên screen width
- ✅ Hiển thị empty state khi không có sản phẩm
- ✅ Hỗ trợ xóa sản phẩm khỏi wishlist

## 🔄 Tái sử dụng logic từ 14_Find

### Những gì được tái sử dụng (SẼ KHÔNG SỬA 14_Find):
1. ✅ **ProductCardFind** - Widget card sản phẩm
2. ✅ **LoadingProductCard** - Skeleton loading
3. ✅ **Responsive breakpoints** - Tính số cột dựa trên screen width
4. ✅ **Spacing logic** - Tính khoảng cách dựa trên device size

### Những gì được tạo mới cho SavedProducts:
1. ✅ **SavedProductsCubit** - Cubit riêng cho sản phẩm đã lưu
2. ✅ **SavedProductsState** - State riêng (thêm SavedProductsEmpty)
3. ✅ **VerticalSavedProducts** - Widget hiển thị (dựa trên VerticalProductFind nhưng không sửa)
4. ✅ **RemoveTap callback** - Xóa sản phẩm khỏi wishlist

## 📱 Các trạng thái xử lý

```dart
SavedProductsLoading      // Đang load lần đầu
SavedProductsLoaded       // Load xong, hiển thị danh sách
SavedProductsEmpty        // Không có sản phẩm nào
SavedProductsError        // Lỗi khi load
```

## 🎨 Cách hiển thị

### Desktop (≥1200px)
- 4 cột, card size: large
- Spacing: 16px

### Tablet (768-1199px)
- 3 cột, card size: medium
- Spacing: 12px

### Mobile (<768px)
- 2 cột, card size: small
- Spacing: 8px

## 🔗 Callbacks

```dart
// Khi nhấn vào sản phẩm
onProductTap: (product) {
  // Navigate to product detail
}

// Khi nhấn xóa khỏi wishlist
onRemoveTap: (product) {
  // Cubit tự động xóa và update UI
  _savedProductsCubit.removeSavedProduct(product.id);
}
```

## 🚀 Tính năng infinite scroll

- Tự động load thêm khi scroll tới 200px trước cuối
- Hiển thị loading skeleton ở cuối
- Dừng load khi hết dữ liệu (hasMoreData = false)

## 📝 TODO - Cần hoàn thiện

1. Kết nối thực tế với backend để lấy sản phẩm đã lưu
2. Kết nối xóa sản phẩm từ wishlist với API
3. Navigate to product detail
4. Thêm animation khi xóa sản phẩm

## ⚠️ Lưu ý QUAN TRỌNG

- ❌ KHÔNG sửa code trong `lib/features/14_Find`
- ✅ Tất cả sửa đổi chỉ trong thư mục `form_save_product`
- ✅ Tái sử dụng widget từ 14_Find bằng import (không copy code)
