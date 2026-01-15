# NavbarCheckOut - Layout Documentation

## Tổng quan

`NavbarCheckOut` là widget quản lý layout checkout với **AreaBuy cố định bên phải** và **ListOrder có thể scroll bên trái**. Widget này thay thế cho `CheckOutCombination` trong kiến trúc cũ.

## Cấu trúc Layout

### Desktop (> 1020px)

```
┌─────────────────────────────────────────────────┐
│                 InfoLayout                      │
│  ┌──────────────────────────────────────────┐   │
│  │         NavbarCheckOut                   │   │
│  │  ┌─────────────────┬──────────────────┐  │   │
│  │  │   ListOrder     │    AreaBuy       │  │   │
│  │  │   (Scrollable)  │    (Fixed)       │  │   │
│  │  │                 │                  │  │   │
│  │  │   - Cart items  │  - Summary       │  │   │
│  │  │   - Can scroll  │  - Checkout btn  │  │   │
│  │  │                 │  - No scroll     │  │   │
│  │  └─────────────────┴──────────────────┘  │   │
│  └──────────────────────────────────────────┘   │
└─────────────────────────────────────────────────┘
```

### Mobile/Tablet (<= 1020px)

```
┌─────────────────────────────────────────────┐
│              InfoLayout                     │
│  ┌───────────────────────────────────────┐  │
│  │        NavbarCheckOut                 │  │
│  │  ┌─────────────────────────────────┐  │  │
│  │  │      ListOrder (Scrollable)     │  │  │
│  │  │                                 │  │  │
│  │  │      - Cart items               │  │  │
│  │  │      - Can scroll               │  │  │
│  │  └─────────────────────────────────┘  │  │
│  │  ┌─────────────────────────────────┐  │  │
│  │  │   AreaBuy (Sticky Bottom)       │  │  │
│  │  │   - Summary (compact mode)      │  │  │
│  │  └─────────────────────────────────┘  │  │
│  └───────────────────────────────────────┘  │
└─────────────────────────────────────────────┘
```

## Tính năng chính

### 1. Desktop Layout
- **ListOrder (Expanded)**: Chiếm không gian còn lại, có `SingleChildScrollView` riêng để scroll danh sách sản phẩm
- **AreaBuy (SizedBox 380px)**: Cố định bên phải, không scroll, luôn hiển thị tóm tắt đơn hàng
- **Margin động**: Giảm dần từ 40px (1400px+) về 0px (1020px)

### 2. Mobile/Tablet Layout  
- **ListOrder**: Scroll bình thường với danh sách sản phẩm
- **AreaBuy**: Sticky bottom với mode compact, shadow để tạo cảm giác nổi lên

## Props

```dart
NavbarCheckOut({
  required List<CartItem> cartItems,
  required bool selectAll,
  required Function(bool?) onSelectAll,
  required Function(String) onToggleItem,
  required Function(String, int) onUpdateQuantity,
  required Function(String) onDeleteItem,
  required VoidCallback onDeleteAllSelected,
  required VoidCallback onCheckout,
  required ScrollController listScrollController,
  required double selectedItemsTotal,
  required double selectedItemsOriginalTotal,
  required double selectedItemsDiscount,
  required int selectedItemsCount,
})
```

## So sánh với kiến trúc cũ

### Cũ (CheckOutCombination + CheckScreenSize)
- InfoLayout scroll toàn bộ nội dung
- AreaBuy nằm trong cùng scroll với ListOrder
- AreaBuy bị đẩy xuống khi scroll

### Mới (NavbarCheckOut)
- InfoLayout tắt scroll (`disableScroll: true`)
- NavbarCheckOut tự quản lý scroll
- ListOrder có scroll riêng
- AreaBuy cố định, không bị ảnh hưởng bởi scroll của ListOrder

## File đã thay đổi

1. **NavbarCheckOut.dart** (Mới): Widget layout chính
2. **CheckOutScreen.dart**: Thay `CheckOutCombination` bằng `NavbarCheckOut`
3. **ListOrder.dart**: `scrollController` thành optional (`ScrollController?`)
4. **CheckScreenSize.dart**: Cập nhật để tương thích với `scrollController` optional

## Lưu ý khi sử dụng

- `InfoLayout` phải có `disableScroll: true` để tắt scroll toàn bộ
- `listScrollController` được truyền xuống `NavbarCheckOut` để quản lý scroll của ListOrder
- AreaBuy không nhận `scrollController` vì nó cố định
- Trên mobile, AreaBuy dùng `isCompact: true` để layout gọn hơn

## Demo

Xem hình ảnh trong issue để thấy cách AreaBuy đứng yên bên phải trong khi ListOrder scroll.
