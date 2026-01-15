import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/model/campain_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/products/request_respone/product_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/PageProductInCampaignResponse.dart';

/// Base state cho Campaigns
abstract class CampaignsState extends Equatable {
  const CampaignsState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Trạng thái khởi tạo
class CampaignsInitial extends CampaignsState {}

/// 🔄 Đang tải danh sách campaigns
class CampaignsLoading extends CampaignsState {}

/// ✅ Đã tải danh sách campaigns thành công
class CampaignsLoaded extends CampaignsState {
  final List<PromotionCampaignResponse> campaigns;
  final bool isFromCache;

  const CampaignsLoaded({required this.campaigns, this.isFromCache = false});

  @override
  List<Object?> get props => [campaigns, isFromCache];
}

/// ❌ Lỗi khi tải campaigns
class CampaignsError extends CampaignsState {
  final String message;

  const CampaignsError(this.message);

  @override
  List<Object?> get props => [message];
}

/// 🔄 Đang tạo campaign mới
class CampaignCreating extends CampaignsState {}

/// ✅ Tạo campaign thành công
class CampaignCreated extends CampaignsState {
  final PromotionCampaign campaign;

  const CampaignCreated(this.campaign);

  @override
  List<Object?> get props => [campaign];
}

/// 🔄 Đang cập nhật campaign
class CampaignUpdating extends CampaignsState {}

/// ✅ Cập nhật campaign thành công
class CampaignUpdated extends CampaignsState {
  final PromotionCampaign campaign;

  const CampaignUpdated(this.campaign);

  @override
  List<Object?> get props => [campaign];
}

/// 🔄 Đang xóa campaign
class CampaignDeleting extends CampaignsState {}

/// ✅ Xóa campaign thành công
class CampaignDeleted extends CampaignsState {
  final String campaignId;

  const CampaignDeleted(this.campaignId);

  @override
  List<Object?> get props => [campaignId];
}

/// ❌ Lỗi thao tác CRUD
class CampaignOperationError extends CampaignsState {
  final String message;

  const CampaignOperationError(this.message);

  @override
  List<Object?> get props => [message];
}

/// ✅ Thao tác thành công - UI nên reload data
///
/// Emit state này sau khi create/update/delete thành công
/// để trigger SWR reload trong list screen
class CampaignOperationSuccess extends CampaignsState {
  const CampaignOperationSuccess();

  @override
  List<Object?> get props => [];
}

/// 🔄 Đang tải danh sách campaigns có phân trang
class PaginatedCampaignsLoading extends CampaignsState {}

/// ✅ Tải danh sách campaigns có phân trang thành công
class PaginatedCampaignsLoaded extends CampaignsState {
  final List<PromotionCampaignResponse> campaigns;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool isLast;
  final bool isEmpty;
  final bool isFromCache;
  final String? lockedCampaignId; // ID của campaign đang toggle (UI lock)

  const PaginatedCampaignsLoaded({
    required this.campaigns,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    this.isLast = false,
    this.isEmpty = false,
    this.isFromCache = false,
    this.lockedCampaignId,
  });

  /// Check if has next page
  bool get hasNextPage => !isLast && page < totalPages - 1;

  /// Check if has previous page
  bool get hasPreviousPage => page > 0;

  @override
  List<Object?> get props => [
    campaigns,
    page,
    size,
    totalElements,
    totalPages,
    isLast,
    isEmpty,
    isFromCache,
    lockedCampaignId,
  ];

  @override
  String toString() =>
      'PaginatedCampaignsLoaded(page: $page, size: $size, total: $totalElements, items: ${campaigns.length}, fromCache: $isFromCache, locked: $lockedCampaignId)';
}

/// ❌ Lỗi khi tải paginated campaigns
class PaginatedCampaignsError extends CampaignsState {
  final String message;

  const PaginatedCampaignsError(this.message);

  @override
  List<Object?> get props => [message];
}

// ============================================
// PRODUCTS FOR CAMPAIGN STATES
// ============================================

/// 🔄 Đang tải danh sách products cho campaign
class CampaignProductsLoading extends CampaignsState {}

/// ✅ Tải danh sách products cho campaign thành công
class CampaignProductsLoaded extends CampaignsState {
  final List<ProductResponse> products;
  final int currentPage;
  final int totalPages;
  final int totalElements;
  final int pageSize;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isFromCache;

  const CampaignProductsLoaded({
    required this.products,
    required this.currentPage,
    required this.totalPages,
    required this.totalElements,
    required this.pageSize,
    this.hasNextPage = false,
    this.hasPreviousPage = false,
    this.isFromCache = false,
  });

  @override
  List<Object?> get props => [
    products,
    currentPage,
    totalPages,
    totalElements,
    pageSize,
    hasNextPage,
    hasPreviousPage,
    isFromCache,
  ];

  @override
  String toString() =>
      'CampaignProductsLoaded(page: $currentPage/$totalPages, size: $pageSize, total: $totalElements, items: ${products.length}, fromCache: $isFromCache)';
}

/// ❌ Lỗi khi tải products cho campaign
class CampaignProductsError extends CampaignsState {
  final String message;

  const CampaignProductsError(this.message);

  @override
  List<Object?> get props => [message];
}

// ============================================
// PRODUCTS IN CAMPAIGN (FOR EDIT) STATES
// ============================================

/// 🔄 Đang tải danh sách products trong campaign (cho edit)
class ProductsInCampaignLoading extends CampaignsState {}

/// ✅ Tải danh sách products trong campaign thành công (cho edit)
class ProductsInCampaignLoaded extends CampaignsState {
  final List<ProductInCampaignResponse> products;
  final int currentPage;
  final int totalPages;
  final int totalElements;
  final int pageSize;
  final bool hasNextPage;
  final bool hasPreviousPage;
  final bool isFromCache;

  const ProductsInCampaignLoaded({
    required this.products,
    required this.currentPage,
    required this.totalPages,
    required this.totalElements,
    required this.pageSize,
    this.hasNextPage = false,
    this.hasPreviousPage = false,
    this.isFromCache = false,
  });

  @override
  List<Object?> get props => [
    products,
    currentPage,
    totalPages,
    totalElements,
    pageSize,
    hasNextPage,
    hasPreviousPage,
    isFromCache,
  ];

  @override
  String toString() =>
      'ProductsInCampaignLoaded(page: $currentPage/$totalPages, size: $pageSize, total: $totalElements, items: ${products.length}, fromCache: $isFromCache)';
}

/// ❌ Lỗi khi tải products trong campaign
class ProductsInCampaignError extends CampaignsState {
  final String message;

  const ProductsInCampaignError(this.message);

  @override
  List<Object?> get props => [message];
}

// ============================================
// 🎨 BANNER CAMPAIGNS STATES - For Home Screen
// ============================================

/// 🔄 Đang tải banner campaigns
class BannerCampaignsLoading extends CampaignsState {}

/// ✅ Đã tải banner campaigns thành công
class BannerCampaignsLoaded extends CampaignsState {
  final List<PromotionCampaign> campaigns;
  final bool isFromCache;

  const BannerCampaignsLoaded({
    required this.campaigns,
    this.isFromCache = false,
  });

  @override
  List<Object?> get props => [campaigns, isFromCache];

  @override
  String toString() =>
      'BannerCampaignsLoaded(count: ${campaigns.length}, fromCache: $isFromCache)';
}

/// ❌ Lỗi khi tải banner campaigns
class BannerCampaignsError extends CampaignsState {
  final String message;

  const BannerCampaignsError(this.message);

  @override
  List<Object?> get props => [message];
}

// ============================================
// 📦 BULK PURCHASE CAMPAIGN STATE - For AffordableShoppingBanner
// ============================================

/// ✅ Đã tải bulk purchase campaign thành công
class BulkPurchaseCampaignLoaded extends CampaignsState {
  final PromotionCampaign campaign;
  final bool isFromCache;

  const BulkPurchaseCampaignLoaded({
    required this.campaign,
    this.isFromCache = false,
  });

  @override
  List<Object?> get props => [campaign, isFromCache];

  @override
  String toString() =>
      'BulkPurchaseCampaignLoaded(name: ${campaign.campaignName}, slug: ${campaign.slug}, fromCache: $isFromCache)';
}
