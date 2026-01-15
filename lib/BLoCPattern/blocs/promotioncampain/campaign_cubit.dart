import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/promotioncampain/campaign_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/model/campain_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/campaign_repository.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/campain_update.dart';
import 'package:green_connect/BLoCPattern/core/repositories/campain/request_response/page_campain_response.dart';

class CampaignsCubit extends Cubit<CampaignsState> {
  final CampaignsRepository _repository;

  int _currentPage = 0;
  String _currentFilter = 'all';
  bool _hasNavigatedAway = false;
  bool _isSearchMode = false;
  String _lastSearchKeyword = '';

  int get currentPage => _currentPage;
  String get currentFilter => _currentFilter;
  bool get hasNavigatedAway => _hasNavigatedAway;
  bool get isSearchMode => _isSearchMode;
  String get lastSearchKeyword => _lastSearchKeyword;

  CampaignsCubit({required CampaignsRepository repository})
    : _repository = repository,
      super(CampaignsInitial());

  void savePageState({required int page, required String filter}) {
    _currentPage = page;
    _currentFilter = filter;
    _hasNavigatedAway = true;
  }

  void clearPageState() {
    _currentPage = 0;
    _currentFilter = 'all';
    _hasNavigatedAway = false;
    _isSearchMode = false;
    _lastSearchKeyword = '';
  }

  void resetNavigationFlag() {
    _hasNavigatedAway = false;
  }

  void enterSearchMode(String keyword) {
    _isSearchMode = true;
    _lastSearchKeyword = keyword;
    _currentPage = 0;
  }

  void exitSearchMode() {
    _isSearchMode = false;
    _lastSearchKeyword = '';
    _currentPage = 0;
  }

  Future<void> loadCampaignsWithSWR({
    required String filter,
    required int page,
    required int size,
  }) async {
    _currentPage = page;
    _currentFilter = filter;
    _isSearchMode = false;
    _lastSearchKeyword = '';

    emit(PaginatedCampaignsLoading());

    try {
      await _repository.getCampaignsWithCacheFirst(
        filter: filter,
        page: page,
        size: size,
        onDataReceived:
            (
              PagePromotionCampaignResponse pageData, {
              required bool isFromCache,
            }) {
              emit(
                PaginatedCampaignsLoaded(
                  campaigns: pageData.content,
                  page: pageData.page,
                  size: pageData.size,
                  totalElements: pageData.totalElements,
                  totalPages: pageData.totalPages,
                  isLast: pageData.isLast,
                  isEmpty: pageData.isEmpty,
                  isFromCache: isFromCache,
                ),
              );
            },
      );
    } catch (e) {
      emit(PaginatedCampaignsError(e.toString()));
    }
  }

  Future<void> searchCampaigns({
    required String keyword,
    required String filter,
    required int page,
    required int size,
  }) async {
    _isSearchMode = true;
    _lastSearchKeyword = keyword;
    _currentPage = page;
    _currentFilter = filter;

    emit(PaginatedCampaignsLoading());

    try {
      await _repository.searchCampaignsWithCacheFirst(
        keyword: keyword,
        filter: filter,
        page: page,
        size: size,
        onDataReceived:
            (
              PagePromotionCampaignResponse pageData, {
              required bool isFromCache,
            }) {
              emit(
                PaginatedCampaignsLoaded(
                  campaigns: pageData.content,
                  page: pageData.page,
                  size: pageData.size,
                  totalElements: pageData.totalElements,
                  totalPages: pageData.totalPages,
                  isLast: pageData.isLast,
                  isEmpty: pageData.isEmpty,
                  isFromCache: isFromCache,
                ),
              );
            },
      );
    } catch (e) {
      emit(PaginatedCampaignsError(e.toString()));
    }
  }

  Future<void> createCampaign(PromotionCampaignCreateRequest request) async {
    emit(CampaignCreating());

    try {
      final campaign = await _repository.createCampaign(request);
      emit(CampaignCreated(campaign));
      emit(const CampaignOperationSuccess());
    } catch (e) {
      emit(CampaignOperationError(e.toString()));
    }
  }

  Future<void> updateCampaign(
    String id,
    PromotionCampaignUpdateRequest request,
  ) async {
    emit(CampaignUpdating());

    try {
      final campaign = await _repository.updateCampaign(id, request);
      emit(CampaignUpdated(campaign));
      emit(const CampaignOperationSuccess());
    } catch (e) {
      emit(CampaignOperationError(e.toString()));
    }
  }

  Future<void> deleteCampaign(String id) async {
    emit(CampaignDeleting());

    try {
      await _repository.deleteCampaign(id);
      emit(CampaignDeleted(id));
      emit(const CampaignOperationSuccess());
    } catch (e) {
      emit(CampaignOperationError(e.toString()));
    }
  }

  Future<void> toggleCampaignStatus(String campaignId, bool newStatus) async {
    final currentState = state;
    if (currentState is! PaginatedCampaignsLoaded) {
      return;
    }

    emit(currentState.copyWith(lockedCampaignId: campaignId));

    final campaignIndex = currentState.campaigns.indexWhere(
      (c) => c.id == campaignId,
    );
    if (campaignIndex == -1) {
      emit(currentState.copyWith(lockedCampaignId: null));
      return;
    }

    final oldFilter = _currentFilter;

    try {
      await _repository.toggleCampaignStatus(campaignId, newStatus);

      if (oldFilter == 'all') {
        await _repository.updateCampaignInCache(
          filter: 'all',
          campaignId: campaignId,
          newIsActive: newStatus,
        );
      } else {
        await _repository.removeItemFromCache(
          filter: oldFilter,
          campaignId: campaignId,
        );
      }

      // ✅ QUAN TRỌNG: Kiểm tra search mode để giữ trạng thái search
      if (_isSearchMode && _lastSearchKeyword.isNotEmpty) {
        print(
          '[CampaignsCubit] Reloading in SEARCH mode: keyword="$_lastSearchKeyword"',
        );
        await searchCampaigns(
          keyword: _lastSearchKeyword,
          filter: oldFilter,
          page: _currentPage,
          size: currentState.size,
        );
      } else {
        print('[CampaignsCubit] Reloading in NORMAL mode');
        await loadCampaignsWithSWR(
          filter: oldFilter,
          page: _currentPage,
          size: currentState.size,
        );
      }
    } catch (e) {
      emit(currentState.copyWith(lockedCampaignId: null));
      emit(CampaignOperationError('Lỗi khi cập nhật trạng thái: $e'));
    }
  }

  Future<void> clearCache() async {
    try {
      await _repository.clearCache();
    } catch (e) {
      print(' [CampaignsCubit] clearCache error: $e');
    }
  }

  Future<void> clearCacheForFilter(String filter) async {
    try {
      await _repository.clearCacheForFilter(filter);
    } catch (e) {
      print(' [CampaignsCubit] clearCacheForFilter error: $e');
    }
  }

  Future<PromotionCampaign> getCampaignById(String id) async {
    try {
      return await _repository.getCampaignById(id);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<PromotionCampaign>> getActiveCampaignsForDropdown() async {
    try {
      return await _repository.getActiveCampaigns();
    } catch (e) {
      return [];
    }
  }

  // ============================================
  // 📦 PRODUCTS FOR CAMPAIGN - SWR Pattern
  // ============================================

  /// Load products cho campaign với SWR strategy (cache-first + background revalidation)
  ///
  /// categoryId: Lọc theo danh mục (null = tất cả)
  /// Strategy:
  /// 1. Emit cache data ngay lập tức (CampaignProductsLoaded với isFromCache=true)
  /// 2. Gọi API trong background
  /// 3. So sánh data mới với cache
  /// 4. Nếu khác → emit data mới (CampaignProductsLoaded với isFromCache=false)
  Future<void> loadProductsForCampaignWithSWR({
    String? categoryId,
    required int page,
    required int size,
  }) async {
    print(
      '📦 [CampaignsCubit] loadProductsForCampaignWithSWR: categoryId=$categoryId, page=$page, size=$size',
    );

    // Emit loading state
    emit(CampaignProductsLoading());

    try {
      // Gọi repository với callback để nhận data từ cache VÀ API
      await _repository.getProductsForCampaignWithCacheFirst(
        categoryId: categoryId,
        page: page,
        size: size,
        onDataReceived: (pageData, {required bool isFromCache}) {
          print(
            '📡 [CampaignsCubit] Received products data - isFromCache: $isFromCache, items: ${pageData.content.length}',
          );

          // Emit state với data mới (cache hoặc API)
          emit(
            CampaignProductsLoaded(
              products: pageData.content,
              currentPage: pageData.page,
              totalPages: pageData.totalPages,
              totalElements: pageData.totalElements,
              pageSize: pageData.size,
              hasNextPage: pageData.hasNext,
              hasPreviousPage: pageData.hasPrevious,
              isFromCache: isFromCache,
            ),
          );
        },
      );
    } catch (e) {
      print('[CampaignsCubit] loadProductsForCampaignWithSWR error: $e');
      emit(CampaignProductsError(e.toString()));
    }
  }

  // ============================================
  // 📦 PRODUCTS IN CAMPAIGN (FOR EDIT) - SWR Pattern
  // ============================================

  /// Load products trong campaign với SWR strategy (cache-first + background revalidation)
  ///
  /// campaignId: ID của campaign cần edit
  /// categoryId: Lọc theo danh mục (null = tất cả)
  /// Strategy:
  /// 1. Emit cache data ngay lập tức (ProductsInCampaignLoaded với isFromCache=true)
  /// 2. Gọi API trong background
  /// 3. So sánh data mới với cache
  /// 4. Nếu khác → emit data mới (ProductsInCampaignLoaded với isFromCache=false)
  Future<void> loadProductsInCampaignWithSWR({
    required String campaignId,
    String? categoryId,
    required int page,
    required int size,
  }) async {
    print(
      '📦 [CampaignsCubit] loadProductsInCampaignWithSWR: campaignId=$campaignId, categoryId=$categoryId, page=$page, size=$size',
    );

    // Emit loading state
    emit(ProductsInCampaignLoading());

    try {
      // Gọi repository với callback để nhận data từ cache VÀ API
      await _repository.getProductsInCampaignWithCacheFirst(
        campaignId: campaignId,
        categoryId: categoryId,
        page: page,
        size: size,
        onDataReceived: (pageData, {required bool isFromCache}) {
          print(
            '📡 [CampaignsCubit] Received products in campaign - isFromCache: $isFromCache, items: ${pageData.content.length}',
          );

          // Emit state với data mới (cache hoặc API)
          emit(
            ProductsInCampaignLoaded(
              products: pageData.content,
              currentPage: pageData.page,
              totalPages: pageData.totalPages,
              totalElements: pageData.totalElements,
              pageSize: pageData.size,
              hasNextPage: !pageData.last,
              hasPreviousPage: !pageData.first,
              isFromCache: isFromCache,
            ),
          );
        },
      );
    } catch (e) {
      print('❌ [CampaignsCubit] loadProductsInCampaignWithSWR error: $e');
      emit(ProductsInCampaignError(e.toString()));
    }
  }

  /// Thêm products vào campaign (batch)
  Future<void> addProductsToCampaign({
    required String campaignId,
    required List<String> productIds,
  }) async {
    print(
      '➕ [CampaignsCubit] addProductsToCampaign: campaignId=$campaignId, count=${productIds.length}',
    );

    try {
      await _repository.addProductsToCampaign(
        campaignId: campaignId,
        productIds: productIds,
      );

      print('✅ [CampaignsCubit] Products added successfully');
      emit(const CampaignOperationSuccess());
    } catch (e) {
      print('❌ [CampaignsCubit] addProductsToCampaign error: $e');
      emit(CampaignOperationError(e.toString()));
    }
  }

  /// Xóa products khỏi campaign (batch)
  Future<void> removeProductsFromCampaign({
    required String campaignId,
    required List<String> productIds,
  }) async {
    print(
      '➖ [CampaignsCubit] removeProductsFromCampaign: campaignId=$campaignId, count=${productIds.length}',
    );

    try {
      await _repository.removeProductsFromCampaign(
        campaignId: campaignId,
        productIds: productIds,
      );

      print('✅ [CampaignsCubit] Products removed successfully');
      emit(const CampaignOperationSuccess());
    } catch (e) {
      print('❌ [CampaignsCubit] removeProductsFromCampaign error: $e');
      emit(CampaignOperationError(e.toString()));
    }
  }

  // ============================================
  // 🎨 BANNER CAMPAIGNS - For Home Screen
  // ============================================

  /// Load campaigns cho banner carousel (active + valid, size=8)
  /// Sử dụng SWR pattern với cache-first strategy
  Future<void> loadBannerCampaigns() async {
    print('🎨 [CampaignsCubit] loadBannerCampaigns - START');

    // Emit loading state (chỉ lần đầu, không có cache)
    emit(BannerCampaignsLoading());

    try {
      await _repository.getBannerCampaigns(
        onDataReceived: (campaigns, {required bool isFromCache}) {
          print(
            '🎨 [CampaignsCubit] Received banner campaigns - isFromCache: $isFromCache, count: ${campaigns.length}',
          );

          // Filter campaigns có coverBannerUrl hợp lệ (URL Cloudinary)
          final validCampaigns = campaigns.where((campaign) {
            final url = campaign.coverBannerUrl;
            return url != null &&
                url.isNotEmpty &&
                (url.contains('cloudinary.com') ||
                    url.contains('res.cloudinary.com'));
          }).toList();

          print(
            '🎨 [CampaignsCubit] Valid campaigns with Cloudinary URLs: ${validCampaigns.length}',
          );

          // Emit loaded state
          emit(
            BannerCampaignsLoaded(
              campaigns: validCampaigns,
              isFromCache: isFromCache,
            ),
          );
        },
      );
    } catch (e) {
      print('🎨❌ [CampaignsCubit] loadBannerCampaigns error: $e');
      emit(BannerCampaignsError(e.toString()));
    }
  }

  // ============================================
  // 📦 BULK PURCHASE CAMPAIGN - For AffordableShoppingBanner
  // ============================================

  /// Cache bulk purchase campaign trong Cubit để các widget có thể truy cập
  PromotionCampaign? _bulkPurchaseCampaign;
  PromotionCampaign? get bulkPurchaseCampaign => _bulkPurchaseCampaign;

  /// Load campaign ưu đãi mua nhiều (Bulk Purchase)
  /// ⚠️ KHÔNG emit state - chỉ cache vào biến để tránh ghi đè BannerCampaignsLoaded
  Future<void> loadBulkPurchaseCampaign() async {
    print('📦 [CampaignsCubit] loadBulkPurchaseCampaign - START');

    try {
      await _repository.getBulkPurchaseCampaign(
        onDataReceived: (campaign, {required bool isFromCache}) {
          print(
            '📦 [CampaignsCubit] Received bulk purchase campaign - isFromCache: $isFromCache, name: ${campaign.campaignName}',
          );

          // ✅ Chỉ cache trong cubit - KHÔNG emit state để tránh ghi đè BannerCampaignsLoaded
          _bulkPurchaseCampaign = campaign;
        },
      );
    } catch (e) {
      print('📦❌ [CampaignsCubit] loadBulkPurchaseCampaign error: $e');
      // Không emit error state, chỉ log - banner vẫn hoạt động bình thường
    }
  }
}

extension PaginatedCampaignsLoadedX on PaginatedCampaignsLoaded {
  PaginatedCampaignsLoaded copyWith({
    List<PromotionCampaignResponse>? campaigns,
    int? page,
    int? size,
    int? totalElements,
    int? totalPages,
    bool? isLast,
    bool? isEmpty,
    bool? isFromCache,
    String? lockedCampaignId,
  }) {
    return PaginatedCampaignsLoaded(
      campaigns: campaigns ?? this.campaigns,
      page: page ?? this.page,
      size: size ?? this.size,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      isLast: isLast ?? this.isLast,
      isEmpty: isEmpty ?? this.isEmpty,
      isFromCache: isFromCache ?? this.isFromCache,
      lockedCampaignId: lockedCampaignId ?? this.lockedCampaignId,
    );
  }
}
