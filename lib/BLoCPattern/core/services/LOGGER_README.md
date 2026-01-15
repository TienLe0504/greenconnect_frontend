# 📝 Logger Service - Hướng dẫn sử dụng

## Tổng quan

Logger Service là service tự động ghi log vào file trong thư mục dự án, giúp debug và theo dõi hoạt động của app.

## Vị trí file log

```
<project_root>/logs/app_YYYY-MM-DD.log
```

**Ví dụ:**
```
d:\School\HK1_Y4\DA_CNTT\green_connect - Copy\logs\app_2025-11-05.log
```

## Tính năng

### 1. Tự động tạo file log theo ngày
- Mỗi ngày một file mới
- Format: `app_YYYY-MM-DD.log`
- Tự động xóa log cũ (giữ 7 ngày gần nhất)

### 2. Ghi log với timestamp
```
[HH:mm:ss.SSS] ℹ️ INFO: [TAG] Message
```

### 3. Các loại log

#### Debug (🐛)
```dart
_logger.debug('Thông tin debug', 'TAG');
```

#### Info (ℹ️)
```dart
_logger.info('Thông tin chung', 'TAG');
```

#### Warning (⚠️)
```dart
_logger.warning('Cảnh báo', 'TAG');
```

#### Error (❌)
```dart
_logger.error('Lỗi xảy ra', exception, stackTrace, 'TAG');
```

#### Success (✅)
```dart
_logger.success('Thành công', 'TAG');
```

#### Network Request (📤)
```dart
_logger.logRequest('POST', '/api/login', {'email': '...', 'password': '...'});
```

#### Network Response (📥)
```dart
_logger.logResponse(200, '/api/login', responseData);
```

## Ví dụ sử dụng

### 1. Trong Auth Repository

```dart
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';

class AuthRepositoryImpl extends BaseRepository {
  final LoggerService _logger = LoggerService();

  Future<LoginResponse> login(LoginRequest request) async {
    _logger.info('🔐 Bắt đầu đăng nhập', 'AUTH');
    
    try {
      final response = await apiClient.post(...);
      
      if (response.code == 1000) {
        _logger.success('Đăng nhập thành công', 'AUTH');
      } else {
        _logger.error('Đăng nhập thất bại: ${response.message}', null, null, 'AUTH');
      }
      
      return response;
    } catch (e, stackTrace) {
      _logger.error('Exception trong login', e, stackTrace, 'AUTH');
      rethrow;
    }
  }
}
```

### 2. Xem đường dẫn file log

```dart
final logger = LoggerService();
print('Log file: ${logger.logFilePath}');
```

### 3. Xóa log cũ

```dart
final logger = LoggerService();
await logger.clearOldLogs(keepDays: 7); // Giữ log 7 ngày gần nhất
```

### 4. Tắt/Bật logging

```dart
final logger = LoggerService();
logger.setEnabled(false); // Tắt log
logger.setEnabled(true);  // Bật log
```

## Format log trong file

```
[08:30:15.123] ℹ️ INFO: [AUTH] 🔐 Bắt đầu đăng nhập
[08:30:15.456] 🐛 DEBUG: [AUTH] 📡 Raw response data: {code: 1000, message: ...}
[08:30:15.789] ℹ️ INFO: [AUTH] 📥 Parsed - Code: 1000, Message: Đăng nhập thành công
[08:30:16.012] ✅ SUCCESS: [AUTH] Code 1000 - Đăng nhập thành công
[08:30:16.234] ℹ️ INFO: [AUTH]    UserID: 5c597b8d-0353-4026-b3f9-b5c0ecf0d7d2
[08:30:16.345] ℹ️ INFO: [AUTH]    Email: admin@greenconnect.com
[08:30:16.456] ℹ️ INFO: [AUTH]    Role: ADMIN
[08:30:16.567] ℹ️ INFO: [AUTH]    Token: eyJhbGciOiJIUzUxMiJ9...
```

## Lưu ý

1. **Console vẫn hiển thị**: Log vừa ghi vào file vừa print ra console để debug
2. **Async operation**: Các thao tác ghi file là async, không block UI
3. **Pending queue**: Log được lưu vào queue nếu file chưa khởi tạo xong
4. **Auto cleanup**: Tự động xóa log cũ hơn 7 ngày
5. **Thread-safe**: Singleton pattern đảm bảo chỉ có 1 instance

## Cách đọc log file

### Trong thư mục dự án
```bash
# Windows
notepad logs\app_2025-11-05.log
# hoặc
type logs\app_2025-11-05.log

# Mac/Linux
cat logs/app_2025-11-05.log
# hoặc theo dõi realtime
tail -f logs/app_2025-11-05.log
```

### Tìm kiếm trong log
```bash
# Windows PowerShell
Select-String -Path logs\app_2025-11-05.log -Pattern "ERROR"

# Mac/Linux
grep "ERROR" logs/app_2025-11-05.log
grep "[AUTH]" logs/app_2025-11-05.log
```

## Dependencies cần thiết

```yaml
# pubspec.yaml
dependencies:
  intl: ^0.18.1  # Format datetime
```

**Lưu ý:** Đã bỏ dependency `path_provider` vì log được lưu trực tiếp trong thư mục dự án.

## Troubleshooting

### 1. Không tìm thấy file log
- File log nằm trong thư mục `logs/` ở root của dự án
- Chạy `logger.logFilePath` để xem đường dẫn chính xác
- Kiểm tra console khi app khởi động: "✅ Log file initialized: ..."

### 2. File log không được tạo
- Kiểm tra quyền ghi file trong thư mục dự án
- Xem console có lỗi "❌ Không thể khởi tạo file log" không
- Thử chạy với quyền admin (Windows)

### 3. Log không ghi vào file
- Đảm bảo `_isEnabled = true`
- Kiểm tra disk space
- Log vẫn được print ra console để debug

## Best Practices

1. **Sử dụng TAG**: Luôn truyền tag để dễ filter log
```dart
_logger.info('Message', 'AUTH'); // ✅ Good
_logger.info('Message');         // ❌ Không có context
```

2. **Log ở những điểm quan trọng**:
- Bắt đầu/kết thúc một operation
- Trước/sau API calls
- Khi có lỗi xảy ra
- Khi state thay đổi

3. **Không log sensitive data**:
```dart
// ❌ BAD - log password
_logger.debug('Login: ${email}:${password}');

// ✅ GOOD - không log password
_logger.debug('Login attempt for: $email');
```

4. **Cleanup định kỳ**:
```dart
// Trong app initialization
final logger = LoggerService();
await logger.clearOldLogs(); // Xóa log cũ
```
