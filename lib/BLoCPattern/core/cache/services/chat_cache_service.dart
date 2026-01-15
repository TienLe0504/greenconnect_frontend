import 'dart:convert';
import '../cache_policy.dart';
import '../cache_manager.dart';

/// 💬 Chat Cache Service
///
/// Quản lý cache cho:
/// - Conversations list
/// - Messages của mỗi conversation
///
/// Sử dụng Hive thông qua CacheManager
class ChatCacheService {
  static const String _conversationsPrefix = 'chat_conversations_';
  static const String _messagesPrefix = 'chat_messages_';
  static const String _timestampSuffix = '_timestamp';

  final CacheManager _cacheManager = CacheManager();

  // Cache duration (10 minutes)
  static const Duration _cacheDuration = Duration(minutes: 10);

  /// 💾 Lưu conversations list vào cache
  Future<void> setConversations(
    Map<String, dynamic> params,
    Map<String, dynamic> data,
  ) async {
    final key = _generateKey(_conversationsPrefix, params);
    await _cacheManager.set(key, data, CachePolicy.conversations);

    // Lưu timestamp
    final timestampKey = '$key$_timestampSuffix';
    await _cacheManager.set(
      timestampKey,
      DateTime.now().millisecondsSinceEpoch,
      CachePolicy.conversations,
    );
  }

  /// 📖 Lấy conversations list từ cache
  Future<Map<String, dynamic>?> getConversations(
    Map<String, dynamic> params,
  ) async {
    final key = _generateKey(_conversationsPrefix, params);

    // Check if expired
    if (!_isValid(key)) {
      return null;
    }

    final cached = _cacheManager.get<Map<String, dynamic>>(
      key,
      (data) => data as Map<String, dynamic>,
    );
    return cached;
  }

  /// 💾 Lưu messages của conversation vào cache
  Future<void> setMessages(
    String conversationId,
    int page,
    Map<String, dynamic> data,
  ) async {
    final key = _generateKey(_messagesPrefix, {
      'conversationId': conversationId,
      'page': page,
    });
    await _cacheManager.set(key, data, CachePolicy.messages);

    // Lưu timestamp
    final timestampKey = '$key$_timestampSuffix';
    await _cacheManager.set(
      timestampKey,
      DateTime.now().millisecondsSinceEpoch,
      CachePolicy.messages,
    );
  }

  /// 📖 Lấy messages từ cache
  Future<Map<String, dynamic>?> getMessages(
    String conversationId,
    int page,
  ) async {
    final key = _generateKey(_messagesPrefix, {
      'conversationId': conversationId,
      'page': page,
    });

    // Check if expired
    if (!_isValid(key)) {
      return null;
    }

    final cached = _cacheManager.get<Map<String, dynamic>>(
      key,
      (data) => data as Map<String, dynamic>,
    );
    return cached;
  }

  /// ✅ Kiểm tra cache có hợp lệ không
  bool hasValidConversations(Map<String, dynamic> params) {
    final key = _generateKey(_conversationsPrefix, params);
    return _isValid(key);
  }

  /// ✅ Kiểm tra messages cache có hợp lệ không
  bool hasValidMessages(String conversationId, int page) {
    final key = _generateKey(_messagesPrefix, {
      'conversationId': conversationId,
      'page': page,
    });
    return _isValid(key);
  }

  /// 🔍 Kiểm tra cache có hợp lệ (chưa expire)
  bool _isValid(String key) {
    if (!_cacheManager.exists(key)) {
      return false;
    }

    final timestampKey = '$key$_timestampSuffix';
    final timestamp = _cacheManager.get<int>(
      timestampKey,
      (data) => data as int,
    );

    if (timestamp == null) {
      return false;
    }

    final cachedTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final difference = now.difference(cachedTime);

    return difference < _cacheDuration;
  }

  /// ⭐ Thêm tin nhắn mới vào cache của conversation
  ///
  /// Được gọi từ ConversationListCubit khi nhận tin nhắn mới
  /// (Để đảm bảo khi quay lại trang tin nhắn, có tin nhắn mới nhất)
  Future<void> addMessageToCache(
    String conversationId,
    Map<String, dynamic> messageJson,
  ) async {
    try {
      // Lấy cache hiện tại (page 0 - chứa tất cả tin nhắn đã sync)
      final existingCache = await getMessages(conversationId, 0);

      if (existingCache == null) {
        // Chưa có cache → tạo mới với tin nhắn này
        final newCacheData = {
          'messages': [messageJson],
          'totalMessages': 1,
          'hasMore': false,
        };
        await setMessages(conversationId, 0, newCacheData);
        print(
          '💾 [ChatCacheService] Created new cache for $conversationId with 1 message',
        );
        return;
      }

      // Đã có cache → thêm tin nhắn vào đầu list
      final List<dynamic> existingMessages = existingCache['messages'] ?? [];

      // Kiểm tra tin nhắn đã tồn tại chưa (dựa vào tempMessageId hoặc id)
      final tempMessageId = messageJson['tempMessageId'] ?? messageJson['id'];
      final alreadyExists = existingMessages.any((msg) {
        final msgTempId = msg['tempMessageId'] ?? msg['id'];
        return msgTempId == tempMessageId;
      });

      if (alreadyExists) {
        print('⏭️ [ChatCacheService] Message already in cache: $tempMessageId');
        return;
      }

      // Thêm tin nhắn mới vào ĐẦU list (tin mới nhất ở đầu)
      final updatedMessages = [messageJson, ...existingMessages];

      final updatedCacheData = {
        'messages': updatedMessages,
        'totalMessages': updatedMessages.length,
        'hasMore': existingCache['hasMore'] ?? false,
      };

      await setMessages(conversationId, 0, updatedCacheData);
      print(
        '💾 [ChatCacheService] Added message to cache for $conversationId. Total: ${updatedMessages.length}',
      );
    } catch (e) {
      print('❌ [ChatCacheService] Failed to add message to cache: $e');
    }
  }

  /// 🧹 Xóa cache conversations
  Future<void> clearConversations() async {
    await _cacheManager.deleteByPattern(_conversationsPrefix);
  }

  /// 🧹 Xóa cache messages của một conversation
  Future<void> clearMessagesForConversation(String conversationId) async {
    // Pattern: chat_messages_{"conversationId":"xxx",...
    await _cacheManager.deleteByPattern(
      '$_messagesPrefix{"conversationId":"$conversationId"',
    );
  }

  /// 🧹 Xóa tất cả cache
  Future<void> clearAll() async {
    await clearConversations();
    await _cacheManager.deleteByPattern(_messagesPrefix);
  }

  /// 🔑 Generate cache key từ params
  String _generateKey(String prefix, Map<String, dynamic> params) {
    final sortedKeys = params.keys.toList()..sort();
    final sortedParams = <String, dynamic>{};
    for (final key in sortedKeys) {
      sortedParams[key] = params[key];
    }
    final paramsString = jsonEncode(sortedParams);
    return '$prefix$paramsString';
  }
}
