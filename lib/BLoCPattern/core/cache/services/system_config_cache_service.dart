// 🗄️ System Configuration Cache Service - Quản lý cache cho chatbot prompt
//
// Singleton service để cache system configuration (chatbot prompt)
// Sử dụng CacheManager để lưu trữ persistent

import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';

class SystemConfigCacheService {
  // Singleton instance
  static final SystemConfigCacheService _instance =
      SystemConfigCacheService._internal();
  factory SystemConfigCacheService() => _instance;

  final CacheManager _cacheManager = CacheManager();

  SystemConfigCacheService._internal();

  // Cache keys
  static const String _keyChatbotPrompt = 'system_config_chatbot_prompt';

  /// Cache chatbot prompt data
  Future<void> cacheChatbotPrompt({required Map<String, dynamic> data}) async {
    await _cacheManager.set(_keyChatbotPrompt, data, CachePolicy.footer);
  }

  /// Get cached chatbot prompt data
  Map<String, dynamic>? getCachedChatbotPrompt() {
    return _cacheManager.get<Map<String, dynamic>>(
      _keyChatbotPrompt,
      (data) => data as Map<String, dynamic>,
    );
  }

  /// Clear all system config cache
  Future<void> clearSystemConfigCache() async {
    await _cacheManager.deleteByPattern('system_config_');
  }

  /// Clear chatbot prompt cache specifically
  Future<void> clearChatbotPromptCache() async {
    await _cacheManager.delete(_keyChatbotPrompt);
  }
}
