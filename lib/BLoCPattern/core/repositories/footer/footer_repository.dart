// 📦 Footer Repository Interface - SWR Pattern
//
// Repository interface cho footer management
// Implement SWR (stale-while-revalidate) pattern:
// 1. Emit cache data ngay lập tức (fast)
// 2. Fetch from API in background
// 3. Update cache và emit fresh data

import 'package:green_connect/BLoCPattern/core/repositories/footer/footer_model.dart';

/// Callback nhận data (cache hoặc API)
/// isFromCache:
/// - true: Data từ cache (emit đầu tiên)
/// - false: Data từ API (emit sau khi revalidate)
typedef OnFooterDataReceived =
    void Function({
      required FooterResponseModel data,
      required bool isFromCache,
    });

/// Footer Repository Interface
abstract class FooterRepository {
  // ============================================
  // 🔄 GET - Load Footer với SWR Pattern
  // ============================================

  /// Load toàn bộ footer data với SWR strategy
  ///
  /// Workflow:
  /// 1. Check cache → Emit cache data ngay (onDataReceived với isFromCache=true)
  /// 2. Call API in background
  /// 3. So sánh data mới với cache
  /// 4. Nếu khác → Update cache + Emit fresh data (onDataReceived với isFromCache=false)
  ///
  /// [includeInactive]: Có lấy các mục bị ẩn không (default: false)
  /// [onDataReceived]: Callback nhận data (gọi 2 lần nếu có cache)
  Future<FooterResponseModel> getFooterWithCacheFirst({
    bool includeInactive = false,
    required OnFooterDataReceived onDataReceived,
  });

  // ============================================
  // 🔼 POST/PUT/DELETE - CRUD Operations
  // ============================================

  /// Bulk update - Lưu tất cả thay đổi (sections + links + deletes)
  ///
  /// Workflow:
  /// 1. Call API với request chứa: sections, deletedSectionIds, deletedLinkIds
  /// 2. Clear cache sau khi success
  /// 3. Return response với statistics (created, updated, deleted counts)
  Future<FooterBulkUpdateResponse> bulkUpdate(FooterBulkUpdateRequest request);

  // ============================================
  // 🗑️ CACHE MANAGEMENT
  // ============================================

  /// Clear tất cả cache
  Future<void> clearCache();

  /// Clear cache footer
  Future<void> clearFooterCache();
}
