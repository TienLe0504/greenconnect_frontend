import 'package:green_connect/BLoCPattern/core/repositories/campain/model/campain_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_update.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/page_campain_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/page_product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/page_product_in_campaign_response.dart';

/// Callback để emit state từ repository về Cubit
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnCampaignsDataReceived =
    void Function(
      List<PromotionCampaign> campaigns, {
      required bool isFromCache,
    });

/// Callback để emit paginated state từ repository về Cubit
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnPaginatedCampaignsDataReceived =
    void Function(
      PagePromotionCampaignResponse pageData, {
      required bool isFromCache,
    });

/// Callback để emit paginated products state từ repository về Cubit
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnPaginatedProductsDataReceived =
    void Function(PageProductResponse pageData, {required bool isFromCache});

/// Callback để emit single campaign state từ repository về Cubit
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnSingleCampaignDataReceived =
    void Function(PromotionCampaign campaign, {required bool isFromCache});

/// Callback để emit paginated products in campaign state từ repository về Cubit (cho edit)
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnPaginatedProductsInCampaignDataReceived =
    void Function(
      PageProductInCampaignResponse pageData, {
      required bool isFromCache,
    });

/// Interface cho Campaigns Repository
/// Định nghĩa các method CRUD cho chiến dịch khuyến mãi
abstract class CampaignsRepository {
  /// ============================================
  /// PUBLIC APIs - Không cần token
  /// ============================================

  /// Lấy các campaigns đang hoạt động (public API)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<PromotionCampaign>> getActiveCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  });

  /// Lấy chi tiết 1 campaign theo ID (public)
  Future<PromotionCampaign> getCampaignById(String id);

  /// ============================================
  /// ADMIN APIs - Cần token Admin
  /// ============================================

  /// Lấy tất cả campaigns (Admin - bao gồm active/hidden)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<PromotionCampaign>> getAllCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  });

  /// Lấy campaigns đã ẩn (inactive) (Admin only)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<PromotionCampaign>> getInactiveCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  });

  /// Lấy campaigns còn hiệu lực (valid: startDate <= now <= endDate, isActive=true)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<PromotionCampaign>> getValidCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  });

  /// Lấy campaigns hết hạn (expired: endDate < now)
  ///
  /// onDataReceived: callback để emit state về Cubit khi có data từ cache hoặc API
  Future<List<PromotionCampaign>> getExpiredCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  });

  /// ============================================
  /// 🎨 BANNER CAMPAIGNS - For Home Screen
  /// ============================================

  /// Lấy campaigns cho banner carousel (active + valid, size=8)
  ///
  /// Dùng cho home screen banner carousel
  /// Fixed: page=0, size=8, filter=active+valid
  /// Strategy: SWR với cache-first
  Future<List<PromotionCampaign>> getBannerCampaigns({
    OnCampaignsDataReceived? onDataReceived,
  });

  /// Lấy campaign ưu đãi mua nhiều (Bulk Purchase)
  ///
  /// Dùng cho AffordableShoppingBanner trên home screen
  /// Endpoint: GET /promotion-campaigns/customer/bulk-purchase/latest
  /// Strategy: SWR với cache-first
  Future<PromotionCampaign?> getBulkPurchaseCampaign({
    OnSingleCampaignDataReceived? onDataReceived,
  });

  /// ============================================
  /// PAGINATED APIs - Admin với phân trang + SWR
  /// ============================================

  /// Lấy campaigns có phân trang với cache-first strategy (SWR)
  ///
  /// Filter: 'all', 'active', 'inactive', 'valid', 'expired'
  /// Strategy:
  /// 1. Emit cached data ngay lập tức (nếu có)
  /// 2. Gọi API trong background
  /// 3. Compare new data với cache
  /// 4. Chỉ emit nếu data thay đổi
  Future<PagePromotionCampaignResponse> getCampaignsWithCacheFirst({
    required String filter,
    required int page,
    required int size,
    required OnPaginatedCampaignsDataReceived onDataReceived,
  });

  /// Tìm kiếm campaigns có phân trang với cache-first strategy (SWR)
  ///
  /// keyword: Từ khóa tìm kiếm
  /// filter: 'all', 'active', 'inactive', 'valid', 'expired'
  /// Strategy giống getCampaignsWithCacheFirst
  Future<PagePromotionCampaignResponse> searchCampaignsWithCacheFirst({
    required String keyword,
    required String filter,
    required int page,
    required int size,
    required OnPaginatedCampaignsDataReceived onDataReceived,
  });

  /// Xóa campaign khỏi cache của filter hiện tại (tất cả pages/sizes)
  ///
  /// Dùng khi toggle status: xóa item khỏi cache của tab active/inactive
  Future<void> removeItemFromCache({
    required String filter,
    required String campaignId,
  });

  /// Cập nhật campaign trong cache (dùng cho tab 'all')
  ///
  /// Tìm campaign trong cache và update isActive status
  Future<void> updateCampaignInCache({
    required String filter,
    required String campaignId,
    required bool newIsActive,
  });

  /// ============================================
  /// PAGINATED APIs - DEPRECATED (giữ để backward compatibility)
  /// ============================================

  /// Lấy tất cả campaigns với phân trang (Admin)
  ///
  /// onDataReceived: callback để emit paginated state về Cubit
  Future<PagePromotionCampaignResponse> getAllCampaignsPaginated({
    int page = 0,
    int size = 20,
    OnPaginatedCampaignsDataReceived? onDataReceived,
  });

  /// Lấy active campaigns với phân trang (Admin)
  Future<PagePromotionCampaignResponse> getActiveCampaignsPaginated({
    int page = 0,
    int size = 20,
    OnPaginatedCampaignsDataReceived? onDataReceived,
  });

  /// Lấy inactive campaigns với phân trang (Admin)
  Future<PagePromotionCampaignResponse> getInactiveCampaignsPaginated({
    int page = 0,
    int size = 20,
    OnPaginatedCampaignsDataReceived? onDataReceived,
  });

  /// Lấy valid campaigns với phân trang (Admin)
  Future<PagePromotionCampaignResponse> getValidCampaignsPaginated({
    int page = 0,
    int size = 20,
    OnPaginatedCampaignsDataReceived? onDataReceived,
  });

  /// Lấy expired campaigns với phân trang (Admin)
  Future<PagePromotionCampaignResponse> getExpiredCampaignsPaginated({
    int page = 0,
    int size = 20,
    OnPaginatedCampaignsDataReceived? onDataReceived,
  });

  /// ============================================
  /// SEARCH APIs
  /// ============================================

  /// Search campaigns by name (Admin) - DEPRECATED
  Future<PagePromotionCampaignResponse> searchCampaigns({
    required String keyword,
    int page = 0,
    int size = 20,
  });

  /// ============================================
  /// CRUD OPERATIONS - Admin only
  /// ============================================

  /// Tạo campaign mới (Admin only)
  Future<PromotionCampaign> createCampaign(
    PromotionCampaignCreateRequest request,
  );

  /// Cập nhật campaign (Admin only)
  Future<PromotionCampaign> updateCampaign(
    String id,
    PromotionCampaignUpdateRequest request,
  );

  /// Xóa campaign (Admin only)
  Future<void> deleteCampaign(String id);

  /// Toggle active/hidden status (Admin only)
  Future<PromotionCampaign> toggleCampaignStatus(String id, bool isActive);

  /// ============================================
  /// PRODUCTS FOR CAMPAIGN - Admin only
  /// ============================================

  /// Lấy danh sách products để thêm vào campaign với cache-first strategy (SWR)
  ///
  /// categoryId: Lọc theo danh mục (null = tất cả)
  /// Strategy:
  /// 1. Emit cached data ngay lập tức (nếu có)
  /// 2. Gọi API trong background
  /// 3. Compare new data với cache
  /// 4. Chỉ emit nếu data thay đổi
  Future<PageProductResponse> getProductsForCampaignWithCacheFirst({
    String? categoryId,
    required int page,
    required int size,
    required OnPaginatedProductsDataReceived onDataReceived,
  });

  /// ============================================
  /// PRODUCTS IN CAMPAIGN (FOR EDIT) - Admin only
  /// ============================================

  /// Lấy danh sách products trong campaign với cache-first strategy (SWR)
  ///
  /// campaignId: ID của campaign cần edit
  /// categoryId: Lọc theo danh mục (null = tất cả)
  /// Strategy:
  /// 1. Emit cached data ngay lập tức (nếu có)
  /// 2. Gọi API trong background
  /// 3. Compare new data với cache
  /// 4. Chỉ emit nếu data thay đổi
  ///
  /// Response chứa ProductInCampaignResponse với field isInCampaign để biết product đã trong campaign chưa
  Future<PageProductInCampaignResponse> getProductsInCampaignWithCacheFirst({
    required String campaignId,
    String? categoryId,
    required int page,
    required int size,
    required OnPaginatedProductsInCampaignDataReceived onDataReceived,
  });

  /// Thêm products vào campaign (batch)
  ///
  /// API: POST /promotion-campaigns/add/{campaignId}/products/batch
  Future<void> addProductsToCampaign({
    required String campaignId,
    required List<String> productIds,
  });

  /// Xóa products khỏi campaign (batch)
  ///
  /// API: POST /promotion-campaigns/remove/{campaignId}/products/batch
  Future<void> removeProductsFromCampaign({
    required String campaignId,
    required List<String> productIds,
  });

  /// ============================================
  /// CACHE OPERATIONS
  /// ============================================

  /// Clear all campaign cache
  Future<void> clearCache();

  /// Clear cache của một filter cụ thể
  Future<void> clearCacheForFilter(String filter);

  /// Clear specific campaign cache
  Future<void> clearCampaignCache(String id);
}
