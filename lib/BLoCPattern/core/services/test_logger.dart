import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';

/// 🧪 Test Logger Service
void testLogger() async {
  final logger = LoggerService();

  print('\n═════════════════════════════════════════');
  print('🧪 Testing Logger Service');
  print('═════════════════════════════════════════\n');

  // Chờ logger khởi tạo xong
  await Future.delayed(Duration(milliseconds: 500));

  // Kiểm tra đường dẫn log file
  print('📝 Log file path: ${logger.logFilePath}');

  // Test các loại log
  logger.debug('Test debug message', 'TEST');
  logger.info('Test info message', 'TEST');
  logger.warning('Test warning message', 'TEST');
  logger.success('Test success message', 'TEST');
  logger.error('Test error message', null, null, 'TEST');

  // Log request/response
  logger.logRequest('POST', '/api/login', {'email': 'test@example.com'});
  logger.logResponse(200, '/api/login', {'code': 1000, 'message': 'Success'});

  print('\n✅ Test completed! Log file should be updated.');
  print('📂 Check log file at: ${logger.logFilePath}');
}
