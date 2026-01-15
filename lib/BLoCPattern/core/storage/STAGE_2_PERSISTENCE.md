# 🔐 Giai Đoạn 2: Lưu Trữ Bền Vững (Persistence)

## 📦 Packages Cần Thiết

Thêm vào `pubspec.yaml`:

```yaml
dependencies:
  # Existing packages...
  
  # ✨ Giai đoạn 2: Persistent Storage
  flutter_secure_storage: ^9.0.0  # Mobile: SecureStorage
  
  # ✨ Optional: Device tracking (sẽ implement sau)
  # device_info_plus: ^10.0.0
```

Sau đó chạy:
```bash
flutter pub get
```

## 🏗️ Cấu Trúc Đã Tạo

```
lib/BLoCPattern/
├── core/
│   ├── storage/                          # ✨ NEW: Persistent Storage
│   │   ├── token_storage.dart            # Interface chung
│   │   ├── secure_token_storage.dart     # Mobile implementation
│   │   ├── web_token_storage.dart        # Web implementation
│   │   └── token_storage_factory.dart    # Factory pattern
│   │
│   └── cache/
│       └── services/
│           └── auth_cache_service.dart   # ✅ Updated: Tích hợp TokenStorage
```

## 🔄 Luồng Hoạt Động

### 1. Đăng nhập thành công
```
User Login
    ↓
AuthRepository.login()
    ↓
AuthCacheService.saveLoginData()
    ├─→ Memory Cache (Giai đoạn 1)
    └─→ Persistent Storage (Giai đoạn 2) ✨
        ├─→ Web: sessionStorage
        └─→ Mobile: flutter_secure_storage
```

### 2. App khởi động lại
```
App Start
    ↓
AuthCacheService.hasStoredSession()
    ├─→ Web: Kiểm tra sessionStorage
    └─→ Mobile: Kiểm tra SecureStorage
    ↓
Nếu có token → Auto restore session
```

## 📝 API Methods Mới

### AuthCacheService

```dart
// ✨ Kiểm tra có session được lưu không
Future<bool> hasStoredSession()

// ✨ Lấy access token từ persistent storage
Future<String?> getStoredAccessToken()

// ✨ Lấy refresh token từ persistent storage
Future<String?> getStoredRefreshToken()

// ✨ Lấy user ID từ persistent storage
Future<String?> getStoredUserId()

// ✨ Lấy device info từ persistent storage
Future<String?> getStoredDeviceInfo()
```

## 🔒 Bảo Mật

### Mobile (SecureStorage)
- ✅ Encrypted storage
- ✅ Keychain (iOS) / KeyStore (Android)
- ✅ Bảo vệ bởi hardware encryption

### Web (SessionStorage)
- ⚠️ Chỉ tồn tại trong session hiện tại
- ⚠️ Mất khi đóng tab/browser
- 💡 Best practice: Backend nên set HttpOnly Cookie cho refreshToken

## 🎯 Next Steps (Giai đoạn 3)

1. Implement auto-restore session khi app khởi động
2. Tích hợp với AuthCubit
3. Handle token refresh logic
4. Implement logout trên tất cả devices

## 🧪 Testing

```dart
// Test persistent storage
final authCache = AuthCacheService();

// Sau khi login
await authCache.saveLoginData(loginResponse);

// Đóng và mở lại app
final hasSession = await authCache.hasStoredSession();
print('Has stored session: $hasSession');

final accessToken = await authCache.getStoredAccessToken();
print('Stored access token: $accessToken');
```

## 📌 Notes

- **Web**: sessionStorage sẽ mất khi đóng tab. Nếu cần "remember me", cần chuyển sang localStorage (nhưng kém an toàn hơn)
- **Mobile**: Tokens được mã hóa và lưu an toàn trong Keychain/KeyStore
- **Device Info**: Hiện tại đơn giản, có thể mở rộng sau với `device_info_plus` package
