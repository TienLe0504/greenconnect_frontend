import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart'
    hide Column, Row, Border, Stack;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;

import 'package:green_connect/BLoCPattern/core/cache/services/image_cache.dart';
import 'package:green_connect/manage/common/admin_colors.dart';

/// Model lưu thông tin ảnh đang chọn (chưa upload)
class SelectedImage {
  final XFile file;
  final String id; // Unique ID để xóa
  final Uint8List? bytes; // Cache bytes để hiển thị thumbnail

  SelectedImage({required this.file, required this.id, this.bytes});
}

/// Model lưu thông tin ảnh đã upload
class ImageUploadResult {
  final String fileName;
  final String url;
  final bool success;
  final String? errorMessage;

  ImageUploadResult({
    required this.fileName,
    required this.url,
    required this.success,
    this.errorMessage,
  });
}

/// Dialog cho phép upload hàng loạt ảnh lên Cloudinary và xuất file Excel đối chiếu
class BulkImageUploadDialog extends StatefulWidget {
  const BulkImageUploadDialog({super.key});

  @override
  State<BulkImageUploadDialog> createState() => _BulkImageUploadDialogState();
}

class _BulkImageUploadDialogState extends State<BulkImageUploadDialog> {
  final ImageCacheService _imageCacheService = ImageCacheService();
  final ImagePicker _picker =
      ImagePicker(); // 🔧 Dùng ImagePicker như product_add.dart

  // State
  List<ImageUploadResult> _uploadResults = []; // Lịch sử upload (giữ lại)
  List<SelectedImage> _selectedImages = []; // Ảnh đang chọn (chưa upload)
  bool _isUploading = false;
  int _currentUploadIndex = 0;
  int _totalFiles = 0;

  // Unique ID counter
  int _imageIdCounter = 0;

  // ScrollController cho thumbnails
  final ScrollController _thumbnailScrollController = ScrollController();

  @override
  void dispose() {
    _thumbnailScrollController.dispose();
    super.dispose();
  }

  /// Bước 1: Chọn nhiều ảnh từ máy tính (dùng ImagePicker như product_add.dart)
  Future<void> _pickImages() async {
    try {
      print('[BulkUpload] 🖼️ Opening ImagePicker...');

      // 🔧 Dùng ImagePicker.pickMultiImage() - hoạt động tốt trên Web
      final List<XFile> pickedFiles = await _picker.pickMultiImage();

      print('[BulkUpload] 📷 Picked ${pickedFiles.length} files');

      if (pickedFiles.isEmpty) {
        print('[BulkUpload] ⚠️ No files selected');
        return;
      }

      // Đọc bytes từ mỗi file để hiển thị thumbnail
      final List<SelectedImage> newImages = [];
      for (final xfile in pickedFiles) {
        try {
          final bytes = await xfile.readAsBytes();
          _imageIdCounter++;
          print(
            '[BulkUpload] ✅ Read file: ${xfile.name}, bytes: ${bytes.length}',
          );
          newImages.add(
            SelectedImage(
              file: xfile,
              id: 'img_$_imageIdCounter',
              bytes: bytes,
            ),
          );
        } catch (e) {
          print('[BulkUpload] ❌ Error reading file ${xfile.name}: $e');
        }
      }

      if (newImages.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(newImages);
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✅ Đã chọn ${newImages.length} ảnh. Tổng: ${_selectedImages.length} ảnh.',
              ),
              backgroundColor: Colors.blue,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      print('[BulkUpload] ❌ Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi khi chọn ảnh: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Xóa một ảnh đã chọn
  void _removeSelectedImage(String id) {
    setState(() {
      _selectedImages.removeWhere((img) => img.id == id);
    });
  }

  /// Bước 2: Upload các ảnh đã chọn lên Cloudinary (hàng loạt - dùng queue)
  Future<void> _uploadSelectedImages() async {
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Vui lòng chọn ảnh trước khi upload'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      setState(() {
        _isUploading = true;
        _currentUploadIndex = 0;
        _totalFiles = _selectedImages.length;
      });

      // Tạo queue từ danh sách ảnh đã chọn
      final queue = List<SelectedImage>.from(_selectedImages);
      final newResults = <ImageUploadResult>[];

      // Upload tuần tự từng ảnh trong queue
      while (queue.isNotEmpty) {
        final selectedImage = queue.removeAt(0);
        final file = selectedImage.file;

        setState(() {
          _currentUploadIndex = _totalFiles - queue.length;
        });

        try {
          // 🔧 Lấy bytes từ cache hoặc đọc lại từ file
          final bytes = selectedImage.bytes ?? await file.readAsBytes();
          final fileName = file.name;

          // Upload lên Cloudinary
          final url = await _imageCacheService.uploadImageFromBytesWithCache(
            bytes: bytes,
            filename: fileName,
            folder: 'green_connect/products',
          );

          // Lưu kết quả thành công
          newResults.add(
            ImageUploadResult(fileName: fileName, url: url, success: true),
          );

          print(
            '[BulkUpload] ✅ Uploaded ($_currentUploadIndex/$_totalFiles): $fileName -> $url',
          );
        } catch (e) {
          // Lưu kết quả thất bại
          newResults.add(
            ImageUploadResult(
              fileName: file.name,
              url: '',
              success: false,
              errorMessage: e.toString(),
            ),
          );

          print('[BulkUpload] ❌ Failed: ${file.name} - $e');
        }

        // Update UI sau mỗi ảnh upload xong
        if (mounted) {
          setState(() {});
        }
      }

      setState(() {
        _isUploading = false;
        // Thêm kết quả mới vào đầu list (mới nhất ở trên)
        _uploadResults.insertAll(0, newResults);
        // Xóa danh sách ảnh đã chọn sau khi upload xong
        _selectedImages.clear();
      });

      // Show thông báo hoàn thành
      if (mounted) {
        final successCount = newResults.where((r) => r.success).length;
        final failCount = newResults.where((r) => !r.success).length;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Upload xong: $successCount/$_totalFiles ảnh. Thất bại: $failCount',
            ),
            backgroundColor: failCount > 0 ? Colors.orange : Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Bước 5: Xuất file Excel đối chiếu (Tên file | Link) - Dùng Syncfusion
  Future<void> _exportMappingExcel() async {
    if (_uploadResults.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Chưa có ảnh nào được upload'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      print('[Excel Export] 📊 Bắt đầu xuất ${_uploadResults.length} kết quả');

      // DEBUG: Kiểm tra dữ liệu có success không
      final successResults = _uploadResults.where((r) => r.success).toList();
      print('[Excel Export] 🔍 Số ảnh thành công: ${successResults.length}');

      if (successResults.isEmpty) {
        // Không có ảnh thành công nào
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('⚠️ Không có ảnh nào upload thành công để xuất'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // 1. Tạo workbook mới với Syncfusion
      final Workbook workbook = Workbook();
      final Worksheet sheet = workbook.worksheets[0];
      sheet.name = 'Danh sach anh'; // Tránh dùng ký tự đặc biệt

      // 2. Tạo header (Row 1)
      sheet.getRangeByIndex(1, 1).setText('Ten file');
      sheet.getRangeByIndex(1, 2).setText('Link Cloudinary');

      // Format header
      sheet.getRangeByIndex(1, 1).cellStyle.bold = true;
      sheet.getRangeByIndex(1, 1).cellStyle.backColor = '#4472C4';
      sheet.getRangeByIndex(1, 1).cellStyle.fontColor = '#FFFFFF';
      sheet.getRangeByIndex(1, 1).cellStyle.hAlign = HAlignType.center;

      sheet.getRangeByIndex(1, 2).cellStyle.bold = true;
      sheet.getRangeByIndex(1, 2).cellStyle.backColor = '#4472C4';
      sheet.getRangeByIndex(1, 2).cellStyle.fontColor = '#FFFFFF';
      sheet.getRangeByIndex(1, 2).cellStyle.hAlign = HAlignType.center;

      print('[Excel Export] ✅ Đã thêm header');

      // 3. Ghi dữ liệu (bắt đầu từ row 2)
      int rowIndex = 2;
      for (final result in successResults) {
        print(
          '[Excel Export] ✍️ Dòng $rowIndex: ${result.fileName} | ${result.url.substring(0, 50)}...',
        );

        // Cột A: Tên file
        sheet.getRangeByIndex(rowIndex, 1).setText(result.fileName);

        // Cột B: Link Cloudinary
        sheet.getRangeByIndex(rowIndex, 2).setText(result.url);

        rowIndex++;
      }

      final dataRowCount = rowIndex - 2; // Số dòng dữ liệu thực tế
      print('[Excel Export] ✅ Đã ghi $dataRowCount dòng dữ liệu');

      // 4. Auto-fit columns
      sheet.getRangeByName('A1').columnWidth = 35;
      sheet.getRangeByName('B1').columnWidth = 60;

      // 5. Lưu file
      final List<int> bytes = workbook.saveAsStream();
      workbook.dispose();

      print('[Excel Export] ✅ Encode thành công: ${bytes.length} bytes');

      if (bytes.isEmpty) {
        throw Exception('File Excel rỗng sau khi encode');
      }

      // 6. Download file trên web - DÙNG BLOB (tránh giới hạn base64)
      final filename =
          'danh_sach_anh_${DateTime.now().millisecondsSinceEpoch}.xlsx';

      if (kIsWeb) {
        print('[Excel Export] 📥 Đang tạo Blob và tải file...');

        // Tạo Blob từ bytes
        final blob = html.Blob([
          bytes,
        ], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');

        // Tạo URL từ Blob
        final url = html.Url.createObjectUrlFromBlob(blob);

        // Tạo link tải xuống
        final anchor = html.AnchorElement(href: url)
          ..setAttribute('download', filename)
          ..style.display = 'none';

        // Thêm vào DOM, click, rồi xóa
        html.document.body?.append(anchor);
        anchor.click();
        anchor.remove();

        // Giải phóng URL
        html.Url.revokeObjectUrl(url);

        print('[Excel Export] ✅ File "$filename" đã tải xuống');
      } else {
        print('[Excel Export] ⚠️ Download chỉ khả dụng trên nền tảng web');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Xuất file Excel thành công!\n$dataRowCount ảnh đã được lưu',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e, stackTrace) {
      print('[Excel Export] ❌ Lỗi: $e');
      print('[Excel Export] Stack trace: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi khi xuất Excel: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Copy link vào clipboard
  void _copyToClipboard(String url) {
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📋 Đã copy link vào clipboard'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  /// Xóa một ảnh khỏi danh sách kết quả (không xuất vào Excel)
  void _removeUploadResult(int index) {
    setState(() {
      final removedItem = _uploadResults[index];
      _uploadResults.removeAt(index);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🗑️ Đã xóa "${removedItem.fileName}" khỏi danh sách'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900, maxHeight: 700),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kho ảnh - Upload hàng loạt',
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AdminColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Upload ảnh lên Cloudinary và xuất file đối chiếu',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Action Area
              _buildActionArea(),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // Results List
              Expanded(child: _buildResultsList()),

              // Bottom Actions
              const SizedBox(height: 16),
              _buildBottomActions(),
            ],
          ),
        ),
      ),
    );
  }

  /// Phần Action (Chọn ảnh & Progress)
  Widget _buildActionArea() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          // Row 2 nút: Chọn ảnh và Upload
          Row(
            children: [
              // Nút chọn ảnh
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isUploading ? null : _pickImages,
                  icon: const Icon(Icons.photo_library, size: 20),
                  label: Text(
                    _selectedImages.isEmpty
                        ? 'CHỌN ẢNH'
                        : 'Đã chọn ${_selectedImages.length} ảnh',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminColors.primary,
                    side: const BorderSide(
                      color: AdminColors.primary,
                      width: 2,
                    ),
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Nút Upload
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: (_isUploading || _selectedImages.isEmpty)
                      ? null
                      : _uploadSelectedImages,
                  icon: const Icon(Icons.cloud_upload, size: 20),
                  label: Text(
                    _isUploading ? 'Đang upload...' : 'UPLOAD',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Progress Bar
          if (_isUploading) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _totalFiles > 0 ? _currentUploadIndex / _totalFiles : 0,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(
                AdminColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Đang upload: $_currentUploadIndex/$_totalFiles ảnh',
              style: GoogleFonts.montserrat(
                fontSize: 13,
                color: AdminColors.textSecondary,
              ),
            ),
          ],

          // Thumbnail ảnh đã chọn với scroll ngang (luôn hiển thị nếu có ảnh)
          if (_selectedImages.isNotEmpty) ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: Scrollbar(
                controller: _thumbnailScrollController,
                thumbVisibility: true, // Luôn hiển thị thanh scroll
                thickness: 8,
                radius: const Radius.circular(4),
                child: ListView.builder(
                  controller: _thumbnailScrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedImages.length,
                  itemBuilder: (context, index) {
                    final selectedImage = _selectedImages[index];
                    return _buildThumbnail(selectedImage);
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isUploading
                  ? 'Đang upload ảnh... Vui lòng đợi.'
                  : 'Đã chọn ${_selectedImages.length} ảnh. Bấm "UPLOAD" để tải lên Cloudinary.',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                color: _isUploading ? Colors.orange[900] : Colors.blue[900],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Widget hiển thị thumbnail một ảnh với nút xóa
  Widget _buildThumbnail(SelectedImage selectedImage) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      child: Stack(
        children: [
          // Thumbnail ảnh
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              // 🔧 Dùng cached bytes từ SelectedImage
              child: selectedImage.bytes != null
                  ? Image.memory(
                      selectedImage.bytes!,
                      key: ValueKey(
                        selectedImage.id,
                      ), // Giữ key để tránh rebuild
                      fit: BoxFit.cover,
                      gaplessPlayback: true, // Tránh flicker
                      errorBuilder: (context, error, stackTrace) {
                        print('[BulkUpload] ❌ Thumbnail error: $error');
                        return const Icon(
                          Icons.broken_image,
                          size: 40,
                          color: Colors.grey,
                        );
                      },
                    )
                  : const Icon(Icons.image, size: 40, color: Colors.grey),
            ),
          ),
          // Nút xóa (X)
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: () => _removeSelectedImage(selectedImage.id),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ),
          // Tên file (rút gọn)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Text(
                selectedImage.file.name,
                style: GoogleFonts.montserrat(fontSize: 9, color: Colors.white),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Danh sách kết quả upload
  Widget _buildResultsList() {
    if (_uploadResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có ảnh nào được upload',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: _uploadResults.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final result = _uploadResults[index];
        return _buildResultItem(result, index + 1);
      },
    );
  }

  /// Item kết quả (Tên file - Link - Nút Copy)
  Widget _buildResultItem(ImageUploadResult result, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Row(
        children: [
          // STT
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: result.success ? Colors.green[50] : Colors.red[50],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$index',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: result.success ? Colors.green[700] : Colors.red[700],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Tên file
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.fileName,
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AdminColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!result.success && result.errorMessage != null)
                  Text(
                    result.errorMessage!,
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      color: Colors.red[700],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Link (rút gọn)
          if (result.success)
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  result.url,
                  style: GoogleFonts.sourceCodePro(
                    fontSize: 11,
                    color: AdminColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

          const SizedBox(width: 12),

          // Actions
          if (result.success) ...[
            // Nút Copy
            IconButton(
              icon: const Icon(Icons.copy, size: 18),
              tooltip: 'Copy link',
              onPressed: () => _copyToClipboard(result.url),
              color: AdminColors.primary,
            ),
            // Nút Xóa (X)
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              tooltip: 'Xóa khỏi danh sách',
              onPressed: () {
                // Hiển thị dialog xác nhận
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(
                      'Xác nhận xóa',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    content: Text(
                      'Bạn có chắc muốn xóa "${result.fileName}" khỏi danh sách?\n\nẢnh sẽ không được xuất vào file Excel.',
                      style: GoogleFonts.montserrat(fontSize: 13),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: Text('Hủy', style: GoogleFonts.montserrat()),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _removeUploadResult(
                            index - 1,
                          ); // index - 1 vì UI bắt đầu từ 1
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          'Xóa',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              color: Colors.red,
            ),
          ] else
            const Icon(Icons.error, size: 18, color: Colors.red),
        ],
      ),
    );
  }

  /// Phần nút dưới cùng
  Widget _buildBottomActions() {
    final successCount = _uploadResults.where((r) => r.success).length;
    final failCount = _uploadResults.where((r) => !r.success).length;
    final totalCount = _uploadResults.length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Thống kê
        if (_uploadResults.isNotEmpty)
          Text(
            'Tổng: $totalCount ảnh | Thành công: $successCount | Thất bại: $failCount',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: AdminColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),

        const Spacer(),

        // Nút xuất Excel
        ElevatedButton.icon(
          onPressed: _uploadResults.isEmpty ? null : _exportMappingExcel,
          icon: const Icon(Icons.file_download, size: 18),
          label: Text(
            'Xuất file Excel',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),

        const SizedBox(width: 12),

        // Nút đóng
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Đóng',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
