# 🔧 Logger Troubleshooting & Debug Guide

## ❌ Vấn đề: File log không được tạo hoặc không có nội dung

### Nguyên nhân thường gặp

1. **Logger chưa khởi tạo xong**
   - LoggerService gọi `_initializeLogFile()` async
   - Có thể mất vài ms để tạo file
   - Cần chờ app khởi động xong

2. **Permissions không đủ**
   - App cần quyền write storage
   - Check `pubspec.yaml` và manifest files

3. **Vị trí file log sai**
   - Tùy platform, log được lưu ở:
     - **Web**: Không hỗ trợ file log (dùng console)
     - **Android**: `/data/data/com.app.name/app_flutter/logs/`
     - **iOS**: `~/Documents/logs/` hoặc `~/Library/Caches/logs/`
     - **Windows**: `C:\Users\YourName\AppData\Local\com.app\logs\`

## 🔍 Cách Debug

### 1. Kiểm tra console output khi app khởi động

Xem có logs từ logger initialization:

```
📂 Log directory: /data/data/com.greenconnect/app_flutter/logs
✅ Đã tạo thư mục logs tại: /data/data/com.greenconnect/app_flutter/logs
📝 Log file path: /data/data/com.greenconnect/app_flutter/logs/app_2025-11-05.log
✅ Logger initialized successfully
```

### 2. In ra đường dẫn file log

```dart
final logger = LoggerService();
print('Log file: ${logger.logFilePath}');
```

Dùng đường dẫn này để:
- Android: `adb pull <path>`
- iOS: Finder → Library → Caches
- Windows: File Explorer

### 3. Test logger trực tiếp

```dart
// Import test file
import 'package:green_connect/BLoCPattern/core/services/test_logger.dart';

// Gọi trong app
testLogger();
```

### 4. Xem logs trong console

```dart
// Tất cả log vẫn được print ra console
// Ngay cả khi ghi file bị lỗi
```

## 📋 Checklist

- [ ] Xem console có "✅ Logger initialized successfully"?
- [ ] Có "📝 Log file path:" message?
- [ ] Có "❌ Không thể khởi tạo file log:" error?
- [ ] App có ghi nhiều log khi đăng nhập?
- [ ] Quyền storage có được cấp?
- [ ] Disk space đủ?

## 🚀 Test Workflow

### 1. Run app
```bash
flutter run -v  # Verbose mode để xem chi tiết
```

### 2. Kiểm tra console output

Tìm các dòng:
```
📂 Log directory: ...
✅ Logger initialized successfully
```

### 3. Trigger actions để ghi log

- Đăng nhập (sẽ ghi log AUTH)
- Gọi API (sẽ ghi log REQUEST/RESPONSE)

### 4. Pull log file

**Android:**
```bash
adb devices  # Liệt kê devices
adb shell find /data/data -name "app_*.log" -type f  # Tìm file log
adb pull /data/data/.../app_2025-11-05.log .  # Pull file
cat app_2025-11-05.log  # Xem nội dung
```

**iOS:**
```bash
# Dùng Xcode → Devices & Simulators
# hoặc
xcrun simctl get_app_container booted com.greenconnect data
```

**Web:**
```
Console log không hỗ trợ file, dùng:
- Browser DevTools → Console tab
- Network tab để xem API requests
```

## 🐛 Common Issues

### Issue 1: "❌ Không thể khởi tạo file log"

**Giải pháp:**
```dart
// Check stack trace từ console
// Thường là permission issue
// Cần add permissions trong Android/iOS manifest
```

### Issue 2: Log logs không được ghi
- Kiểm tra `_isEnabled = true`
- Log được queue trong `_pendingLogs` nếu chưa init
- Xem console có error không

### Issue 3: File quá lớn
- App tự xóa log cũ hơn 7 ngày
- Có thể thay đổi:
  ```dart
  await logger.clearOldLogs(keepDays: 3);
  ```

## 📊 Expected Output

### Console (print statements)
```
📂 Log directory: /data/data/.../app_flutter/logs
✅ Đã tạo thư mục logs tại: /data/data/.../app_flutter/logs
📝 Log file path: /data/data/.../app_flutter/logs/app_2025-11-05.log
✅ Logger initialized successfully
📥 Writing 0 pending logs...
```

### Log File Content (app_2025-11-05.log)
```
[08:30:15.123] ═══════════════════════════════════════════════
[08:30:15.124] 📝 Log started at 2025-11-05 08:30:15.123456
[08:30:15.125] 📂 Log file: /data/data/.../app_flutter/logs/app_2025-11-05.log
[08:30:15.126] ═══════════════════════════════════════════════

[08:30:20.456] ℹ️ INFO: [AUTH] 🔐 Bắt đầu đăng nhập
[08:30:21.789] 📥 Parsed - Code: 1000, Message: Đăng nhập thành công
[08:30:22.012] ✅ SUCCESS: [AUTH] Code 1000 - Đăng nhập thành công
```

## ✅ Success Indicators

- ✅ Console shows "Logger initialized successfully"
- ✅ Log file exists with correct path
- ✅ Log file contains dated entries
- ✅ Each action appears in log with timestamp
- ✅ Console still shows print() outputs

## 📞 If still not working

1. Verify `path_provider` in pubspec.yaml
2. Run `flutter pub get`
3. Run `flutter clean && flutter pub get`
4. Test with provided `test_logger.dart`
5. Check platform-specific permissions
