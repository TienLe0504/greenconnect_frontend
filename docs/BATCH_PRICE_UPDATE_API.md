# 💰 Batch Price Update API Documentation

## Overview
API endpoint để cập nhật giá và % giảm giá hàng loạt cho nhiều biến thể sản phẩm cùng lúc.

---

## Endpoint

```
POST /products/updateflash
```

**Authorization**: Yêu cầu JWT Token (Admin hoặc Marketing Manager role)

---

## Request

### Headers
```
Content-Type: application/json
Authorization: Bearer <JWT_TOKEN>
```

### Body
```json
{
  "updates": [
    {
      "productId": "uuid-string",
      "variantId": "uuid-string",
      "price": 150000.0,
      "discountPercentage": 15.0
    },
    {
      "productId": "uuid-string",
      "variantId": "uuid-string",
      "price": 200000.0,
      "discountPercentage": 20.0
    }
  ]
}
```

### Field Descriptions

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `updates` | Array | ✅ | Danh sách các biến thể cần cập nhật |
| `updates[].productId` | UUID String | ✅ | ID của sản phẩm chứa biến thể |
| `updates[].variantId` | UUID String | ✅ | ID của biến thể cần cập nhật |
| `updates[].price` | Double | ❌ | Giá mới của biến thể (VND). Nếu không truyền, giữ nguyên giá cũ |
| `updates[].discountPercentage` | Double | ❌ | % giảm giá mới (0-100). Đặt 0 để xóa giảm giá. Nếu không truyền, giữ nguyên |

**Lưu ý**: Ít nhất một trong hai field `price` hoặc `discountPercentage` phải được truyền cho mỗi variant.

---

## Response

### Success (200 OK)
```json
{
  "success": true,
  "message": "Cập nhật giá thành công cho 5 biến thể",
  "data": {
    "totalUpdated": 5,
    "successCount": 5,
    "failedCount": 0
  }
}
```

### Partial Success (200 OK)
```json
{
  "success": true,
  "message": "Cập nhật giá hoàn tất với một số lỗi",
  "data": {
    "totalUpdated": 5,
    "successCount": 3,
    "failedCount": 2,
    "failures": [
      {
        "variantId": "uuid-string",
        "reason": "Variant not found"
      }
    ]
  }
}
```

### Error Responses

#### 400 Bad Request
```json
{
  "success": false,
  "message": "Invalid request body",
  "errors": [
    "discountPercentage must be between 0 and 100",
    "price must be greater than 0"
  ]
}
```

#### 401 Unauthorized
```json
{
  "success": false,
  "message": "Unauthorized - Invalid or expired token"
}
```

#### 403 Forbidden
```json
{
  "success": false,
  "message": "Access denied - Insufficient permissions"
}
```

#### 500 Internal Server Error
```json
{
  "success": false,
  "message": "Internal server error",
  "error": "Error details..."
}
```

---

## Expected Server Behavior

1. **Validation**:
   - Kiểm tra `discountPercentage` trong khoảng [0, 100]
   - Kiểm tra `productId` và `variantId` tồn tại
   - Kiểm tra quyền của user

2. **Update Logic**:
   - Cập nhật trường `discount_percentage` trong bảng `product_variants`
   - Tính toán lại `discounted_price` = `price * (1 - discount_percentage / 100)`
   - Cập nhật `min_value` và `max_value` của product nếu cần

3. **Response**:
   - Trả về HTTP 200 nếu có ít nhất 1 update thành công
   - Trả về HTTP 400/500 nếu tất cả đều thất bại

---

## Frontend Usage

File: `lib/manage/products/widgets/batch_price_update_dialog.dart`

```dart
// Gọi API
final response = await _apiClient.post(
  ApiEndpoints.productsUpdateFlash,
  data: {'updates': updates},
);

// Kiểm tra response
if (response.statusCode == 200) {
  // Success - đóng dialog và reload
}
```

---

## Notes

- Client sẽ gửi tất cả variants của các sản phẩm đã chọn, kể cả những variant không thay đổi
- Server nên handle idempotent (gọi nhiều lần với cùng data không gây side effects)
- Khi `discountPercentage = 0`, server nên clear discount (không áp dụng giảm giá)

---

## Related Files

| File | Description |
|------|-------------|
| `api_endpoints.dart` | Định nghĩa endpoint: `productsUpdateFlash = '/products/updateflash'` |
| `batch_price_update_dialog.dart` | Dialog UI để chỉnh giá hàng loạt |
| `products_list_screen.dart` | Màn hình danh sách sản phẩm với checkbox selection |
