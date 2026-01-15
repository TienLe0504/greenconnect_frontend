import 'dart:io';
import 'dart:typed_data';
import 'package:hive/hive.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:green_connect/BLoCPattern/core/services/cloudinary_service.dart';

/// 🖼️ Service quản lý cache ảnh từ Cloudinary
///
/// Features:
/// - Cache ảnh đã upload để tránh upload trùng
/// - Cache ảnh đã tải về từ Cloudinary
/// - Kiểm tra file local trước khi upload
/// - Hỗ trợ cả Web và Mobile
class ImageCacheService {
  static const String _cacheBoxName = 'image_cache';
  static const String _uploadHistoryKey = 'upload_history';

  Box? _cacheBox;
  final CloudinaryService _cloudinaryService = CloudinaryService();

  /// Initialize cache box
  Future<void> init() async {
    if (_cacheBox == null || !_cacheBox!.isOpen) {
      _cacheBox = await Hive.openBox(_cacheBoxName);
      print('[ImageCache] ✅ Cache box opened');
    }
  }

  /// Đảm bảo cache box đã được init
  Future<void> _ensureInitialized() async {
    if (_cacheBox == null || !_cacheBox!.isOpen) {
      await init();
    }
  }

  /// 📤 Upload ảnh lên Cloudinary với cache check
  ///
  /// Flow:
  /// 1. Tính hash của file ảnh
  /// 2. Check xem file hash này đã upload chưa
  /// 3. Nếu chưa → Upload lên Cloudinary → Lưu mapping hash -> url
  /// 4. Nếu rồi → Trả về URL từ cache
  ///
  /// Returns: Cloudinary URL
  Future<String> uploadImageWithCache({
    required String filePath,
    String folder = 'green_connect',
  }) async {
    await _ensureInitialized();

    try {
      print('[ImageCache] 📤 Uploading image: $filePath');

      // 1️⃣ Tính hash của file
      final fileHash = await _calculateFileHash(filePath);
      print('[ImageCache] 🔑 File hash: $fileHash');

      // 2️⃣ Check upload history
      final uploadHistory = _getUploadHistory();
      if (uploadHistory.containsKey(fileHash)) {
        final cachedUrl = uploadHistory[fileHash] as String;
        print('[ImageCache] ✅ Found cached upload URL: $cachedUrl');
        return cachedUrl;
      }

      // 3️⃣ Upload to Cloudinary (Universal - Web + Mobile)
      print('[ImageCache] ☁️ Uploading to Cloudinary...');

      late String cloudinaryUrl;

      if (kIsWeb) {
        // ✅ WEB: Read bytes and use uploadImageFromBytes
        print('[ImageCache] 🌐 Web mode - reading file bytes for upload...');
        // Note: filePath trên web là blob URL, không thể đọc trực tiếp
        // Cần đọc từ XFile trước khi gọi service này
        throw UnsupportedError(
          'Web upload requires passing bytes. '
          'Use uploadImageFromBytesWithCache() instead.',
        );
      } else {
        // ✅ MOBILE: Đọc file và upload
        print('[ImageCache] 📱 Mobile mode - reading file...');
        final file = File(filePath);
        final bytes = await file.readAsBytes();
        final filename = filePath.split('/').last;

        cloudinaryUrl = await _cloudinaryService.uploadImageFromBytes(
          bytes,
          filename: filename,
          folder: folder,
        );
      }

      print('[ImageCache] ✅ Upload success: $cloudinaryUrl');

      // 4️⃣ Save to upload history
      uploadHistory[fileHash] = cloudinaryUrl;
      await _saveUploadHistory(uploadHistory);
      print('[ImageCache] 💾 Saved to upload history');

      return cloudinaryUrl;
    } catch (e) {
      print('[ImageCache] ❌ Upload error: $e');
      rethrow;
    }
  }

  /// 📤 Upload ảnh từ bytes lên Cloudinary với cache check (Universal)
  ///
  /// Dùng cho cả Web và Mobile
  ///
  /// Returns: Cloudinary URL
  Future<String> uploadImageFromBytesWithCache({
    required List<int> bytes,
    required String filename,
    String folder = 'green_connect',
  }) async {
    await _ensureInitialized();

    try {
      print('[ImageCache] 📤 Uploading image from bytes: $filename');

      // 1️⃣ Tính hash của file bytes
      final fileHash = md5.convert(bytes).toString();
      print('[ImageCache] 🔑 File hash: $fileHash');

      // 2️⃣ Check upload history
      final uploadHistory = _getUploadHistory();
      if (uploadHistory.containsKey(fileHash)) {
        final cachedUrl = uploadHistory[fileHash] as String;
        print('[ImageCache] ✅ Found cached upload URL: $cachedUrl');
        return cachedUrl;
      }

      // 3️⃣ Upload to Cloudinary
      print('[ImageCache] ☁️ Uploading to Cloudinary...');
      final cloudinaryUrl = await _cloudinaryService.uploadImageFromBytes(
        bytes,
        filename: filename,
        folder: folder,
      );
      print('[ImageCache] ✅ Upload success: $cloudinaryUrl');

      // 4️⃣ Save to upload history
      uploadHistory[fileHash] = cloudinaryUrl;
      await _saveUploadHistory(uploadHistory);
      print('[ImageCache] 💾 Saved to upload history');

      return cloudinaryUrl;
    } catch (e) {
      print('[ImageCache] ❌ Upload error: $e');
      rethrow;
    }
  }

  /// 📥️ Lấy ảnh từ cache hoặc tải về từ Cloudinary
  ///
  /// Flow:
  /// 1. Check cache local theo URL
  /// 2. Nếu có → Trả về bytes từ cache
  /// 3. Nếu không → Download từ Cloudinary → Cache → Trả về
  ///
  /// Returns: Image bytes (Uint8List)
  Future<Uint8List?> getImageBytes(String imageUrl) async {
    await _ensureInitialized();

    try {
      // 1️⃣ Check cache TRƯỚC
      final cacheKey = _generateCacheKey(imageUrl);
      print('[ImageCache] 🔍 Checking cache for key: $cacheKey');
      print('[ImageCache] 🔗 URL: $imageUrl');

      final cachedBytes = _cacheBox!.get(cacheKey);

      if (cachedBytes != null) {
        print(
          '[ImageCache] 📦 Found cached data, type: ${cachedBytes.runtimeType}',
        );

        // ✅ Cache HIT - convert và return ngay
        if (cachedBytes is Uint8List) {
          print(
            '[ImageCache] ✅ Cache HIT (Uint8List) - ${cachedBytes.length} bytes - KHÔNG CẦN DOWNLOAD',
          );
          return cachedBytes;
        } else if (cachedBytes is List<int>) {
          final bytes = Uint8List.fromList(cachedBytes);
          print(
            '[ImageCache] ✅ Cache HIT (List<int>) - ${bytes.length} bytes - KHÔNG CẦN DOWNLOAD',
          );
          return bytes;
        } else {
          // Invalid cache data - xóa và download lại
          print(
            '[ImageCache] ⚠️ Invalid cache data type: ${cachedBytes.runtimeType}',
          );
          await _cacheBox!.delete(cacheKey);
        }
      } else {
        print('[ImageCache] ❌ Cache MISS - no data found');
      }

      // 2️⃣ Cache MISS hoặc invalid - MỚI download from Cloudinary
      print('[ImageCache] ☁️ Downloading from Cloudinary: $imageUrl');
      final response = await http.get(Uri.parse(imageUrl));

      if (response.statusCode == 200) {
        // <-- Đã sửa lỗi 00 thành 200
        final bytes = response.bodyBytes;
        print(
          '[ImageCache] ✅ Downloaded ${bytes.length} bytes from Cloudinary',
        );

        // 3️⃣ Save to cache cho lần sau
        await _cacheBox!.put(cacheKey, bytes);
        print('[ImageCache] 💾 Saved to cache with key: $cacheKey');

        return bytes;
      } else {
        print('[ImageCache] ❌ Download failed - HTTP ${response.statusCode}');
        return null;
      }
    } catch (e, stackTrace) {
      print('[ImageCache] ❌ Error getting image: $e');
      print('[ImageCache] Stack trace: $stackTrace');
      return null;
    }
  }

  /// 🔥 Pre-warm cache: Download nhiều ảnh cùng lúc (background)
  ///
  /// Dùng để tải trước tất cả ảnh trong list categories
  /// để user không phải đợi khi scroll/switch tab
  Future<void> prewarmCache(List<String> imageUrls) async {
    if (imageUrls.isEmpty) return;

    print('[ImageCache] 🔥 Pre-warming cache for ${imageUrls.length} images');

    // Download song song (không chờ)
    final futures = imageUrls.map((url) async {
      try {
        await getImageBytes(url);
      } catch (e) {
        print('[ImageCache] ⚠️ Failed to prewarm: $url');
      }
    });

    await Future.wait(futures);
    print('[ImageCache] ✅ Pre-warm completed');
  }

  /// 🗑️ Clear image cache
  Future<void> clearImageCache() async {
    await _ensureInitialized();

    // Clear tất cả keys trừ upload_history
    final keysToDelete = _cacheBox!.keys
        .where((key) => key != _uploadHistoryKey)
        .toList();
    for (final key in keysToDelete) {
      await _cacheBox!.delete(key);
    }
    print('[ImageCache] 🗑️ Cleared ${keysToDelete.length} cached images');
  }

  /// 🗑️ Clear upload history
  Future<void> clearUploadHistory() async {
    await _ensureInitialized();
    await _cacheBox!.delete(_uploadHistoryKey);
    print('[ImageCache] 🗑️ Cleared upload history');
  }

  /// 📊 Get cache stats
  Map<String, dynamic> getCacheStats() {
    if (_cacheBox == null || !_cacheBox!.isOpen) {
      return {'error': 'Cache not initialized'};
    }

    final totalKeys = _cacheBox!.length;
    final uploadHistory = _getUploadHistory();
    final cachedImages =
        totalKeys -
        (uploadHistory.isNotEmpty ? 1 : 0); // Trừ upload_history key nếu có

    return {
      'total_cached_images': cachedImages,
      'upload_history_count': uploadHistory.length,
      'cache_box_keys': totalKeys,
    };
  }

  // ============================================
  // Private Helper Methods
  // ============================================

  /// Tính hash của file (MD5)
  Future<String> _calculateFileHash(String filePath) async {
    try {
      if (kIsWeb) {
        // Web: Use file path as hash (cannot read file bytes in web)
        return md5.convert(utf8.encode(filePath)).toString();
      } else {
        // Mobile: Read file and calculate hash
        final file = File(filePath);
        final bytes = await file.readAsBytes();
        return md5.convert(bytes).toString();
      }
    } catch (e) {
      print('[ImageCache] Error calculating hash: $e');
      // Fallback: Use file path
      return md5.convert(utf8.encode(filePath)).toString();
    }
  }

  /// Generate cache key từ URL
  String _generateCacheKey(String url) {
    return 'img_${md5.convert(utf8.encode(url)).toString()}';
  }

  /// Get upload history từ cache
  Map<String, dynamic> _getUploadHistory() {
    final history = _cacheBox!.get(_uploadHistoryKey);
    if (history is Map) {
      return Map<String, dynamic>.from(history);
    }
    return {};
  }

  /// Save upload history vào cache
  Future<void> _saveUploadHistory(Map<String, dynamic> history) async {
    await _cacheBox!.put(_uploadHistoryKey, history);
  }
}
