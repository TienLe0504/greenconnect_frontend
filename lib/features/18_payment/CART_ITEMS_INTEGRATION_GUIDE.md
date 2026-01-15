## 📋 Hướng Dẫn Truyền Sản Phẩm Từ Checkout Sang Payment

### 1. **Model CartItem** (`cart_item.dart`)
- Chứa thông tin sản phẩm: ID, tên, giá, số lượng, ảnh
- `imageBytes`: Truyền ảnh dạng Base64 để load nhanh (không cần tải từ mạng)
- `imageUrl`: Fallback nếu không có bytes

### 2. **PaymentState** (Cập nhật)
```dart
class PaymentLoaded {
  final List<CartItem> cartItems; // ✅ Danh sách sản phẩm từ checkout
  ...
}
```

### 3. **Cách Truyền Dữ Liệu Từ CheckOut Sang Payment**

Trong `CheckOutScreen.dart`, khi nhấn nút thanh toán:

```dart
// Chuyển đổi CartItem từ checkout
List<CartItem> selectedItems = _cartItems
    .where((item) => item.isSelected)
    .map((item) => CartItem(
      id: item.id,
      name: item.name,
      imageBytes: item.imageBytes, // ✅ Truyền bytes nếu có
      imageUrl: item.imageUrl,
      originalPrice: item.originalPrice,
      discountPrice: item.discountPrice,
      unit: item.unit,
      quantity: item.quantity,
      minPurchase: item.minPurchase,
    ))
    .toList();

// Emit vào PaymentCubit
context.read<PaymentCubit>().updateCartItems(selectedItems);

// Navigate đến Payment
Navigator.of(context).push(...);
```

### 4. **Trong PaymentCubit**

```dart
void updateCartItems(List<CartItem> cartItems) {
  final currentState = state as PaymentLoaded;
  emit(currentState.copyWith(cartItems: cartItems));
}
```

### 5. **UI Hiển Thị**

`ProductDetailsListWidget` tự động xử lý:
- ✅ **≤ 2 sản phẩm**: Hiển thị card đầy đủ
- ✅ **> 2 sản phẩm**: Hiển thị 2 ảnh compact + nút dropdown để xem chi tiết
- ✅ **Ảnh từ bytes**: Load nhanh mà không cần tải từ mạng
- ✅ **Fallback ảnh từ URL**: Nếu không có bytes

### 6. **Cấu Trúc Dữ Liệu CartItem**

```dart
CartItem(
  id: '1',
  name: 'AquaNova Live Mussels 1',
  imageBytes: 'iVBORw0KGgoAAAANS...', // Base64 string
  imageUrl: 'https://...',  // Fallback
  originalPrice: 100000,
  discountPrice: 12300000,
  unit: '1 kg',
  quantity: 1,
  minPurchase: 1,
)
```

### 7. **Đặc Điểm Nổi Bật**

- ✅ Ảnh encode dạng Base64 → Load instant (không cần network)
- ✅ Fallback URL nếu bytes không khả dụng
- ✅ Vietnamese currency formatting (₫)
- ✅ Hiển thị giá gốc + giá giảm
- ✅ Compact layout cho > 2 sản phẩm
- ✅ Expandable section với smooth toggle

### 8. **Ví Dụ Checkout → Payment**

```dart
// Checkout
final cartItems = [
  CartItem(id: '1', name: 'Product 1', quantity: 2, imageBytes: '...'),
  CartItem(id: '2', name: 'Product 2', quantity: 1, imageBytes: '...'),
  CartItem(id: '3', name: 'Product 3', quantity: 1, imageBytes: '...'),
];

// Gửi sang Payment
context.read<PaymentCubit>().updateCartItems(cartItems);

// Payment hiển thị tự động
// - 2 ảnh compact + dropdown
// - Click dropdown → xem 3 sản phẩm chi tiết
```

### 9. **Thêm Method Vào PaymentCubit**

```dart
class PaymentCubit extends Cubit<PaymentState> {
  ...
  
  void updateCartItems(List<CartItem> cartItems) {
    final currentState = state as PaymentLoaded;
    emit(currentState.copyWith(cartItems: cartItems));
  }
}
```

### 10. **Bắt Đầu**

Bây giờ bạn có thể:
1. ✅ Truyền danh sách sản phẩm từ checkout
2. ✅ Ảnh load nhanh từ bytes
3. ✅ UI tự động điều chỉnh theo số lượng sản phẩm
4. ✅ Chi phí tính toán chính xác (giá × số lượng)
