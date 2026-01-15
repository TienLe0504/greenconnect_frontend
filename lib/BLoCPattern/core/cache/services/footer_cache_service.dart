// 🗄️ Footer Cache Service - Quản lý cache footer data
//
// Singleton service để cache footer sections và links
// Sử dụng CacheManager để lưu trữ persistent

import 'package:green_connect/BLoCPattern/core/cache/cache_manager.dart';
import 'package:green_connect/BLoCPattern/core/cache/cache_policy.dart';

class FooterCacheService {
  // Singleton instance
  static final FooterCacheService _instance = FooterCacheService._internal();
  factory FooterCacheService() => _instance;

  final CacheManager _cacheManager = CacheManager();

  FooterCacheService._internal();

  // Cache keys
  static const String _keyFooterAll = 'footer_all';
  static const String _keyFooterActive = 'footer_active';

  /// Cache footer data (all sections + links)
  Future<void> cacheFooterData({
    required Map<String, dynamic> data,
    bool activeOnly = false,
  }) async {
    final key = activeOnly ? _keyFooterActive : _keyFooterAll;
    await _cacheManager.set(key, data, CachePolicy.footer);
  }

  /// Get cached footer data
  Map<String, dynamic>? getCachedFooterData({bool activeOnly = false}) {
    final key = activeOnly ? _keyFooterActive : _keyFooterAll;
    return _cacheManager.get<Map<String, dynamic>>(
      key,
      (data) => data as Map<String, dynamic>,
    );
  }

  /// Clear all footer cache
  Future<void> clearFooterCache() async {
    await _cacheManager.deleteByPattern('footer_');
  }

  /// Clear specific footer cache
  Future<void> clearSpecificFooterCache({bool activeOnly = false}) async {
    final key = activeOnly ? _keyFooterActive : _keyFooterAll;
    await _cacheManager.delete(key);
  }
}
