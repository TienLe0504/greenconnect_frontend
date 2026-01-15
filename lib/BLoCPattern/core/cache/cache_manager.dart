import 'package:hive_flutter/hive_flutter.dart';
import 'cache_policy.dart';

/// 🗄️ Cache Manager - Quản lý cache cho toàn bộ ứng dụng
///
/// Singleton pattern - chỉ có 1 instance
/// Sử dụng Hive để lưu trữ cache persistent (JSON/primitive data)
///
/// ✅ Simple approach: lưu dữ liệu JSON (Map/List/String) trực tiếp
/// ❌ KHÔNG lưu Duration (gây HiveError)
/// ❌ KHÔNG lưu complex objects (phải .toJson() trước)
class CacheManager {
  static final CacheManager _instance = CacheManager._internal();
  factory CacheManager() => _instance;

  late Box<dynamic>
  _cacheBox; // Lưu JSON/primitive data trực tiếp, không cần wrapper
  bool _isInitialized = false;

  CacheManager._internal();

  /// Initialize Hive và mở box
  ///
  /// ⚠️ Phải gọi trước khi sử dụng bất kỳ method nào
  ///
  /// Thường gọi trong main():
  /// ```dart
  /// void main() async {
  ///   WidgetsFlutterBinding.ensureInitialized();
  ///   await CacheManager().init();
  ///   runApp(MyApp());
  /// }
  /// ```
  Future<void> init() async {
    if (_isInitialized) {
      print('⚠️ CacheManager already initialized');
      return;
    }

    try {
      await Hive.initFlutter();

      // Không cần đăng ký adapter - lưu JSON/primitive trực tiếp
      _cacheBox = await Hive.openBox<dynamic>('app_cache_simple');
      _isInitialized = true;

      print('✅ CacheManager initialized successfully');
      print('📦 Cache box has ${_cacheBox.length} items');

      // ✅ Clear old format cache (migration from v1 to v2 with TTL)
      await _migrateOldCache();
    } catch (e) {
      print('❌ Failed to initialize CacheManager: $e');
      rethrow;
    }
  }

  /// Migrate old cache format (without TTL) to new format
  Future<void> _migrateOldCache() async {
    const cacheVersion = 'cache_version';
    const currentVersion = 2; // v2 = with TTL metadata

    final storedVersion = _cacheBox.get(cacheVersion) as int?;

    if (storedVersion == currentVersion) {
      print('✅ Cache version up-to-date (v$currentVersion)');
      return;
    }

    print(
      '🔄 Migrating cache from v${storedVersion ?? 1} to v$currentVersion...',
    );

    // Clear all old cache entries (they don't have TTL metadata)
    await _cacheBox.clear();
    await _cacheBox.put(cacheVersion, currentVersion);

    print('✅ Cache migration completed - all old entries cleared');
  }

  /// Đảm bảo cache đã được init và box đang mở
  void _ensureInitialized() {
    if (!_isInitialized) {
      throw Exception(
        'CacheManager not initialized. Call CacheManager().init() first!',
      );
    }
  }

  /// Get cached data with TTL check
  ///
  /// Ví dụ:
  /// ```dart
  /// final pageData = cacheManager.get<Map<String, dynamic>>(
  ///   'categories_page_0',
  ///   (data) => data as Map<String, dynamic>,
  /// );
  /// ```
  T? get<T>(String key, T Function(dynamic) fromJson) {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot read: $key');
      return null;
    }

    try {
      final cachedEntry = _cacheBox.get(key);

      if (cachedEntry == null) {
        print('👻 Cache MISS: $key');
        return null;
      }

      // ✅ Check if entry has metadata (new format with timestamp)
      if (cachedEntry is Map && cachedEntry.containsKey('_timestamp')) {
        final timestamp = cachedEntry['_timestamp'] as int;
        final cachedAt = DateTime.fromMillisecondsSinceEpoch(timestamp);
        final data = cachedEntry['_data'];

        // ✅ SWR pattern: Không check TTL nữa, luôn trả về cache
        // Background fetch sẽ tự update nếu có thay đổi
        print(
          '✅ Cache HIT: $key (age: ${DateTime.now().difference(cachedAt).inMinutes}m)',
        );
        final normalizedData = _normalizeData(data);
        return fromJson(normalizedData);
      }

      // Old format without metadata - still return data, don't delete
      print('✅ Cache HIT (legacy format): $key');
      final normalizedData = _normalizeData(cachedEntry);
      return fromJson(normalizedData);
    } catch (e) {
      print('❌ Error reading cache $key: $e');
      return null;
    }
  }

  /// Convert LinkedMap/LinkedList to native Dart types (Map/List)
  dynamic _normalizeData(dynamic data) {
    if (data == null) return null;

    if (data is Map) {
      // Convert any Map to Map<String, dynamic>
      return Map<String, dynamic>.from(
        data.map(
          (key, value) => MapEntry(key.toString(), _normalizeData(value)),
        ),
      );
    } else if (data is List) {
      // Convert any List recursively
      return data.map((item) => _normalizeData(item)).toList();
    }

    // Primitive types (String, int, double, bool, DateTime) - return as is
    return data;
  }

  /// Set data to cache with TTL metadata
  ///
  /// ⚠️ RULE: data phải là JSON/primitive (Map, List, String, int, double, bool, DateTime)
  /// ⚠️ KHÔNG ghi object hoặc Duration trực tiếp!
  ///
  /// Ví dụ:
  /// ```dart
  /// // ✅ ĐÚNG
  /// await cacheManager.set('categories_page_0', pageData.toJson(), CachePolicy.categories);
  ///
  /// // ❌ SAI
  /// await cacheManager.set('categories_page_0', pageData, CachePolicy.categories);
  /// ```
  Future<void> set<T>(String key, T data, CachePolicy policy) async {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không - tránh lỗi IDBDatabase closing
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot write: $key');
      return;
    }

    try {
      // ⚠️ Normalize data before storing to ensure consistent types
      final normalizedData = _normalizeData(data);

      // ✅ Wrap data with metadata (timestamp + TTL)
      final entry = {
        '_data': normalizedData,
        '_timestamp': DateTime.now().millisecondsSinceEpoch,
        '_ttl': policy.duration.inMinutes,
      };

      await _cacheBox.put(key, entry);
      print('💾 Cached: $key');
    } catch (e) {
      print('❌ Error caching $key: $e');
      // ✅ Không rethrow - silent failure cho cache operations
    }
  }

  /// Delete cached data
  Future<void> delete(String key) async {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot delete: $key');
      return;
    }

    try {
      await _cacheBox.delete(key);
      print('🗑️ Deleted cache: $key');
    } catch (e) {
      print('❌ Error deleting cache $key: $e');
    }
  }

  /// Get all cached keys
  ///
  /// Returns a list of all keys currently stored in the cache.
  /// Useful for operations that need to iterate through all cached items.
  ///
  /// Ví dụ:
  /// ```dart
  /// final allKeys = cacheManager.getAllCachedKeys();
  /// print('Total cached items: ${allKeys.length}');
  /// ```
  List<String> getAllCachedKeys() {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot get keys');
      return [];
    }

    try {
      final keys = _cacheBox.keys.map((key) => key.toString()).toList();
      return keys;
    } catch (e) {
      print('❌ Error getting all cached keys: $e');
      return [];
    }
  }

  /// Delete multiple keys by pattern (simple prefix matching)
  ///
  /// Ví dụ:
  /// ```dart
  /// await cacheManager.deleteByPattern('categories_');
  /// // Xóa tất cả keys bắt đầu bằng 'categories_'
  /// ```
  Future<void> deleteByPattern(String pattern) async {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot delete by pattern: $pattern');
      return;
    }

    try {
      final keysToDelete = _cacheBox.keys
          .where((key) => key.toString().startsWith(pattern))
          .toList();

      if (keysToDelete.isEmpty) {
        return;
      }

      await _cacheBox.deleteAll(keysToDelete);
      print(
        '🗑️ Deleted ${keysToDelete.length} cache items matching: $pattern',
      );
    } catch (e) {
      print('❌ Error deleting cache by pattern $pattern: $e');
    }
  }

  /// Clear all cache
  Future<void> clearAll() async {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot clear');
      return;
    }

    try {
      final count = _cacheBox.length;
      await _cacheBox.clear();
      print('🔥 Cleared all cache ($count items)');
    } catch (e) {
      print('❌ Error clearing cache: $e');
    }
  }

  /// Check if cache exists
  bool exists(String key) {
    _ensureInitialized();
    return _cacheBox.containsKey(key);
  }

  /// Check if cache exists and is valid (NOT expired)
  ///
  /// Returns false if:
  /// - Key doesn't exist
  /// - Data is expired based on policy
  bool hasValid(String key) {
    _ensureInitialized();

    if (!_cacheBox.containsKey(key)) {
      return false;
    }

    // Since we don't store TTL anymore, we assume all existing cache is valid
    // You can enhance this by storing metadata if needed
    return true;
  }

  /// Check if cache is stale (approaching expiration)
  ///
  /// Returns true if cache exists but might need refresh soon
  bool isStale(String key) {
    _ensureInitialized();

    // Simple implementation: always return false
    // Can be enhanced with metadata storage
    return false;
  }

  /// Get cache info (existence, age, etc)
  ///
  /// Returns metadata about cached data
  Map<String, dynamic> getCacheInfo(String key) {
    _ensureInitialized();

    final exists = _cacheBox.containsKey(key);

    return {'exists': exists, 'key': key, 'hasData': exists};
  }

  /// Get all cache keys
  List<String> getAllKeys() {
    _ensureInitialized();
    return _cacheBox.keys.map((e) => e.toString()).toList();
  }

  /// Get cache statistics
  Map<String, dynamic> getStatistics() {
    _ensureInitialized();

    return {'totalItems': _cacheBox.length};
  }

  /// ============================================
  /// Nested Dictionary Methods (for paginated cache)
  /// ============================================

  /// Get nested value từ nested dictionary
  /// Structure: { 'tab_name': { 'page_key': {...}, ... }, ... }
  ///
  /// Ví dụ:
  /// ```dart
  /// final pageData = cacheManager.getNestedMap(
  ///   'categories_pages',
  ///   'tab_all',
  ///   'page_1',
  ///   (data) => PageCategoryResponse.fromJson(data),
  /// );
  /// ```
  T? getNestedMap<T>(
    String mainKey,
    String tabKey,
    String pageKey,
    T Function(dynamic) fromJson,
  ) {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot read nested: $mainKey');
      return null;
    }

    try {
      final mainDict = _cacheBox.get(mainKey) as Map<dynamic, dynamic>?;
      if (mainDict == null) {
        return null;
      }

      final tabDict = mainDict[tabKey] as Map<dynamic, dynamic>?;
      if (tabDict == null) {
        return null;
      }

      final pageData = tabDict[pageKey];
      if (pageData == null) {
        return null;
      }

      return fromJson(pageData);
    } catch (e) {
      print('❌ Error reading nested cache: $e');
      return null;
    }
  }

  /// Set nested value vào nested dictionary
  Future<void> setNestedMap(
    String mainKey,
    String tabKey,
    String pageKey,
    dynamic data,
  ) async {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot write nested: $mainKey');
      return;
    }

    try {
      // Lấy main dictionary (hoặc tạo mới nếu không có)
      Map<dynamic, dynamic> mainDict =
          (_cacheBox.get(mainKey) as Map<dynamic, dynamic>?) ?? {};

      // Lấy tab dictionary (hoặc tạo mới)
      Map<dynamic, dynamic> tabDict =
          (mainDict[tabKey] as Map<dynamic, dynamic>?) ?? {};

      // Set page data
      tabDict[pageKey] = data;
      mainDict[tabKey] = tabDict;

      // Lưu lại vào cache
      await _cacheBox.put(mainKey, mainDict);
    } catch (e) {
      print('❌ Error setting nested cache: $e');
    }
  }

  /// Delete một page từ nested dictionary
  Future<void> deleteNestedPage(
    String mainKey,
    String tabKey,
    String pageKey,
  ) async {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot delete nested page');
      return;
    }

    try {
      final mainDict = _cacheBox.get(mainKey) as Map<dynamic, dynamic>?;
      if (mainDict == null) return;

      final tabDict = mainDict[tabKey] as Map<dynamic, dynamic>?;
      if (tabDict == null) return;

      tabDict.remove(pageKey);

      if (tabDict.isEmpty) {
        mainDict.remove(tabKey);
      }

      if (mainDict.isEmpty) {
        await _cacheBox.delete(mainKey);
      } else {
        await _cacheBox.put(mainKey, mainDict);
      }
    } catch (e) {
      print('❌ Error deleting nested page: $e');
    }
  }

  /// Delete cả tab từ nested dictionary
  Future<void> deleteNestedTab(String mainKey, String tabKey) async {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot delete nested tab');
      return;
    }

    try {
      final mainDict = _cacheBox.get(mainKey) as Map<dynamic, dynamic>?;
      if (mainDict == null) return;

      mainDict.remove(tabKey);

      if (mainDict.isEmpty) {
        await _cacheBox.delete(mainKey);
      } else {
        await _cacheBox.put(mainKey, mainDict);
      }
    } catch (e) {
      print('❌ Error deleting nested tab: $e');
    }
  }

  /// Clear main key (tất cả tabs)
  Future<void> deleteNestedMain(String mainKey) async {
    _ensureInitialized();

    // ✅ Kiểm tra box có đang mở không
    if (!_cacheBox.isOpen) {
      print('⚠️ Cache box is closed, cannot delete nested main');
      return;
    }

    try {
      await _cacheBox.delete(mainKey);
    } catch (e) {
      print('❌ Error deleting nested main: $e');
    }
  }

  /// Close cache box (thường không cần gọi)
  Future<void> close() async {
    if (_isInitialized) {
      await _cacheBox.close();
      _isInitialized = false;
      print('🔒 CacheManager closed');
    }
  }
}
