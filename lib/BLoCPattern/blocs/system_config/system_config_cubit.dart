// 🤖 System Configuration Cubit - Quản lý state với SWR Pattern

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/system_config/system_config_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/system_config/system_config_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/system_config/system_config_model.dart';

class SystemConfigCubit extends Cubit<SystemConfigState> {
  final SystemConfigRepository _repository;

  SystemConfigCubit({required SystemConfigRepository repository})
    : _repository = repository,
      super(SystemConfigInitial());

  // ============================================
  // 📋 LOAD CHATBOT PROMPT WITH SWR PATTERN
  // ============================================

  /// Load chatbot prompt với SWR strategy
  ///
  /// Workflow:
  /// 1. Emit cache data ngay (SystemConfigLoaded với isFromCache=true)
  /// 2. Fetch API in background
  /// 3. Emit fresh data (SystemConfigLoaded với isFromCache=false)
  Future<void> loadChatbotPrompt() async {
    try {
      print('🤖 [SystemConfigCubit] loadChatbotPrompt');
      emit(SystemConfigLoading());

      await _repository.getChatbotPromptWithCacheFirst(
        onDataReceived: ({required data, required isFromCache}) {
          print(
            '🤖 [SystemConfigCubit] onDataReceived: isFromCache=$isFromCache',
          );
          emit(SystemConfigLoaded(config: data, isFromCache: isFromCache));
        },
      );
      print('🤖 [SystemConfigCubit] loadChatbotPrompt completed');
    } catch (e) {
      print('🤖 [SystemConfigCubit] loadChatbotPrompt error: $e');
      emit(SystemConfigError(e.toString()));
    }
  }

  // ============================================
  // 💾 UPDATE CHATBOT PROMPT
  // ============================================

  /// Update chatbot prompt
  ///
  /// [configValue]: Nội dung prompt mới
  Future<void> updateChatbotPrompt(String configValue) async {
    try {
      emit(SystemConfigUpdateLoading());

      final request = SystemConfigUpdateRequest(configValue: configValue);
      final response = await _repository.updateChatbotPrompt(request);

      emit(SystemConfigUpdateSuccess(response));

      // Reload sau khi update
      await loadChatbotPrompt();
    } catch (e) {
      emit(SystemConfigUpdateError(e.toString()));
    }
  }

  // ============================================
  // 🗑️ CACHE MANAGEMENT
  // ============================================

  /// Clear all cache (force refresh)
  Future<void> clearCache() async {
    await _repository.clearCache();
  }

  /// Clear chatbot prompt cache only
  Future<void> clearChatbotPromptCache() async {
    await _repository.clearChatbotPromptCache();
  }
}
