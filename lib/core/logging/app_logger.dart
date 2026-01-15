import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import 'log_sink_io.dart' if (dart.library.html) 'log_sink_stub.dart';

/// Simple application logger. Writes logs to the console and to a file (native)
/// or memory (web stub).
class AppLogger {
  static AppLogger? _instance;
  final LogSink _sink;
  final DateFormat _fmt = DateFormat("yyyy-MM-dd HH:mm:ss.SSS");

  // Đếm số lần lỗi xuất hiện
  final Map<String, int> _errorCounts = {};
  final List<String> _errorHistory = [];

  AppLogger._(this._sink);

  static Future<void> init({String path = 'logs/app.log'}) async {
    if (_instance != null) return;
    final sink = LogSink(path);
    _instance = AppLogger._(sink);
    _instance!._log('INFO', 'AppLogger initialized');
  }

  static AppLogger get instance {
    if (_instance == null) throw StateError('AppLogger not initialized');
    return _instance!;
  }

  Future<void> _write(String line) async {
    try {
      await _sink.write(line);
    } catch (_) {
      // ignore
    }
  }

  void _log(String level, String message) {
    final ts = _fmt.format(DateTime.now());
    final line = '[$ts] [$level] $message';
    developer.log(line, name: 'green_connect');
    _write(line);
  }

  void info(String message) => _log('INFO', message);
  void warn(String message) => _log('WARN', message);

  void error(String message, {StackTrace? stackTrace, dynamic error}) {
    _log('ERROR', message);

    // Đếm lỗi
    final errorKey = _categorizeError(message);
    _errorCounts[errorKey] = (_errorCounts[errorKey] ?? 0) + 1;
    _errorHistory.add('$errorKey [${_errorCounts[errorKey]}x]');

    // Log stack trace nếu có
    if (stackTrace != null) {
      _log('STACK', stackTrace.toString());
    }

    // Mỗi 20 lỗi, in summary
    if (_errorHistory.length % 20 == 0) {
      printErrorSummary();
    }
  }

  /// Phân loại lỗi dựa trên message
  String _categorizeError(String message) {
    if (message.contains('Text layout not available')) {
      return 'TEXT_LAYOUT_ERROR';
    } else if (message.contains('mouse_tracker.dart')) {
      return 'MOUSE_TRACKER_ASSERTION';
    } else if (message.contains('object.dart')) {
      return 'OBJECT_RENDERING_ASSERTION';
    } else if (message.contains('Leading widget consumes')) {
      return 'LISTTILE_LEADING_WIDTH_ERROR';
    } else if (message.contains('box.dart')) {
      return 'BOX_RENDERING_ASSERTION';
    } else if (message.contains('sliver_multi_box_adaptor')) {
      return 'SLIVER_ADAPTOR_ASSERTION';
    } else if (message.contains('Unexpected null value')) {
      return 'NULL_VALUE_ERROR';
    } else if (message.contains('ProviderNotFoundException')) {
      return 'PROVIDER_NOT_FOUND';
    }
    return 'UNKNOWN_ERROR';
  }

  /// In tóm tắt các lỗi
  void printErrorSummary() {
    if (_errorCounts.isEmpty) {
      info('✅ No errors logged');
      return;
    }

    _log('INFO', '=' * 60);
    _log('INFO', '📊 ERROR SUMMARY');
    _log('INFO', 'Total unique errors: ${_errorCounts.length}');
    _log('INFO', 'Total error occurrences: ${_errorHistory.length}');
    _log('INFO', '=' * 60);

    // Sắp xếp theo số lần xuất hiện
    final sortedErrors = _errorCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (var entry in sortedErrors) {
      _log('INFO', '  [${entry.value}x] ${entry.key}');
    }

    _log('INFO', '=' * 60);
  }

  /// Export error summary to string
  String getErrorSummary() {
    if (_errorCounts.isEmpty) return 'No errors logged';

    final buffer = StringBuffer();
    buffer.writeln('ERROR SUMMARY - ${DateTime.now()}');
    buffer.writeln('=' * 60);
    buffer.writeln('Total unique errors: ${_errorCounts.length}');
    buffer.writeln('Total error occurrences: ${_errorHistory.length}');
    buffer.writeln('=' * 60);

    final sortedErrors = _errorCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (var entry in sortedErrors) {
      buffer.writeln('  [${entry.value}x] ${entry.key}');
    }

    return buffer.toString();
  }

  /// Lấy số lần lỗi xuất hiện
  int getErrorCount(String errorType) => _errorCounts[errorType] ?? 0;

  /// Xóa lịch sử lỗi
  void clearErrorHistory() {
    _errorCounts.clear();
    _errorHistory.clear();
    info('🧹 Error logs cleared');
  }

  Future<void> close() => _sink.close();
}
