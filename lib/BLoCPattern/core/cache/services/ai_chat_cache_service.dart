import '../cache_manager.dart';
import '../cache_policy.dart';
import 'package:green_connect/features/22_chat_with_ai/models/ai_message_model.dart';

/// 💬 AI Chat Cache Service
///
/// Quản lý cache cho:
/// - Messages trong session (phân trang)
/// - Danh sách sessions của user
/// - SessionId hiện tại
class AiChatCacheService {
  final CacheManager _cacheManager = CacheManager();

  // ============================================
  // SESSION MESSAGES CACHE
  // ============================================

  /// Cache key cho messages trong session
  /// Format: "ai_chat_messages_{sessionId}_page_{page}"
  String _messagesCacheKey(String sessionId, int page) =>
      'ai_chat_messages_${sessionId}_page_$page';

  /// Lưu messages của 1 page vào cache
  Future<void> cacheMessages({
    required String sessionId,
    required int page,
    required List<AiChatMessage> messages,
  }) async {
    final key = _messagesCacheKey(sessionId, page);
    final data = messages.map((m) => m.toJson()).toList();
    await _cacheManager.set(key, data, CachePolicy.messages);
  }

  /// Lấy messages từ cache
  List<AiChatMessage>? getCachedMessages({
    required String sessionId,
    required int page,
  }) {
    final key = _messagesCacheKey(sessionId, page);
    return _cacheManager.get<List<AiChatMessage>>(
      key,
      (data) =>
          (data as List).map((item) => AiChatMessage.fromJson(item)).toList(),
    );
  }

  /// Xóa cache messages của session
  Future<void> clearSessionMessages(String sessionId) async {
    await _cacheManager.deleteByPattern('ai_chat_messages_${sessionId}_');
  }

  // ============================================
  // SESSIONS LIST CACHE
  // ============================================

  /// Cache key cho danh sách sessions
  String _sessionsListKey(String userId) => 'ai_chat_sessions_$userId';

  /// Lưu danh sách sessions vào cache
  Future<void> cacheSessions({
    required String userId,
    required List<AiChatSession> sessions,
  }) async {
    final key = _sessionsListKey(userId);
    final data = sessions.map((s) => s.toJson()).toList();
    await _cacheManager.set(key, data, CachePolicy.conversations);
  }

  /// Lấy danh sách sessions từ cache
  List<AiChatSession>? getCachedSessions(String userId) {
    final key = _sessionsListKey(userId);
    return _cacheManager.get<List<AiChatSession>>(
      key,
      (data) =>
          (data as List).map((item) => AiChatSession.fromJson(item)).toList(),
    );
  }

  /// Xóa cache sessions
  Future<void> clearSessionsList(String userId) async {
    await _cacheManager.delete(_sessionsListKey(userId));
  }

  // ============================================
  // CURRENT SESSION ID
  // ============================================

  /// Cache key cho sessionId hiện tại
  String _currentSessionKey(String userId) => 'ai_chat_current_session_$userId';

  /// Lưu sessionId hiện tại
  Future<void> cacheCurrentSession({
    required String userId,
    required String sessionId,
  }) async {
    final key = _currentSessionKey(userId);
    await _cacheManager.set(key, sessionId, CachePolicy.session);
  }

  /// Lấy sessionId hiện tại
  String? getCurrentSession(String userId) {
    final key = _currentSessionKey(userId);
    return _cacheManager.get<String>(key, (data) => data as String);
  }

  /// Xóa sessionId hiện tại (khi bắt đầu chat mới)
  Future<void> clearCurrentSession(String userId) async {
    await _cacheManager.delete(_currentSessionKey(userId));
  }

  // ============================================
  // SESSION STATE (PAGE + METADATA)
  // ============================================

  /// Cache key cho state của session (currentPage, hasMore, etc.)
  String _sessionStateKey(String sessionId) => 'ai_chat_state_$sessionId';

  /// Lưu state của session
  Future<void> cacheSessionState({
    required String sessionId,
    required int currentPage,
    required bool hasMoreHistory,
  }) async {
    final key = _sessionStateKey(sessionId);
    final data = {
      'currentPage': currentPage,
      'hasMoreHistory': hasMoreHistory,
      'lastUpdated': DateTime.now().toIso8601String(),
    };
    await _cacheManager.set(key, data, CachePolicy.messages);
  }

  /// Lấy state của session từ cache
  Map<String, dynamic>? getSessionState(String sessionId) {
    final key = _sessionStateKey(sessionId);
    return _cacheManager.get<Map<String, dynamic>>(
      key,
      (data) => Map<String, dynamic>.from(data),
    );
  }

  /// Xóa state của session
  Future<void> clearSessionState(String sessionId) async {
    await _cacheManager.delete(_sessionStateKey(sessionId));
  }

  // ============================================
  // CLEAR ALL
  // ============================================

  /// Xóa toàn bộ cache AI chat của user
  Future<void> clearAll(String userId) async {
    await clearSessionsList(userId);
    await clearCurrentSession(userId);
    // Xóa tất cả messages của user
    await _cacheManager.deleteByPattern('ai_chat_messages_');
  }

  // ============================================
  // SAVED CHAT STATE (METADATA ONLY - NOT MESSAGES)
  // ============================================

  /// Cache key cho metadata state hiện tại (sessionId + currentPage + hasMore)
  /// Messages lưu riêng từng page với _messagesCacheKey()
  String _savedChatStateKey() => 'ai_chat_saved_state';

  /// Lưu metadata state hiện tại (KHÔNG lưu messages)
  /// Messages được lưu riêng từng page với cacheMessages()
  Future<void> saveChatState({
    required String sessionId,
    required int currentPage,
    required bool hasMoreHistory,
  }) async {
    final key = _savedChatStateKey();
    final data = {
      'sessionId': sessionId,
      'currentPage': currentPage,
      'hasMoreHistory': hasMoreHistory,
      'lastUpdated': DateTime.now().toIso8601String(),
    };
    await _cacheManager.set(key, data, CachePolicy.messages);
  }

  /// Lấy saved state metadata từ cache
  Map<String, dynamic>? getSavedChatState() {
    final key = _savedChatStateKey();
    return _cacheManager.get<Map<String, dynamic>>(
      key,
      (data) => Map<String, dynamic>.from(data),
    );
  }

  /// Xóa saved state
  Future<void> clearSavedState() async {
    await _cacheManager.delete(_savedChatStateKey());
  }

  /// Xóa toàn bộ cache AI chat (không cần userId)
  /// Sử dụng khi logout để đảm bảo xóa hết cache
  Future<void> clearAllCache() async {
    await _cacheManager.deleteByPattern('ai_chat_');
    print('🗑️ [AiChatCacheService] Cleared all AI chat cache');
  }
}
