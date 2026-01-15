import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/category/category_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/category_repository_impl.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/resquest_response/create_category.dart';

/// Categories Cubit - Quan ly state danh muc
///
/// Xu ly:
/// - Load categories tu API + Cache
/// - CRUD operations (Create, Update, Delete)
/// - Toggle active/inactive status
/// - Save/restore current page state
class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoriesRepository _repository;

  // Page tracking - de restore trang khi quay lai tu add/edit
  int _currentPage = 0;
  String _currentFilter = 'all'; // 'all', 'active', 'inactive'
  String _lastCachedFilter =
      ''; // Track filter of last loaded data (for clear cache)
  bool _hasNavigatedAway = false; // Track nếu user đã navigate away (add/edit)

  // 🔍 Search mode tracking
  bool _isSearchMode = false;
  String _lastSearchKeyword = '';

  int get currentPage => _currentPage;
  String get currentFilter => _currentFilter;
  bool get hasNavigatedAway => _hasNavigatedAway; // Getter để check restore
  bool get isSearchMode => _isSearchMode;
  String get lastSearchKeyword => _lastSearchKeyword;

  CategoriesCubit({required CategoriesRepository repository})
    : _repository = repository,
      super(const CategoriesInitial());

  /// Luu current page & filter (khi navigate away)
  void savePageState({required int page, required String filter}) {
    _currentPage = page;
    _currentFilter = filter;
    _hasNavigatedAway = true; // ✅ Mark đã navigate away
    print(
      '[CategoriesCubit] Saved page state: page=$page, filter=$filter, hasNavigatedAway=true',
    );
  }

  /// Clear page state (khi navigate to other menu)
  void clearPageState() {
    _currentPage = 0;
    _currentFilter = 'all';
    _hasNavigatedAway = false; // ✅ Reset flag
    print('[CategoriesCubit] Cleared page state');
  }

  /// Reset navigation flag (sau khi restore xong)
  void resetNavigationFlag() {
    _hasNavigatedAway = false;
    print('[CategoriesCubit] Reset navigation flag');
  }

  /// Enter search mode
  void enterSearchMode(String keyword) {
    _isSearchMode = true;
    _lastSearchKeyword = keyword;
    print('[CategoriesCubit] Entered search mode: keyword="$keyword"');
  }

  /// Exit search mode
  void exitSearchMode() {
    _isSearchMode = false;
    _lastSearchKeyword = '';
    print('[CategoriesCubit] Exited search mode');
  }

  /// Load tất cả categories (Admin)
  ///
  /// Luồng:
  /// 1. Emit loading state
  /// . Gọi repository với callback
  /// 3. Repository sẽ emit cache data trước (nếu có)
  /// 4. Repository gọi API và compare với cache
  /// 5. Nếu khác thì emit lại data mới
  Future<void> loadAllCategories() async {
    try {
      print('[CategoriesCubit] Loading all categories...');
      emit(const CategoriesLoading());

      await _repository.getAllCategories(
        onDataReceived:
            (List<CategoryModel> categories, {required bool isFromCache}) {
              print(
                '[CategoriesCubit] Received categories - fromCache: $isFromCache, count: ${categories.length}',
              );
              emit(
                CategoriesLoaded(
                  categories: categories,
                  isFromCache: isFromCache,
                ),
              );
            },
      );

      print('[CategoriesCubit] Finished loading all categories');
    } catch (e) {
      print('[CategoriesCubit] Error loading categories: $e');
      emit(CategoriesError(message: e.toString()));
    }
  }

  /// Load cac categories dang hoat dong (Public)
  Future<void> loadActiveCategories() async {
    try {
      print('[CategoriesCubit] Loading active categories...');

      emit(const CategoriesLoading());

      await _repository.getActiveCategories(
        onDataReceived:
            (List<CategoryModel> categories, {required bool isFromCache}) {
              print(
                '[CategoriesCubit] Received active categories - fromCache: $isFromCache, count: ${categories.length}',
              );
              emit(
                CategoriesLoaded(
                  categories: categories,
                  isFromCache: isFromCache,
                ),
              );
            },
      );

      print('[CategoriesCubit] Finished loading active categories');
    } catch (e) {
      print('[CategoriesCubit] Error loading active categories: $e');
      emit(CategoriesError(message: e.toString()));
    }
  }

  /// Load cac categories khong hoat dong (Admin)
  Future<void> loadInactiveCategories() async {
    try {
      print('[CategoriesCubit] Loading inactive categories...');

      emit(const CategoriesLoading());

      await _repository.getInactiveCategories(
        onDataReceived:
            (List<CategoryModel> categories, {required bool isFromCache}) {
              print(
                '[CategoriesCubit] Received inactive categories - fromCache: $isFromCache, count: ${categories.length}',
              );
              emit(
                CategoriesLoaded(
                  categories: categories,
                  isFromCache: isFromCache,
                ),
              );
            },
      );

      print('[CategoriesCubit] Finished loading inactive categories');
    } catch (e) {
      print('[CategoriesCubit] Error loading inactive categories: $e');
      emit(CategoriesError(message: e.toString()));
    }
  }

  /// Load chi tiết 1 category
  Future<void> loadCategoryById(String id) async {
    try {
      print('[CategoriesCubit] Loading category: $id');

      emit(const CategoriesLoading());

      final category = await _repository.getCategoryById(id);

      print('[CategoriesCubit] Loaded category: ${category.name}');
      emit(CategoriesLoaded(categories: [category]));
    } catch (e) {
      print('[CategoriesCubit] Error loading category: $e');
      emit(CategoriesError(message: e.toString()));
    }
  }

  /// 🎯 Lấy active categories cho dropdown (size=50) - SWR
  Future<List<CategoryModel>> getActiveCategoriesForDropdown({
    OnCategoriesDataReceived? onDataReceived,
  }) async {
    print('[CategoriesCubit] 🎯 Getting active categories for dropdown');
    return await _repository.getActiveCategoriesForDropdown(
      onDataReceived: onDataReceived,
    );
  }

  /// Tạo category mới (Admin)
  ///
  /// ✅ Emit CategoryOperationSuccess để trigger SWR reload trong list screen
  Future<void> createCategory(CreateCategoryRequest request) async {
    try {
      print('[CategoriesCubit] Creating category: ${request.name}');

      emit(const CategoryCreating());

      final category = await _repository.createCategory(request);

      print('[CategoriesCubit]  Category created: ${category.id}');

      // ✅ Emit success để trigger SWR reload trong list screen
      emit(const CategoryOperationSuccess());

      print('[CategoriesCubit] Emitted CategoryOperationSuccess');
    } catch (e) {
      print('[CategoriesCubit]  Error creating category: $e');
      emit(CategoryOperationError(message: e.toString()));
    }
  }

  /// Cập nhật category (Admin)
  ///
  /// ✅ Emit CategoryOperationSuccess để trigger SWR reload trong list screen
  Future<void> updateCategory(
    String categoryId,
    UpdateCategoryRequest request,
  ) async {
    try {
      print('[CategoriesCubit] Updating category: $categoryId');

      emit(const CategoryUpdating());

      final category = await _repository.updateCategory(categoryId, request);

      print('[CategoriesCubit]  Category updated: ${category.id}');

      // ✅ Emit success để trigger SWR reload trong list screen
      emit(const CategoryOperationSuccess());

      print('[CategoriesCubit] Emitted CategoryOperationSuccess');
    } catch (e) {
      print('[CategoriesCubit]  Error updating category: $e');
      emit(CategoryOperationError(message: e.toString()));
    }
  }

  /// Xóa category (Admin)
  Future<void> deleteCategory(String id) async {
    try {
      print('[CategoriesCubit] Deleting category: $id');

      emit(const CategoryDeleting());

      await _repository.deleteCategory(id);

      print('[CategoriesCubit] Category deleted: $id');
      emit(CategoryDeleted(id));

      // ✅ KHÔNG reload all - list_category sẽ tự remove khỏi UI
      // await loadAllCategories(); // ❌ Removed - gây clear cache
      print('[CategoriesCubit] Category deleted - cache preserved');
    } catch (e) {
      print('[CategoriesCubit] Error deleting category: $e');
      emit(CategoryOperationError(message: e.toString()));
    }
  }

  /// Toggle trạng thái active/inactive (Admin) - PESSIMISTIC UPDATE
  ///
  /// Logic khác nhau theo tab:
  /// - Tab "Tất cả": Item vẫn ở UI, update isActive status, update cache
  /// - Tab "Active/Inactive": Delete item khỏi UI + xóa cache
  Future<void> toggleCategoryStatus(String id) async {
    try {
      print(
        '[CategoriesCubit] Toggle status - locking UI for: $id, filter: $_lastCachedFilter',
      );

      final currentState = state;
      if (currentState is PaginatedCategoriesLoaded) {
        final categoryIndex = currentState.categories.indexWhere(
          (c) => c.id == id,
        );
        if (categoryIndex != -1) {
          final category = currentState.categories[categoryIndex];

          // LOCK UI: Emit with lockedCategoryId
          final lockedState = PaginatedCategoriesLoaded(
            categories: currentState.categories,
            page: currentState.page,
            size: currentState.size,
            totalElements: currentState.totalElements,
            totalPages: currentState.totalPages,
            isFromCache: false,
            lockedCategoryId: id, // Lock this category
          );
          emit(lockedState);
          print('[CategoriesCubit] UI Locked');

          // Send to server (blocking - wait for response)
          try {
            print('[CategoriesCubit] Sending toggle request to server...');
            final serverCategory = await _repository.toggleCategoryStatus(id);
            print(
              '[CategoriesCubit] Server confirmed toggle: ${serverCategory.isActive}',
            );

            if (_lastCachedFilter == 'all') {
              // TAB "TẤT CẢ": Update isActive status + keep item in UI + update cache
              print('[CategoriesCubit] Tab ALL - updating item status + cache');
              final updatedCategory = category.copyWith(
                isActive: serverCategory.isActive,
              );
              final updatedCategories = List<CategoryModel>.from(
                currentState.categories,
              );
              updatedCategories[categoryIndex] = updatedCategory;

              // Update cache của page hiện tại (tab "all")
              await _repository.updateCategoryInCache(
                filter: _lastCachedFilter,
                page: currentState.page,
                size: currentState.size,
                totalElements: currentState
                    .totalElements, // ✅ Pass totalElements thật từ state
                updatedCategories: updatedCategories,
              );

              // ✅ XÓA item khỏi cache của tab khác (active/inactive)
              // Vì item đã thay đổi status → cần xóa khỏi cache tab cũ
              final repo = _repository;
              if (repo is CategoriesRepositoryImpl) {
                if (serverCategory.isActive) {
                  // Item bây giờ active → xóa khỏi cache tab "inactive"
                  print('[CategoriesCubit] Removing item from inactive cache');
                  await repo.removeItemFromCache(
                    filter: 'inactive',
                    categoryId: id,
                  );
                } else {
                  // Item bây giờ inactive → xóa khỏi cache tab "active"
                  print('[CategoriesCubit] Removing item from active cache');
                  await repo.removeItemFromCache(
                    filter: 'active',
                    categoryId: id,
                  );
                }
              }

              // Unlock UI + show updated list with new status
              emit(
                PaginatedCategoriesLoaded(
                  categories: updatedCategories,
                  page: currentState.page,
                  size: currentState.size,
                  totalElements: currentState.totalElements,
                  totalPages: currentState.totalPages,
                  isFromCache: false,
                  lockedCategoryId: null, // Unlock UI
                ),
              );
              print(
                '[CategoriesCubit] UI Unlocked - item status updated in UI and cache',
              );

              // ✅ QUAN TRỌNG: Reload để sync với server (check search mode)
              if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
                print(
                  '[CategoriesCubit] Reloading in SEARCH mode: keyword="$_lastSearchKeyword"',
                );
                await searchCategoriesWithSWR(
                  keyword: _lastSearchKeyword,
                  filter: _lastCachedFilter,
                  page: currentState.page,
                  size: currentState.size,
                );
              } else {
                print('[CategoriesCubit] Reloading in NORMAL mode');
                // Reload để sync (optional - có thể bỏ nếu không cần)
              }
            } else {
              // TAB "ACTIVE/INACTIVE": Delete item khỏi UI + delete khỏi cache page
              print(
                '[CategoriesCubit] Tab ${_lastCachedFilter.toUpperCase()} - deleting item + cache',
              );
              final updatedCategories = List<CategoryModel>.from(
                currentState.categories,
              );
              updatedCategories.removeAt(categoryIndex);

              // ✅ XÓA item khỏi TẤT CẢ pages của tab hiện tại
              // Không chỉ update page hiện tại vì user có thể load page khác
              final repo = _repository;
              if (repo is CategoriesRepositoryImpl) {
                print(
                  '[CategoriesCubit] Removing item from ALL pages of ${_lastCachedFilter} cache',
                );
                await repo.removeItemFromCache(
                  filter: _lastCachedFilter,
                  categoryId: id,
                );
              }

              // Unlock UI + show updated list
              emit(
                PaginatedCategoriesLoaded(
                  categories: updatedCategories,
                  page: currentState.page,
                  size: currentState.size,
                  totalElements: currentState.totalElements - 1,
                  totalPages: currentState.totalPages,
                  isFromCache: false,
                  lockedCategoryId: null, // Unlock UI
                ),
              );
              print(
                '[CategoriesCubit] UI Unlocked - item deleted from UI and all cache pages',
              );

              // ✅ QUAN TRỌNG: Reload để sync với server (check search mode)
              if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
                print(
                  '[CategoriesCubit] Reloading in SEARCH mode: keyword="$_lastSearchKeyword"',
                );
                await searchCategoriesWithSWR(
                  keyword: _lastSearchKeyword,
                  filter: _lastCachedFilter,
                  page: currentState.page,
                  size: currentState.size,
                );
              } else {
                print('[CategoriesCubit] Reloading in NORMAL mode');
                // Reload để sync (optional)
              }
            }
          } catch (serverError) {
            // ERROR: Revert + unlock
            print('[CategoriesCubit] Server error: $serverError');

            // Show error toast + revert state
            emit(
              PaginatedCategoriesLoaded(
                categories: currentState.categories,
                page: currentState.page,
                size: currentState.size,
                totalElements: currentState.totalElements,
                totalPages: currentState.totalPages,
                isFromCache: false,
                lockedCategoryId: null, // Unlock UI
              ),
            );

            emit(
              CategoryOperationError(
                message: 'Loi cap nhat trang thai: $serverError',
              ),
            );
          }
        }
      }
    } catch (e) {
      print('[CategoriesCubit] Unexpected error in toggle: $e');
      emit(CategoryOperationError(message: e.toString()));
    }
  }

  /// ============================================
  /// 🎯 HÀM SWR DUY NHẤT - LOAD CATEGORIES
  /// ============================================

  /// Load categories với SWR pattern (cache-first + background refresh)
  ///
  /// Luồng SWR chuẩn:
  /// 1. Emit cache ngay (nếu có) → UI instant load
  /// 2. Background call API
  /// 3. So sánh → Nếu khác → emit lại (UI refresh)
  ///
  /// ✅ Dùng cho: List, Tab switching, Add→Back, Edit→Back, F5
  Future<void> loadCategoriesWithSWR({
    required String filter, // 'all', 'active', 'inactive'
    required int page, // 0-indexed (API format)
    required int size,
  }) async {
    // ✅ Reset search mode khi load normal
    _isSearchMode = false;
    _lastSearchKeyword = '';

    try {
      _lastCachedFilter = filter;

      print(
        '[CategoriesCubit]  Load SWR: filter=$filter, page=$page, size=$size',
      );

      // ✅ Emit Loading NGAY nếu chưa có cache (để hiện skeleton)
      emit(const PaginatedCategoriesLoading());

      // Gọi repository với callback để nhận data theo thời gian thực
      await _repository.getCategoriesWithCacheFirst(
        filter: filter,
        page: page,
        size: size,
        onDataReceived: (pageData, {required bool isFromCache}) {
          final timestamp = DateTime.now().toString().substring(11, 23);

          print(
            '[CategoriesCubit] [$timestamp] ${isFromCache ? '📦 Cache' : '🌐 API'}: '
            '${pageData.content.length} items, total: ${pageData.totalElements}',
          );

          // Nếu cache empty → skip (đợi API)
          if (isFromCache && pageData.content.isEmpty) {
            print('[CategoriesCubit] Cache empty → waiting for API...');
            return;
          }

          // Emit state với data nhận được
          emit(
            PaginatedCategoriesLoaded(
              categories: pageData.content,
              page: pageData.page,
              size: pageData.size,
              totalElements: pageData.totalElements,
              totalPages: pageData.totalPages,
              isFromCache: isFromCache,
            ),
          );
        },
      );

      print('[CategoriesCubit]  Load SWR completed');
    } catch (e) {
      print('[CategoriesCubit]  Load SWR error: $e');
      emit(PaginatedCategoriesError(message: e.toString()));
    }
  }

  /// ============================================
  /// 🔍 SEARCH CATEGORIES VỚI SWR
  /// ============================================

  /// Search categories với SWR pattern
  ///
  /// Logic giống loadCategoriesWithSWR nhưng có keyword
  /// Cache key: categories_search_{keyword}_{filter}_p{page}_s{size}
  Future<void> searchCategoriesWithSWR({
    required String keyword,
    required String filter, // 'all', 'active', 'inactive'
    required int page, // 0-indexed (API format)
    required int size,
  }) async {
    // ✅ Set search mode
    _isSearchMode = true;
    _lastSearchKeyword = keyword;

    try {
      _lastCachedFilter = filter;

      print(
        '[CategoriesCubit] 🔍 Search SWR: keyword="$keyword", filter=$filter, page=$page, size=$size',
      );

      // ✅ Emit Loading NGAY nếu chưa có cache
      emit(const PaginatedCategoriesLoading());

      // Gọi repository search method
      await _repository.searchCategoriesWithCacheFirst(
        keyword: keyword,
        filter: filter,
        page: page,
        size: size,
        onDataReceived: (pageData, {required bool isFromCache}) {
          final timestamp = DateTime.now().toString().substring(11, 23);

          print(
            '[CategoriesCubit] [$timestamp] ${isFromCache ? '📦 Cache' : '🌐 API'} (Search): '
            '${pageData.content.length} items, total: ${pageData.totalElements}',
          );

          // Nếu cache empty → skip
          if (isFromCache && pageData.content.isEmpty) {
            print('[CategoriesCubit] Search cache empty → waiting for API...');
            return;
          }

          // Emit state
          emit(
            PaginatedCategoriesLoaded(
              categories: pageData.content,
              page: pageData.page,
              size: pageData.size,
              totalElements: pageData.totalElements,
              totalPages: pageData.totalPages,
              isFromCache: isFromCache,
            ),
          );
        },
      );

      print('[CategoriesCubit] ✅ Search SWR completed');
    } catch (e) {
      print('[CategoriesCubit] ❌ Search SWR error: $e');
      emit(PaginatedCategoriesError(message: e.toString()));
    }
  }

  /// ============================================
  /// DEPRECATED - Redirect sang loadCategoriesWithSWR
  /// ============================================

  /// Load active categories có phân trang (Public)
  @Deprecated('Use loadCategoriesWithSWR instead')
  Future<void> loadActiveCategoriesPaginated({
    required int page,
    required int size,
  }) async {
    return loadCategoriesWithSWR(filter: 'active', page: page, size: size);
  }

  /// Load inactive categories có phân trang (Admin)
  @Deprecated('Use loadCategoriesWithSWR instead')
  Future<void> loadInactiveCategoriesPaginated({
    required int page,
    required int size,
  }) async {
    return loadCategoriesWithSWR(filter: 'inactive', page: page, size: size);
  }

  /// Load tất cả categories có phân trang (Admin)
  @Deprecated('Use loadCategoriesWithSWR instead')
  Future<void> loadAllCategoriesPaginated({
    required int page,
    required int size,
  }) async {
    return loadCategoriesWithSWR(filter: 'all', page: page, size: size);
  }

  /// Load categories with cache-first strategy
  @Deprecated('Use loadCategoriesWithSWR instead')
  Future<void> loadCategoriesWithCacheFirst({
    required String filter,
    required int page,
    required int size,
  }) async {
    return loadCategoriesWithSWR(filter: filter, page: page, size: size);
  }

  /// Refresh categories (Pull-to-refresh)
  Future<void> refreshCategories() async {
    await loadAllCategories();
  }

  /// Clear cache của một filter cụ thể
  ///
  /// Dùng khi F5 hoặc cần force refresh từ server
  Future<void> clearCache(String filter) async {
    print('[CategoriesCubit] 🗑️ Clearing cache for filter: $filter');

    // Cast repository để access method mới
    final repo = _repository;
    if (repo is CategoriesRepositoryImpl) {
      await repo.clearCacheByFilter(filter);
    } else {
      // Fallback: clear all cache
      await _repository.clearCategoryCache();
    }
  }
}
