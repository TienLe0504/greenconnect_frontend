import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

/// 📝 Logger Service
///
/// Service để log thông tin debug, warning, error vào file
class LoggerService {
  static final LoggerService _instance = LoggerService._internal();
  factory LoggerService() => _instance;

  bool _isEnabled = true;
  File? _logFile;
  bool _isInitialized = false;
  final List<String> _pendingLogs = [];

  LoggerService._internal() {
    _initializeLogFile();
  }

  /// Khởi tạo file log
  Future<void> _initializeLogFile() async {
    try {
      // Lấy thư mục tạm của app
      Directory logDir;

      try {
        // Ưu tiên: Application Documents Directory
        final appDir = await getApplicationDocumentsDirectory();
        logDir = Directory('${appDir.path}/logs');
      } catch (e) {
        // Fallback: Application Support Directory
        try {
          final appSupportDir = await getApplicationSupportDirectory();
          logDir = Directory('${appSupportDir.path}/logs');
        } catch (e2) {
          // Final fallback: System temp directory
          final tempDir = await getTemporaryDirectory();
          logDir = Directory('${tempDir.path}/app_logs');
        }
      }

      print('📂 Log directory: ${logDir.path}');

      // Tạo thư mục logs nếu chưa có
      if (!await logDir.exists()) {
        await logDir.create(recursive: true);
        print('✅ Đã tạo thư mục logs tại: ${logDir.path}');
      }

      // Tạo file log với tên theo ngày
      final dateFormat = DateFormat('yyyy-MM-dd');
      final fileName = 'app_${dateFormat.format(DateTime.now())}.log';
      _logFile = File('${logDir.path}/$fileName');

      print('📝 Log file path: ${_logFile!.path}');

      // Tạo file nếu chưa có
      if (!await _logFile!.exists()) {
        await _logFile!.create();
      }

      // Ghi header log
      await _writeToFile('═══════════════════════════════════════════════');
      await _writeToFile('📝 Log started at ${DateTime.now()}');
      await _writeToFile('📂 Log file: ${_logFile!.path}');
      await _writeToFile('═══════════════════════════════════════════════\n');

      _isInitialized = true;
      print('✅ Logger initialized successfully');

      // Ghi các log đang chờ
      if (_pendingLogs.isNotEmpty) {
        print('📥 Writing ${_pendingLogs.length} pending logs...');
        for (final log in _pendingLogs) {
          await _writeToFile(log);
        }
        _pendingLogs.clear();
      }
    } catch (e, stackTrace) {
      print('❌ Không thể khởi tạo file log: $e');
      print('📚 Stack trace: $stackTrace');
      _isInitialized = false;
    }
  }

  /// Ghi log vào file
  Future<void> _writeToFile(String message) async {
    if (_logFile == null) {
      _pendingLogs.add(message);
      return;
    }

    try {
      if (!await _logFile!.exists()) {
        print('⚠️ Log file không tồn tại, tạo lại...');
        await _logFile!.create();
      }

      final timestamp = DateFormat('HH:mm:ss.SSS').format(DateTime.now());
      final logMessage = '[$timestamp] $message\n';

      await _logFile!.writeAsString(logMessage, mode: FileMode.append);
    } catch (e) {
      print('❌ Lỗi ghi log: $e');
      _pendingLogs.add(message);
    }
  }

  /// Ghi log (vào file hoặc pending queue)
  void _log(String message) {
    if (!_isEnabled) return;

    // Vẫn print ra console để debug
    print(message);

    // Ghi vào file hoặc thêm vào queue
    if (_isInitialized) {
      _writeToFile(message);
    } else {
      _pendingLogs.add(message);
    }
  }

  /// Xóa log cũ (giữ lại log của 7 ngày gần nhất)
  Future<void> clearOldLogs({int keepDays = 7}) async {
    try {
      if (_logFile == null) return;

      final logDir = _logFile!.parent;
      if (!await logDir.exists()) return;

      final files = logDir.listSync();
      final now = DateTime.now();

      for (final file in files) {
        if (file is File && file.path.endsWith('.log')) {
          final stat = await file.stat();
          final age = now.difference(stat.modified).inDays;

          if (age > keepDays) {
            await file.delete();
            _log('🗑️ Đã xóa log cũ: ${file.path}');
          }
        }
      }
    } catch (e) {
      _log('❌ Lỗi xóa log cũ: $e');
    }
  }

  /// Enable/Disable logging
  void setEnabled(bool enabled) {
    _isEnabled = enabled;
  }

  /// Lấy đường dẫn file log hiện tại
  String? get logFilePath => _logFile?.path;

  /// Log debug message
  void debug(String message, [String? tag]) {
    final tagPrefix = tag != null ? '[$tag] ' : '';
    _log('🐛 DEBUG: $tagPrefix$message');
  }

  /// Log info message
  void info(String message, [String? tag]) {
    final tagPrefix = tag != null ? '[$tag] ' : '';
    _log('ℹ️ INFO: $tagPrefix$message');
  }

  /// Log warning message
  void warning(String message, [String? tag]) {
    final tagPrefix = tag != null ? '[$tag] ' : '';
    _log('⚠️ WARNING: $tagPrefix$message');
  }

  /// Log error message
  void error(
    String message, [
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  ]) {
    final tagPrefix = tag != null ? '[$tag] ' : '';
    _log('❌ ERROR: $tagPrefix$message');
    if (error != null) {
      _log('   Error: $error');
    }
    if (stackTrace != null) {
      _log('   StackTrace: $stackTrace');
    }
  }

  /// Log success message
  void success(String message, [String? tag]) {
    final tagPrefix = tag != null ? '[$tag] ' : '';
    _log('✅ SUCCESS: $tagPrefix$message');
  }

  /// Log network request
  void logRequest(String method, String url, [Map<String, dynamic>? data]) {
    _log('📤 REQUEST: $method $url');
    if (data != null) {
      _log('   Data: $data');
    }
  }

  /// Log network response
  void logResponse(int statusCode, String url, [dynamic data]) {
    _log('📥 RESPONSE: $statusCode $url');
    if (data != null) {
      _log('   Data: $data');
    }
  }
}
