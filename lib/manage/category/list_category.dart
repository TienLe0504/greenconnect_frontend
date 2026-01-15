// lib/manage/categories/screens/categories_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/category/category_state.dart';
import 'package:green_connect/BLoCPattern/blocs/category/cateory_cubit.dart';
import 'package:green_connect/BLoCPattern/core/cache/services/image_cache.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/widgets/cached_image_widget.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';

class CategoriesListScreen extends StatefulWidget {
  final String initialTab; // 'all', 'active', 'inactive'
  final int initialPage; // 1-indexed

  const CategoriesListScreen({
    Key? key,
    this.initialTab = 'all',
    this.initialPage = 1,
  }) : super(key: key);

  @override
  State<CategoriesListScreen> createState() => _CategoriesListScreenState();
}

class _CategoriesListScreenState extends State<CategoriesListScreen> {
  late List<CategoryModel> allCategories = [];
  late List<CategoryModel> filteredCategories = [];

  final TextEditingController searchController = TextEditingController();
  int currentPage = 1;

  // ✅ Số items mỗi page
  static const int itemsPerPage = 20;

  // Trạng thái cho bộ lọc
  String filterStatus = 'all'; // 'all', 'active', 'inactive'

  // 🔍 Search mode tracking
  bool isSearchMode = false; // true khi đang search
  String lastSearchKeyword = ''; // Lưu keyword cuối cùng

  // Loading state
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    // ❌ KHÔNG dùng addListener nữa - sẽ search khi nhấn nút
    // searchController.addListener(_filterCategories);

    // ✅ Khởi tạo state từ URL parameters
    currentPage = widget.initialPage;
    filterStatus = widget.initialTab;

    // ✅ QUAN TRỌNG: Đồng bộ trạng thái search từ Cubit về UI
    // Khi quay lại từ Edit/Add screen, Cubit vẫn giữ trạng thái search
    final cubit = context.read<CategoriesCubit>();
    if (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty) {
      isSearchMode = true;
      lastSearchKeyword = cubit.lastSearchKeyword;
      searchController.text = cubit.lastSearchKeyword;
      // Restore page từ Cubit nếu có
      currentPage = cubit.currentPage + 1; // API page 0-indexed -> UI 1-indexed
      print(
        '[ListCategory] initState - RESTORED search mode: keyword="$lastSearchKeyword", page=$currentPage',
      );
    } else {
      print('[ListCategory] initState - tab=$filterStatus, page=$currentPage');
    }

    // Clear cache trước khi load (để force skeleton + fresh data)
    // Đây là F5 hoặc first load → nên lấy data mới nhất từ server
    _clearCacheAndLoad();
  }

  /// Clear cache và load data mới (dùng cho F5 refresh)
  Future<void> _clearCacheAndLoad() async {
    print('[ListCategory] Clearing cache before load (F5 detected)');

    // Clear cache của filter hiện tại
    await context.read<CategoriesCubit>().clearCache(filterStatus);

    // Load data (sẽ hiển thị skeleton vì cache đã clear)
    _loadCategoriesFromCubit();
  }

  /// ✅ Detect khi GoRouter navigate back với params mới
  /// GoRouter CÓ THỂ tái sử dụng widget → initState() không chạy
  @override
  void didUpdateWidget(CategoriesListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ✅ Check nếu tab hoặc page thay đổi
    final tabChanged = oldWidget.initialTab != widget.initialTab;
    final pageChanged = oldWidget.initialPage != widget.initialPage;

    if (tabChanged || pageChanged) {
      print(
        '[ListCategory]  didUpdateWidget - '
        'tab: ${oldWidget.initialTab} → ${widget.initialTab}, '
        'page: ${oldWidget.initialPage} → ${widget.initialPage}',
      );

      // ✅ Update state
      setState(() {
        filterStatus = widget.initialTab;
        currentPage = widget.initialPage;
      });

      //  Trigger SWR ngay lập tức
      _loadCategoriesFromCubit();
    }
  }

  /// Load categories từ Cubit - Gọi SWR pattern
  ///
  /// ✅ LUÔN gọi API (background refresh) để có data mới nhất
  void _loadCategoriesFromCubit() {
    final cubit = context.read<CategoriesCubit>();

    // Convert currentPage (1-indexed) to 0-indexed for API
    final apiPage = currentPage - 1;

    // Check nếu đang ở search mode
    if (isSearchMode && lastSearchKeyword.isNotEmpty) {
      print(
        '[ListCategory] 🔍 Load SEARCH SWR: keyword="$lastSearchKeyword", filter=$filterStatus, page=$currentPage',
      );

      // Gọi search API với SWR
      cubit.searchCategoriesWithSWR(
        keyword: lastSearchKeyword,
        filter: filterStatus,
        page: apiPage,
        size: itemsPerPage,
      );
    } else {
      print(
        '[ListCategory]  Load SWR: filter=$filterStatus, page=$currentPage (API page=$apiPage)',
      );

      //  Gọi hàm SWR duy nhất
      cubit.loadCategoriesWithSWR(
        filter: filterStatus,
        page: apiPage,
        size: itemsPerPage,
      );
    }
  }

  /// Xử lý search khi nhấn nút tìm kiếm
  void _handleSearch() {
    final keyword = searchController.text.trim();

    if (keyword.isEmpty) {
      // Nếu xóa hết text → quay về normal mode
      print('[ListCategory] Search cleared → Back to normal mode');
      setState(() {
        isSearchMode = false;
        lastSearchKeyword = '';
        currentPage = 1; // Reset về page 1
      });

      // ✅ Notify Cubit thoát search mode
      context.read<CategoriesCubit>().exitSearchMode();

      // Load lại data normal
      _loadCategoriesFromCubit();
      return;
    }

    // Nếu keyword khác với keyword cũ → reset page về 1
    if (keyword != lastSearchKeyword) {
      setState(() {
        lastSearchKeyword = keyword;
        isSearchMode = true;
        currentPage = 1; // Reset page khi search mới
      });
    }

    print('[ListCategory] 🔍 Search triggered: keyword="$keyword"');

    // ✅ Notify Cubit về search mode
    context.read<CategoriesCubit>().enterSearchMode(keyword);

    // Trigger search SWR
    _loadCategoriesFromCubit();
  }

  /// Xử lý khi text trong search box thay đổi
  void _handleSearchTextChanged(String value) {
    // Nếu xóa hết text → tự động quay về normal mode
    if (value.trim().isEmpty && isSearchMode) {
      print('[ListCategory] Search text cleared → Auto back to normal mode');
      setState(() {
        isSearchMode = false;
        lastSearchKeyword = '';
        currentPage = 1;
      });

      // ✅ Notify Cubit thoát search mode
      context.read<CategoriesCubit>().exitSearchMode();

      // Load lại data normal
      _loadCategoriesFromCubit();
    }
  }

  // Hàm toggle category status dùng Cubit
  void _toggleCategoryStatus(CategoryModel category, bool newStatus) {
    print('[ListCategory] Toggle status: ${category.id} -> $newStatus');
    // Cubit sẽ tự động toggle (không cần truyền newStatus)
    context.read<CategoriesCubit>().toggleCategoryStatus(category.id);
  }

  /// Pre-warm image cache - Tải trước tất cả ảnh trong list
  void _prewarmImageCache(List<CategoryModel> categories) {
    final imageCacheService = ImageCacheService(); // Singleton instance

    // Lấy tất cả image URLs (bỏ qua null/empty)
    final imageUrls = categories
        .where((c) => c.imageUrl != null && c.imageUrl!.isNotEmpty)
        .map((c) => c.imageUrl!)
        .toList();

    if (imageUrls.isEmpty) {
      print('[ListCategory] No images to prewarm');
      return;
    }

    print('[ListCategory] Pre-warming cache for ${imageUrls.length} images');

    // Download trong background (không chờ)
    imageCacheService
        .prewarmCache(imageUrls)
        .then((_) {
          print('[ListCategory] Image cache prewarmed');
        })
        .catchError((e) {
          print('[ListCategory] Prewarm error (non-critical): $e');
        });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoriesCubit, CategoriesState>(
      listener: (context, state) {
        // ⚠️ IGNORE các state trung gian từ create/update operations
        if (state is CategoryCreating || state is CategoryUpdating) {
          print(
            '[ListCategory] ⚠️ Ignoring ${state.runtimeType} - operation in progress',
          );
          return; // Không xử lý gì cả
        }

        //  QUAN TRỌNG: Lắng nghe CategoryOperationSuccess để trigger SWR
        if (state is CategoryOperationSuccess) {
          print(
            '[ListCategory] Received CategoryOperationSuccess → Force reload SWR',
          );

          // ✅ Trigger SWR reload ngay lập tức
          _loadCategoriesFromCubit();
          return; // Early return để tránh các if/else sau
        }

        // Khi state thay đổi, update UI
        if (state is CategoriesLoading || state is PaginatedCategoriesLoading) {
          print('[ListCategory] Loading...');
          setState(() {
            isLoading = true;
          });
        } else if (state is PaginatedCategoriesLoaded) {
          print(
            '[ListCategory] Got PaginatedCategoriesLoaded: ${state.categories.length} items, page: ${state.page}, locked: ${state.lockedCategoryId}',
          );
          setState(() {
            isLoading = false;
            allCategories = state.categories;
            // ✅ API đã filter theo filterStatus rồi, không lọc lại
            filteredCategories = allCategories;
          });

          // 🔥 Pre-warm image cache cho tất cả ảnh trong list
          _prewarmImageCache(state.categories);
        } else if (state is CategoriesLoaded) {
          print(
            '[ListCategory] Got CategoriesLoaded: ${state.categories.length} items',
          );
          setState(() {
            isLoading = false;
            allCategories = state.categories;
            _applySearchFilter();
          });
        } else if (state is CategoryOperationError) {
          // 🛑 Hiển thị lỗi khi update thất bại (pessimistic)
          print('[ListCategory] CategoryOperationError: ${state.message}');
          setState(() {
            isLoading = false; // ✅ Tắt loading khi có lỗi
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${state.message}'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is CategoriesError ||
            state is PaginatedCategoriesError) {
          final message = state is CategoriesError
              ? state.message
              : (state as PaginatedCategoriesError).message;
          print('[ListCategory] Error: $message');
          setState(() {
            isLoading = false;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Loi: $message')));
        }
      },
      child: BlocBuilder<CategoriesCubit, CategoriesState>(
        builder: (context, state) {
          final isUILocked =
              state is PaginatedCategoriesLoaded &&
              state.lockedCategoryId != null;

          return AdminLayout(
            pageTitle: 'Quản lý Danh mục',
            currentRoute: '/manage/categories',
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(context, isUILocked),
                  const SizedBox(height: 24),

                  // Search + Filters
                  _buildSearchAndFilters(isUILocked),
                  const SizedBox(height: 20),

                  // Tính toán phân trang
                  _buildContentOrLoading(state, isUILocked),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Hiển thị loading hoặc table + pagination
  Widget _buildContentOrLoading(CategoriesState state, bool isUILocked) {
    // Skeleton loading khi đang load
    if (isLoading) {
      return _buildSkeletonLoading();
    }

    // Không có dữ liệu
    if (allCategories.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(
            'Khong co du lieu',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              color: AdminColors.textSecondary,
            ),
          ),
        ),
      );
    }

    // Khi dùng paginated API, dữ liệu đã được server phân trang
    // Chỉ cần hiển thị allCategories trực tiếp
    return Column(
      children: [
        // Categories Table
        _buildCategoriesTable(allCategories, state, isUILocked),
        const SizedBox(height: 20),

        // Pagination
        if (state is PaginatedCategoriesLoaded) _buildPagination(state),
      ],
    );
  }

  /// Apply search filter local (search không call API)
  void _applySearchFilter() {
    filteredCategories = allCategories.where((category) {
      final matchesSearch = category.name.toLowerCase().contains(
        searchController.text.toLowerCase(),
      );

      final matchesStatus =
          (filterStatus == 'all') ||
          (filterStatus == 'active' && category.isActive) ||
          (filterStatus == 'inactive' && !category.isActive);

      return matchesSearch && matchesStatus;
    }).toList();
  }

  Widget _buildHeader(BuildContext context, bool isUILocked) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Danh mục sản phẩm',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            BlocBuilder<CategoriesCubit, CategoriesState>(
              builder: (context, state) {
                if (state is PaginatedCategoriesLoaded) {
                  return Text(
                    'Tổng: ${state.totalElements} danh mục',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: AdminColors.textSecondary,
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: isUILocked
              ? null
              : () {
                  // ✅ Navigate với path parameters để preserve state
                  context.go(
                    '/manage/categories/add/$filterStatus/$currentPage',
                  );
                  print(
                    '[ListCategory] → Navigate to add with: tab=$filterStatus, page=$currentPage',
                  );
                },
          icon: const Icon(Icons.add),
          label: Text(
            'Thêm danh mục',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters(bool isUILocked) {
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
        children: [
          // Search bar với nút tìm kiếm
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: _handleSearchTextChanged,
                  onSubmitted: (_) => _handleSearch(), // Enter để search
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm theo tên danh mục...',
                    hintStyle: GoogleFonts.montserrat(
                      color: AdminColors.textHint,
                      fontSize: 12,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AdminColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AdminColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AdminColors.border),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AdminColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AdminColors.primary,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  style: GoogleFonts.montserrat(fontSize: 12),
                  enabled: !isUILocked,
                ),
              ),
              const SizedBox(width: 8),
              // Nút tìm kiếm
              ElevatedButton.icon(
                onPressed: isUILocked ? null : _handleSearch,
                icon: const Icon(Icons.search, size: 18),
                label: Text(
                  'Tìm',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Filter buttons
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterButton('Tất cả', 'all', isUILocked),
                      const SizedBox(width: 8),
                      _buildFilterButton('Hoạt động', 'active', isUILocked),
                      const SizedBox(width: 8),
                      _buildFilterButton('Đã ẩn', 'inactive', isUILocked),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, String value, bool isUILocked) {
    final isActive = filterStatus == value;
    return FilterChip(
      label: Text(
        label,
        style: GoogleFonts.montserrat(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.white : AdminColors.textSecondary,
        ),
      ),
      backgroundColor: isActive ? AdminColors.primary : Colors.transparent,
      side: BorderSide(
        color: isActive ? AdminColors.primary : AdminColors.border,
      ),
      onSelected: isUILocked
          ? null
          : (selected) {
              setState(() {
                filterStatus = value;
                currentPage = 1; // Reset về page 1 khi đổi tab
              });

              // ✅ Navigate với GoRouter (GoRouter sẽ trigger didUpdateWidget)
              context.go('/manage/categories/$filterStatus/$currentPage');
            },
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildCategoriesTable(
    List<CategoryModel> categories,
    CategoriesState state,
    bool isUILocked,
  ) {
    return Container(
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
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AdminColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: AdminColors.border)),
            ),
            child: Row(
              children: [
                Expanded(flex: 1, child: _buildHeaderCell('Ảnh')),
                Expanded(flex: 4, child: _buildHeaderCell('Tên danh mục')),
                Expanded(flex: 2, child: _buildHeaderCell('Thứ tự')),
                Expanded(flex: 2, child: _buildHeaderCell('Trạng thái')),
                const SizedBox(width: 60), // Cho nút Hành động
              ],
            ),
          ),

          // Table Rows
          ...categories.map((category) {
            final isItemLocked =
                state is PaginatedCategoriesLoaded &&
                state.lockedCategoryId == category.id;
            return Opacity(
              opacity: isItemLocked ? 0.6 : 1.0,
              child: Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: AdminColors.border)),
                  color: isItemLocked
                      ? AdminColors.background
                      : Colors.transparent,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    // Ảnh
                    Expanded(
                      flex: 1,
                      child: (category.imageUrl?.isNotEmpty ?? false)
                          ? CachedImageWidget(
                              imageUrl: category.imageUrl!,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              borderRadius: BorderRadius.circular(6),
                              placeholder: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: AdminColors.background,
                                ),
                                child: const Center(
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.grey,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              errorWidget: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: AdminColors.background,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    size: 20,
                                    color: AdminColors.textHint,
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                color: AdminColors.background,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 20,
                                  color: AdminColors.textHint,
                                ),
                              ),
                            ),
                    ),
                    // Tên danh mục
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          category.name,
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    // Thứ tự
                    Expanded(
                      flex: 2,
                      child: Text(
                        category.displayOrder.toString(),
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Trạng thái (Toggle)
                    Expanded(
                      flex: 2,
                      child: Stack(
                        children: [
                          Transform.scale(
                            scale: 0.7,
                            alignment: Alignment.centerLeft,
                            child: Switch(
                              value: category.isActive,
                              onChanged: isItemLocked
                                  ? null
                                  : (newValue) {
                                      _toggleCategoryStatus(category, newValue);
                                    },
                              activeColor: AdminColors.success,
                            ),
                          ),
                          if (isItemLocked)
                            Positioned(
                              right: 20,
                              top: 10,
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AdminColors.primary,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Hành động
                    SizedBox(
                      width: 60,
                      child: IconButton(
                        icon: const Icon(
                          Icons.edit,
                          size: 16,
                          color: AdminColors.textSecondary,
                        ),
                        tooltip: 'Sửa danh mục',
                        onPressed: isItemLocked
                            ? null
                            : () {
                                // ✅ Navigate với path parameters để preserve state
                                context.go(
                                  '/manage/categories/${category.id}/edit/$filterStatus/$currentPage',
                                );
                                print(
                                  '[ListCategory] → Navigate to edit with: tab=$filterStatus, page=$currentPage',
                                );
                              },
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Text(
      text,
      style: GoogleFonts.montserrat(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AdminColors.textSecondary,
      ),
    );
  }

  Widget _buildPagination(PaginatedCategoriesLoaded state) {
    final totalPages = state.totalPages;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Trang $currentPage / $totalPages',
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: currentPage > 1
                    ? () {
                        setState(() => currentPage--);
                        context.go(
                          '/manage/categories/$filterStatus/$currentPage',
                        );
                      }
                    : null,
                icon: const Icon(Icons.chevron_left, size: 20),
              ),
              ...List.generate(totalPages <= 5 ? totalPages : 5, (index) {
                final pageNum = index + 1;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => currentPage = pageNum);
                      context.go('/manage/categories/$filterStatus/$pageNum');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: currentPage == pageNum
                            ? AdminColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: currentPage == pageNum
                              ? AdminColors.primary
                              : AdminColors.border,
                        ),
                      ),
                      child: Text(
                        '$pageNum',
                        style: GoogleFonts.montserrat(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: currentPage == pageNum
                              ? Colors.white
                              : AdminColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              IconButton(
                onPressed: currentPage < totalPages
                    ? () {
                        setState(() => currentPage++);
                        context.go(
                          '/manage/categories/$filterStatus/$currentPage',
                        );
                      }
                    : null,
                icon: const Icon(Icons.chevron_right, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Skeleton Loading - Hieu ung tai du lieu
  Widget _buildSkeletonLoading() {
    return Container(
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
        children: [
          // Table Header (giong real)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AdminColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: AdminColors.border)),
            ),
            child: Row(
              children: [
                Expanded(flex: 1, child: _buildHeaderCell('Anh')),
                Expanded(flex: 4, child: _buildHeaderCell('Ten danh muc')),
                Expanded(flex: 2, child: _buildHeaderCell('Thu tu')),
                Expanded(flex: 2, child: _buildHeaderCell('Trang thai')),
                const SizedBox(width: 60),
              ],
            ),
          ),

          // Skeleton rows (5 rows)
          ...List.generate(5, (index) {
            return Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AdminColors.border)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Anh skeleton
                  Expanded(
                    flex: 1,
                    child: _buildSkeletonBox(width: 40, height: 40, radius: 6),
                  ),
                  // Ten danh muc skeleton
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: _buildSkeletonBox(
                        width: double.infinity,
                        height: 14,
                        radius: 4,
                      ),
                    ),
                  ),
                  // Thu tu skeleton
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 30, height: 14, radius: 4),
                  ),
                  // Trang thai skeleton
                  Expanded(
                    flex: 2,
                    child: _buildSkeletonBox(width: 40, height: 24, radius: 4),
                  ),
                  // Action skeleton
                  const SizedBox(
                    width: 60,
                    child: Icon(
                      Icons.edit,
                      size: 16,
                      color: Colors.transparent,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  /// Skeleton box voi shimmer effect
  Widget _buildSkeletonBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AdminColors.background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: ShaderMask(
        shaderCallback: (bounds) {
          return LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Colors.grey[300]!, Colors.grey[100]!, Colors.grey[300]!],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(bounds);
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
