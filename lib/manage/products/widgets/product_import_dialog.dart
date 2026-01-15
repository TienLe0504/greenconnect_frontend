import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/blocs/products/products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/products/products_state.dart';
import 'package:universal_html/html.dart'
    as html
    show FileUploadInputElement, File;

/// Dialog để upload file Excel và import sản phẩm
class ProductImportDialog extends StatefulWidget {
  const ProductImportDialog({super.key});

  @override
  State<ProductImportDialog> createState() => _ProductImportDialogState();
}

class _ProductImportDialogState extends State<ProductImportDialog> {
  // State variables
  String? _selectedFileName;
  int? _selectedFileSize;
  String? _selectedFilePath; // For desktop: file path
  html.File? _selectedWebFile; // For web: File object
  String? _errorMessage;

  /// Chọn file Excel
  Future<void> _pickFile() async {
    try {
      if (kIsWeb) {
        // Web platform - sử dụng html.FileUploadInputElement
        final html.FileUploadInputElement uploadInput =
            html.FileUploadInputElement();
        uploadInput.accept = '.xlsx,.xls';
        uploadInput.click();

        uploadInput.onChange.listen((event) {
          final files = uploadInput.files;
          if (files != null && files.isNotEmpty) {
            final file = files[0];

            // Validate file extension
            final fileName = file.name;
            if (!fileName.endsWith('.xlsx') && !fileName.endsWith('.xls')) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('❌ File phải có định dạng .xlsx hoặc .xls'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
              return;
            }

            // Validate file size (max 10MB)
            if (file.size > 10 * 1024 * 1024) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('❌ Kích thước file không được vượt quá 10MB'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
              return;
            }

            setState(() {
              _selectedFileName = fileName;
              _selectedFileSize = file.size;
              _selectedWebFile = file; // Store file object for web
              _errorMessage = null;
            });
          }
        });
      } else {
        // Desktop/Mobile platform - sử dụng FilePicker (cần cài package)
        // For now, show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Chức năng này chỉ hỗ trợ trên web'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('[ProductImport] ❌ Lỗi chọn file: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi chọn file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Tiến hành import
  Future<void> _handleImport() async {
    if (kIsWeb && _selectedWebFile == null) {
      setState(() {
        _errorMessage = 'Vui lòng chọn file Excel';
      });
      return;
    } else if (!kIsWeb && _selectedFilePath == null) {
      setState(() {
        _errorMessage = 'Vui lòng chọn file Excel';
      });
      return;
    }

    // Gọi Cubit để import
    await context.read<ProductsCubit>().importProductsFromExcel(
      filePath: _selectedFilePath,
      webFile: _selectedWebFile,
    );
  }

  /// Clear state khi đóng dialog
  void _clearState() {
    _selectedFileName = null;
    _selectedFileSize = null;
    _selectedFilePath = null;
    _selectedWebFile = null;
    _errorMessage = null;
  }

  /// Đóng dialog và clear state
  void _closeDialog() {
    _clearState();
    // ✅ Reset BLoC state về ProductsInitial để lần sau mở dialog sẽ sạch
    context.read<ProductsCubit>().resetToInitial();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductsCubit, ProductsState>(
      listener: (context, state) {
        // Không cần listener vì UI sẽ tự update qua builder
      },
      builder: (context, state) {
        // Nếu đang upload, hiển thị loading
        if (state is ProductsImporting) {
          return _buildLoadingDialog();
        }

        // Nếu có kết quả, hiển thị kết quả
        if (state is ProductsImported) {
          return _buildResultDialog(
            totalProcessed: state.totalProcessed,
            successCount: state.successCount,
            failedCount: state.failedCount,
            details: state.details,
          );
        }

        // Nếu có lỗi, hiển thị error
        if (state is ProductsImportError) {
          return _buildUploadDialog(errorMessage: state.message);
        }

        // Mặc định: Hiển thị dialog upload
        return _buildUploadDialog();
      },
    );
  }

  /// Dialog upload file
  Widget _buildUploadDialog({String? errorMessage}) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 550,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(
                  Icons.upload_file,
                  color: AdminColors.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Import sản phẩm từ Excel',
                    style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _closeDialog,
                  icon: const Icon(Icons.close),
                  color: AdminColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Ghi chú hướng dẫn
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Lưu ý quan trọng',
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• Vui lòng chọn file Excel theo đúng định dạng file mẫu\n'
                    '• Nếu chưa có file mẫu, vui lòng tải xuống từ nút "Tải file mẫu"\n'
                    '• File phải có định dạng .xlsx hoặc .xls\n'
                    '• Kích thước file không được vượt quá 10MB\n'
                    '• Đảm bảo dữ liệu trong file đã được điền đầy đủ và chính xác',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: Colors.blue.shade900,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Chọn file
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _errorMessage != null
                      ? Colors.red
                      : Colors.grey.shade300,
                  width: 2,
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  if (_selectedFileName == null) ...[
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Chưa chọn file',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ] else ...[
                    Icon(
                      Icons.insert_drive_file,
                      size: 48,
                      color: Colors.green.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _selectedFileName!,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(_selectedFileSize! / 1024).toStringAsFixed(2)} KB',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.folder_open, size: 18),
                    label: Text(
                      _selectedFileName == null
                          ? 'Chọn file Excel'
                          : 'Chọn file khác',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminColors.primary,
                      side: const BorderSide(color: AdminColors.primary),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Error message
            if (errorMessage != null || _errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        errorMessage ?? _errorMessage!,
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _closeDialog,
                  child: Text(
                    'Hủy',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w600,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed:
                      (kIsWeb
                          ? _selectedWebFile != null
                          : _selectedFilePath != null)
                      ? _handleImport
                      : null,
                  icon: const Icon(Icons.upload, size: 18),
                  label: Text(
                    'Tiến hành Import',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    disabledBackgroundColor: Colors.grey.shade300,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Dialog loading khi đang upload
  Widget _buildLoadingDialog() {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AdminColors.primary),
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            Text(
              'Đang xử lý import...',
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vui lòng đợi trong giây lát',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: AdminColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Dialog hiển thị kết quả import
  Widget _buildResultDialog({
    required int totalProcessed,
    required int successCount,
    required int failedCount,
    required List<ProductImportDetail> details,
  }) {
    final isAllSuccess = failedCount == 0;
    final successDetails = details.where((d) => !d.isFailed).toList();
    final failedDetails = details.where((d) => d.isFailed).toList();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 700,
        constraints: const BoxConstraints(maxHeight: 750),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header với icon
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isAllSuccess
                        ? Colors.green.shade50
                        : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isAllSuccess ? Icons.check_circle : Icons.warning,
                    color: isAllSuccess
                        ? Colors.green.shade600
                        : Colors.orange.shade600,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAllSuccess
                            ? '🎉 Import thành công!'
                            : 'Import hoàn tất',
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AdminColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isAllSuccess
                            ? 'Tất cả sản phẩm đã được import thành công'
                            : 'Một số sản phẩm không thể import',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _closeDialog,
                  icon: const Icon(Icons.close),
                  color: AdminColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Thống kê
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  _buildStatItem(
                    'Tổng số',
                    totalProcessed.toString(),
                    Colors.blue,
                  ),
                  const SizedBox(width: 16),
                  _buildStatItem(
                    'Thành công',
                    successCount.toString(),
                    Colors.green,
                  ),
                  if (failedCount > 0) ...[
                    const SizedBox(width: 16),
                    _buildStatItem(
                      'Thất bại',
                      failedCount.toString(),
                      Colors.red,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ✅ Danh sách chi tiết với scroll
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Danh sách sản phẩm thành công
                    if (successDetails.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: Colors.green.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Sản phẩm đã import thành công (${successDetails.length})',
                            style: GoogleFonts.montserrat(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AdminColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 200),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.green.shade200),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: successDetails.length,
                          separatorBuilder: (context, index) =>
                              Divider(height: 1, color: Colors.grey.shade200),
                          itemBuilder: (context, index) {
                            final detail = successDetails[index];
                            return _buildSuccessProductCard(detail);
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Danh sách sản phẩm thất bại
                    if (failedDetails.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Sản phẩm không thể import (${failedDetails.length})',
                            style: GoogleFonts.montserrat(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AdminColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Các sản phẩm bị bỏ qua hoặc thất bại trong quá trình import',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 300),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.red.shade200),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: failedDetails.length,
                          separatorBuilder: (context, index) =>
                              Divider(height: 1, color: Colors.grey.shade200),
                          itemBuilder: (context, index) {
                            final detail = failedDetails[index];
                            return _buildFailedProductCard(detail);
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: _closeDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: Text(
                    'Đã hiểu',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Widget hiển thị thống kê
  Widget _buildStatItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: AdminColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Card hiển thị sản phẩm thành công
  Widget _buildSuccessProductCard(ProductImportDetail detail) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.check_circle,
              color: Colors.green.shade600,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.productName,
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AdminColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Mã: ${detail.refId}',
                  style: GoogleFonts.robotoMono(
                    fontSize: 12,
                    color: AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Card hiển thị sản phẩm thất bại
  Widget _buildFailedProductCard(ProductImportDetail detail) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  detail.refId,
                  style: GoogleFonts.robotoMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.red.shade700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  detail.productName,
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AdminColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),

          // Danh sách lỗi
          if (detail.errors != null && detail.errors!.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...detail.errors!.map(
              (error) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 16,
                      color: Colors.red.shade600,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error,
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          color: Colors.red.shade700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
