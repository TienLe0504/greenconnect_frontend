# Voucher System Documentation

## 📁 Cấu trúc thư mục

```
lib/features/13_account/voucher/
├── models/
│   └── voucher_model.dart          # Model cho voucher với các trạng thái
├── cubit/
│   ├── voucher_cubit.dart          # Business logic & state management
│   └── voucher_state.dart          # Các state của voucher
└── widgets/
    ├── voucher_card.dart            # Card hiển thị 1 voucher
    ├── voucher_card_skeleton.dart   # Skeleton loading cho card
    └── voucher_list_view.dart       # ListView với grid responsive
```

## 🎨 Tính năng

### 1. **3 Tab voucher**
- ✅ **Có sẵn** (available): Voucher chưa dùng, còn hạn
- ✅ **Đã sử dụng** (used): Voucher đã dùng hết quota
- ✅ **Đã hết hạn** (expired): Voucher hết hạn hoặc không active

### 2. **Responsive Grid Layout**
- Desktop (>900px): **3 cột**
- Tablet (600-900px): **2 cột**
- Mobile (<600px): **1 cột**

### 3. **Infinite Scroll**
- Load 6 vouchers/lần (2 hàng x 3 cột)
- Auto load more khi scroll đến 90%
- Skeleton loading khi đang tải

### 4. **Voucher Card Design**
- Gradient header với giá trị giảm giá
- Dotted line separator
- Status badge (Đã dùng / Hết hạn)
- Mã voucher với border
- Thời hạn sử dụng
- Disabled state cho voucher không dùng được

## 📊 JSON Structure

```json
{
  "voucherCode": "SUMMER2025",
  "description": "Giảm giá 20% cho tất cả sản phẩm trái cây trong mùa hè",
  "voucherType": "PERCENTAGE",
  "discountValue": 20.00,
  "maxDiscountAmount": 200000,
  "minOrderValue": 500000,
  "maxUsageCount": 1000,
  "startDate": "2025-11-11T00:00:00",
  "endDate": "2025-12-10T23:59:59",
  "usageLimitPerUser": 3,
  "isActive": true,
  "currentUsageCount": 450,
  "userUsageCount": 0
}
```

## 🔧 Cách sử dụng

### 1. Tích hợp vào form_save.dart
```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/voucher/cubit/voucher_cubit.dart';
import 'package:green_connect/features/13_account/voucher/widgets/voucher_list_view.dart';

class FormSave extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VoucherCubit(),
      child: VoucherListView(scrollController: _scrollController),
    );
  }
}
```

### 2. Thay mock data bằng API thực
Trong `voucher_cubit.dart`, thay method `_generateMockVouchers()` bằng:

```dart
Future<List<VoucherModel>> _fetchVouchersFromAPI() async {
  final response = await http.get(Uri.parse('your-api-url/vouchers'));
  final List<dynamic> data = json.decode(response.body);
  return data.map((json) => VoucherModel.fromJson(json)).toList();
}
```

## 🎯 Logic xử lý status

Voucher tự động xác định status dựa vào:

1. **Expired**: `DateTime.now() > endDate` hoặc `!isActive`
2. **Used**: `userUsageCount >= usageLimitPerUser`
3. **Available**: Còn lại

## 🎨 Màu sắc

- **Primary**: `#1976D2` (Blue)
- **Orange Gradient**: `#FF6B35` → `#FF8C42`
- **Used Badge**: Blue shade
- **Expired Badge**: Red shade
- **Disabled**: Grey shades

## 📦 Dependencies cần thêm

Trong `pubspec.yaml`:

```yaml
dependencies:
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  intl: ^0.18.1
  shimmer: ^3.0.0
```

## 🚀 Tối ưu hóa

1. **Pagination**: Chỉ load 6 vouchers/lần
2. **Shimmer loading**: UX tốt hơn khi đang load
3. **Responsive**: Tự động điều chỉnh số cột
4. **State management**: Bloc pattern cho clean architecture
5. **Dialog chi tiết**: Xem thêm thông tin voucher

## 🐛 Lưu ý

- Cần cài package `shimmer` cho skeleton loading
- Cần cài package `intl` cho format ngày tháng
- Có thể custom màu sắc trong `voucher_card.dart`
- Mock data có sẵn 12 vouchers để test
