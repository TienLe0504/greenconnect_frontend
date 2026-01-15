// 📦 System Configuration Repository Interface

import 'package:green_connect/BLoCPattern/core/repositories/system_config/system_config_model.dart';

/// Callback để emit data (cache hoặc API)
typedef OnSystemConfigDataReceived =
    void Function({
      required SystemConfigResponse data,
      required bool isFromCache,
    });

abstract class SystemConfigRepository {
  /// Load chatbot prompt với SWR pattern (cache-first)
  ///
  /// Workflow:
  /// 1. Emit cache data ngay (nếu có)
  /// 2. Fetch API in background
  /// 3. Emit fresh data nếu khác cache
  Future<SystemConfigResponse> getChatbotPromptWithCacheFirst({
    required OnSystemConfigDataReceived onDataReceived,
  });

  /// Update chatbot prompt (PUT)
  Future<SystemConfigResponse> updateChatbotPrompt(
    SystemConfigUpdateRequest request,
  );

  /// Clear all cache
  Future<void> clearCache();

  /// Clear chatbot prompt cache specifically
  Future<void> clearChatbotPromptCache();
}
