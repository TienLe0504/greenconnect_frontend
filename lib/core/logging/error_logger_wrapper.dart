// lib/core/logging/error_logger_wrapper.dart
import 'package:flutter/material.dart';
import 'app_logger.dart';

/// Wrapper để tự động bắt và log các lỗi Flutter
class ErrorLoggerWrapper extends StatelessWidget {
  final Widget child;

  const ErrorLoggerWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Bắt các lỗi từ ErrorWidget
    ErrorWidget.builder = (FlutterErrorDetails details) {
      // Log lỗi
      try {
        AppLogger.instance.error(
          details.exception.toString(),
          stackTrace: details.stack,
          error: details.exception,
        );
      } catch (e) {
        // Nếu logger chưa init, in ra console
        debugPrint('ERROR: ${details.exception}');
      }

      // Trả về widget lỗi đẹp hơn
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 80),
                  const SizedBox(height: 16),
                  const Text(
                    'Oops! Something went wrong',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    details.exception.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Reload app
                    },
                    child: const Text('Reload'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    };

    return child;
  }
}

/// Mixin để log các lỗi trong StatefulWidget
mixin ErrorLoggingMixin<T extends StatefulWidget> on State<T> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _logIfError(() => super.didChangeDependencies());
  }

  void _logIfError(VoidCallback callback) {
    try {
      callback();
    } catch (e, stackTrace) {
      AppLogger.instance.error(
        'Error in ${T.toString()}: $e',
        stackTrace: stackTrace,
        error: e,
      );
      rethrow;
    }
  }
}
