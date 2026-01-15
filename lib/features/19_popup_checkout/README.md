# Checkout Cart Icon Popup - Implementation Guide

## Overview

Đã tạo một checkout cart popup component hoàn chỉnh với các tính năng:

- ✅ Badge hiển thị số lượng sản phẩm (màu cam)
- ✅ Popup hover giống hình người dùng gửi
- ✅ Icon giao hàng xanh + thông tin delivery
- ✅ Progress bar cho free shipping
- ✅ Danh sách sản phẩm gọn (ảnh, tên, số lượng, giá)
- ✅ Scroll nếu quá dài (max height 300px)
- ✅ Skeleton loader khi tải dữ liệu
- ✅ Auto-hide sau 2-3 giây hover

## File Structure

```
lib/features/19_popup_checkout/
├── models/
│   └── cart_summary.dart          # CartItemSummary, CheckoutSummary models
├── widgets/
│   ├── cart_item_card.dart        # Card hiển thị từng sản phẩm
│   ├── checkout_popup.dart        # Main popup component
│   └── checkout_cart_icon.dart    # Icon giỏ hàng + badge + logic
├── index.dart                      # Barrel export
└── README.md (this file)
```

## Component Details

### 1. CheckoutCartIcon (Main Component)

**Location**: `lib/features/19_popup_checkout/widgets/checkout_cart_icon.dart`

**Props**:
```dart
CheckoutCartIcon(
  cartItems: List<CartItem>,          // Danh sách cart items
  onCheckoutPressed: VoidCallback?,   // Callback khi nhấn nút
  isLoading: bool = false,            // Đang tải data
  iconSize: double = 24,              // Kích thước icon
  hoverDelay: Duration = 3 seconds,   // Thời gian trước khi ẩn popup
)
```

**Features**:
- ✅ Icon giỏ hàng với màu xanh nếu có items, xám nếu rỗng
- ✅ Badge số lượng (màu cam, góc top-right)
- ✅ Popup trigger khi hover vào icon
- ✅ Auto-hide popup nếu hover ra ngoài > delay time
- ✅ Popup còn visible nếu di chuột vào popup

### 2. CheckoutPopup (Popup Container)

**Location**: `lib/features/19_popup_checkout/widgets/checkout_popup.dart`

**Features**:
- Header: Icon xe xanh + "Giao hàng tận nơi" + số items badge
- Progress bar: Hiển thị tiến độ free shipping
- Items list: SingleChildScrollView với max height 300px
- Footer: Tổng tiền + nút "Đi đến giỏ hàng" (cyan)
- Skeleton loader cho tất cả sections

**Dimensions**:
- Width: 380px
- Max height items list: 300px
- Rounded corners: 12px

### 3. CartItemCard (Item Display)

**Location**: `lib/features/19_popup_checkout/widgets/cart_item_card.dart`

**Display**:
```
[Image] [Tên sản phẩm]
        x{qty}  {unit}        ${price}
```

**Features**:
- ✅ Image thumbnail 60x60px
- ✅ Tên sản phẩm (max 2 lines, ellipsis)
- ✅ Số lượng + đơn vị
- ✅ Tính giá tương ứng qty
- ✅ Skeleton loading state

## Usage in Headers

### HeaderDesktop

```dart
class HeaderDesktop extends StatelessWidget {
  final TextEditingController searchController;
  final bool showLogo;
  final List<CartItem> cartItems;  // ✅ Thêm parameter này

  const HeaderDesktop({
    required this.searchController,
    this.showLogo = true,
    this.cartItems = const [],      // ✅ Default rỗng
  });

  // ...

  Widget _buildTopRow(BuildContext context) {
    return Row(
      children: [
        // ... other widgets ...

        /// ✅ Thay thế ElevatedButton bằng CheckoutCartIcon
        CheckoutCartIcon(
          cartItems: cartItems,
          hoverDelay: const Duration(seconds: 2),
        ),
      ],
    );
  }
}
```

**Cách sử dụng**:

```dart
// Khi tạo HeaderDesktop, truyền danh sách cart items
HeaderDesktop(
  searchController: _searchController,
  cartItems: _cartItems,  // ← Truyền từ state/cubit
)
```

### HeaderMobile & HeaderTablet

Tương tự như HeaderDesktop - cộng thêm parameter `cartItems` và thay thế icon button bằng `CheckoutCartIcon`.

## Integration with CheckOutScreen

CheckoutCartIcon sử dụng **chung** dữ liệu CartItem model từ CheckOutScreen:

```dart
// CheckOutScreen.dart
class CartItem {
  final String id;
  final String name;
  final String imageUrl;
  final double originalPrice;
  final double? discountPrice;
  final String unit;
  int quantity;
  bool isSelected;
  final int? minPurchase;

  double get finalPrice => discountPrice ?? originalPrice;
  double get totalPrice => finalPrice * quantity;
}
```

**Conversion logic**:

CheckoutCartIcon tự động convert `CartItem` → `CartItemSummary` trong method `_convertToSummary()`:

```dart
List<CartItemSummary> _convertToSummary() {
  return widget.cartItems
      .map((item) => CartItemSummary(
        id: item.id,
        name: item.name,
        imageUrl: item.imageUrl,
        price: item.finalPrice,
        quantity: item.quantity,
        unit: item.unit,
      ))
      .toList();
}
```

## Data Flow

```
InfoLayout 
  ↓
Header (Desktop/Mobile/Tablet)
  ├─ cartItems: List<CartItem>  ← From CheckOutScreen state
  ↓
CheckoutCartIcon
  ├─ _convertToSummary()  ← Convert to CartItemSummary
  ├─ _createCheckoutSummary()  ← Build CheckoutSummary
  ↓
CheckoutPopup
  ├─ Display header (delivery info + badge)
  ├─ Display items list (cart_item_card x N)
  └─ Display footer (total + button)
```

## Features

### Badge Display

```
- Nếu cartItems.length = 0: Không hiển thị badge
- Nếu cartItems.length <= 99: Hiển thị số thực (vd: 5)
- Nếu cartItems.length > 99: Hiển thị "99+"
- Badge background: Orange.shade500
- Badge border: White (2px)
- Badge shadow: Orange shadow
```

### Popup Auto-hide

```
User hover vào icon
  ↓
Popup hiển thị ngay lập tức
  ↓
Nếu hover vào popup: Popup stay visible (timer cancel)
Nếu hover ra ngoài popup: Popup ẩn sau {hoverDelay} (default: 3s)
```

### Skeleton Loader

```
isLoading = true
  ↓
- Header: Icon + Text skeletons
- Items: 3 item card skeletons
- Footer: Total + Button skeletons
  ↓
isLoading = false
  ↓
Real data displayed
```

## Styling

### Colors

- Icon background (active): `Color.fromARGB(255, 39, 29, 146)` (xanh tím)
- Icon background (inactive): `Colors.grey.shade300`
- Badge: `Colors.orange.shade500`
- Delivery info box: `Colors.blue.shade50`
- Delivery icon: `Colors.blue.shade600`
- Button: `Colors.cyan.shade500`
- Button shadow: `Colors.cyan.shade500.withOpacity(0.3)`
- Divider: `Colors.grey.shade200`

### Typography

- Header text: 14px, w600, black87
- Item name: 13px, w600
- Item quantity: 12px, w500
- Footer total: 16px, w700, primary color (0xFF272D92)
- Footer total label: 13px

## Files Updated

### New Files Created (5)

1. `lib/features/19_popup_checkout/models/cart_summary.dart`
2. `lib/features/19_popup_checkout/widgets/cart_item_card.dart`
3. `lib/features/19_popup_checkout/widgets/checkout_popup.dart`
4. `lib/features/19_popup_checkout/widgets/checkout_cart_icon.dart`
5. `lib/features/19_popup_checkout/index.dart`

### Files Modified (3)

1. `lib/features/9_Navbar/navbar/layout/header_desktop.dart`
   - ✅ Added import for `19_popup_checkout` & `CartItem`
   - ✅ Added `cartItems` parameter
   - ✅ Replaced ElevatedButton with CheckoutCartIcon

2. `lib/features/9_Navbar/navbar/layout/header_mobile.dart`
   - ✅ Added import for `19_popup_checkout` & `CartItem`
   - ✅ Added `cartItems` parameter
   - ✅ Replaced icon button with CheckoutCartIcon

3. `lib/features/9_Navbar/navbar/layout/header_tablet.dart`
   - ✅ Added import for `19_popup_checkout` & `CartItem`
   - ✅ Added `cartItems` parameter
   - ✅ Replaced ElevatedButton with CheckoutCartIcon

## Next Steps

### 1. Update InfoLayout to pass cartItems to Headers

**File**: `lib/features/12_main_layout/info_layout.dart`

```dart
// Get cart items from CheckOutScreen or state management
final List<CartItem> cartItems = /* ... */;

// Pass to headers
HeaderDesktop(
  searchController: _searchController,
  cartItems: cartItems,
)
```

### 2. Test in Different Scenarios

- [ ] Empty cart (no badge)
- [ ] 1 item (badge shows "1")
- [ ] 99+ items (badge shows "99+")
- [ ] Hover vào icon → popup hiển thị
- [ ] Hover vào popup → popup stay visible
- [ ] Hover ra ngoài → popup ẩn sau 2-3 giây
- [ ] Click "Đi đến giỏ hàng" → navigate to /checkout
- [ ] Responsive: mobile, tablet, desktop

### 3. Performance Optimization (Optional)

- [ ] Memoize `CartItemSummary` conversion
- [ ] Use `_convertToSummary()` chỉ khi cartItems thay đổi
- [ ] Consider BLoC/Cubit for cart state (nếu chưa có)

## Troubleshooting

### Badge không hiển thị

**Solution**: Kiểm tra `cartItems.length > 0`

### Popup không hiển thị khi hover

**Solution**: 
- Kiểm tra `_showCheckoutPopup()` được gọi
- Kiểm tra Overlay widget ở trên cùng widget tree
- Debug: Thêm `print('Showing popup')` trong `_showCheckoutPopup()`

### Popup không ẩn tự động

**Solution**:
- Kiểm tra `_hideCheckoutPopup()` được gọi
- Kiểm tra delay timer chính xác

### Image không load

**Solution**: Kiểm tra `imageUrl` valid URL format, có internet connection

## References

- Material Design: https://material.io/components/cards
- Flutter Overlay: https://api.flutter.dev/flutter/widgets/Overlay-class.html
- Flutter MouseRegion: https://api.flutter.dev/flutter/widgets/MouseRegion-class.html
