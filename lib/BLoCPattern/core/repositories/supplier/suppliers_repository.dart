import 'package:green_connect/BLoCPattern/core/repositories/supplier/model/supplier_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/request_response/request_supplier.dart';
import 'package:green_connect/BLoCPattern/core/repositories/supplier/request_response/page_supplier.dart';

/// Callback để emit state từ repository về Cubit
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnSuppliersDataReceived =
    void Function(List<SupplierModel> suppliers, {required bool isFromCache});

/// Callback để emit paginated state từ repository về Cubit
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnPaginatedSuppliersDataReceived =
    void Function(PageSupplierResponse pageData, {required bool isFromCache});

/// Interface cho Suppliers Repository
/// Định nghĩa các method CRUD cho nhà cung cấp
abstract class SuppliersRepository {
  /// Lấy tất cả suppliers (dành cho Admin - bao gồm inactive)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<SupplierModel>> getAllSuppliers({
    OnSuppliersDataReceived? onDataReceived,
  });

  /// Lấy các suppliers đang hoạt động (public API - không cần token)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<SupplierModel>> getActiveSuppliers({
    OnSuppliersDataReceived? onDataReceived,
  });

  /// 🎯 Lấy tất cả active suppliers (size=50) cho dropdown - SWR
  ///
  /// Dùng riêng cho dropdown/select trong add/edit forms
  /// Cache key riêng: 'suppliers_dropdown_active'
  /// Strategy: Cache-first + background revalidation
  Future<List<SupplierModel>> getActiveSuppliersForDropdown({
    OnSuppliersDataReceived? onDataReceived,
  });

  /// 🔓 NEW: Lấy tất cả suppliers từ PUBLIC API (không cần token)
  ///
  /// Dùng cho dropdown filter trong trang danh mục sản phẩm
  /// Cache key riêng: 'suppliers_public_all_dropdown'
  /// Endpoint: GET /suppliers/public/all/latest/page?page=0&size=50
  /// Strategy: Cache-first + background revalidation (SWR)
  /// **KHÔNG CẦN TOKEN** - PUBLIC API
  Future<List<SupplierModel>> getAllSuppliersPublic({
    OnSuppliersDataReceived? onDataReceived,
  });

  /// Lấy các suppliers không hoạt động (Admin only)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<SupplierModel>> getInactiveSuppliers({
    OnSuppliersDataReceived? onDataReceived,
  });

  /// Lấy chi tiết 1 supplier theo ID
  Future<SupplierModel> getSupplierById(String id);

  /// Tạo supplier mới (Admin only)
  Future<SupplierModel> createSupplier(CreateSupplierRequest request);

  /// Cập nhật supplier (Admin only)
  Future<SupplierModel> updateSupplier(
    String id,
    UpdateSupplierRequest request,
  );

  /// Xóa supplier (Admin only)
  Future<void> deleteSupplier(String id);

  /// Toggle isActive status của supplier (Admin only)
  Future<SupplierModel> toggleSupplierStatus(String id, bool isActive);

  /// ============================================
  /// Paginated Methods với SWR Pattern
  /// ============================================

  /// Lấy suppliers có phân trang với cache-first strategy (SWR)
  ///
  /// Filter: 'all', 'active', 'inactive'
  /// Strategy:
  /// 1. Emit cached data ngay lập tức (nếu có)
  /// 2. Gọi API trong background
  /// 3. Compare new data với cache
  /// 4. Chỉ emit nếu data thay đổi
  Future<PageSupplierResponse> getSuppliersWithCacheFirst({
    required String filter,
    required int page,
    required int size,
    required OnPaginatedSuppliersDataReceived onDataReceived,
  });

  /// Tìm kiếm suppliers có phân trang với cache-first strategy (SWR)
  ///
  /// keyword: Từ khóa tìm kiếm (hỗ trợ tiếng Việt có dấu)
  /// filter: 'all', 'active', 'inactive'
  /// Strategy giống getSuppliersWithCacheFirst
  Future<PageSupplierResponse> searchSuppliersWithCacheFirst({
    required String keyword,
    required String filter,
    required int page,
    required int size,
    required OnPaginatedSuppliersDataReceived onDataReceived,
  });

  /// Xóa supplier khỏi cache của filter hiện tại (tất cả pages/sizes)
  ///
  /// Dùng khi toggle status: xóa item khỏi cache của tab active/inactive
  /// Loop qua các page 0-9 và size 10/20/50 để tìm và xóa item
  Future<void> removeItemFromCache({
    required String filter,
    required String supplierId,
  });

  /// Cập nhật supplier trong cache (dùng cho tab 'all')
  ///
  /// Tìm supplier trong cache và update isActive status
  Future<void> updateSupplierInCache({
    required String filter,
    required String supplierId,
    required bool newIsActive,
  });

  /// Clear all supplier cache
  Future<void> clearCache();

  /// Clear cache của một filter cụ thể
  Future<void> clearCacheForFilter(String filter);

  /// ✅ Update supplier detail cache (dùng khi toggle status)
  /// Cập nhật cache chi tiết của supplier để edit screen hiện đúng data mới
  Future<void> updateSupplierDetailCache(String supplierId, bool newIsActive);

  /// ✅ Clear supplier detail cache (dùng khi cần force refresh trong edit screen)
  /// Xóa cache chi tiết của supplier để load lại từ API
  Future<void> clearSupplierDetailCache(String supplierId);
}
