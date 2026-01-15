/// 🌐 WEB IMPLEMENTATION: Listen for background messages from Service Worker
///
/// File này được import trên web platform.
/// Sử dụng dart:html để listen custom events từ index.html.

import 'dart:html' as html;
import 'dart:convert';

/// Register listener cho web background messages
void registerWebBackgroundMessageListener(
  Function(Map<String, dynamic>) callback,
) {
  print('');
  print('🌐 ═══════════════════════════════════════════════════════════');
  print('🌐 [WebEventListener] Registering fcm-background-message listener...');
  print('🌐 ═══════════════════════════════════════════════════════════');
  print('');

  html.window.addEventListener('fcm-background-message', (event) {
    try {
      final customEvent = event as html.CustomEvent;
      final detail = customEvent.detail;

      print('');
      print('📥 ═══════════════════════════════════════════════════════════');
      print('📥 [WebEventListener] RECEIVED BACKGROUND MESSAGE!');
      print('📥 [WebEventListener] Detail type: ${detail?.runtimeType}');
      print('📥 [WebEventListener] Detail: $detail');
      print('📥 ═══════════════════════════════════════════════════════════');
      print('');

      // Parse payload từ detail
      Map<String, dynamic> payload = {};
      if (detail != null) {
        if (detail is Map) {
          // JavaScript object được convert thành Map
          payload = _convertJsMapToMap(detail);
        } else if (detail is String) {
          payload = jsonDecode(detail) as Map<String, dynamic>;
        }
      }

      print('📥 [WebEventListener] Parsed payload: $payload');

      // Gọi callback
      callback(payload);

      print('✅ [WebEventListener] Callback invoked successfully!');
    } catch (e, stackTrace) {
      print('❌ [WebEventListener] Error processing event: $e');
      print('❌ [WebEventListener] StackTrace: $stackTrace');
    }
  });

  print('✅ [WebEventListener] Listener registered successfully!');
}

/// Helper để convert JavaScript Map sang Dart Map (recursive)
Map<String, dynamic> _convertJsMapToMap(dynamic jsObject) {
  if (jsObject == null) return {};

  if (jsObject is Map) {
    final result = <String, dynamic>{};
    jsObject.forEach((key, value) {
      if (value is Map) {
        result[key.toString()] = _convertJsMapToMap(value);
      } else {
        result[key.toString()] = value;
      }
    });
    return result;
  }

  return {};
}
