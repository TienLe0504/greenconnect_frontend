import 'package:flutter/foundation.dart' show kIsWeb;
import 'token_storage.dart';
import 'web_token_storage.dart';
import 'secure_token_storage.dart';

/// 🏭 Factory to create appropriate TokenStorage based on platform
class TokenStorageFactory {
  static TokenStorage create() {
    if (kIsWeb) {
      return WebTokenStorage();
    } else {
      // Mobile (iOS/Android)
      return SecureTokenStorage();
    }
  }
}
