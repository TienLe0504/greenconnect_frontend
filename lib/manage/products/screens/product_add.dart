import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/products/products_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_cubit.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/image_cache.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/manage/products/services/product_excel_template_service.dart';
import 'package:green_connect/manage/products/widgets/bulk_image_upload_dialog.dart';
import 'package:green_connect/manage/products/widgets/product_import_dialog.dart';
import 'package:image_picker/image_picker.dart';

// --- Helper Validator (Nếu bạn chưa có) ---
class Validators {
  static String? required(String? value) {
    if (value == null || value.isEmpty) {
      return 'Trường này là bắt buộc';
    }
    return null;
  }
}
// -----------------------------------------

// Helper class để quản lý controllers cho mỗi biến thể
class _ProductVariantForm {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController unitController = TextEditingController();
  final TextEditingController discountController = TextEditingController();
  bool isDefault = false;

  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    unitController.dispose();
    discountController.dispose();
  }
}

// Helper class để quản lý controllers cho mỗi ảnh
class _ProductImageForm {
  XFile? pickedFile; // Lưu file đã chọn
  bool isMain = false;

  void dispose() {
    // Không cần dispose gì vì XFile không phải là controller
  }
}

class ProductAddScreen extends StatefulWidget {
  const ProductAddScreen({Key? key}) : super(key: key);

  @override
  State<ProductAddScreen> createState() => _ProductAddScreenState();
}

class _ProductAddScreenState extends State<ProductAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker(); // Khởi tạo ImagePicker

  // Controllers cho thông tin chính
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  // State cho thông tin phụ
  bool _isActive = true;
  bool _isFeatured = false;
  String? _selectedCategoryId;
  String? _selectedSupplierId;

  // Dữ liệu động cho biến thể và hình ảnh
  final List<_ProductVariantForm> _variants = [];
  final List<_ProductImageForm> _images = [];

  // 🎯 Danh sách cho dropdowns (loaded from API)
  List<SupplierModel> _suppliers = [];
  List<CategoryModel> _categories = [];
  bool _isLoadingDropdowns = true;

  @override
  void initState() {
    super.initState();
    _addVariantField();
    _addImageField(isMain: true);
    _loadDropdownData(); // 🎯 Load suppliers & categories
  }

  /// 🎯 Load suppliers and categories for dropdowns
  Future<void> _loadDropdownData() async {
    print('[ProductAdd] Loading dropdown data...');

    try {
      // Load suppliers and categories in parallel
      final results = await Future.wait([
        context.read<SuppliersCubit>().getActiveSuppliersForDropdown(),
        context.read<CategoriesCubit>().getActiveCategoriesForDropdown(
          onDataReceived: null, // Not using callback
        ),
      ]);

      if (mounted) {
        setState(() {
          _suppliers = results[0] as List<SupplierModel>;
          _categories = results[1] as List<CategoryModel>;
          _isLoadingDropdowns = false;
        });
        print(
          '✅ [ProductAdd] Loaded ${_suppliers.length} suppliers, ${_categories.length} categories',
        );
      }
    } catch (e) {
      print('[ProductAdd] Error loading dropdowns: $e');
      if (mounted) {
        setState(() {
          _isLoadingDropdowns = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    for (var v in _variants) {
      v.dispose();
    }
    for (var i in _images) {
      i.dispose();
    }
    super.dispose();
  }

  void _addVariantField() {
    setState(() {
      _variants.add(_ProductVariantForm());
    });
  }

  void _removeVariantField(int index) {
    setState(() {
      _variants[index].dispose();
      _variants.removeAt(index);
    });
  }

  void _setDefaultVariant(int index) {
    setState(() {
      for (int i = 0; i < _variants.length; i++) {
        _variants[i].isDefault = (i == index);
      }
    });
  }

  void _addImageField({bool isMain = false}) {
    setState(() {
      final newImage = _ProductImageForm();
      newImage.isMain = isMain;
      _images.add(newImage);
    });
  }

  void _removeImageField(int index) {
    setState(() {
      _images[index].dispose();
      _images.removeAt(index);
    });
  }

  void _setMainImage(int index) {
    setState(() {
      for (int i = 0; i < _images.length; i++) {
        _images[i].isMain = (i == index);
      }
    });
  }

  Future<void> _pickImage(int index) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _images[index].pickedFile = image;
      });
    }
  }

  /// 🔄 Reset form để user có thể thêm sản phẩm tiếp
  void _resetForm() {
    setState(() {
      // Clear controllers
      _nameController.clear();
      _descriptionController.clear();

      // Reset state
      _isActive = true;
      _isFeatured = false;
      _selectedCategoryId = null;
      _selectedSupplierId = null;

      // Clear variants and add 1 default
      for (var v in _variants) {
        v.dispose();
      }
      _variants.clear();
      _addVariantField();

      // Clear images and add 1 default
      for (var i in _images) {
        i.dispose();
      }
      _images.clear();
      _addImageField(isMain: true);
    });

    print('✅ [ProductAdd] Form reset - ready for next product');
  }

  /// 📥 Tải file Excel mẫu
  Future<void> _downloadExcelTemplate(BuildContext context) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Đang tải file mẫu...',
                  style: GoogleFonts.montserrat(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  'Vui lòng đợi',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      print('[ProductAdd] 📥 Bắt đầu tải file Excel mẫu...');

      // Kiểm tra xem đã load dropdown data chưa
      if (_isLoadingDropdowns) {
        print('[ProductAdd] ⏳ Đang load dropdowns, chờ...');
        // Đợi load xong
        await Future.delayed(const Duration(milliseconds: 500));

        // Kiểm tra lại
        int retryCount = 0;
        while (_isLoadingDropdowns && retryCount < 10) {
          await Future.delayed(const Duration(milliseconds: 500));
          retryCount++;
        }

        if (_isLoadingDropdowns) {
          throw Exception('Timeout: Không thể load dữ liệu dropdown');
        }
      }

      // Tạo service
      final excelService = ProductExcelTemplateService();

      // Gọi method tạo file
      final success = await excelService.generateAndDownloadTemplate(
        categories: _categories,
        suppliers: _suppliers,
      );

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Show result
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Tải file Excel mẫu thành công!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Không thể tải file Excel'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('[ProductAdd] ❌ Lỗi khi tải file Excel: $e');

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Show error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng điền đầy đủ các trường bắt buộc'),
        ),
      );
      return;
    }
    if (_variants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sản phẩm phải có ít nhất 1 biến thể')),
      );
      return;
    }
    if (!_variants.any((v) => v.isDefault)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn 1 biến thể làm mặc định')),
      );
      return;
    }
    if (_images.where((img) => img.pickedFile != null).isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ít nhất 1 hình ảnh')),
      );
      return;
    }

    // ✅ Show loading overlay with skeleton
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon skeleton
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Text skeleton
                Container(
                  width: 200,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 150,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                // Progress bar skeleton
                Container(
                  width: double.infinity,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 0.6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AdminColors.primary.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      // Step 1: Upload images to Cloudinary
      print('[ProductAdd] 📤 Uploading images to Cloudinary...');
      final imageCacheService = ImageCacheService();
      List<CreateProductImageRequest> uploadedImages = [];
      String? mainImageUrl;

      for (int i = 0; i < _images.length; i++) {
        final imgForm = _images[i];
        if (imgForm.pickedFile != null) {
          final bytes = await imgForm.pickedFile!.readAsBytes();
          final filename = imgForm.pickedFile!.name;

          final url = await imageCacheService.uploadImageFromBytesWithCache(
            bytes: bytes,
            filename: filename,
            folder: 'green_connect/products',
          );

          uploadedImages.add(
            CreateProductImageRequest(
              mediaType: 'IMAGE',
              mediaUrl: url,
              displayOrder: i,
            ),
          );

          // Set main image if this is the first or marked as main
          if (imgForm.isMain || mainImageUrl == null) {
            mainImageUrl = url;
          }

          print('[ProductAdd] Image uploaded ($i): $url');
        }
      }

      // Ensure at least one main image
      if (mainImageUrl == null && uploadedImages.isNotEmpty) {
        mainImageUrl = uploadedImages.first.mediaUrl;
      }

      // Step 2: Build request
      final request = CreateProductRequest(
        categoryId: _selectedCategoryId!,
        supplierId: _selectedSupplierId!,
        name: _nameController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        isActive: _isActive,
        isFeatured: _isFeatured,
        mainImageUrl: mainImageUrl,
        images: uploadedImages,
        variants: _variants.map((v) {
          return CreateProductVariantRequest(
            name: v.nameController.text,
            price: double.tryParse(v.priceController.text) ?? 0,
            stockQuantity: int.tryParse(v.stockController.text) ?? 0,
            unit: v.unitController.text,
            isDefault: v.isDefault,
            discountPercentage: v.discountController.text.isEmpty
                ? null
                : double.tryParse(v.discountController.text),
          );
        }).toList(),
      );

      // Validate request
      final validationError = request.validate();
      if (validationError != null) {
        // ✅ Close loading dialog BEFORE showing error
        if (mounted) {
          Navigator.of(context).pop(); // Close loading dialog
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(validationError),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (!mounted) return;

      // ✅ Call Cubit to create product (async, không await)
      context.read<ProductsCubit>().createProduct(request);

      // ✅ Close loading dialog
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
      }

      // ✅ THAY ĐỔI: Thay vì navigate back, reset form và show success
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '✅ Tạo sản phẩm thành công! Có thể tiếp tục thêm sản phẩm mới.',
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Reset form để user có thể thêm tiếp
        _resetForm();
      }
    } catch (e) {
      // ✅ Close loading dialog on error
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
      }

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
    return AdminLayout(
      pageTitle: 'Thêm Sản phẩm',
      currentRoute: '/manage/products',
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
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
    // ✅ Get current tab/page from URL
    final uri = GoRouterState.of(context).uri;
    final pathSegments = uri.pathSegments;
    final currentTab = pathSegments.length > 3 ? pathSegments[3] : 'all';
    final currentPage = pathSegments.length > 4 ? pathSegments[4] : '1';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 900;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HÀNG 1: Tiêu đề + Nút Back
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () =>
                      context.go('/manage/products/$currentTab/$currentPage'),
                  tooltip: 'Quay lại',
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Thêm Sản phẩm mới',
                        style: GoogleFonts.montserrat(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AdminColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Điền thông tin chi tiết cho sản phẩm của bạn',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: AdminColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // HÀNG 2: Desktop layout (màn hình lớn)
            if (!isSmallScreen) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  // Nút kho ảnh
                  OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => const BulkImageUploadDialog(),
                      );
                    },
                    icon: const Icon(Icons.photo_library, size: 18),
                    label: Text(
                      'Kho ảnh',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminColors.primary,
                      side: const BorderSide(color: AdminColors.primary),
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Nút tải định dạng Excel
                  OutlinedButton.icon(
                    onPressed: () => _downloadExcelTemplate(context),
                    icon: const Icon(Icons.file_download, size: 18),
                    label: Text(
                      'Tải định dạng Excel',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminColors.primary,
                      side: const BorderSide(color: AdminColors.primary),
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Nút tải Excel thêm sản phẩm
                  OutlinedButton.icon(
                    onPressed: () async {
                      final result = await showDialog<bool>(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const ProductImportDialog(),
                      );
                      if (result == true) {
                        if (mounted) {
                          context.go(
                            '/manage/products/$currentTab/$currentPage',
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.upload_file, size: 18),
                    label: Text(
                      'Tải Excel thêm sản phẩm',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminColors.primary,
                      side: const BorderSide(color: AdminColors.primary),
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Nút Hủy bỏ
                  TextButton(
                    onPressed: () =>
                        context.go('/manage/products/$currentTab/$currentPage'),
                    child: Text(
                      'Hủy bỏ',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        color: AdminColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Nút Lưu sản phẩm
                  ElevatedButton.icon(
                    onPressed: _saveProduct,
                    icon: const Icon(Icons.save),
                    label: Text(
                      'Lưu sản phẩm',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                      ),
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

            // HÀNG 2 & 3: Mobile layout (màn hình nhỏ)
            if (isSmallScreen) ...[
              const SizedBox(height: 12),
              // Hàng các nút thao tác
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => const BulkImageUploadDialog(),
                      );
                    },
                    icon: const Icon(Icons.photo_library, size: 16),
                    label: Text(
                      'Kho ảnh',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminColors.primary,
                      side: const BorderSide(color: AdminColors.primary),
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _downloadExcelTemplate(context),
                    icon: const Icon(Icons.file_download, size: 16),
                    label: Text(
                      'Tải Excel mẫu',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminColors.primary,
                      side: const BorderSide(color: AdminColors.primary),
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final result = await showDialog<bool>(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const ProductImportDialog(),
                      );
                      if (result == true) {
                        if (mounted) {
                          context.go(
                            '/manage/products/$currentTab/$currentPage',
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.upload_file, size: 16),
                    label: Text(
                      'Import Excel',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminColors.primary,
                      side: const BorderSide(color: AdminColors.primary),
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Hàng Hủy bỏ và Lưu sản phẩm
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => context.go(
                        '/manage/products/$currentTab/$currentPage',
                      ),
                      child: Text(
                        'Hủy bỏ',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _saveProduct,
                      icon: const Icon(Icons.save, size: 18),
                      label: Text(
                        'Lưu sản phẩm',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  // --- Các Card Widget ---

  Widget _buildLeftColumn() {
    return Column(
      children: [
        _buildMainInfoCard(),
        const SizedBox(height: 24),
        _buildImageCard(),
        const SizedBox(height: 24),
        _buildVariantCard(),
      ],
    );
  }

  Widget _buildRightColumn() {
    return Column(
      children: [
        _buildStatusCard(),
        const SizedBox(height: 24),
        _buildOrganizationCard(),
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
            label: 'Tên sản phẩm',
            validator: Validators.required,
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _descriptionController,
            label: 'Mô tả',
            maxLines: 5,
          ),
        ],
      ),
    );
  }

  Widget _buildImageCard() {
    return _buildCard(
      title: 'Hình ảnh sản phẩm',
      child: Column(
        children: [
          ..._images.asMap().entries.map((entry) {
            int idx = entry.key;
            _ProductImageForm imgForm = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      border: Border.all(color: AdminColors.border),
                      borderRadius: BorderRadius.circular(8),
                      color: AdminColors.background,
                    ),
                    child: imgForm.pickedFile == null
                        ? const Icon(
                            Icons.image_outlined,
                            color: AdminColors.textHint,
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: kIsWeb
                                ? Image.network(
                                    imgForm.pickedFile!.path,
                                    fit: BoxFit.cover,
                                  )
                                : Image.file(
                                    File(imgForm.pickedFile!.path),
                                    fit: BoxFit.cover,
                                  ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextButton(
                          onPressed: () => _pickImage(idx),
                          child: Text(
                            imgForm.pickedFile == null
                                ? 'Chọn ảnh'
                                : 'Thay đổi ảnh',
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (imgForm.pickedFile != null)
                          Text(
                            imgForm.pickedFile!.name,
                            style: GoogleFonts.montserrat(
                              fontSize: 11,
                              color: AdminColors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                      ],
                    ),
                  ),
                  Tooltip(
                    message: 'Đặt làm ảnh chính',
                    child: Radio(
                      value: true,
                      groupValue: imgForm.isMain,
                      onChanged: (bool? value) {
                        if (value == true) {
                          _setMainImage(idx);
                        }
                      },
                      activeColor: AdminColors.primary,
                    ),
                  ),
                  if (_images.length > 1)
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AdminColors.error,
                      ),
                      onPressed: () => _removeImageField(idx),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          TextButton.icon(
            icon: const Icon(Icons.add_photo_alternate_outlined, size: 16),
            label: Text(
              'Thêm hình ảnh',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
            ),
            onPressed: () => _addImageField(),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantCard() {
    return _buildCard(
      title: 'Biến thể & Giá',
      child: Column(
        children: [
          ..._variants.asMap().entries.map((entry) {
            int idx = entry.key;
            _ProductVariantForm v = entry.value;
            return Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Biến thể ${idx + 1}',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      if (_variants.length > 1)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AdminColors.error,
                            size: 20,
                          ),
                          onPressed: () => _removeVariantField(idx),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTextFormField(
                    controller: v.nameController,
                    label: 'Tên biến thể (ví dụ: 500g, 1kg)',
                    validator: Validators.required,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextFormField(
                          controller: v.priceController,
                          label: 'Giá (đ)',
                          keyboardType: TextInputType.number,
                          validator: Validators.required,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextFormField(
                          controller: v.discountController,
                          label: '% Giảm giá (ví dụ: 10)',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextFormField(
                          controller: v.stockController,
                          label: 'Tồn kho',
                          keyboardType: TextInputType.number,
                          validator: Validators.required,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextFormField(
                          controller: v.unitController,
                          label: 'Đơn vị (kg, gói)',
                          validator: Validators.required,
                        ),
                      ),
                    ],
                  ),
                  CheckboxListTile(
                    title: Text(
                      'Đặt làm mặc định',
                      style: GoogleFonts.montserrat(fontSize: 12),
                    ),
                    value: v.isDefault,
                    onChanged: (bool? value) {
                      if (value == true) {
                        _setDefaultVariant(idx);
                      }
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    activeColor: AdminColors.primary,
                  ),
                ],
              ),
            );
          }),
          TextButton.icon(
            icon: const Icon(Icons.add_circle_outline, size: 16),
            label: Text(
              'Thêm biến thể',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
            ),
            onPressed: _addVariantField,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return _buildCard(
      title: 'Trạng thái',
      child: Column(
        children: [
          SwitchListTile(
            title: Text(
              'Hoạt động',
              style: GoogleFonts.montserrat(fontSize: 12),
            ),
            subtitle: Text(
              'Sản phẩm sẽ được hiển thị cho khách hàng.',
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
          SwitchListTile(
            title: Text('Nổi bật', style: GoogleFonts.montserrat(fontSize: 12)),
            subtitle: Text(
              'Sản phẩm sẽ hiển thị ở trang chủ.',
              style: GoogleFonts.montserrat(
                fontSize: 11,
                color: AdminColors.textSecondary,
              ),
            ),
            value: _isFeatured,
            onChanged: (val) => setState(() => _isFeatured = val),
            activeColor: AdminColors.success,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildOrganizationCard() {
    return _buildCard(
      title: 'Tổ chức',
      child: _isLoadingDropdowns
          ? Column(
              children: [
                // Skeleton cho Category dropdown
                _buildSkeletonDropdown(),
                const SizedBox(height: 16),
                // Skeleton cho Supplier dropdown
                _buildSkeletonDropdown(),
              ],
            )
          : Column(
              children: [
                _buildDropdown(
                  label: 'Danh mục',
                  value: _selectedCategoryId,
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedCategoryId = val),
                  validator: Validators.required,
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Nhà cung cấp',
                  value: _selectedSupplierId,
                  items: _suppliers.map((supplier) {
                    return DropdownMenuItem(
                      value: supplier.id,
                      child: Text(supplier.name),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedSupplierId = val),
                  validator: Validators.required,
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

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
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
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.montserrat(
          color: AdminColors.textSecondary,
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
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items,
      onChanged: onChanged,
      validator: validator,
      hint: Text(
        'Chọn $label',
        style: GoogleFonts.montserrat(
          fontSize: 12,
          color: AdminColors.textSecondary,
        ),
      ),
      style: GoogleFonts.montserrat(
        fontSize: 12,
        color: AdminColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.montserrat(
          color: AdminColors.textSecondary,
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
      ),
    );
  }

  /// Skeleton loading cho dropdown
  Widget _buildSkeletonDropdown() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Label skeleton
            Container(
              width: 80,
              height: 10,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            // Value skeleton
            Container(
              width: double.infinity,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
