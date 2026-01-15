import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';
import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/model/campain_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/model/campain_product.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_update.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/PageProductInCampaignResponse.dart';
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

class PromotionEditScreen extends StatefulWidget {
  final String
  promotionCampaignId; // *** REQUIRED: ID của campaign cần edit ***
  final String? tab;
  final String? page;

  const PromotionEditScreen({
    Key? key,
    required this.promotionCampaignId,
    this.tab,
    this.page,
  }) : super(key: key);

  @override
  State<PromotionEditScreen> createState() => _PromotionEditScreenState();
}

class _PromotionEditScreenState extends State<PromotionEditScreen> {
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
  String? _existingCoverImageUrl; // *** Ảnh cũ từ campaign hiện tại ***

  // Campaign data
  PromotionCampaignResponse?
  _campaign; // *** Dữ liệu campaign được load từ API ***
  bool _isLoadingCampaign = true;

  // State cho việc chọn sản phẩm
  Set<String> _originalProductIds =
      {}; // *** Track products ban đầu để so sánh changes ***
  Map<String, bool> _selectedProducts = {}; // Map<product_id, isSelected>
  Map<String, ProductInCampaignResponse> _selectedProductsCache =
      {}; // 🎯 Cache thông tin sản phẩm đã chọn (giữ khi chuyển trang)
  Set<String> _removedProductIds =
      {}; // 🗑️ Track sản phẩm bị remove qua nút thùng rác (để gọi endpoint riêng)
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

    // 🧹 CRITICAL: Clear all product-related state trước khi load data mới
    //_clearProductState();

    _loadCampaignData(); // 🎯 CRITICAL: Load campaign first to fill form
    _loadCategories(); // 🎯 Load categories for dropdown
    _loadProductsInCampaign(); // 🎯 Load products IN campaign (edit screen)
  }

  /// 🧹 Clear all product-related state để đảm bảo không có data cũ

  /// 🎯 Load campaign data để fill form và track original products
  Future<void> _loadCampaignData() async {
    print(
      '[PromotionEdit] 📋 Loading campaign data - ID: ${widget.promotionCampaignId}',
    );

    setState(() => _isLoadingCampaign = true);

    try {
      // ✅ Gọi API qua Cubit để lấy campaign detail
      final campaign = await context.read<CampaignsCubit>().getCampaignById(
        widget.promotionCampaignId,
      );

      print('[PromotionEdit] ✅ Campaign loaded: ${campaign.campaignName}');
      print(
        '[PromotionEdit] 🖼️ Cover URL from backend: "${campaign.coverBannerUrl}"',
      );
      print(
        '[PromotionEdit] 🖼️ URL is null: ${campaign.coverBannerUrl == null}',
      );
      print(
        '[PromotionEdit] 🖼️ URL is empty: ${campaign.coverBannerUrl?.isEmpty ?? true}',
      );

      if (mounted) {
        setState(() {
          _campaign = PromotionCampaignResponse(
            id: campaign.id,
            campaignName: campaign.campaignName,
            description: campaign.description,
            slug: campaign.slug,
            startDate: campaign.startDate,
            endDate: campaign.endDate,
            isActive: campaign.isActive,
            coverBannerUrl: campaign.coverBannerUrl,
            urlViewAll: campaign.urlViewAll,
            campaignType: campaign.campaignType?.value,
            displayOrder: campaign.displayOrder,
            discountPercentage: campaign.discountPercentage,
            productCount: campaign.promotionProducts?.length ?? 0,
          );

          // ✅ Fill form fields
          _campaignNameController.text = campaign.campaignName;
          _slugController.text = campaign.slug;
          _descriptionController.text = campaign.description ?? '';
          _displayOrderController.text = campaign.displayOrder.toString();
          _discountValueController.text =
              campaign.discountPercentage?.toString() ?? '';

          // ✅ Set dates, type, status
          _startDate = campaign.startDate;
          _endDate = campaign.endDate;
          _campaignType = campaign.campaignType;
          _isActive = campaign.isActive;

          // ✅ Validate URL - chỉ giữ URL hợp lệ từ Cloudinary
          final coverUrl = campaign.coverBannerUrl;
          if (coverUrl != null &&
              coverUrl.isNotEmpty &&
              (coverUrl.contains('cloudinary.com') ||
                  coverUrl.contains('res.cloudinary.com'))) {
            _existingCoverImageUrl = coverUrl;
            print(
              '[PromotionEdit] ✅ Valid Cloudinary URL: "$_existingCoverImageUrl"',
            );
          } else {
            _existingCoverImageUrl = null; // ❌ URL giả hoặc không hợp lệ
            print('[PromotionEdit] ⚠️ Invalid/mock URL ignored: "$coverUrl"');
          }

          // ✅ Track original products để tính diff khi save
          if (campaign.promotionProducts != null) {
            _originalProductIds = Set.from(
              campaign.promotionProducts!.map((p) => p.productId),
            );

            // ✅ Initialize selected products map
            for (var productId in _originalProductIds) {
              _selectedProducts[productId] = true;
            }

            print(
              '[PromotionEdit] 📦 Original products: ${_originalProductIds.length}',
            );
          }

          _isLoadingCampaign = false;
        });
      }
    } catch (e) {
      print('[PromotionEdit] ❌ Error loading campaign: $e');
      if (mounted) {
        setState(() => _isLoadingCampaign = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi tải chiến dịch: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }

  /// 🎯 Load categories for dropdown filter
  Future<void> _loadCategories() async {
    print('[PromotionEdit] Loading categories...');

    try {
      final categories = await context
          .read<CategoriesCubit>()
          .getActiveCategoriesForDropdown(onDataReceived: null);

      if (mounted) {
        setState(() {
          _categories = categories;
          _isLoadingCategories = false;
        });
        print('✅ [PromotionEdit] Loaded ${_categories.length} categories');
      }
    } catch (e) {
      print('[PromotionEdit] Error loading categories: $e');
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
        });
      }
    }
  }

  /// 🎯 Load products IN campaign with SWR pattern
  void _loadProductsInCampaign() {
    print(
      '[PromotionEdit] 📦 Loading products in campaign - campaignId: ${widget.promotionCampaignId}, categoryId: $_selectedCategoryFilter, page: $_productSelectPage',
    );

    context.read<CampaignsCubit>().loadProductsInCampaignWithSWR(
      campaignId:
          widget.promotionCampaignId, // *** REQUIRED for edit screen ***
      categoryId: _selectedCategoryFilter, // null = all categories
      page: _productSelectPage,
      size: _productSelectItemsPerPage,
    );

    print('[PromotionEdit] 📦 loadProductsInCampaignWithSWR called');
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
    // ✅ FIX: Cho phép chọn từ ngày cũ nhất (campaign cũ hoặc 30 ngày trước)
    final now = DateTime.now();
    final defaultFirstDate = now.subtract(const Duration(days: 30));
    final effectiveFirstDate = _startDate.isBefore(defaultFirstDate)
        ? _startDate
        : defaultFirstDate;

    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: effectiveFirstDate,
      lastDate: now.add(const Duration(days: 365)),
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
    List<ProductInCampaignResponse> currentFilteredProducts,
  ) {
    setState(() {
      _selectAllInCategory = value ?? false;
      for (var product in currentFilteredProducts) {
        _selectedProducts[product.id] = _selectAllInCategory;

        if (_selectAllInCategory) {
          // ✅ Chọn tất cả → Thêm vào cache, gỡ khỏi danh sách xóa
          _selectedProductsCache[product.id] = product;
          _removedProductIds.remove(product.id);
        } else {
          // ❌ Bỏ chọn tất cả → Xóa cache
          _selectedProductsCache.remove(product.id);

          // Nếu là sản phẩm cũ (có trong DB) → Thêm vào danh sách xóa
          if (_originalProductIds.contains(product.id)) {
            _removedProductIds.add(product.id);
          }
        }
      }

      print(
        '[PromotionEdit] 🔄 Toggle select all: ${_selectAllInCategory ? "SELECT" : "DESELECT"} (removed count: ${_removedProductIds.length})',
      );
    });
  }

  // Hàm bỏ tick sản phẩm (từ bảng Tóm tắt - nhấn thùng rác)
  void _unselectProduct(String productId) {
    print('[PromotionEdit] 🗑️ _unselectProduct called: $productId');
    print(
      '   → Product in _originalProductIds? ${_originalProductIds.contains(productId)}',
    );
    print('   → _originalProductIds: $_originalProductIds');

    setState(() {
      _selectedProducts[productId] = false;
      _selectedProductsCache.remove(productId); // 🎯 Xóa khỏi cache

      // 🗑️ Nếu product này nằm trong danh sách ban đầu (_originalProductIds),
      // thêm vào _removedProductIds để gọi endpoint remove riêng khi save
      if (_originalProductIds.contains(productId)) {
        _removedProductIds.add(productId);
        print(
          '[PromotionEdit] ✅ Added to removed list: $productId (total removed: ${_removedProductIds.length})',
        );
      } else {
        print(
          '[PromotionEdit] ⏭️  Product NOT in original list - skip adding to _removedProductIds',
        );
        print('   → This is a newly added product (not saved yet)');
      }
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

    // ✅ Calculate diff for batch operations
    final currentSelected = selectedProductIds.toSet();
    final toAdd = currentSelected.difference(_originalProductIds).toList();
    // 🗑️ CHANGE: Chỉ lấy products đã remove qua thùng rác (không dùng diff set)
    final toRemove = _removedProductIds.toList();

    print('[PromotionEdit] 📊 Product changes:');
    print('  - Original products: ${_originalProductIds.length}');
    print('     IDs: $_originalProductIds');
    print('  - Current selected: ${currentSelected.length}');
    print('     IDs: $currentSelected');
    print('  - To add (NEW products): ${toAdd.length}');
    print('     IDs: $toAdd');
    print('  - To remove (via trash 🗑️): ${toRemove.length}');
    print('     IDs: $toRemove');
    print('  - _removedProductIds set: $_removedProductIds');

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
      String? coverBannerUrl =
          _existingCoverImageUrl; // ✅ Keep existing if no new image
      if (_coverImage != null) {
        print('[PromotionEdit] 📤 Uploading cover image to Cloudinary...');
        final imageCacheService =
            ImageCacheService(); // ✅ Create instance directly

        final bytes = await _coverImage!.readAsBytes();
        final filename = _coverImage!.name;

        coverBannerUrl = await imageCacheService.uploadImageFromBytesWithCache(
          bytes: bytes,
          filename: filename,
          folder: 'promotions',
        );
        print('[PromotionEdit] ✅ Cover uploaded: $coverBannerUrl');
      }

      // 3. 🎯 Tạo list ProductDiscountItem từ TẤT CẢ sản phẩm đã chọn (giống promotion_add.dart)
      final discountValue =
          double.tryParse(_discountValueController.text) ?? 0.0;
      final List<ProductDiscountItem> productsWithDiscount = [];

      _selectedProducts.forEach((productId, isSelected) {
        if (isSelected) {
          productsWithDiscount.add(
            ProductDiscountItem(
              productId: productId,
              discountType: DiscountType.percentage,
              discountValue: discountValue,
            ),
          );
        }
      });

      print(
        '[PromotionEdit] 📦 Sending ${productsWithDiscount.length} products with update request',
      );

      // 4. ✅ UPDATE campaign info VỚI danh sách sản phẩm
      final updateRequest = PromotionCampaignUpdateRequest(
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
        discountPercentage: _discountValueController.text.isEmpty
            ? null
            : double.tryParse(_discountValueController.text),
        productsToAdd: productsWithDiscount, // 🎯 Gửi list tổng hợp sản phẩm
      );

      print('📤 [PromotionEdit] Updating campaign with products...');

      // ✅ Call UPDATE (not CREATE)
      await context.read<CampaignsCubit>().updateCampaign(
        widget.promotionCampaignId,
        updateRequest,
      );

      // 5. 🗑️ Batch remove products (CHỈ KHI có sản phẩm bị remove qua thùng rác)
      if (_removedProductIds.isNotEmpty) {
        print(
          '[PromotionEdit] ➖ Removing ${_removedProductIds.length} products (via trash button)...',
        );
        print(
          '   ⚠️  Backend chỉ remove khỏi campaign, KHÔNG tự clear discount từ variants',
        );
        print(
          '   → Products bị remove vẫn giữ discount trong product_variants table',
        );

        await context.read<CampaignsCubit>().removeProductsFromCampaign(
          campaignId: widget.promotionCampaignId,
          productIds: _removedProductIds.toList(),
        );

        print('[PromotionEdit] ✅ Remove products completed');
        print(
          '   ℹ️  Lưu ý: Nếu cần clear discount hoàn toàn, backend cần implement thêm logic',
        );
      } else {
        print(
          '[PromotionEdit] ⏭️  No products to remove (skip remove endpoint)',
        );
      }

      // 6. ✅ Reload campaign data để invalidate cache (sau khi hoàn tất add + remove)
      if (mounted) {
        print(
          '[PromotionEdit] 🔄 Reloading campaign data to invalidate SWR cache...',
        );
        await context.read<CampaignsCubit>().getCampaignById(
          widget.promotionCampaignId,
        );
        print('[PromotionEdit] ✅ Campaign reloaded - cache invalidated');
      }

      if (!mounted) return;

      // 7. ✅ Lấy tab/page từ path parameters
      final uri = GoRouterState.of(context).uri;
      final pathSegments = uri.pathSegments;

      // Path: /manage/promotions/edit/:id/:tab/:page
      final currentTab = pathSegments.length > 4 ? pathSegments[4] : 'all';
      final currentPage = pathSegments.length > 5 ? pathSegments[5] : '1';

      print(
        '🔍 [PromotionEdit] Navigating back to: /manage/promotions?tab=$currentTab&page=$currentPage',
      );

      // 8. ✅ Close loading dialog
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
      }

      // 9. ✅ Navigate back (SWR sẽ tự động reload list screen sau khi cache invalidated)
      if (mounted) {
        context.go('/manage/promotions?tab=$currentTab&page=$currentPage');
        print(
          '[PromotionEdit] ✅ Navigation completed - SWR will auto-reload list',
        );
      }

      print('[PromotionEdit] ✅ Campaign updated successfully!');
    } catch (e) {
      print('[PromotionEdit] ❌ Error: $e');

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
      pageTitle: 'Chỉnh sửa Chiến dịch', // ✅ Changed from "Tạo"
      currentRoute: '/manage/promotions',
      child: Form(
        key: _formKey,
        child: BlocConsumer<CampaignsCubit, CampaignsState>(
          listener: (context, state) {
            // Handle error
            if (state is ProductsInCampaignError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Lỗi: ${state.message}'),
                  backgroundColor: AdminColors.error,
                ),
              );
            }
          },
          builder: (context, state) {
            // ✅ Show skeleton loading if campaign data is still loading
            if (_isLoadingCampaign) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 24),
                    _buildSkeletonForm(),
                  ],
                ),
              );
            }

            // Extract products from state
            List<ProductInCampaignResponse> products = [];
            int totalPages = 1;
            bool isLoading = state is ProductsInCampaignLoading;

            if (state is ProductsInCampaignLoaded) {
              products = state.products;
              totalPages = state.totalPages;

              // 🎯 Cache products đã được chọn ban đầu (từ campaign gốc)
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  bool needsUpdate = false;
                  for (var product in products) {
                    // Nếu product này đã được chọn (từ ban đầu hoặc user tick)
                    // và chưa có trong cache -> thêm vào cache
                    if (_selectedProducts[product.id] == true &&
                        !_selectedProductsCache.containsKey(product.id)) {
                      _selectedProductsCache[product.id] = product;
                      needsUpdate = true;
                    }
                  }

                  // Update selectAll checkbox state
                  if (products.isNotEmpty) {
                    final allSelected = products.every(
                      (p) => _selectedProducts[p.id] == true,
                    );
                    if (_selectAllInCategory != allSelected) {
                      needsUpdate = true;
                      _selectAllInCategory = allSelected;
                    }
                  }

                  if (needsUpdate) {
                    setState(() {});
                  }
                }
              });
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

                  // Path: /manage/promotions/edit/:id/:tab/:page
                  final currentTab = pathSegments.length > 4
                      ? pathSegments[4]
                      : 'all';
                  final currentPage = pathSegments.length > 5
                      ? pathSegments[5]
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

                // Path: /manage/promotions/edit/:id/:tab/:page
                final currentTab = pathSegments.length > 4
                    ? pathSegments[4]
                    : 'all';
                final currentPage = pathSegments.length > 5
                    ? pathSegments[5]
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
    List<ProductInCampaignResponse> products,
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
    List<ProductInCampaignResponse> products,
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
                          _loadProductsInCampaign(); // Load lại products IN campaign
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
                            final bool isChecked = value ?? false;
                            _selectedProducts[product.id] = isChecked;

                            print(
                              '[PromotionEdit] 🔘 Checkbox changed: ${product.id} → $isChecked',
                            );
                            print(
                              '   → _selectedProducts count: ${_selectedProducts.values.where((v) => v).length}',
                            );
                            print(
                              '   → Is in _originalProductIds? ${_originalProductIds.contains(product.id)}',
                            );

                            if (isChecked) {
                              // ✅ TRƯỜNG HỢP 1: NGƯỜI DÙNG CHỌN (TICK)

                              // 1. Cache lại thông tin sản phẩm
                              _selectedProductsCache[product.id] = product;

                              // 2. QUAN TRỌNG: Nếu trước đó lỡ bỏ tick (đã vào danh sách xóa),
                              // thì giờ tick lại phải gỡ khỏi danh sách xóa.
                              _removedProductIds.remove(product.id);

                              if (_originalProductIds.contains(product.id)) {
                                print(
                                  '[PromotionEdit] ✅ Re-ticked EXISTING product: ${product.id}',
                                );
                              } else {
                                print(
                                  '[PromotionEdit] ➕ Ticked NEW product (will be added): ${product.id}',
                                );
                              }
                            } else {
                              // ❌ TRƯỜNG HỢP 2: NGƯỜI DÙNG BỎ CHỌN (UNTICK)

                              // 1. Xóa khỏi cache
                              _selectedProductsCache.remove(product.id);

                              // 2. QUAN TRỌNG: Nếu sản phẩm này ĐÃ CÓ từ ban đầu (trong DB),
                              // thì phải thêm vào danh sách cần xóa (_removedProductIds)
                              // để endpoint remove được gọi khi bấm Lưu.
                              if (_originalProductIds.contains(product.id)) {
                                _removedProductIds.add(product.id);
                                print(
                                  '[PromotionEdit] 🗑️ Unticked product marked for removal: ${product.id} (total: ${_removedProductIds.length})',
                                );
                              } else {
                                print(
                                  '[PromotionEdit] ⏭️  Unticked NEW product (not in DB yet) - skip removal list',
                                );
                              }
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
                            if (product.variants != null &&
                                product.variants!.isNotEmpty)
                              Text(
                                'SKU: ${product.variants!.first['sku'] ?? "N/A"}',
                                style: GoogleFonts.montserrat(
                                  fontSize: 10,
                                  color: AdminColors.textHint,
                                ),
                              ),
                            Row(
                              children: [
                                if (product.minValue != null &&
                                    product.maxValue != null)
                                  Text(
                                    'Giá: ${NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(product.minValue ?? 0)} - ${NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(product.maxValue ?? 0)}',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 11,
                                      color: AdminColors.primary,
                                    ),
                                  ),
                                const SizedBox(width: 12),
                                if (product.variants != null &&
                                    product.variants!.isNotEmpty &&
                                    product.variants!.first['stockQuantity'] !=
                                        null)
                                  Text(
                                    'Tồn kho: ${product.variants!.first['stockQuantity'] ?? 0}',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 11,
                                      color:
                                          ((product
                                                          .variants!
                                                          .first['stockQuantity']
                                                      as int?) ??
                                                  0) >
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
  Widget _buildSummaryCard(List<ProductInCampaignResponse> selectedProducts) {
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
                    subtitle:
                        product.variants != null && product.variants!.isNotEmpty
                        ? Text(
                            'ID: ${product.id} | Giá: ${product.minValue != null ? NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(product.minValue!) : 'N/A'} - ${product.maxValue != null ? NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(product.maxValue!) : 'N/A'}',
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
                    _loadProductsInCampaign();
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
                    _loadProductsInCampaign();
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
    return _buildCard(
      title: 'Hiển thị',
      child: Column(
        children: [
          // ✅ Cover Banner với CachedImageWidget
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ảnh bìa',
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: AdminColors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _coverImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: kIsWeb
                            ? FutureBuilder(
                                future: _coverImage!.readAsBytes(),
                                builder: (context, snapshot) {
                                  if (snapshot.hasData) {
                                    return Image.memory(
                                      snapshot.data!,
                                      fit: BoxFit.cover,
                                    );
                                  }
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                },
                              )
                            : Image.file(
                                File(_coverImage!.path),
                                fit: BoxFit.cover,
                              ),
                      )
                    : _existingCoverImageUrl != null &&
                          _existingCoverImageUrl!.isNotEmpty
                    ? CachedImageWidget(
                        imageUrl: _existingCoverImageUrl!,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                        borderRadius: BorderRadius.circular(8),
                      )
                    : Center(
                        child: Icon(
                          Icons.image,
                          size: 48,
                          color: AdminColors.border,
                        ),
                      ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.upload),
                label: Text(
                  _coverImage != null
                      ? 'Thay đổi ảnh'
                      : (_existingCoverImageUrl != null &&
                            _existingCoverImageUrl!.isNotEmpty)
                      ? 'Thay đổi ảnh'
                      : 'Chọn ảnh mới',
                  style: GoogleFonts.montserrat(fontSize: 12),
                ),
              ),
              // ⚠️ Warning nếu campaign có URL giả từ mock data
              if (_existingCoverImageUrl == null &&
                  _campaign?.coverBannerUrl != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber,
                        size: 16,
                        color: Colors.orange[700],
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'URL ảnh cũ không hợp lệ. Vui lòng upload ảnh mới.',
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: Colors.orange[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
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

  /// 🎨 Skeleton loading cho toàn bộ form khi đang load campaign
  Widget _buildSkeletonForm() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double breakpoint = 960;
        if (constraints.maxWidth > breakpoint) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _buildSkeletonCard(height: 300),
                    const SizedBox(height: 24),
                    _buildSkeletonCard(height: 400),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    _buildSkeletonCard(height: 200),
                    const SizedBox(height: 24),
                    _buildSkeletonCard(height: 250),
                    const SizedBox(height: 24),
                    _buildSkeletonCard(height: 150),
                  ],
                ),
              ),
            ],
          );
        } else {
          return Column(
            children: [
              _buildSkeletonCard(height: 300),
              const SizedBox(height: 24),
              _buildSkeletonCard(height: 400),
              const SizedBox(height: 24),
              _buildSkeletonCard(height: 200),
              const SizedBox(height: 24),
              _buildSkeletonCard(height: 250),
            ],
          );
        }
      },
    );
  }

  /// Helper widget cho skeleton card
  Widget _buildSkeletonCard({required double height}) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title skeleton
          Container(
            width: 150,
            height: 20,
            decoration: BoxDecoration(
              color: AdminColors.border.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),
          // Content skeleton
          Expanded(
            child: ListView.builder(
              itemCount: (height / 80).floor(),
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: AdminColors.border.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
