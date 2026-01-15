import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_cubit.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/image_cache.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/request_response/request_supplier.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

// Validators
class Validators {
  static String? required(String? value) {
    if (value == null || value.isEmpty) {
      return 'Trường này là bắt buộc';
    }
    return null;
  }

  static String? isEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Trường này là bắt buộc';
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) {
      return 'Vui lòng nhập email hợp lệ';
    }
    return null;
  }

  static String? isPhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Trường này là bắt buộc';
    }
    // Remove spaces and special characters for validation
    final cleanValue = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');

    // Check if contains only digits
    if (!RegExp(r'^[0-9]+$').hasMatch(cleanValue)) {
      return 'Số điện thoại chỉ được chứa chữ số';
    }

    // Vietnam phone: exactly 10 or 11 digits, starts with 0
    if (cleanValue.length < 10 || cleanValue.length > 11) {
      return 'Số điện thoại phải có 10-11 chữ số';
    }

    if (!cleanValue.startsWith('0')) {
      return 'Số điện thoại phải bắt đầu bằng số 0';
    }

    return null;
  }

  static String? Function(String?) maxLength(int max) {
    return (String? value) {
      if (value != null && value.length > max) {
        return 'Tối đa $max ký tự';
      }
      return null;
    };
  }

  static String? Function(String?) minLength(int min) {
    return (String? value) {
      if (value != null && value.isNotEmpty && value.length < min) {
        return 'Tối thiểu $min ký tự';
      }
      return null;
    };
  }

  // Combine multiple validators
  static String? Function(String?) combine(
    List<String? Function(String?)> validators,
  ) {
    return (String? value) {
      for (final validator in validators) {
        final result = validator(value);
        if (result != null) return result;
      }
      return null;
    };
  }
}

class SupplierAddScreen extends StatefulWidget {
  const SupplierAddScreen({Key? key}) : super(key: key);

  @override
  State<SupplierAddScreen> createState() => _SupplierAddScreenState();
}

class _SupplierAddScreenState extends State<SupplierAddScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();

  // State
  bool _isActive = true;
  XFile? _logoFile;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Chọn ảnh
  Future<void> _pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _logoFile = image;
      });
    }
  }

  // ✅ Lưu nhà cung cấp với BLoC (không dùng loading dialog - giống category)
  void _saveSupplier() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng điền đầy đủ các trường bắt buộc'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ Validate: Logo không được để trống
    if (_logoFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn logo cho nhà cung cấp'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Step 1: Upload logo if exists
      String? logoUrl;
      if (_logoFile != null) {
        print('[SupplierAdd] 📤 Uploading logo to Cloudinary...');
        final imageCacheService = ImageCacheService();

        final bytes = await _logoFile!.readAsBytes();
        final filename = _logoFile!.name;

        logoUrl = await imageCacheService.uploadImageFromBytesWithCache(
          bytes: bytes,
          filename: filename,
          folder: 'green_connect/suppliers',
        );
        print('[SupplierAdd] ✅ Logo uploaded: $logoUrl');
      }

      // Step 2: Create supplier via Cubit
      final request = CreateSupplierRequest(
        name: _nameController.text,
        email: _emailController.text.isEmpty ? null : _emailController.text,
        phoneNumber: _phoneController.text.isEmpty
            ? null
            : _phoneController.text,
        address: _addressController.text.isEmpty
            ? null
            : _addressController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        logoUrl: logoUrl,
        isActive: _isActive,
      );

      if (!mounted) return;

      // ✅ Lấy tab/page từ path parameters (giống category)
      final uri = GoRouterState.of(context).uri;
      final pathSegments = uri.pathSegments;

      // Path: /manage/suppliers/add/:tab/:page
      final currentTab = pathSegments.length > 3 ? pathSegments[3] : 'all';
      final currentPage = pathSegments.length > 4 ? pathSegments[4] : '1';

      // ✅ Gọi Cubit để create supplier (BlocListener sẽ handle success/error)
      context.read<SuppliersCubit>().createSupplier(request);

      // ✅ Navigate back NGAY - không chờ response (giống category)
      // BlocListener ở list screen sẽ trigger reload khi nhận SupplierOperationSuccess
      if (mounted) {
        context.go('/manage/suppliers/$currentTab/$currentPage');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ KHÔNG dùng BlocListener - giống category pattern
    // List screen sẽ lắng nghe SupplierOperationSuccess và tự reload
    return AdminLayout(
      pageTitle: 'Tạo Nhà cung cấp',
      currentRoute: '/manage/suppliers',
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context),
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
        // Tiêu đề
        Expanded(
          child: Row(
            children: [
              // Nút Back
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  // ✅ Lấy tab/page từ path parameters (giống category)
                  final uri = GoRouterState.of(context).uri;
                  final pathSegments = uri.pathSegments;

                  // Path: /manage/suppliers/add/:tab/:page
                  final currentTab = pathSegments.length > 3
                      ? pathSegments[3]
                      : 'all';
                  final currentPage = pathSegments.length > 4
                      ? pathSegments[4]
                      : '1';

                  context.go('/manage/suppliers/$currentTab/$currentPage');
                },
                tooltip: 'Quay lại danh sách',
              ),
              const SizedBox(width: 8),
              // Tiêu đề
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tạo Nhà cung cấp mới',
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
        // Nút Lưu/Hủy
        Row(
          children: [
            TextButton(
              onPressed: () {
                // ✅ Lấy tab/page từ path parameters (giống category)
                final uri = GoRouterState.of(context).uri;
                final pathSegments = uri.pathSegments;

                // Path: /manage/suppliers/add/:tab/:page
                final currentTab = pathSegments.length > 3
                    ? pathSegments[3]
                    : 'all';
                final currentPage = pathSegments.length > 4
                    ? pathSegments[4]
                    : '1';

                context.go('/manage/suppliers/$currentTab/$currentPage');
              },
              child: Text(
                'Hủy bỏ',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _saveSupplier,
              icon: const Icon(Icons.save),
              label: Text(
                'Lưu nhà cung cấp',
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

  // Cột trái
  Widget _buildLeftColumn() {
    return Column(
      children: [
        _buildMainInfoCard(),
        const SizedBox(height: 24),
        _buildContactCard(),
      ],
    );
  }

  Widget _buildMainInfoCard() {
    return _buildCard(
      title: 'Thông tin chung',
      child: Column(
        children: [
          _buildTextFormField(
            controller: _nameController,
            label: 'Tên nhà cung cấp',
            validator: (value) {
              final required = Validators.required(value);
              if (required != null) return required;

              if (value!.length < 2) {
                return 'Tên phải có ít nhất 2 ký tự';
              }
              if (value.length > 100) {
                return 'Tên không được vượt quá 100 ký tự';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _addressController,
            label: 'Địa chỉ',
            maxLines: 2,
            validator: (value) {
              final required = Validators.required(value);
              if (required != null) return required;

              if (value!.length < 10) {
                return 'Địa chỉ phải có ít nhất 10 ký tự';
              }
              if (value.length > 200) {
                return 'Địa chỉ không được vượt quá 200 ký tự';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _descriptionController,
            label: 'Mô tả',
            hint: 'Mô tả ngắn gọn về nhà cung cấp',
            maxLines: 4,
            validator: (value) {
              if (value != null && value.length > 500) {
                return 'Mô tả không được vượt quá 500 ký tự';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return _buildCard(
      title: 'Thông tin liên hệ',
      child: Column(
        children: [
          _buildTextFormField(
            controller: _emailController,
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            validator: Validators.isEmail,
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _phoneController,
            label: 'Số điện thoại',
            keyboardType: TextInputType.phone,
            validator: Validators.isPhone,
          ),
        ],
      ),
    );
  }

  // Cột phải
  Widget _buildRightColumn() {
    return Column(
      children: [
        _buildStatusCard(),
        const SizedBox(height: 24),
        _buildLogoCard(),
      ],
    );
  }

  Widget _buildStatusCard() {
    return _buildCard(
      title: 'Trạng thái',
      child: SwitchListTile(
        title: Text(
          'Kích hoạt',
          style: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          _isActive
              ? 'Nhà cung cấp sẽ được hiển thị'
              : 'Nhà cung cấp đang bị ẩn',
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

  Widget _buildLogoCard() {
    return _buildCard(
      title: 'Logo',
      child: Column(
        children: [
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
              child: _logoFile == null
                  ? const Center(
                      child: Icon(
                        Icons.add_a_photo_outlined,
                        color: AdminColors.textHint,
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: kIsWeb
                          ? Image.network(_logoFile!.path, fit: BoxFit.cover)
                          : Image.file(
                              File(_logoFile!.path),
                              fit: BoxFit.cover,
                            ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Logo nhà cung cấp (logo_url)',
            style: GoogleFonts.montserrat(
              fontSize: 10,
              color: AdminColors.textHint,
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widgets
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
