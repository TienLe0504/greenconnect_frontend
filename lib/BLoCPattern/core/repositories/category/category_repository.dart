import 'package:green_connect/BLoCPattern/core/repositories/category/model/model_categoriesss.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/resquest_response/create_category.dart';
import 'package:green_connect/BLoCPattern/core/repositories/category/resquest_response/page_categoriess.dart';

/// Callback để emit state từ repository về Cubit
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnCategoriesDataReceived =
    void Function(List<CategoryModel> categories, {required bool isFromCache});

/// Callback để emit paginated state từ repository về Cubit
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnPaginatedCategoriesDataReceived =
    void Function(PageCategoryResponse pageData, {required bool isFromCache});

/// Interface cho Categories Repository
/// Định nghĩa các method CRUD cho danh mục
abstract class CategoriesRepository {
  /// Lấy tất cả categories (dành cho Admin - bao gồm inactive)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<CategoryModel>> getAllCategories({
    OnCategoriesDataReceived? onDataReceived,
  });

  /// Lấy các categories đang hoạt động (public API - không cần token)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<CategoryModel>> getActiveCategories({
    OnCategoriesDataReceived? onDataReceived,
  });

  /// 🎯 Lấy tất cả active categories (size=50) cho dropdown - SWR
  ///
  /// Dùng riêng cho dropdown/select trong add/edit forms
  /// Cache key riêng: 'categories_dropdown_active'
  /// Strategy: Cache-first + background revalidation
  Future<List<CategoryModel>> getActiveCategoriesForDropdown({
    OnCategoriesDataReceived? onDataReceived,
  });

  /// Lấy các categories không hoạt động (Admin only)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<CategoryModel>> getInactiveCategories({
    OnCategoriesDataReceived? onDataReceived,
  });

  /// Lấy chi tiết 1 category theo ID
  Future<CategoryModel> getCategoryById(String id);

  /// Tạo category mới (Admin only)
  Future<CategoryModel> createCategory(CreateCategoryRequest request);

  /// Cập nhật category (Admin only)
  Future<CategoryModel> updateCategory(
    String categoryId,
    UpdateCategoryRequest request,
  );

  /// Xóa category (Admin only)
  Future<void> deleteCategory(String id);

  /// Toggle trạng thái active/inactive (Admin only)
  Future<CategoryModel> toggleCategoryStatus(String id);

  /// ============================================
  /// Paginated Endpoints
  /// ============================================

  /// Clear tất cả category cache (sau toggle/delete để tránh stale data)
  Future<void> clearCategoryCache();

  /// Update category cache của page cụ thể (sau toggle status)
  /// Dùng khi cần update/delete item trong cache của page hiện tại
  Future<void> updateCategoryInCache({
    required String filter, // 'all', 'active', 'inactive'
    required int page,
    required int size,
    required int totalElements, // ✅ Total thật sự từ DB (sau khi +/- item)
    required List<CategoryModel> updatedCategories,
  });

  /// Xóa 1 item khỏi cache của một filter cụ thể (all pages)
  /// Dùng khi toggle status: xóa item khỏi cache của tab hiện tại
  /// để tránh hiển thị item đã chuyển tab
  Future<void> removeItemFromCache({
    required String filter, // 'all', 'active', 'inactive'
    required String categoryId,
  });

  ///  Load categories với cache-first strategy
  ///
  /// Flow:
  /// 1. Check cache trước
  /// . Nếu có cache → emit isFromCache=true → return cached data
  /// 3. Background refresh từ API → emit isFromCache=false
  /// 4. Nếu không có cache → chờ API → emit isFromCache=false
  ///
  /// Dùng khi restore state từ add/edit để tránh flash skeleton
  Future<PageCategoryResponse> getCategoriesWithCacheFirst({
    required String filter, // 'all', 'active', 'inactive'
    required int page,
    required int size,
    required OnPaginatedCategoriesDataReceived onDataReceived,
  });

  /// Search categories với cache-first strategy
  ///
  /// Flow giống getCategoriesWithCacheFirst nhưng có thêm keyword
  /// Cache key: categories_search_{keyword}_{filter}_p{page}_s{size}
  Future<PageCategoryResponse> searchCategoriesWithCacheFirst({
    required String keyword, // Từ khóa tìm kiếm
    required String filter, // 'all', 'active', 'inactive'
    required int page,
    required int size,
    required OnPaginatedCategoriesDataReceived onDataReceived,
  });

  /// 🎯 Load active categories cho sidebar (PUBLIC - no auth)
  ///
  /// Endpoint: /categories/customer/active/latest/page
  /// Strategy: SWR (Stale-While-Revalidate)
  /// Cache key: categories_sidebar_active_p{page}_s{size}
  ///
  /// Flow:
  /// 1. Check cache → emit isFromCache=true (instant UI)
  /// 2. Background API call → emit isFromCache=false (fresh data)
  Future<PageCategoryResponse> getSidebarActiveCategories({
    required int page,
    required int size,
    required OnPaginatedCategoriesDataReceived onDataReceived,
  });
}
