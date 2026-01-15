import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/data/converters/es_product_converter.dart';
import 'package:green_connect/data/repositories/elasticsearch/elasticsearch_repository.dart';
import 'package:green_connect/data/repositories/elasticsearch/impl/elasticsearch_repository_impl.dart';
import 'package:green_connect/data/repositories/elasticsearch/request_response/es_product_filter_request.dart';
import 'package:green_connect/features/14_Find/cubit/elasticsearch_search_state.dart';

/// 🔍 Elasticsearch Search Cubit - Quản lý tìm kiếm sản phẩm với SWR Pattern
///
/// Chức năng:
/// - Tìm kiếm basic (keyword only)
/// - Tìm kiếm advanced (keyword + filter + sort)
/// - Infinite scroll (load more)
/// - SWR: Cache-first, revalidate in background
class ElasticsearchSearchCubit extends Cubit<ElasticsearchSearchState> {
  final ElasticsearchRepository _repository;

  // ✅ Tự động tính page size dựa trên screen width
  int _pageSize = 20; // ✅ Default 20 sản phẩm
  int _initialPageSize = 20; // ✅ Initial load 20 sản phẩm

  ElasticsearchSearchCubit({ElasticsearchRepository? repository})
    : _repository = repository ?? ElasticsearchRepositoryImpl(),
      super(const ElasticsearchSearchInitial());

  /// ✅ Tính page size dựa trên screen width (giống ProductCategoryCubit)
  static int calculatePageSize(double screenWidth) {
    int crossAxisCount;
    if (screenWidth >= 1535) {
      crossAxisCount = 5;
    } else if (screenWidth >= 1510) {
      crossAxisCount = 5;
    } else if (screenWidth >= 1310) {
      crossAxisCount = 4;
    } else if (screenWidth >= 1200) {
      crossAxisCount = 4;
    } else if (screenWidth >= 1100) {
      crossAxisCount = 4;
    } else if (screenWidth >= 1000) {
      crossAxisCount = 4;
    } else if (screenWidth >= 571) {
      crossAxisCount = 3;
    } else {
      crossAxisCount = 3;
    }
    // Return số sản phẩm cho 2 rows
    return crossAxisCount * 2;
  }

  /// ✅ Set page size dựa trên screen width
  void setPageSizeFromScreenWidth(double screenWidth) {
    final crossAxisCount =
        calculatePageSize(screenWidth) ~/ 2; // Lấy lại crossAxisCount
    _initialPageSize = crossAxisCount * 2; // 2 rows cho lần đầu
    _pageSize = crossAxisCount; // 1 row cho load more
  }

  /// ============================================
  /// 🔍 BASIC SEARCH
  /// ============================================

  Future<void> basicSearch({String? keyword, bool isLoadMore = false}) async {
    print(
      '🔍 [ElasticsearchSearchCubit] basicSearch: keyword="$keyword", isLoadMore=$isLoadMore',
    );

    final currentState = state;

    if (isLoadMore && currentState is ElasticsearchSearchLoaded) {
      if (currentState.isLoadingMore) {
        print('⚠️ [ElasticsearchSearchCubit] Already loading more, skip');
        return;
      }
      if (!currentState.hasNextPage) {
        print('⚠️ [ElasticsearchSearchCubit] No more pages, skip');
        return;
      }

      print(
        '🔄 [ElasticsearchSearchCubit] Start loading more: current page=${currentState.currentPage}',
      );
      emit(currentState.copyWith(isLoadingMore: true));

      final nextPage = currentState.currentPage + 1;
      await _loadBasicSearch(
        keyword: keyword,
        page: nextPage,
        size: _pageSize,
        isLoadMore: true,
      );
    } else {
      print(
        '🆕 [ElasticsearchSearchCubit] Initial search with pageSize=$_initialPageSize',
      );
      emit(const ElasticsearchSearchLoading());

      await _loadBasicSearch(
        keyword: keyword,
        page: 0,
        size: _initialPageSize,
        isLoadMore: false,
      );
    }
  }

  /// ============================================
  /// 🔍 ADVANCED SEARCH
  /// ============================================

  Future<void> advancedSearch({
    required EsProductFilterRequest filter,
    bool isLoadMore = false,
  }) async {
    print(
      '🔍 [ElasticsearchSearchCubit] advancedSearch: filter=$filter, isLoadMore=$isLoadMore',
    );

    final currentState = state;

    if (isLoadMore && currentState is ElasticsearchSearchLoaded) {
      if (currentState.isLoadingMore) {
        print('⚠️ [ElasticsearchSearchCubit] Already loading more, skip');
        return;
      }
      if (!currentState.hasNextPage) {
        print('⚠️ [ElasticsearchSearchCubit] No more pages, skip');
        return;
      }

      print(
        '🔄 [ElasticsearchSearchCubit] Start loading more: current page=${currentState.currentPage}',
      );
      emit(currentState.copyWith(isLoadingMore: true));

      final nextPage = currentState.currentPage + 1;
      await _loadAdvancedSearch(
        filter: filter,
        page: nextPage,
        size: _pageSize,
        isLoadMore: true,
      );
    } else {
      print(
        '🆕 [ElasticsearchSearchCubit] Initial search with pageSize=$_initialPageSize',
      );
      emit(const ElasticsearchSearchLoading());

      await _loadAdvancedSearch(
        filter: filter,
        page: 0,
        size: _initialPageSize,
        isLoadMore: false,
      );
    }
  }

  /// ============================================
  /// 📥 LOAD BASIC SEARCH (Internal)
  /// ============================================

  Future<void> _loadBasicSearch({
    String? keyword,
    required int page,
    required int size,
    required bool isLoadMore,
    bool isRetrying = false,
  }) async {
    try {
      print(
        '🌐 [ElasticsearchSearchCubit] API call: page=$page, size=$size, isRetrying=$isRetrying',
      );
      final pageResponse = await _repository.searchProducts(
        keyword: keyword,
        page: page,
        size: size,
      );

      print(
        '✅ [ElasticsearchSearchCubit] Loaded: ${pageResponse.content.length} items',
      );

      // ✅ Convert EsProduct → Product
      final products = EsProductConverter.toProductList(pageResponse.content);

      final currentState = state;

      if (isLoadMore && currentState is ElasticsearchSearchLoaded) {
        // ✅ Validate: Chỉ append nếu page mới > page hiện tại
        if (pageResponse.page <= currentState.currentPage) {
          print(
            '⚠️ [ElasticsearchSearchCubit] Skip duplicate page: response.page=${pageResponse.page}',
          );
          emit(currentState.copyWith(isLoadingMore: false));
          return;
        }

        // ✅ Deduplicate: Loại bỏ sản phẩm trùng lặp bằng ID
        final existingIds = currentState.products.map((p) => p.id).toSet();
        final newProducts = products
            .where((p) => !existingIds.contains(p.id))
            .toList();

        print(
          '🔍 [ElasticsearchSearchCubit] Dedup check: response.page=${pageResponse.page}, current.page=${currentState.currentPage}, existing=${currentState.products.length}, new=${products.length}, unique=${newProducts.length}',
        );

        // ✅ GIẢI PHÁP: Nếu unique=0 VÀ còn trang tiếp theo → Tự động retry
        if (newProducts.isEmpty && pageResponse.hasNext && !isRetrying) {
          print(
            '🔄 [ElasticsearchSearchCubit] unique=0 but hasNext=true → Auto retry next page',
          );
          final nextPage = pageResponse.page + 1;
          await _loadBasicSearch(
            keyword: keyword,
            page: nextPage,
            size: size,
            isLoadMore: true,
            isRetrying:
                true, // ✅ Đánh dấu đây là retry để tránh vòng lặp vô hạn
          );
          return; // ✅ Không emit state, tiếp tục giữ loading
        }

        final allProducts = [...currentState.products, ...newProducts];

        emit(
          ElasticsearchSearchLoaded(
            products: allProducts,
            currentFilter: currentState.currentFilter,
            currentPage: pageResponse.page,
            pageSize: pageResponse.size,
            totalElements: pageResponse.totalElements,
            totalPages: pageResponse.totalPages,
            hasNextPage: pageResponse.hasNext,
            hasPreviousPage: pageResponse.hasPrevious,
            isLoadingMore: false,
            isFromCache: false,
          ),
        );
      } else {
        // ✅ Load lần đầu
        emit(
          ElasticsearchSearchLoaded(
            products: products,
            currentFilter: EsProductFilterRequest(keyword: keyword),
            currentPage: pageResponse.page,
            pageSize: pageResponse.size,
            totalElements: pageResponse.totalElements,
            totalPages: pageResponse.totalPages,
            hasNextPage: pageResponse.hasNext,
            hasPreviousPage: pageResponse.hasPrevious,
            isLoadingMore: false,
            isFromCache: false,
          ),
        );
      }
    } catch (e) {
      print('❌ [ElasticsearchSearchCubit] Error: $e');
      emit(ElasticsearchSearchError(e.toString()));
    }
  }

  /// ============================================
  /// 📥 LOAD ADVANCED SEARCH (Internal)
  /// ============================================

  Future<void> _loadAdvancedSearch({
    required EsProductFilterRequest filter,
    required int page,
    required int size,
    required bool isLoadMore,
    bool isRetrying = false,
  }) async {
    try {
      print(
        '🌐 [ElasticsearchSearchCubit] API call: page=$page, size=$size, isRetrying=$isRetrying',
      );
      final pageResponse = await _repository.advancedSearch(
        filter: filter,
        page: page,
        size: size,
      );

      print(
        '✅ [ElasticsearchSearchCubit] Loaded: ${pageResponse.content.length} items',
      );

      // ✅ Convert EsProduct → Product
      final products = EsProductConverter.toProductList(pageResponse.content);

      final currentState = state;

      if (isLoadMore && currentState is ElasticsearchSearchLoaded) {
        // ✅ Validate: Chỉ append nếu page mới > page hiện tại
        if (pageResponse.page <= currentState.currentPage) {
          print(
            '⚠️ [ElasticsearchSearchCubit] Skip duplicate page: response.page=${pageResponse.page}',
          );
          emit(currentState.copyWith(isLoadingMore: false));
          return;
        }

        // ✅ Deduplicate: Loại bỏ sản phẩm trùng lặp bằng ID
        final existingIds = currentState.products.map((p) => p.id).toSet();
        final newProducts = products
            .where((p) => !existingIds.contains(p.id))
            .toList();

        print(
          '🔍 [ElasticsearchSearchCubit] Dedup check: response.page=${pageResponse.page}, current.page=${currentState.currentPage}, existing=${currentState.products.length}, new=${products.length}, unique=${newProducts.length}',
        );

        // ✅ GIẢI PHÁP: Nếu unique=0 VÀ còn trang tiếp theo → Tự động retry
        if (newProducts.isEmpty && pageResponse.hasNext && !isRetrying) {
          print(
            '🔄 [ElasticsearchSearchCubit] unique=0 but hasNext=true → Auto retry next page',
          );
          final nextPage = pageResponse.page + 1;
          await _loadAdvancedSearch(
            filter: filter,
            page: nextPage,
            size: size,
            isLoadMore: true,
            isRetrying:
                true, // ✅ Đánh dấu đây là retry để tránh vòng lặp vô hạn
          );
          return; // ✅ Không emit state, tiếp tục giữ loading
        }

        final allProducts = [...currentState.products, ...newProducts];

        emit(
          ElasticsearchSearchLoaded(
            products: allProducts,
            currentFilter: filter,
            currentPage: pageResponse.page,
            pageSize: pageResponse.size,
            totalElements: pageResponse.totalElements,
            totalPages: pageResponse.totalPages,
            hasNextPage: pageResponse.hasNext,
            hasPreviousPage: pageResponse.hasPrevious,
            isLoadingMore: false,
            isFromCache: false,
          ),
        );
      } else {
        // ✅ Load lần đầu
        emit(
          ElasticsearchSearchLoaded(
            products: products,
            currentFilter: filter,
            currentPage: pageResponse.page,
            pageSize: pageResponse.size,
            totalElements: pageResponse.totalElements,
            totalPages: pageResponse.totalPages,
            hasNextPage: pageResponse.hasNext,
            hasPreviousPage: pageResponse.hasPrevious,
            isLoadingMore: false,
            isFromCache: false,
          ),
        );
      }
    } catch (e) {
      print('❌ [ElasticsearchSearchCubit] Error: $e');
      emit(ElasticsearchSearchError(e.toString()));
    }
  }

  /// ============================================
  /// 🔄 RELOAD (Refresh data)
  /// ============================================

  Future<void> reload() async {
    final currentState = state;
    if (currentState is ElasticsearchSearchLoaded) {
      // Re-run search with current filter
      await advancedSearch(filter: currentState.currentFilter);
    }
  }
}
