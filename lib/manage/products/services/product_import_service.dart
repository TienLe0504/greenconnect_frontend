import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:green_connect/BLoCPattern/core/api/api_client.dart';
import 'package:green_connect/BLoCPattern/core/api/api_response.dart';
import 'package:green_connect/manage/products/models/product_import_models.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html show File, FileReader;

/// Service xử lý import sản phẩm từ file Excel
class ProductImportService {
  final ApiClient _apiClient = ApiClient();

  /// Import sản phẩm từ file Excel
  ///
  /// [filePath] - Đường dẫn file Excel (for desktop/mobile)
  /// [webFile] - File object (for web)
  /// Returns: [ProductImportResultResponse] - Kết quả import
  Future<ApiResponse<ProductImportResultResponse>> importProductsFromExcel({
    String? filePath,
    html.File? webFile,
  }) async {
    try {
      print('[ProductImport] 📤 Bắt đầu upload file');

      // Tạo FormData với file
      final FormData formData;

      if (kIsWeb && webFile != null) {
        // Web: sử dụng html.File
        print('[ProductImport] Web mode - File: ${webFile.name}');
        formData = FormData.fromMap({
          'file': MultipartFile.fromBytes(
            await _readWebFile(webFile),
            filename: webFile.name,
          ),
        });
      } else if (filePath != null) {
        // Desktop/Mobile: sử dụng file path
        print('[ProductImport] Desktop mode - File: $filePath');
        formData = FormData.fromMap({
          'file': await MultipartFile.fromFile(
            filePath,
            filename: filePath.split('/').last,
          ),
        });
      } else {
        return ApiResponse.error(message: 'Không có file được chọn');
      }

      // Gọi API import
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/products/import',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
          // Timeout dài hơn cho upload file
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      print('[ProductImport] ✅ Response status: ${response.statusCode}');
      print('[ProductImport] Response data: ${response.data}');

      // Parse response
      if (response.statusCode == 200 && response.data != null) {
        final apiResponse = response.data!;

        // Check success field
        if (apiResponse['success'] == true || apiResponse['code'] == 1000) {
          final result = ProductImportResultResponse.fromJson(
            apiResponse['data'] as Map<String, dynamic>,
          );

          return ApiResponse.success(
            data: result,
            message: apiResponse['message'] as String? ?? 'Import thành công',
            statusCode: response.statusCode,
          );
        } else {
          return ApiResponse.error(
            message: apiResponse['message'] as String? ?? 'Import thất bại',
            statusCode: response.statusCode,
          );
        }
      } else {
        return ApiResponse.error(
          message: 'Phản hồi từ server không hợp lệ',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      print('[ProductImport] ❌ DioException: ${e.message}');

      if (e.response != null) {
        final errorData = e.response!.data;
        if (errorData is Map<String, dynamic>) {
          return ApiResponse.error(
            message: errorData['message'] as String? ?? 'Import thất bại',
            statusCode: e.response!.statusCode,
            errors: errorData,
          );
        }
      }

      return ApiResponse.error(
        message: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      print('[ProductImport] ❌ Exception: $e');
      return ApiResponse.error(message: 'Lỗi không xác định: ${e.toString()}');
    }
  }

  /// Đọc file từ web (html.File) thành bytes
  Future<List<int>> _readWebFile(html.File file) async {
    // ignore: avoid_web_libraries_in_flutter
    final reader = html.FileReader();
    reader.readAsArrayBuffer(file);

    await reader.onLoad.first;

    final result = reader.result;
    if (result != null) {
      return (result as List<dynamic>).cast<int>();
    }

    throw Exception('Không thể đọc file');
  }

  /// Lấy thông báo lỗi từ DioException
  String _getErrorMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Kết nối timeout - Vui lòng thử lại';
      case DioExceptionType.sendTimeout:
        return 'Upload file timeout - File quá lớn hoặc mạng chậm';
      case DioExceptionType.receiveTimeout:
        return 'Nhận phản hồi timeout - Vui lòng thử lại';
      case DioExceptionType.badResponse:
        return 'Lỗi từ server: ${error.response?.statusCode}';
      case DioExceptionType.cancel:
        return 'Yêu cầu đã bị hủy';
      default:
        return 'Lỗi kết nối mạng - Vui lòng kiểm tra kết nối';
    }
  }
}
