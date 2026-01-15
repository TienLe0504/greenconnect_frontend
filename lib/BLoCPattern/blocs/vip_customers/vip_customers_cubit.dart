// 👑 VIP Customers Cubit - SWR Pattern (giống Products pattern)

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/vip_customers/vip_customers_repository.dart';
import 'package:green_connect/BLoCPattern/core/reports/models/vip_customer_models.dart';
import 'vip_customers_state.dart';

/// 👑 VIP Customers Cubit - Qu\u1ea3n lý state VIP customers v\u1edbi SWR Pattern
///
/// X\u1eed lý:
/// - Load VIP customers t\u1eeb API + Cache (SWR strategy gi\u1ed1ng Products)
/// - Pagination support
/// - Date range filtering (preset + custom dates)
/// - Callback pattern: Repository t\u1ef1 g\u1ecdi callback 2 l\u1ea7n (cache + API)
class VipCustomersCubit extends Cubit<VipCustomersState> {
  final VipCustomersRepository _repository;

  // ============================================
  // Page & Filter Tracking
  // ============================================
  int _currentPage = 0;
  DateRangePreset _currentPreset = DateRangePreset.thirtyDays;
  String? _currentStartDate;
  String? _currentEndDate;

  // ============================================
  // Getters
  // ============================================
  int get currentPage => _currentPage;
  DateRangePreset get currentPreset => _currentPreset;
  String? get currentStartDate => _currentStartDate;
  String? get currentEndDate => _currentEndDate;

  VipCustomersCubit({
    required VipCustomersRepository repository,
  })  : _repository = repository,
        super(VipCustomersInitial());

  // ============================================
  // 📦 LOAD VIP CUSTOMERS WITH SWR PATTERN
  // ============================================

  /// Load VIP customers với SWR pattern (giống Products)
  ///
  /// Flow:
  /// 1. Emit Loading state
  /// 2. Repository callback với cache data (nếu có) → emit Loaded ngay
  /// 3. Repository callback với API data → emit Loaded lại
  Future<void> loadVipCustomersWithSWR({
    required DateRangePreset preset,
    String? startDate,
    String? endDate,
    required int page,
    int size = 10,
  }) async {
    print(
      '[VipCustomersCubit] loadVipCustomersWithSWR: preset=$preset, page=$page, size=$size',
    );

    _currentPage = page;
    _currentPreset = preset;
    _currentStartDate = startDate;
    _currentEndDate = endDate;

    // Emit loading state first (callback sẽ emit Loaded khi có data)
    emit(VipCustomersLoading());

    try {
      // Gọi repository với callback pattern (giống Products)
      await _repository.getVipCustomersWithCacheFirst(
        preset: preset,
        startDate: startDate,
        endDate: endDate,
        page: page,
        size: size,
        onDataReceived: (VipCustomerPageResponse pageData,
            {required bool isFromCache}) {
          print(
            '[VipCustomersCubit] 📡 Received data - isFromCache: $isFromCache, items: ${pageData.content.length}',
          );

          // Emit state với data mới (cache hoặc API)
          emit(VipCustomersLoaded(
            customers: pageData.content,
            currentPage: pageData.number,
            totalPages: pageData.totalPages,
            totalElements: pageData.totalElements,
            pageSize: pageData.size,
            hasNextPage: !pageData.last,
            hasPreviousPage: !pageData.first,
            isFromCache: isFromCache,
            preset: preset,
            startDate: startDate,
            endDate: endDate,
          ));
        },
      );
    } catch (e) {
      print('[VipCustomersCubit] ❌ Error: $e');
      emit(VipCustomersError(e.toString()));
    }
  }

  // ============================================
  // 🗑️ CLEAR CACHE
  // ============================================

  Future<void> clearAllCache() async {
    print('[VipCustomersCubit] clearAllCache');
    // Implement if needed
  }

  Future<void> clearCacheForPreset(DateRangePreset preset) async {
    print('[VipCustomersCubit] clearCacheForPreset: $preset');
    // Implement if needed
  }
}
