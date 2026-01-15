import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../api/api_config.dart';

/// ☁️ Cloudinary Service
///
/// Service để upload hình ảnh/video lên Cloudinary
/// Support cả Web và Mobile
class CloudinaryService {
  static final CloudinaryService _instance = CloudinaryService._internal();
  factory CloudinaryService() => _instance;

  late final Dio _dio;

  CloudinaryService._internal() {
    _dio = Dio();
  }

  /// Upload image to Cloudinary (Support Web + Mobile)
  ///
  /// [filePath] - Đường dẫn file local (Mobile) hoặc XFile path (Web)
  /// [folder] - Thư mục trên Cloudinary (optional)
  ///
  /// Returns: Secure URL của image đã upload
  Future<String> uploadImage(String filePath, {String? folder}) async {
    try {
      print('☁️ Uploading image to Cloudinary...');

      late FormData formData;

      if (kIsWeb) {
        // ✅ WEB: Dùng bytes từ XFile
        print('[Cloudinary] 🕸️ Web mode - reading file as bytes...');

        // Trên web, filePath thực ra là blob URL hoặc data URL
        // Cần đọc file từ XFile đã được pick trước đó
        // Tuy nhiên, ta không thể truyền XFile vào đây được
        // Giải pháp: Thay đổi signature để nhận bytes thay vì path

        throw UnsupportedError(
          'Web upload requires using uploadImageFromBytes() instead. '
          'Please use XFile.readAsBytes() and pass bytes to uploadImageFromBytes().',
        );
      } else {
        // ✅ MOBILE: Dùng File
        print('[Cloudinary] 📱 Mobile mode - using File...');
        formData = FormData.fromMap({
          'file': await MultipartFile.fromFile(filePath),
          'upload_preset': ApiConfig.cloudinaryUploadPreset,
          'cloud_name': ApiConfig.cloudinaryCloudName,
          if (folder != null) 'folder': folder,
        });
      }

      final response = await _dio.post(
        ApiConfig.cloudinaryUploadUrl,
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      if (response.statusCode == 200) {
        final secureUrl = response.data['secure_url'] as String;
        print('✅ Image uploaded successfully: $secureUrl');
        return secureUrl;
      } else {
        throw Exception('Upload failed with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('❌ Cloudinary upload error: ${e.message}');
      throw Exception('Failed to upload image: ${e.message}');
    } catch (e) {
      print('❌ Unexpected error: $e');
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Upload image from bytes (Universal - Web + Mobile)
  ///
  /// [bytes] - Bytes của image/video
  /// [filename] - Tên file (với extension)
  /// [folder] - Thư mục trên Cloudinary (optional)
  ///
  /// Returns: Secure URL của image/video đã upload
  Future<String> uploadImageFromBytes(
    List<int> bytes, {
    required String filename,
    String? folder,
  }) async {
    try {
      // ✅ Detect nếu là video dựa trên extension
      final isVideo =
          filename.toLowerCase().endsWith('.mp4') ||
          filename.toLowerCase().endsWith('.mov') ||
          filename.toLowerCase().endsWith('.avi') ||
          filename.toLowerCase().endsWith('.webm');

      final uploadUrl = isVideo
          ? ApiConfig.cloudinaryUploadUrl.replaceAll('/image/', '/video/')
          : ApiConfig.cloudinaryUploadUrl;

      print(
        '☁️ Uploading ${isVideo ? "video" : "image"} from bytes to Cloudinary...',
      );
      print('[Cloudinary] File: $filename, Size: ${bytes.length} bytes');
      print('[Cloudinary] Upload URL: $uploadUrl');
      print('[Cloudinary] Upload Preset: ${ApiConfig.cloudinaryUploadPreset}');

      // ✅ UNSIGNED UPLOAD - Chỉ cần upload_preset và file
      // ⚠️ KHÔNG GỬI api_key, timestamp, signature
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: filename),
        'upload_preset': ApiConfig.cloudinaryUploadPreset,
        if (folder != null) 'folder': folder,
      });

      print('[Cloudinary] Sending unsigned request...');
      final response = await _dio.post(
        uploadUrl,
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
          validateStatus: (status) {
            print('[Cloudinary] Response status: $status');
            return status != null && status < 500;
          },
        ),
      );

      print('[Cloudinary] Response status code: ${response.statusCode}');
      print('[Cloudinary] Response data: ${response.data}');

      if (response.statusCode == 200) {
        final secureUrl = response.data['secure_url'] as String;
        print(
          '✅ ${isVideo ? "Video" : "Image"} uploaded successfully: $secureUrl',
        );
        return secureUrl;
      } else {
        print('❌ Upload failed with status ${response.statusCode}');
        print('❌ Error response: ${response.data}');
        throw Exception(
          'Upload failed with status: ${response.statusCode}. Response: ${response.data}',
        );
      }
    } on DioException catch (e) {
      print('❌ Cloudinary upload error: ${e.message}');
      print('❌ Error response: ${e.response?.data}');
      throw Exception(
        'Failed to upload: ${e.message}. Response: ${e.response?.data}',
      );
    } catch (e) {
      print('❌ Unexpected error: $e');
      throw Exception('Failed to upload: $e');
    }
  }

  /// Upload multiple images
  ///
  /// Returns: List of secure URLs
  Future<List<String>> uploadMultipleImages(
    List<String> filePaths, {
    String? folder,
  }) async {
    List<String> urls = [];

    for (var filePath in filePaths) {
      try {
        final url = await uploadImage(filePath, folder: folder);
        urls.add(url);
      } catch (e) {
        print('⚠️ Failed to upload $filePath: $e');
        // Continue with other files
      }
    }

    return urls;
  }

  /// 🎬 Upload video from bytes (for Web/Mobile)
  ///
  /// [bytes] - Video file bytes
  /// [filename] - Tên file (với extension)
  /// [folder] - Thư mục trên Cloudinary (optional)
  ///
  /// Returns: Secure URL của video đã upload
  Future<String> uploadVideoFromBytes(
    List<int> bytes, {
    required String filename,
    String? folder,
  }) async {
    try {
      print('🎬 Uploading video from bytes to Cloudinary...');
      print('[Cloudinary] File: $filename, Size: ${bytes.length} bytes');
      print('[Cloudinary] Upload URL: ${ApiConfig.cloudinaryVideoUploadUrl}');
      print('[Cloudinary] Upload Preset: ${ApiConfig.cloudinaryUploadPreset}');

      // ✅ UNSIGNED UPLOAD - Chỉ cần upload_preset và file
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: filename),
        'upload_preset': ApiConfig.cloudinaryUploadPreset,
        'resource_type': 'video',
        if (folder != null) 'folder': folder,
      });

      print('[Cloudinary] Sending unsigned video request...');
      final response = await _dio.post(
        ApiConfig.cloudinaryVideoUploadUrl,
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
          validateStatus: (status) {
            print('[Cloudinary] Video response status: $status');
            return status != null && status < 500;
          },
        ),
      );

      print('[Cloudinary] Video response status code: ${response.statusCode}');
      print('[Cloudinary] Video response data: ${response.data}');

      if (response.statusCode == 200) {
        final secureUrl = response.data['secure_url'] as String;
        print('✅ Video uploaded successfully: $secureUrl');
        return secureUrl;
      } else {
        print('❌ Video upload failed with status ${response.statusCode}');
        print('❌ Error response: ${response.data}');
        throw Exception(
          'Video upload failed with status: ${response.statusCode}. Response: ${response.data}',
        );
      }
    } on DioException catch (e) {
      print('❌ Cloudinary video upload error: ${e.message}');
      print('❌ Error response: ${e.response?.data}');
      throw Exception(
        'Failed to upload video: ${e.message}. Response: ${e.response?.data}',
      );
    } catch (e) {
      print('❌ Unexpected video upload error: $e');
      throw Exception('Failed to upload video: $e');
    }
  }

  /// Upload video to Cloudinary
  ///
  /// Similar to uploadImage but for video files
  Future<String> uploadVideo(String filePath, {String? folder}) async {
    try {
      print('🎬 Uploading video to Cloudinary...');

      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        'upload_preset': ApiConfig.cloudinaryUploadPreset,
        'cloud_name': ApiConfig.cloudinaryCloudName,
        'resource_type': 'video',
        if (folder != null) 'folder': folder,
      });

      final response = await _dio.post(
        ApiConfig.cloudinaryUploadUrl.replaceAll('/image/', '/video/'),
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      if (response.statusCode == 200) {
        final secureUrl = response.data['secure_url'] as String;
        print('✅ Video uploaded successfully: $secureUrl');
        return secureUrl;
      } else {
        throw Exception('Upload failed with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('❌ Cloudinary video upload error: ${e.message}');
      throw Exception('Failed to upload video: ${e.message}');
    } catch (e) {
      print('❌ Unexpected error: $e');
      throw Exception('Failed to upload video: $e');
    }
  }

  /// Delete image from Cloudinary
  ///
  /// [publicId] - Public ID của image trên Cloudinary
  Future<bool> deleteImage(String publicId) async {
    try {
      // Note: Deletion requires authentication (API key & secret)
      // This is typically done on backend for security
      print('🛡️ Delete image should be done on backend: $publicId');
      return false;
    } catch (e) {
      print('❌ Delete error: $e');
      return false;
    }
  }
}
