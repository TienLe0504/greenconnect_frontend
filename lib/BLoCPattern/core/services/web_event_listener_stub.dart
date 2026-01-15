/// 📱 MOBILE STUB: Không làm gì cả
///
/// File này được import trên mobile platforms.
/// Tất cả functions đều là no-op vì mobile không có dart:html.

/// Register listener cho web background messages (NO-OP on mobile)
void registerWebBackgroundMessageListener(
  Function(Map<String, dynamic>) callback,
) {
  // NO-OP on mobile platforms
  print('📱 [WebEventListener] Skipping web listener on mobile platform');
}
