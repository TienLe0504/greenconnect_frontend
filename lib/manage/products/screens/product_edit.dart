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
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/update_product.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:image_picker/image_picker.dart';

// --- Helper Validator (Copy từ file Add) ---
class Validators {
  static String? required(String? value) {
    if (value == null || value.isEmpty) {
      return 'Trường này là bắt buộc';
    }
    return null;
  }
}
// -----------------------------------------

// Helper class cho Biến thể (Thêm 'id' để theo dõi)
class _ProductVariantForm {
  final String? id; // ID của biến thể đã có
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController unitController = TextEditingController();
  final TextEditingController discountController = TextEditingController();
  bool isDefault = false;
  bool isActive = true; // ✅ Toggle active/inactive variant

  _ProductVariantForm({
    this.id,
    String initialName = '',
    double initialPrice = 0,
    int initialStock = 0,
    String initialUnit = '',
    double? initialDiscount,
    this.isDefault = false,
    this.isActive = true, // ✅ Default active
  }) {
    nameController.text = initialName;
    priceController.text = initialPrice.toStringAsFixed(0);
    stockController.text = initialStock.toString();
    unitController.text = initialUnit;
    discountController.text = initialDiscount?.toStringAsFixed(0) ?? '';
  }

  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    unitController.dispose();
    discountController.dispose();
  }
}

// Helper class cho Hình ảnh (Nâng cấp để xử lý cả URL cũ và File mới)
class _ProductImageForm {
  final String? id; // ID của ảnh đã có
  String? existingMediaUrl; // URL của ảnh đã có
  XFile? pickedFile; // File ảnh mới chọn
  bool isMain = false;

  _ProductImageForm({
    this.id,
    this.existingMediaUrl,
    this.pickedFile,
    this.isMain = false,
  });

  void dispose() {}
}

class ProductEditScreen extends StatefulWidget {
  final String productId; // *** THAY ĐỔI: Nhận ID từ router ***

  const ProductEditScreen({
    Key? key,
    required this.productId, // *** THAY ĐỔI ***
  }) : super(key: key);

  @override
  State<ProductEditScreen> createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends State<ProductEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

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

  // *** State cho việc tải dữ liệu (managed by Cubit) ***
  bool _isLoading = true;
  ProductResponse? _product; // Sản phẩm sẽ được fetch về

  @override
  void initState() {
    super.initState();
    // ✅ Load dropdowns and fetch product details
    _loadDropdownData();
    _fetchProductDetails();
  }

  /// 🎯 Load suppliers and categories for dropdowns
  Future<void> _loadDropdownData() async {
    print('[ProductEdit] Loading dropdown data...');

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
          '✅ [ProductEdit] Loaded ${_suppliers.length} suppliers, ${_categories.length} categories',
        );
      }
    } catch (e) {
      print('[ProductEdit] Error loading dropdowns: $e');
      if (mounted) {
        setState(() {
          _isLoadingDropdowns = false;
        });
      }
    }
  }

  Future<void> _fetchProductDetails() async {
    setState(() => _isLoading = true);

    try {
      // ✅ Call Cubit to get product by ID (returns ProductResponse directly)
      final productResponse = await context
          .read<ProductsCubit>()
          .getProductById(widget.productId);

      if (!mounted) return;

      setState(() {
        _product = productResponse;
        _isLoading = false;
      });

      // ✅ Populate form from product (productResponse is the product)
      _nameController.text = productResponse.name;
      _descriptionController.text = productResponse.description ?? '';
      _isActive = productResponse.isActive;
      _isFeatured = productResponse.isFeatured;
      _selectedCategoryId = productResponse.category?.id;
      _selectedSupplierId = productResponse.supplier?.id;

      // ✅ Load variants
      _variants.clear();
      for (var variant in productResponse.variants) {
        _variants.add(
          _ProductVariantForm(
            id: variant.id,
            initialName: variant.name,
            initialPrice: variant.price,
            initialStock: variant.stockQuantity,
            initialUnit: variant.unit,
            initialDiscount: variant.discountPercentage,
            isDefault: variant.isDefault,
            isActive: variant.isActive, // ✅ Load isActive
          ),
        );
      }

      // ✅ Load images
      _images.clear();
      for (var image in productResponse.images) {
        _images.add(
          _ProductImageForm(
            id: image.id,
            existingMediaUrl: image.mediaUrl,
            isMain: image.isMain,
          ),
        );
      }

      // Ensure at least 1 image slot
      if (_images.isEmpty) {
        _addImageField(isMain: true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi tải sản phẩm: $e'),
            backgroundColor: Colors.red,
          ),
        );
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

  // --- Các hàm quản lý Biến thể & Hình ảnh ---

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
      final newImage = _ProductImageForm(isMain: isMain);
      _images.add(newImage);
      if (isMain) _setMainImage(_images.length - 1);
    });
  }

  void _removeImageField(int index) {
    setState(() {
      _images[index].dispose();
      _images.removeAt(index);
      // Nếu xóa ảnh chính, chọn ảnh đầu tiên làm ảnh chính mới
      if (_images.isNotEmpty && !_images.any((img) => img.isMain)) {
        _images.first.isMain = true;
      }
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
        _images[index].existingMediaUrl = null; // Hủy URL cũ nếu chọn file mới
        // ✅ Xóa id cũ để backend tạo record mới (không update ảnh cũ)
        _images[index] = _ProductImageForm(
          id: null, // ✅ Bỏ id cũ
          pickedFile: image,
          isMain: _images[index].isMain,
        );
      });
    }
  }

  // --- HÀM LƯU (CẬP NHẬT) ---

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
    if (!_images.any(
      (img) => img.pickedFile != null || img.existingMediaUrl != null,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ít nhất 1 hình ảnh')),
      );
      return;
    }

    // ✅ Show loading overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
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
                  'Đang cập nhật sản phẩm...',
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
      // Step 1: Upload new images (if any) to Cloudinary
      print('[ProductEdit] 📤 Processing images...');
      final imageCacheService = ImageCacheService();
      List<UpdateProductImageRequest> finalImages = [];
      String? mainImageUrl;

      for (int i = 0; i < _images.length; i++) {
        final imgForm = _images[i];
        String? urlForPayload;

        if (imgForm.pickedFile != null) {
          // New image: Upload to Cloudinary
          final bytes = await imgForm.pickedFile!.readAsBytes();
          final filename = imgForm.pickedFile!.name;

          urlForPayload = await imageCacheService.uploadImageFromBytesWithCache(
            bytes: bytes,
            filename: filename,
            folder: 'green_connect/products',
          );
          print('[ProductEdit] ✅ New image uploaded ($i): $urlForPayload');
        } else if (imgForm.existingMediaUrl != null) {
          // Existing image: Keep URL
          urlForPayload = imgForm.existingMediaUrl;
        }

        if (urlForPayload != null) {
          finalImages.add(
            UpdateProductImageRequest(
              id: imgForm
                  .id, // ✅ Truyền id từ imgForm (null nếu ảnh mới, có giá trị nếu giữ nguyên)
              mediaType: 'IMAGE',
              mediaUrl: urlForPayload,
              displayOrder: i,
              isMain: imgForm.isMain, // ✅ GỬI FIELD isMain
            ),
          );

          if (imgForm.isMain) {
            mainImageUrl = urlForPayload;
          }
        }
      }

      // Ensure at least one main image
      if (mainImageUrl == null && finalImages.isNotEmpty) {
        mainImageUrl = finalImages.first.mediaUrl;
      }

      // Step 2: Build update request
      final request = UpdateProductRequest(
        name: _nameController.text.trim(), // ✅ Thêm trim()
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(), // ✅ Thêm trim()
        isActive: _isActive,
        isFeatured: _isFeatured,
        categoryId: _selectedCategoryId,
        supplierId: _selectedSupplierId,
        mainImageUrl: mainImageUrl,
        images: finalImages,
        variants: _variants.map((v) {
          return UpdateProductVariantRequest(
            id: v.id, // Keep ID if exists
            name: v.nameController.text,
            price: double.tryParse(v.priceController.text) ?? 0,
            stockQuantity: int.tryParse(v.stockController.text) ?? 0,
            unit: v.unitController.text,
            isDefault: v.isDefault,
            isActive: v.isActive, // ✅ Send isActive
            discountPercentage: v.discountController.text.isEmpty
                ? null
                : double.tryParse(v.discountController.text),
          );
        }).toList(),
      );

      // 🔍 DEBUG: Log số lượng ảnh và IDs
      print('[ProductEdit] 🖼️ Sending ${finalImages.length} images:');
      for (var i = 0; i < finalImages.length; i++) {
        print(
          '  [$i] id: ${finalImages[i].id} | url: ${finalImages[i].mediaUrl?.substring(0, 50)}...',
        );
      }
      print(
        '[ProductEdit] 📊 Original product had ${_product?.images.length} images',
      );
      print(
        '[ProductEdit] 📊 Current _images list has ${_images.length} items',
      );

      // 🔍 DEBUG: Log tên sản phẩm và variants
      print('[ProductEdit] 📝 Product Name: "${request.name}"');
      print('[ProductEdit] 🎨 Sending ${request.variants?.length ?? 0} variants:');
      request.variants?.asMap().forEach((i, v) {
        print('  [$i] id: ${v.id} | name: "${v.name}" | price: ${v.price} | stock: ${v.stockQuantity} | isDefault: ${v.isDefault} | isActive: ${v.isActive}');
      });

      // Validate request
      final validationError = request.validate();
      if (validationError != null) {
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

      // ✅ Call repository trực tiếp để update (không qua Cubit)
      // Vì chúng ta cần await và reload form, không cần trigger state change
      try {
        await context.read<ProductsCubit>().updateProduct(
          widget.productId,
          request,
        );
      } catch (e) {
        // Handle error từ Cubit
        if (mounted) {
          Navigator.of(context).pop(); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return; // Exit early on error
      }

      // ✅ Close loading dialog
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
      }

      // ✅ Show success và reload
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Cập nhật sản phẩm thành công!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Reload product details từ server (sau khi update xong)
        await _fetchProductDetails();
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
      pageTitle: 'Chỉnh sửa Sản phẩm', // Đổi tiêu đề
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

              // *** THAY ĐỔI: Thêm trình tải (loading) ***
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_product == null) // Nếu fetch lỗi
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text('Không thể tải dữ liệu sản phẩm.'),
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
    final currentTab = pathSegments.length > 4 ? pathSegments[4] : 'all';
    final currentPage = pathSegments.length > 5 ? pathSegments[5] : '1';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // --- CỤM TIÊU ĐỀ (ĐÃ BỌC ROW VÀ EXPANDED) ---
        Expanded(
          child: Row(
            children: [
              // --- NÚT BACK ĐÃ THÊM ---
              IconButton(
                icon: const Icon(Icons.arrow_back),
                // ✅ Quay về đúng tab và page
                onPressed: () =>
                    context.go('/manage/products/$currentTab/$currentPage'),
                tooltip: 'Quay lại',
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
                          : 'Chỉnh sửa: ${_product?.name ?? ''}',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cập nhật thông tin chi tiết cho sản phẩm',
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
        ),
        // --- CỤM NÚT LƯU/HỦY ---
        Row(
          children: [
            TextButton(
              // ✅ Quay về đúng tab và page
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
            ElevatedButton.icon(
              onPressed: _isLoading
                  ? null
                  : _saveProduct, // Vô hiệu hóa khi đang tải
              icon: const Icon(Icons.save),
              label: Text(
                'Cập nhật',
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

  // --- Các Card Widget ---

  Widget _buildLeftColumn() {
    return Column(
      children: [
        _buildMainInfoCard(),
        const SizedBox(height: 24),
        _buildImageCard(), // Sẽ cần cập nhật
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
            controller: _nameController, // Đã được gán trong _initForm
            label: 'Tên sản phẩm',
            validator: Validators.required,
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _descriptionController, // Đã được gán trong _initForm
            label: 'Mô tả',
            maxLines: 5,
          ),
        ],
      ),
    );
  }

  // --- CẬP NHẬT _buildImageCard ---
  Widget _buildImageCard() {
    return _buildCard(
      title: 'Hình ảnh sản phẩm',
      child: Column(
        children: [
          ..._images.asMap().entries.map((entry) {
            int idx = entry.key;
            _ProductImageForm imgForm = entry.value;

            // Quyết định widget preview
            Widget previewWidget;
            if (imgForm.pickedFile != null) {
              // 1. Ưu tiên file mới chọn
              previewWidget = kIsWeb
                  ? Image.network(imgForm.pickedFile!.path, fit: BoxFit.cover)
                  : Image.file(
                      File(imgForm.pickedFile!.path),
                      fit: BoxFit.cover,
                    );
            } else if (imgForm.existingMediaUrl != null &&
                imgForm.existingMediaUrl!.isNotEmpty) {
              // 2. Dùng URL cũ
              previewWidget = Image.network(
                imgForm.existingMediaUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) {
                  return const Icon(
                    Icons.broken_image,
                    color: AdminColors.textHint,
                  );
                },
              );
            } else {
              // 3. Ảnh rỗng
              previewWidget = const Icon(
                Icons.image_outlined,
                color: AdminColors.textHint,
              );
            }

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
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: previewWidget,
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
                            (imgForm.pickedFile == null &&
                                    imgForm.existingMediaUrl == null)
                                ? 'Chọn ảnh'
                                : 'Thay đổi ảnh',
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (imgForm.pickedFile != null)
                          Text(
                            imgForm.pickedFile!.name, // Tên file mới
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
                      // ✅ Toggle active/inactive thay vì xóa
                      Row(
                        children: [
                          Text(
                            v.isActive ? 'Hoạt động' : 'Không hoạt động',
                            style: GoogleFonts.montserrat(
                              fontSize: 11,
                              color: v.isActive
                                  ? AdminColors.success
                                  : AdminColors.textSecondary,
                            ),
                          ),
                          Switch(
                            value: v.isActive,
                            onChanged: (value) {
                              setState(() {
                                v.isActive = value;
                              });
                            },
                            activeColor: AdminColors.success,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTextFormField(
                    controller: v.nameController, // Đã gán
                    label: 'Tên biến thể (ví dụ: 500g, 1kg)',
                    validator: Validators.required,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextFormField(
                          controller: v.priceController, // Đã gán
                          label: 'Giá (đ)',
                          keyboardType: TextInputType.number,
                          validator: Validators.required,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextFormField(
                          controller: v.discountController, // Đã gán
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
                          controller: v.stockController, // Đã gán
                          label: 'Tồn kho',
                          keyboardType: TextInputType.number,
                          validator: Validators.required,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextFormField(
                          controller: v.unitController, // Đã gán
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
                    value: v.isDefault, // Đã gán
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
            value: _isActive, // Đã gán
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
            value: _isFeatured, // Đã gán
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
      child: Column(
        children: [
          _buildDropdown(
            label: 'Danh mục',
            value: _selectedCategoryId, // Đã gán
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
            value: _selectedSupplierId, // Đã gán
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

  // --- Helper Widgets (Không đổi) ---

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
    required void Function(String?)? onChanged,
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
}
