// lib/manage/suppliers/screens/suppliers_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_state.dart';
import 'package:green_connect/BLoCPattern/blocs/supplier/supplier_cubit.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/manage/layout/admin_layout.dart';
import 'package:green_connect/manage/common/admin_colors.dart';

class SuppliersListScreen extends StatefulWidget {
  final String initialTab; // 'all', 'active', 'inactive'
  final int initialPage; // 1-indexed

  const SuppliersListScreen({
    Key? key,
    this.initialTab = 'all',
    this.initialPage = 1,
  }) : super(key: key);

  @override
  State<SuppliersListScreen> createState() => _SuppliersListScreenState();
}

class _SuppliersListScreenState extends State<SuppliersListScreen> {
  final TextEditingController searchController = TextEditingController();
  int currentPage = 1;

  // ✅ Số items mỗi page
  static const int itemsPerPage = 20;

  // Trạng thái cho bộ lọc
  String filterStatus = 'all'; // 'all', 'active', 'inactive'

  // 🔍 Search mode tracking
  bool isSearchMode = false;
  String lastSearchKeyword = '';

  // Loading state
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    // ✅ Khởi tạo state từ URL parameters
    currentPage = widget.initialPage;
    filterStatus = widget.initialTab;

    print('[ListSupplier] initState - tab=$filterStatus, page=$currentPage');

    // ✅ QUAN TRỌNG: Sync search state từ Cubit (giống products)
    final cubit = context.read<SuppliersCubit>();
    if (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty) {
      setState(() {
        isSearchMode = true;
        lastSearchKeyword = cubit.lastSearchKeyword;
        searchController.text = cubit.lastSearchKeyword;
      });
      print(
        '🔍 [ListSupplier] Restored search mode from Cubit: "${cubit.lastSearchKeyword}"',
      );
    }

    // ✅ Load data (SWR sẽ tự động: cache first → API background)
    // KHÔNG clear cache ở đây - chỉ clear khi F5 (hard refresh)
    _loadSuppliersFromCubit();
  }

  /// Detect khi GoRouter navigate back với params mới
  @override
  void didUpdateWidget(SuppliersListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final tabChanged = oldWidget.initialTab != widget.initialTab;
    final pageChanged = oldWidget.initialPage != widget.initialPage;

    if (tabChanged || pageChanged) {
      print(
        '[ListSupplier] didUpdateWidget - tab changed: $tabChanged, page changed: $pageChanged',
      );
      filterStatus = widget.initialTab;
      currentPage = widget.initialPage;
      _loadSuppliersFromCubit();
    }
  }

  /// Load suppliers từ Cubit - SWR pattern
  void _loadSuppliersFromCubit() {
    final cubit = context.read<SuppliersCubit>();
    final apiPage = currentPage - 1;

    // ✅ Check cả UI state VÀ Cubit state (defensive check giống products)
    final shouldSearch =
        (isSearchMode && lastSearchKeyword.isNotEmpty) ||
        (cubit.isSearchMode && cubit.lastSearchKeyword.isNotEmpty);

    if (shouldSearch) {
      final keyword = lastSearchKeyword.isNotEmpty
          ? lastSearchKeyword
          : cubit.lastSearchKeyword;
      cubit.searchSuppliers(
        keyword: keyword,
        filter: filterStatus,
        page: apiPage,
        size: itemsPerPage,
      );
    } else {
      cubit.loadSuppliersWithSWR(
        filter: filterStatus,
        page: apiPage,
        size: itemsPerPage,
      );
    }
  }

  /// Xử lý search
  void _handleSearch() {
    final keyword = searchController.text.trim();

    if (keyword.isEmpty) {
      if (isSearchMode) {
        setState(() {
          isSearchMode = false;
          lastSearchKeyword = '';
          currentPage = 1;
        });
        context.read<SuppliersCubit>().exitSearchMode();
        _loadSuppliersFromCubit();
      }
      return;
    }

    if (keyword != lastSearchKeyword) {
      setState(() {
        currentPage = 1;
      });
    }

    setState(() {
      isSearchMode = true;
      lastSearchKeyword = keyword;
    });

    context.read<SuppliersCubit>().enterSearchMode(keyword);
    print('[ListSupplier] 🔍 Search triggered: keyword="$keyword"');
    _loadSuppliersFromCubit();
  }

  /// Xử lý khi text search thay đổi
  void _handleSearchTextChanged(String value) {
    if (value.isEmpty && isSearchMode) {
      setState(() {
        isSearchMode = false;
        lastSearchKeyword = '';
        currentPage = 1;
      });
      context.read<SuppliersCubit>().exitSearchMode();
      _loadSuppliersFromCubit();
    }
  }

  /// Toggle supplier status
  void _toggleSupplierStatus(SupplierModel supplier, bool newStatus) {
    context.read<SuppliersCubit>().toggleSupplierStatus(supplier.id, newStatus);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SuppliersCubit, SuppliersState>(
      listener: (context, state) {
        // ✅ QUAN TRỌNG: Lắng nghe SupplierOperationSuccess để trigger SWR reload
        if (state is SupplierOperationSuccess) {
          print(
            '[ListSupplier] ✅ Received SupplierOperationSuccess → Force reload SWR',
          );

          // ✅ Trigger SWR reload ngay lập tức (cache first → API background)
          _loadSuppliersFromCubit();

          // ✅ Show success message (tạo message ở đây, giống category)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Thao tác thành công'),
              backgroundColor: AdminColors.success,
              duration: Duration(seconds: 2),
            ),
          );
          return; // Early return để tránh các if/else sau
        }

        // ✅ Hiển thị lỗi khi operation thất bại
        if (state is SupplierOperationError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AdminColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      child: BlocBuilder<SuppliersCubit, SuppliersState>(
        builder: (context, state) {
          // Lock UI nếu đang toggle
          final isUILocked =
              state is PaginatedSuppliersLoaded &&
              state.lockedSupplierId != null;

          return AdminLayout(
            pageTitle: 'Quản lý Nhà cung cấp',
            currentRoute: '/manage/suppliers',
            child: _buildContentOrLoading(state, isUILocked),
          );
        },
      ),
    );
  }

  Widget _buildContentOrLoading(SuppliersState state, bool isUILocked) {
    // ✅ Nếu có data (cache hoặc loaded) → hiển thị full page
    if (state is PaginatedSuppliersLoaded) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isUILocked),
            const SizedBox(height: 24),
            _buildSearchAndFilters(isUILocked),
            const SizedBox(height: 20),
            _buildSuppliersTable(state, isUILocked),
            const SizedBox(height: 20),
            _buildPagination(state),
          ],
        ),
      );
    }

    // ✅ Loading state → Hiển thị header/search + skeleton CHỈ cho table
    if (state is PaginatedSuppliersLoading) {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isUILocked),
            const SizedBox(height: 24),
            _buildSearchAndFilters(isUILocked),
            const SizedBox(height: 20),
            _buildSkeletonLoading(), // ← Skeleton CHỈ cho table
          ],
        ),
      );
    }

    // ✅ Error state
    if (state is PaginatedSuppliersError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AdminColors.error),
            const SizedBox(height: 16),
            Text('Lỗi: ${state.message}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSuppliersFromCubit,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    // ✅ Default fallback
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildHeader(BuildContext context, bool isUILocked) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nhà cung cấp',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            BlocBuilder<SuppliersCubit, SuppliersState>(
              builder: (context, state) {
                if (state is PaginatedSuppliersLoaded) {
                  return Text(
                    'Tổng: ${state.totalElements} nhà cung cấp',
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
                  context.read<SuppliersCubit>().savePageState(
                    page: currentPage - 1,
                    filter: filterStatus,
                  );
                  context.go(
                    '/manage/suppliers/add/$filterStatus/$currentPage',
                  );
                },
          icon: const Icon(Icons.add),
          label: Text(
            'Thêm nhà cung cấp',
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
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  enabled: !isUILocked,
                  onChanged: _handleSearchTextChanged,
                  onSubmitted: (_) =>
                      _handleSearch(), // ✅ Bổ sung: Search khi nhấn Enter
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm theo tên',
                    hintStyle: GoogleFonts.montserrat(
                      color: AdminColors.textHint,
                      fontSize: 12,
                    ),
                    // prefixIcon: const Icon(
                    //   Icons.search,
                    //   color: AdminColors.textSecondary,
                    // ),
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
                ),
              ),
              const SizedBox(width: 8),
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
                currentPage = 1;
                isSearchMode = false;
                lastSearchKeyword = '';
                searchController.clear();
              });
              context.read<SuppliersCubit>().exitSearchMode();
              context.go('/manage/suppliers/$value/1');
            },
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildSuppliersTable(PaginatedSuppliersLoaded state, bool isUILocked) {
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
                Expanded(flex: 1, child: _buildHeaderCell('Logo')),
                Expanded(flex: 3, child: _buildHeaderCell('Tên nhà cung cấp')),
                Expanded(flex: 3, child: _buildHeaderCell('Email')),
                Expanded(flex: 2, child: _buildHeaderCell('SĐT')),
                Expanded(flex: 2, child: _buildHeaderCell('Trạng thái')),
                const SizedBox(width: 60), // Cho nút Hành động
              ],
            ),
          ),

          // Table Rows
          ...state.suppliers.map((supplier) {
            final isLocked = state.lockedSupplierId == supplier.id;

            return Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AdminColors.border)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Logo
                  Expanded(
                    flex: 1,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: AdminColors.background,
                        image:
                            supplier.logoUrl != null &&
                                supplier.logoUrl!.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(supplier.logoUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child:
                          supplier.logoUrl == null || supplier.logoUrl!.isEmpty
                          ? const Center(
                              child: Icon(
                                Icons.storefront,
                                size: 20,
                                color: AdminColors.textHint,
                              ),
                            )
                          : null,
                    ),
                  ),
                  // Tên nhà cung cấp
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        supplier.name,
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AdminColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  // Email
                  Expanded(
                    flex: 3,
                    child: Text(
                      supplier.email ?? 'N/A',
                      style: GoogleFonts.montserrat(fontSize: 12),
                    ),
                  ),
                  // SĐT
                  Expanded(
                    flex: 2,
                    child: Text(
                      supplier.phoneNumber ?? 'N/A',
                      style: GoogleFonts.montserrat(fontSize: 12),
                    ),
                  ),
                  // Trạng thái (Toggle)
                  Expanded(
                    flex: 2,
                    child: Transform.scale(
                      scale: 0.7,
                      alignment: Alignment.centerLeft,
                      child: Switch(
                        value: supplier.isActive,
                        onChanged: isLocked
                            ? null
                            : (newValue) {
                                _toggleSupplierStatus(supplier, newValue);
                              },
                        activeColor: AdminColors.success,
                      ),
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
                      tooltip: 'Sửa nhà cung cấp',
                      onPressed: isUILocked
                          ? null
                          : () {
                              context.read<SuppliersCubit>().savePageState(
                                page: currentPage - 1,
                                filter: filterStatus,
                              );
                              context.go(
                                '/manage/suppliers/${supplier.id}/edit/$filterStatus/$currentPage',
                              );
                            },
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

  Widget _buildPagination(PaginatedSuppliersLoaded state) {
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
                          '/manage/suppliers/$filterStatus/$currentPage',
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
                      context.go('/manage/suppliers/$filterStatus/$pageNum');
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
                          '/manage/suppliers/$filterStatus/$currentPage',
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

  /// Skeleton Loading - CHỈ cho table, không bao gồm header/search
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
          // Table Header (giống real)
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
                Expanded(flex: 1, child: _buildHeaderCell('Logo')),
                Expanded(flex: 3, child: _buildHeaderCell('Tên nhà cung cấp')),
                Expanded(flex: 3, child: _buildHeaderCell('Email')),
                Expanded(flex: 2, child: _buildHeaderCell('SĐT')),
                Expanded(flex: 2, child: _buildHeaderCell('Trạng thái')),
                const SizedBox(width: 60),
              ],
            ),
          ),

          // Skeleton rows (5 hàng)
          ...List.generate(5, (index) {
            return Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AdminColors.border)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Logo skeleton
                  Expanded(
                    flex: 1,
                    child: _buildSkeletonBox(width: 40, height: 40, radius: 8),
                  ),
                  // Name skeleton
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: _buildSkeletonBox(
                        width: double.infinity,
                        height: 16,
                        radius: 4,
                      ),
                    ),
                  ),
                  // Email skeleton
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: _buildSkeletonBox(
                        width: double.infinity,
                        height: 16,
                        radius: 4,
                      ),
                    ),
                  ),
                  // Phone skeleton
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: _buildSkeletonBox(
                        width: 80,
                        height: 16,
                        radius: 4,
                      ),
                    ),
                  ),
                  // Status skeleton
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: _buildSkeletonBox(
                        width: 60,
                        height: 24,
                        radius: 12,
                      ),
                    ),
                  ),
                  // Actions skeleton
                  const SizedBox(width: 60),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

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
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
