import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/category/category_state.dart';
import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/image_cache.dart';
import 'package:green_connect/BLoCPattern/core/widgets/cached_image_widget.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/resquest_response/create_category.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';

// --- Helper Validator (Copy từ file Add) ---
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

class CategoryEditScreen extends StatefulWidget {
  final String categoryId; // *** NHẬN ID TỪ ROUTER ***

  const CategoryEditScreen({Key? key, required this.categoryId})
    : super(key: key);

  @override
  State<CategoryEditScreen> createState() => _CategoryEditScreenState();
}

class _CategoryEditScreenState extends State<CategoryEditScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers cho Form
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _displayOrderController;

  // State
  bool _isActive = true;
  XFile? _imageFile; // Ảnh mới chọn
  String? _existingImageUrl; // Ảnh cũ đã tải

  // State cho việc tải dữ liệu
  bool _isLoading = true;
  CategoryModel? _category; // Dữ liệu sẽ được fetch

  @override
  void initState() {
    super.initState();
    // Khởi tạo controller rỗng
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _displayOrderController = TextEditingController();

    // Gọi hàm fetch dữ liệu
    _fetchCategoryDetails();
  }

  Future<void> _fetchCategoryDetails() async {
    try {
      // Gọi Cubit để fetch category
      await context.read<CategoriesCubit>().loadCategoryById(widget.categoryId);

      // Dữ liệu sẽ được emit qua state listener
      setState(() => _isLoading = false);
    } catch (e) {
      print('[CategoryEdit] Error fetching: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: ${e.toString()}')));
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _displayOrderController.dispose();
    super.dispose();
  }

  // Hàm chọn ảnh (Không đổi)
  Future<void> _pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imageFile = image;
      });
    }
  }

  // *** THAY ĐỔI: Hàm CẬP NHẬT dùng Cubit + Cloudinary ***
  void _updateCategory() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng điền đầy đủ các trường bắt buộc'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ Validate: Phải có ảnh (mới hoặc cũ)
    if (_imageFile == null &&
        (_existingImageUrl == null || _existingImageUrl!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ảnh danh mục'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      _showLoadingDialog('Đang cập nhật danh mục...');

      // Step 1: Upload new image if exists
      String? newImageUrl = _existingImageUrl; // Dùng ảnh cũ as default
      if (_imageFile != null) {
        print('[CategoryEdit]  Uploading new image to Cloudinary...');
        final imageCacheService = ImageCacheService();

        // ✅ Đọc bytes từ XFile (universal - web + mobile)
        final bytes = await _imageFile!.readAsBytes();
        final filename = _imageFile!.name;

        newImageUrl = await imageCacheService.uploadImageFromBytesWithCache(
          bytes: bytes,
          filename: filename,
          folder: 'green_connect/categories',
        );
        print('[CategoryEdit] ✅ New image uploaded: $newImageUrl');
      }

      // Step : Update category via Cubit
      final request = UpdateCategoryRequest(
        name: _nameController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        imageUrl: newImageUrl,
        displayOrder: int.tryParse(_displayOrderController.text) ?? 0,
        isActive: _isActive,
      );

      if (!mounted) return;

      // ✅ Lấy tab/page từ path parameters
      final uri = GoRouterState.of(context).uri;
      final pathSegments = uri.pathSegments;

      // Path: /manage/categories/:id/edit/:tab/:page
      final currentTab = pathSegments.length > 4 ? pathSegments[4] : 'all';
      final currentPageStr = pathSegments.length > 5 ? pathSegments[5] : '1';

      // ✅ Gọi Cubit và AWAIT để đợi update xong
      await context.read<CategoriesCubit>().updateCategory(
        widget.categoryId,
        request,
      );

      // ✅ Close loading dialog
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
      }

      // ✅ Navigate back với path parameters sau khi update thành công
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Cập nhật danh mục thành công!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Navigate về list
        context.go('/manage/categories/$currentTab/$currentPageStr');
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
    return BlocListener<CategoriesCubit, CategoriesState>(
      listener: (context, state) {
        if (state is CategoriesLoaded && state.categories.isNotEmpty) {
          // ✅ loadCategoryById emit CategoriesLoaded với 1 item
          print(
            '[CategoryEdit]  Received category data: ${state.categories.first.name}',
          );
          final category = state.categories.first;
          setState(() {
            _category = category;
            _nameController.text = category.name;
            _descriptionController.text = category.description ?? '';
            _displayOrderController.text = category.displayOrder.toString();
            _isActive = category.isActive;
            _existingImageUrl = category.imageUrl;
            _isLoading = false;
          });
        } else if (state is CategoriesError) {
          print('[CategoryEdit] ❌ Error: ${state.message}');
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${state.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: AdminLayout(
        pageTitle: 'Chỉnh sửa Danh mục',
        currentRoute: '/manage/categories',
        // *** SỬA: ĐẶT SINGLECHILDSCROLLVIEW LÀM CHILD TRỰC TIẾP ***
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(context),

                // *** SỬA: THÊM LẠI SIZEDBOX GIỐNG FILE LIST ***
                const SizedBox(height: 4),

                // *** THÊM TRÌNH TẢI (LOADING) ***
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(3.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_category == null) // Nếu fetch lỗi
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(3.0),
                      child: Text('Không thể tải dữ liệu danh mục.'),
                    ),
                  )
                else
                  // Layout Responsive
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const double breakpoint = 960;
                      if (constraints.maxWidth > breakpoint) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: _buildLeftColumn()),
                            const SizedBox(width: 4),
                            Expanded(flex: 1, child: _buildRightColumn()),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            _buildLeftColumn(),
                            const SizedBox(height: 4),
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

                  // Path: /manage/categories/:id/edit/:tab/:page
                  final currentTab = pathSegments.length > 4
                      ? pathSegments[4]
                      : 'all';
                  final currentPage = pathSegments.length > 5
                      ? pathSegments[5]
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
                      _isLoading
                          ? 'Đang tải...'
                          : 'Chỉnh sửa: ${_category?.name ?? ''}',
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

                // Path: /manage/categories/:id/edit/:tab/:page
                final currentTab = pathSegments.length > 4
                    ? pathSegments[4]
                    : 'all';
                final currentPage = pathSegments.length > 5
                    ? pathSegments[5]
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
              onPressed: _isLoading ? null : _updateCategory, // Đổi hàm
              icon: const Icon(Icons.save),
              label: Text(
                'Cập nhật', // Đổi chữ
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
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
    // ✅ Dùng CachedImageWidget để có fade-in và cache
    Widget imageWidget;
    if (_imageFile != null) {
      // 1. Ưu tiên ảnh mới chọn (local preview)
      imageWidget = kIsWeb
          ? Image.network(_imageFile!.path, fit: BoxFit.cover)
          : Image.file(File(_imageFile!.path), fit: BoxFit.cover);
    } else if (_existingImageUrl != null && _existingImageUrl!.isNotEmpty) {
      // . Dùng CachedImageWidget cho ảnh từ server
      imageWidget = CachedImageWidget(
        imageUrl: _existingImageUrl!,
        width: double.infinity,
        height: 150,
        fit: BoxFit.cover,
        placeholder: Container(
          color: AdminColors.background,
          child: Center(
            child: Icon(
              Icons.image_outlined,
              color: AdminColors.textHint,
              size: 40,
            ),
          ),
        ),
        errorWidget: Container(
          color: AdminColors.background,
          child: const Icon(
            Icons.image_not_supported,
            color: AdminColors.textHint,
            size: 40,
          ),
        ),
      );
    } else {
      // 3. Không có ảnh
      imageWidget = const Center(
        child: Icon(Icons.add_a_photo_outlined, color: AdminColors.textHint),
      );
    }

    return _buildCard(
      title: 'Hiển thị',
      child: Column(
        children: [
          _buildTextFormField(
            controller: _displayOrderController,
            label: 'Thứ tự hiển thị (display_order)',
            keyboardType: TextInputType.number,
            validator: Validators.isNumber,
          ),
          const SizedBox(height: 16),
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imageWidget,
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
    // *** SỬA: Thêm padding cho card để nó không dính sát lề ***
    // (Thêm margin, xóa padding mặc định của SingleChildScrollView)
    return Container(
      // margin: const EdgeInsets.only(bottom: 24), // Đã bỏ margin, dựa vào SizedBox bên ngoài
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
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      keyboardType: keyboardType,
      readOnly: readOnly,
      style: GoogleFonts.montserrat(
        fontSize: 12,
        color: readOnly ? AdminColors.textSecondary : AdminColors.textPrimary,
      ),
      decoration: _buildInputDecoration(label: label, hint: hint).copyWith(
        fillColor: readOnly ? AdminColors.background : null,
        filled: readOnly,
      ),
    );
  }
}
