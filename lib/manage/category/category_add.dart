import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/image_cache.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/resquest_response/create_category.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

// --- Helper Validator (Nếu bạn chưa có) ---
class Validators {
  static String? required(String? value) {
    if (value == null || value.isEmpty) {
      return 'Trường này là bắt buộc';
    }
    return null;
  }

  static String? isNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập một số hợp lệ';
    }
    if (double.tryParse(value) == null) {
      return 'Vui lòng nhập một số hợp lệ';
    }
    return null;
  }
}
// -----------------------------------------

class CategoryAddScreen extends StatefulWidget {
  const CategoryAddScreen({Key? key}) : super(key: key);

  @override
  State<CategoryAddScreen> createState() => _CategoryAddScreenState();
}

class _CategoryAddScreenState extends State<CategoryAddScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers cho Form
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _displayOrderController = TextEditingController(text: '0');

  // State
  bool _isActive = true;
  XFile? _imageFile;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _displayOrderController.dispose();
    super.dispose();
  }

  /// 🔄 Reset form để user có thể thêm category tiếp
  void _resetForm() {
    setState(() {
      // Clear controllers
      _nameController.clear();
      _descriptionController.clear();
      _displayOrderController.text = '0';

      // Reset state
      _isActive = true;
      _imageFile = null;
    });

    print('✅ [CategoryAdd] Form reset - ready for next category');
  }

  // Hàm chọn ảnh
  Future<void> _pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imageFile = image;
      });
    }
  }

  // Hàm lưu
  void _saveCategory() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng điền đầy đủ các trường bắt buộc'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ Validate thêm: Phải có ảnh
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ảnh danh mục'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      // Show loading dialog
      _showLoadingDialog('Đang tạo danh mục...');

      // Step 1: Upload image if exists
      String? imageUrl;
      if (_imageFile != null) {
        print('[CategoryAdd] 📤 Uploading image to Cloudinary with cache...');
        final imageCacheService = ImageCacheService();

        // ✅ Đọc bytes từ XFile (universal - web + mobile)
        final bytes = await _imageFile!.readAsBytes();
        final filename = _imageFile!.name;

        imageUrl = await imageCacheService.uploadImageFromBytesWithCache(
          bytes: bytes,
          filename: filename,
          folder: 'green_connect/categories',
        );
        print('[CategoryAdd] ✅ Image uploaded: $imageUrl');
      }

      // Step 2: Create category via Cubit
      final request = CreateCategoryRequest(
        name: _nameController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        imageUrl: imageUrl,
        displayOrder: int.tryParse(_displayOrderController.text) ?? 0,
        isActive: _isActive,
      );

      if (!mounted) return;

      // ✅ Gọi Cubit và AWAIT để đợi create xong
      await context.read<CategoriesCubit>().createCategory(request);

      // ✅ Close loading dialog
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
      }

      // ✅ Show success và reset form (GIỮ LẠI TRANG ADD)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '✅ Tạo danh mục thành công! Có thể tiếp tục thêm danh mục mới.',
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Reset form để user có thể thêm tiếp
        _resetForm();
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AdminColors.primary),
            const SizedBox(height: 16),
            Text(
              message,
              style: GoogleFonts.montserrat(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      pageTitle: 'Tạo Danh mục',
      currentRoute: '/manage/categories',
      // *** SỬA: ĐẶT SINGLECHILDSCROLLVIEW LÀM CHILD TRỰC TIẾP ***
      child: SingleChildScrollView(
        child: Form(
          // Form nằm bên trong SingleChildScrollView
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context),

              // *** SỬA: THÊM LẠI SIZEDBOX NHƯ FILE LIST CỦA BẠN ***
              const SizedBox(height: 24),

              // Layout Responsive
              LayoutBuilder(
                builder: (context, constraints) {
                  const double breakpoint = 960;
                  if (constraints.maxWidth > breakpoint) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildLeftColumn()),
                        const SizedBox(width: 24),
                        Expanded(flex: 1, child: _buildRightColumn()),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        _buildLeftColumn(),
                        const SizedBox(height: 24),
                        _buildRightColumn(),
                      ],
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // --- CỤM TIÊU ĐỀ ---
        Expanded(
          child: Row(
            children: [
              // --- NÚT BACK ---
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  // ✅ Lấy tab/page từ path parameters
                  final uri = GoRouterState.of(context).uri;
                  final pathSegments = uri.pathSegments;

                  // Path: /manage/categories/add/:tab/:page
                  final currentTab = pathSegments.length > 3
                      ? pathSegments[3]
                      : 'all';
                  final currentPage = pathSegments.length > 4
                      ? pathSegments[4]
                      : '1';

                  context.go('/manage/categories/$currentTab/$currentPage');
                },
                tooltip: 'Quay lại danh sách',
              ),
              const SizedBox(width: 8),
              // --- TIÊU ĐỀ ---
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tạo Danh mục mới',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // --- CỤM NÚT LƯU/HỦY ---
        Row(
          children: [
            TextButton(
              onPressed: () {
                // ✅ Lấy tab/page từ path parameters
                final uri = GoRouterState.of(context).uri;
                final pathSegments = uri.pathSegments;

                // Path: /manage/categories/add/:tab/:page
                final currentTab = pathSegments.length > 3
                    ? pathSegments[3]
                    : 'all';
                final currentPage = pathSegments.length > 4
                    ? pathSegments[4]
                    : '1';

                context.go('/manage/categories/$currentTab/$currentPage');
              },
              child: Text(
                'Hủy bỏ',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w500,
                  color: AdminColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _saveCategory,
              icon: const Icon(Icons.save),
              label: Text(
                'Lưu danh mục',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --- CỘT TRÁI ---

  Widget _buildLeftColumn() {
    return _buildCard(
      title: 'Thông tin cơ bản',
      child: Column(
        children: [
          _buildTextFormField(
            controller: _nameController,
            label: 'Tên danh mục',
            validator: Validators.required,
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _descriptionController,
            label: 'Mô tả',
            hint: 'Mô tả ngắn gọn về danh mục',
            maxLines: 5,
          ),
        ],
      ),
    );
  }

  // --- CỘT PHẢI ---

  Widget _buildRightColumn() {
    return Column(
      children: [
        _buildStatusCard(),
        const SizedBox(height: 24),
        _buildDisplayCard(),
      ],
    );
  }

  Widget _buildStatusCard() {
    return _buildCard(
      title: 'Trạng thái',
      child: SwitchListTile(
        title: Text(
          'Kích hoạt danh mục',
          style: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          _isActive ? 'Danh mục sẽ được hiển thị' : 'Danh mục đang bị ẩn',
          style: GoogleFonts.montserrat(
            fontSize: 11,
            color: AdminColors.textSecondary,
          ),
        ),
        value: _isActive,
        onChanged: (val) => setState(() => _isActive = val),
        activeColor: AdminColors.success,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildDisplayCard() {
    return _buildCard(
      title: 'Hiển thị',
      child: Column(
        children: [
          // ✅ display_order được backend tự động xử lý - ẩn khỏi UI
          // _buildTextFormField(
          //   controller: _displayOrderController,
          //   label: 'Thứ tự hiển thị (display_order)',
          //   keyboardType: TextInputType.number,
          //   validator: Validators.isNumber,
          // ),
          // const SizedBox(height: 16),
          // Chọn ảnh
          Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: AdminColors.border),
              borderRadius: BorderRadius.circular(8),
              color: AdminColors.background,
            ),
            child: InkWell(
              onTap: _pickImage,
              child: _imageFile == null
                  ? const Center(
                      child: Icon(
                        Icons.add_a_photo_outlined,
                        color: AdminColors.textHint,
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: kIsWeb
                          ? Image.network(_imageFile!.path, fit: BoxFit.cover)
                          : Image.file(
                              File(_imageFile!.path),
                              fit: BoxFit.cover,
                            ),
                    ),
            ),
          ),
          Text(
            'Ảnh danh mục (image_url)',
            style: GoogleFonts.montserrat(
              fontSize: 10,
              color: AdminColors.textHint,
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AdminColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration({required String label, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: GoogleFonts.montserrat(
        color: AdminColors.textSecondary,
        fontSize: 12,
      ),
      hintStyle: GoogleFonts.montserrat(
        color: AdminColors.textHint,
        fontSize: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AdminColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AdminColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AdminColors.primary, width: 2),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: GoogleFonts.montserrat(fontSize: 12),
      decoration: _buildInputDecoration(label: label, hint: hint),
    );
  }
}
