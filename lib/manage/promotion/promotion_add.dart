import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';
import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/model/campain_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/model/campain_product.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/BLoCPattern/core/widgets/cached_image_widget.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/image_cache.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

// --- Helper Validator ---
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

class PromotionAddScreen extends StatefulWidget {
  final String? tab;
  final String? page;

  const PromotionAddScreen({Key? key, this.tab, this.page}) : super(key: key);

  @override
  State<PromotionAddScreen> createState() => _PromotionAddScreenState();
}

class _PromotionAddScreenState extends State<PromotionAddScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers cho Form
  final _campaignNameController = TextEditingController();
  final _slugController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _displayOrderController = TextEditingController(text: '0');
  final _discountValueController = TextEditingController();

  // State
  late DateTime _startDate;
  late DateTime _endDate;
  bool _isActive = true;
  CampaignType? _campaignType;
  XFile? _coverImage;

  // State cho việc chọn sản phẩm
  Map<String, bool> _selectedProducts = {}; // Map<product_id, isSelected>
  Map<String, ProductResponse> _selectedProductsCache =
      {}; // 🎯 Cache thông tin sản phẩm đã chọn (giữ khi chuyển trang)
  String? _selectedCategoryFilter; // Dùng để lọc bảng (null = 'all')
  bool _selectAllInCategory = false; // State cho checkbox "Chọn tất cả"

  // State cho phân trang
  int _productSelectPage = 0; // Trang của bảng CHỌN (0-based)
  final int _productSelectItemsPerPage = 10;

  // 🎯 Real data for dropdowns (loaded from API)
  List<CategoryModel> _categories = [];
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();

    // ✅ Initialize dates - normalize về đầu ngày (00:00:00)
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _endDate = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 30));

    _loadCategories(); // 🎯 Load categories for dropdown
    _loadProductsForCampaign(); // 🎯 Load products for campaign
  }

  /// 🎯 Load categories for dropdown filter
  Future<void> _loadCategories() async {
    print('[PromotionAdd] Loading categories...');

    try {
      final categories = await context
          .read<CategoriesCubit>()
          .getActiveCategoriesForDropdown(onDataReceived: null);

      if (mounted) {
        setState(() {
          _categories = categories;
          _isLoadingCategories = false;
        });
        print('✅ [PromotionAdd] Loaded ${_categories.length} categories');
      }
    } catch (e) {
      print('[PromotionAdd] Error loading categories: $e');
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
        });
      }
    }
  }

  /// 🎯 Load products for campaign with SWR pattern
  void _loadProductsForCampaign() {
    print(
      '[PromotionAdd] Loading products - categoryId: $_selectedCategoryFilter, page: $_productSelectPage',
    );
    context.read<CampaignsCubit>().loadProductsForCampaignWithSWR(
      categoryId: _selectedCategoryFilter, // null = all categories
      page: _productSelectPage,
      size: _productSelectItemsPerPage,
    );
  }

  @override
  void dispose() {
    _campaignNameController.dispose();
    _slugController.dispose();
    _descriptionController.dispose();
    _displayOrderController.dispose();
    _discountValueController.dispose();
    super.dispose();
  }

  // Hàm chọn ngày (Không đổi)
  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );
    if (picked != null &&
        picked != DateTimeRange(start: _startDate, end: _endDate)) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  // Hàm chọn ảnh banner (Không đổi)
  Future<void> _pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _coverImage = image;
      });
    }
  }

  // Hàm tick "Chọn tất cả (theo bộ lọc)"
  void _toggleSelectAll(
    bool? value,
    List<ProductResponse> currentFilteredProducts,
  ) {
    setState(() {
      _selectAllInCategory = value ?? false;
      for (var product in currentFilteredProducts) {
        _selectedProducts[product.id] = _selectAllInCategory;
        // 🎯 Cache product info khi chọn
        if (_selectAllInCategory) {
          _selectedProductsCache[product.id] = product;
        } else {
          _selectedProductsCache.remove(product.id);
        }
      }
    });
  }

  // Hàm bỏ tick sản phẩm (từ bảng Tóm tắt)
  void _unselectProduct(String productId) {
    setState(() {
      _selectedProducts[productId] = false;
      _selectedProductsCache.remove(productId); // 🎯 Xóa khỏi cache
    });
  }

  // ✅ Lưu promotion campaign với upload image
  void _savePromotion() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng điền đầy đủ các trường bắt buộc'),
          backgroundColor: AdminColors.error,
        ),
      );
      return;
    }

    // 1. Lấy danh sách sản phẩm đã chọn
    final List<String> selectedProductIds = [];
    _selectedProducts.forEach((productId, isSelected) {
      if (isSelected) {
        selectedProductIds.add(productId);
      }
    });

    if (selectedProductIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bạn phải chọn ít nhất 1 sản phẩm để áp dụng'),
          backgroundColor: AdminColors.error,
        ),
      );
      return;
    }

    // ✅ Show loading overlay with skeleton (giống product_add.dart)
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
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 0.6,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AdminColors.primary.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(2),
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
      // 2. Upload cover image if exists (using Cloudinary)
      String? coverBannerUrl;
      if (_coverImage != null) {
        print('[PromotionAdd] 📤 Uploading cover image to Cloudinary...');
        final imageCacheService =
            ImageCacheService(); // ✅ Create instance directly

        final bytes = await _coverImage!.readAsBytes();
        final filename = _coverImage!.name;

        coverBannerUrl = await imageCacheService.uploadImageFromBytesWithCache(
          bytes: bytes,
          filename: filename,
          folder: 'promotions',
        );
        print('[PromotionAdd] ✅ Cover uploaded: $coverBannerUrl');
      }

      // 3. Tạo ProductDiscountRequest từ selected products
      final products = selectedProductIds.map((productId) {
        return ProductDiscountRequest(
          productId: productId,
          discountType: DiscountType.percentage,
          discountValue: double.tryParse(_discountValueController.text) ?? 0.0,
        );
      }).toList();

      // 4. Tạo PromotionCampaignCreateRequest
      final request = PromotionCampaignCreateRequest(
        campaignName: _campaignNameController.text.trim(),
        slug: _slugController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        isActive: _isActive,
        coverBannerUrl: coverBannerUrl,
        urlViewAll: null, // ✅ Removed - not needed
        campaignType: _campaignType?.value,
        // ❌ Đã bỏ displayOrder - server sẽ tự thêm order lớn nhất
        discountPercentage: _discountValueController.text.isEmpty
            ? null
            : double.tryParse(_discountValueController.text),
        products: products,
      );

      // 🐛 DEBUG: Print request để kiểm tra
      print('📤 [PromotionAdd] Request data:');
      print('  - campaignName: ${request.campaignName}');
      print('  - slug: ${request.slug}');
      print('  - startDate: ${request.startDate}');
      print('  - endDate: ${request.endDate}');
      print('  - campaignType: ${request.campaignType}');
      print('  - discountPercentage: ${request.discountPercentage}');
      print('  - products count: ${request.products.length}');
      print('  - JSON: ${request.toJson()}');

      if (!mounted) return;

      // 5. ✅ Lấy tab/page từ path parameters
      final uri = GoRouterState.of(context).uri;
      final pathSegments = uri.pathSegments;

      // Path: /manage/promotions/add/:tab/:page
      final currentTab = pathSegments.length > 3 ? pathSegments[3] : 'all';
      final currentPage = pathSegments.length > 4 ? pathSegments[4] : '1';

      print(
        '🔍 [PromotionAdd] Navigating back to: /manage/promotions?tab=$currentTab&page=$currentPage',
      );

      // 6. ✅ Gọi Cubit để create campaign (BlocListener sẽ handle success/error)
      context.read<CampaignsCubit>().createCampaign(request);

      // ✅ Close loading dialog
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
      }

      // 7. ✅ Navigate back NGAY - không chờ response
      // BlocListener ở list screen sẽ trigger reload khi nhận CampaignOperationSuccess
      if (mounted) {
        // ✅ Navigate với QUERY PARAMS (promotions dùng query params, không phải path params)
        context.go('/manage/promotions?tab=$currentTab&page=$currentPage');
      }
    } catch (e) {
      print('[PromotionAdd] ❌ Error: $e');

      // ✅ Close loading dialog on error
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      pageTitle: 'Tạo Chiến dịch',
      currentRoute: '/manage/promotions',
      child: Form(
        key: _formKey,
        child: BlocConsumer<CampaignsCubit, CampaignsState>(
          listener: (context, state) {
            // Handle error
            if (state is CampaignProductsError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Lỗi: ${state.message}'),
                  backgroundColor: AdminColors.error,
                ),
              );
            }
          },
          builder: (context, state) {
            // Extract products from state
            List<ProductResponse> products = [];
            int totalPages = 1;
            bool isLoading = state is CampaignProductsLoading;

            if (state is CampaignProductsLoaded) {
              products = state.products;
              totalPages = state.totalPages;

              // Update selectAll checkbox state
              if (products.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    final allSelected = products.every(
                      (p) => _selectedProducts[p.id] == true,
                    );
                    if (_selectAllInCategory != allSelected) {
                      setState(() {
                        _selectAllInCategory = allSelected;
                      });
                    }
                  }
                });
              }
            }

            // Get selected products for summary - 🎯 Lấy từ cache thay vì trang hiện tại
            final selectedProducts = _selectedProductsCache.values.toList();

            return SingleChildScrollView(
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
                            Expanded(
                              flex: 2,
                              child: _buildLeftColumn(
                                products,
                                totalPages,
                                isLoading,
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(flex: 1, child: _buildRightColumn()),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            _buildLeftColumn(products, totalPages, isLoading),
                            const SizedBox(height: 24),
                            _buildRightColumn(),
                          ],
                        );
                      }
                    },
                  ),

                  // Tóm tắt (Hiển thị ở dưới cùng)
                  const SizedBox(height: 24),
                  _buildSummaryCard(selectedProducts),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    // (Không đổi)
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

                  // Path: /manage/promotions/add/:tab/:page
                  final currentTab = pathSegments.length > 3
                      ? pathSegments[3]
                      : 'all';
                  final currentPage = pathSegments.length > 4
                      ? pathSegments[4]
                      : '1';

                  // ✅ Navigate với QUERY PARAMS (promotions dùng query params, không phải path params)
                  context.go(
                    '/manage/promotions?tab=$currentTab&page=$currentPage',
                  );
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
                      'Tạo Chiến dịch Khuyến mãi',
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

                // Path: /manage/promotions/add/:tab/:page
                final currentTab = pathSegments.length > 3
                    ? pathSegments[3]
                    : 'all';
                final currentPage = pathSegments.length > 4
                    ? pathSegments[4]
                    : '1';

                // ✅ Navigate với QUERY PARAMS (promotions dùng query params, không phải path params)
                context.go(
                  '/manage/promotions?tab=$currentTab&page=$currentPage',
                );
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
              onPressed: _savePromotion,
              icon: const Icon(Icons.save),
              label: Text(
                'Lưu chiến dịch',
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

  Widget _buildLeftColumn(
    List<ProductResponse> products,
    int totalPages,
    bool isLoading,
  ) {
    return Column(
      children: [
        _buildMainInfoCard(),
        const SizedBox(height: 24),
        _buildProductSelectionCard(products, totalPages, isLoading),
      ],
    );
  }

  Widget _buildMainInfoCard() {
    return _buildCard(
      title: 'Thông tin cơ bản',
      child: Column(
        children: [
          _buildTextFormField(
            controller: _campaignNameController,
            label: 'Tên chiến dịch',
            validator: Validators.required,
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _slugController,
            label: 'Slug (URL thân thiện)',
            hint: 'ví dụ: flash-sale-2025',
            validator: Validators.required,
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _descriptionController,
            label: 'Mô tả',
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  // *** HÀM ĐÃ ĐƯỢC CẬP NHẬT (thêm 1 param) ***
  Widget _buildProductSelectionCard(
    List<ProductResponse> products,
    int totalPages,
    bool isLoading,
  ) {
    return _buildCard(
      title: 'Sản phẩm áp dụng',
      child: Column(
        children: [
          // Filter theo danh mục
          Row(
            children: [
              Expanded(
                child: _isLoadingCategories
                    ? _buildSkeletonDropdown()
                    : DropdownButtonFormField<String>(
                        value: _selectedCategoryFilter,
                        decoration: _buildInputDecoration(
                          label: 'Lọc theo danh mục',
                        ),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(
                              'Tất cả danh mục',
                              style: GoogleFonts.montserrat(fontSize: 12),
                            ),
                          ),
                          ..._categories.map(
                            (category) => DropdownMenuItem(
                              value: category.id,
                              child: Text(
                                category.name,
                                style: GoogleFonts.montserrat(fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedCategoryFilter = val;
                            _productSelectPage =
                                0; // Reset về trang 0 (API 0-based)
                          });
                          _loadProductsForCampaign(); // Load lại products
                        },
                      ),
              ),
              const SizedBox(width: 8),
              // Checkbox "Chọn tất cả"
              Tooltip(
                message:
                    'Chọn tất cả sản phẩm trong danh mục đã lọc (${products.length} sản phẩm)',
                child: Checkbox(
                  value: _selectAllInCategory,
                  onChanged: (val) {
                    _toggleSelectAll(val, products);
                  },
                ),
              ),
              Text('Tất cả', style: GoogleFonts.montserrat(fontSize: 11)),
            ],
          ),
          const SizedBox(height: 16),
          // Bảng chọn sản phẩm
          Container(
            height: 400,
            decoration: BoxDecoration(
              border: Border.all(color: AdminColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: isLoading
                ? _buildProductSkeletonList()
                : products.isEmpty
                ? Center(
                    child: Text(
                      'Không có sản phẩm',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: AdminColors.textHint,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final isSelected = _selectedProducts[product.id] ?? false;

                      return CheckboxListTile(
                        value: isSelected,
                        onChanged: (bool? value) {
                          setState(() {
                            _selectedProducts[product.id] = value ?? false;
                            // 🎯 Cache/remove product info
                            if (value == true) {
                              _selectedProductsCache[product.id] = product;
                            } else {
                              _selectedProductsCache.remove(product.id);
                            }
                          });
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                        secondary: SizedBox(
                          width: 40,
                          height: 40,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: CachedImageWidget(
                              imageUrl: product.mainImageUrl ?? '',
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        title: Text(
                          product.name,
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (product.variants.isNotEmpty)
                              Text(
                                'SKU: ${product.variants.first.sku ?? "N/A"}',
                                style: GoogleFonts.montserrat(
                                  fontSize: 10,
                                  color: AdminColors.textHint,
                                ),
                              ),
                            Row(
                              children: [
                                if (product.variants.isNotEmpty)
                                  Text(
                                    'Giá: ${NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(product.variants.first.price)}',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 11,
                                      color: AdminColors.primary,
                                    ),
                                  ),
                                const SizedBox(width: 12),
                                if (product.variants.isNotEmpty)
                                  Text(
                                    'Tồn kho: ${product.variants.first.stockQuantity}',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 11,
                                      color:
                                          product.variants.first.stockQuantity >
                                              0
                                          ? AdminColors.success
                                          : AdminColors.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          // Phân trang cho bảng sản phẩm
          _buildProductPagination('select', totalPages),
        ],
      ),
    );
  }

  // *** HÀM ĐÃ ĐƯỢC CẬP NHẬT ***
  Widget _buildSummaryCard(List<ProductResponse> selectedProducts) {
    return _buildCard(
      title: 'Sản phẩm đã chọn (${selectedProducts.length})',
      child: Column(
        children: [
          if (selectedProducts.isEmpty)
            Container(
              height: 100,
              child: Center(
                child: Text(
                  'Chưa chọn sản phẩm nào.',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: AdminColors.textHint,
                  ),
                ),
              ),
            )
          else
            // Bảng tóm tắt (hiển thị tất cả - không phân trang)
            Container(
              constraints: BoxConstraints(maxHeight: 300),
              decoration: BoxDecoration(
                border: Border.all(color: AdminColors.border),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: selectedProducts.length,
                itemBuilder: (context, index) {
                  final product = selectedProducts[index];
                  return ListTile(
                    dense: true,
                    leading: SizedBox(
                      width: 30,
                      height: 30,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: CachedImageWidget(
                          imageUrl: product.mainImageUrl ?? '',
                          width: 30,
                          height: 30,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    title: Text(
                      product.name,
                      style: GoogleFonts.montserrat(fontSize: 12),
                    ),
                    subtitle: product.variants.isNotEmpty
                        ? Text(
                            'SKU: ${product.variants.first.sku ?? "N/A"} | Giá: ${NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(product.variants.first.price)}',
                            style: GoogleFonts.montserrat(
                              fontSize: 11,
                              color: AdminColors.textSecondary,
                            ),
                          )
                        : null,
                    trailing: IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        color: AdminColors.error,
                        size: 18,
                      ),
                      onPressed: () {
                        _unselectProduct(product.id);
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // *** HÀM ĐƯỢC NÂNG CẤP: PHÂN TRANG CHO 2 BẢNG ***
  Widget _buildProductPagination(String type, int totalPages) {
    // API dùng 0-based, UI dùng 1-based
    int currentPage = _productSelectPage + 1; // Chỉ dùng cho 'select'

    // Không hiển thị nếu chỉ có 1 trang hoặc type không phải 'select'
    if (type != 'select' || totalPages <= 1) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Trang $currentPage / $totalPages',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
          IconButton(
            iconSize: 20,
            onPressed: _productSelectPage > 0
                ? () {
                    setState(() {
                      _productSelectPage--;
                    });
                    _loadProductsForCampaign();
                  }
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            iconSize: 20,
            onPressed: currentPage < totalPages
                ? () {
                    setState(() {
                      _productSelectPage++;
                    });
                    _loadProductsForCampaign();
                  }
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  // --- CỘT PHẢI ---

  Widget _buildRightColumn() {
    return Column(
      children: [
        _buildScheduleCard(),
        const SizedBox(height: 24),
        _buildDisplayCard(),
        const SizedBox(height: 24),
        _buildDiscountCard(),
      ],
    );
  }

  Widget _buildScheduleCard() {
    // (Không đổi)
    return _buildCard(
      title: 'Thời gian & Trạng thái',
      child: Column(
        children: [
          _buildInfoRow(
            'Ngày bắt đầu',
            DateFormat('dd/MM/yyyy').format(_startDate),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            'Ngày kết thúc',
            DateFormat('dd/MM/yyyy').format(_endDate),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _selectDateRange,
              icon: const Icon(Icons.calendar_today, size: 16),
              label: Text(
                'Chọn khoảng ngày',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const Divider(height: 24),
          SwitchListTile(
            title: Text(
              'Kích hoạt chiến dịch',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              _isActive ? 'Chiến dịch sẽ hiển thị' : 'Chiến dịch đang tắt',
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
        ],
      ),
    );
  }

  Widget _buildDisplayCard() {
    // (Không đổi)
    return _buildCard(
      title: 'Hiển thị',
      child: Column(
        children: [
          // ❌ Đã ẩn displayOrder - server tự thêm order lớn nhất
          DropdownButtonFormField<CampaignType>(
            value: _campaignType,
            decoration: _buildInputDecoration(label: 'Loại chiến dịch'),
            hint: Text(
              'Chọn loại chiến dịch',
              style: GoogleFonts.montserrat(fontSize: 12),
            ),
            items: CampaignType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(
                  type.displayName, // ✅ Hiển thị tên tiếng Việt
                  style: GoogleFonts.montserrat(fontSize: 12),
                ),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _campaignType = val;
              });
            },
            validator: (value) =>
                value == null ? 'Trường này là bắt buộc' : null,
          ),
          const SizedBox(height: 16),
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
              child: _coverImage == null
                  ? const Center(
                      child: Icon(
                        Icons.add_a_photo_outlined,
                        color: AdminColors.textHint,
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: kIsWeb
                          ? Image.network(_coverImage!.path, fit: BoxFit.cover)
                          : Image.file(
                              File(_coverImage!.path),
                              fit: BoxFit.cover,
                            ),
                    ),
            ),
          ),
          Text(
            'Ảnh bìa (Cover Banner)',
            style: GoogleFonts.montserrat(
              fontSize: 10,
              color: AdminColors.textHint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountCard() {
    // Chỉ giữ lại phần trăm giảm giá
    return _buildCard(
      title: 'Giảm giá áp dụng',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mức giảm theo phần trăm này sẽ áp dụng cho TẤT CẢ sản phẩm bạn đã chọn ở trên.',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _discountValueController,
            label: 'Phần trăm giảm (%)',
            hint: 'Ví dụ: 10, 25, 50',
            keyboardType: TextInputType.number,
            validator: Validators.isNumber,
          ),
          const SizedBox(height: 8),
          Text(
            'Nhập giá trị từ 0-100',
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

  /// Skeleton loading cho bảng sản phẩm
  Widget _buildProductSkeletonList() {
    return ListView.builder(
      itemCount: 8, // Hiển thị 8 skeleton items
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              // Checkbox skeleton
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 16),
              // Image skeleton
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              // Text content skeleton
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product name skeleton
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // SKU skeleton
                    Container(
                      height: 10,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Price & stock skeleton
                    Row(
                      children: [
                        Container(
                          height: 11,
                          width: 80,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          height: 11,
                          width: 60,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Skeleton loading cho dropdown danh mục
  Widget _buildSkeletonDropdown() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AdminColors.border),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[50],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Label skeleton
          Container(
            width: 100,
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
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    // (Không đổi)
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
    // (Không đổi)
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
    // (Không đổi)
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: GoogleFonts.montserrat(fontSize: 12),
      decoration: _buildInputDecoration(label: label, hint: hint),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isTotal = false}) {
    // (Không đổi)
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: isTotal ? 14 : 12,
            color: isTotal
                ? AdminColors.textPrimary
                : AdminColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: isTotal ? 16 : 13,
              color: AdminColors.textPrimary,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
