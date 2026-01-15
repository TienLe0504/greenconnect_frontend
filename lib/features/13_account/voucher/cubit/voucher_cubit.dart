import 'package:flutter_bloc/flutter_bloc.dart';
import 'voucher_state.dart';
import '../models/voucher_model.dart';

class VoucherCubit extends Cubit<VoucherState> {
  VoucherCubit() : super(VoucherInitial());

  int _availablePage = 0;
  int _usedPage = 0;
  int _expiredPage = 0;
  final int _pageSize = 6; // 2 hàng x 3 cột

  Future<void> loadVouchers() async {
    emit(VoucherLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      // Mock data - thay bằng API call thực tế
      final allVouchers = _generateMockVouchers();

      final available = allVouchers
          .where((v) => v.status == 'available')
          .take(_pageSize)
          .toList();
      final used = allVouchers
          .where((v) => v.status == 'used')
          .take(_pageSize)
          .toList();
      final expired = allVouchers
          .where((v) => v.status == 'expired')
          .take(_pageSize)
          .toList();

      emit(
        VoucherLoaded(
          availableVouchers: available,
          usedVouchers: used,
          expiredVouchers: expired,
          hasMoreAvailable: available.length >= _pageSize,
          hasMoreUsed: used.length >= _pageSize,
          hasMoreExpired: expired.length >= _pageSize,
        ),
      );
    } catch (e) {
      emit(VoucherError('Không thể tải voucher: $e'));
    }
  }

  Future<void> loadMoreVouchers(String tab) async {
    if (state is! VoucherLoaded) return;

    final currentState = state as VoucherLoaded;

    // Check if has more for current tab
    if (tab == 'available' && !currentState.hasMoreAvailable) return;
    if (tab == 'used' && !currentState.hasMoreUsed) return;
    if (tab == 'expired' && !currentState.hasMoreExpired) return;

    emit(
      VoucherLoadingMore(
        availableVouchers: currentState.availableVouchers,
        usedVouchers: currentState.usedVouchers,
        expiredVouchers: currentState.expiredVouchers,
        tab: tab,
      ),
    );

    await Future.delayed(const Duration(milliseconds: 600));

    try {
      final allVouchers = _generateMockVouchers();

      if (tab == 'available') {
        _availablePage++;
        final newVouchers = allVouchers
            .where((v) => v.status == 'available')
            .skip(_availablePage * _pageSize)
            .take(_pageSize)
            .toList();

        emit(
          currentState.copyWith(
            availableVouchers: [
              ...currentState.availableVouchers,
              ...newVouchers,
            ],
            hasMoreAvailable: newVouchers.length >= _pageSize,
          ),
        );
      } else if (tab == 'used') {
        _usedPage++;
        final newVouchers = allVouchers
            .where((v) => v.status == 'used')
            .skip(_usedPage * _pageSize)
            .take(_pageSize)
            .toList();

        emit(
          currentState.copyWith(
            usedVouchers: [...currentState.usedVouchers, ...newVouchers],
            hasMoreUsed: newVouchers.length >= _pageSize,
          ),
        );
      } else if (tab == 'expired') {
        _expiredPage++;
        final newVouchers = allVouchers
            .where((v) => v.status == 'expired')
            .skip(_expiredPage * _pageSize)
            .take(_pageSize)
            .toList();

        emit(
          currentState.copyWith(
            expiredVouchers: [...currentState.expiredVouchers, ...newVouchers],
            hasMoreExpired: newVouchers.length >= _pageSize,
          ),
        );
      }
    } catch (e) {
      emit(VoucherError('Không thể tải thêm voucher: $e'));
    }
  }

  void switchTab(String tab) {
    // Tab switching logic handled by UI state
  }

  List<VoucherModel> _generateMockVouchers() {
    final now = DateTime.now();
    return [
      // Available vouchers
      VoucherModel(
        voucherCode: 'SUMMER2025',
        description: 'Giảm 20% cho tất cả sản phẩm trái cây trong mùa hè',
        voucherType: 'PERCENTAGE',
        discountValue: 20.0,
        maxDiscountAmount: 200000,
        minOrderValue: 500000,
        maxUsageCount: 1000,
        startDate: now.subtract(const Duration(days: 10)),
        endDate: now.add(const Duration(days: 30)),
        usageLimitPerUser: 3,
        isActive: true,
        currentUsageCount: 450,
        userUsageCount: 0,
      ),
      VoucherModel(
        voucherCode: 'FREESHIP50',
        description: 'Miễn phí vận chuyển cho đơn hàng trên 50K',
        voucherType: 'FIXED_AMOUNT',
        discountValue: 50000,
        minOrderValue: 50000,
        maxUsageCount: 500,
        startDate: now.subtract(const Duration(days: 5)),
        endDate: now.add(const Duration(days: 15)),
        usageLimitPerUser: 5,
        isActive: true,
        currentUsageCount: 120,
        userUsageCount: 1,
      ),
      VoucherModel(
        voucherCode: 'NEWUSER100',
        description: 'Giảm 100K cho khách hàng mới',
        voucherType: 'FIXED_AMOUNT',
        discountValue: 100000,
        minOrderValue: 300000,
        maxUsageCount: 200,
        startDate: now.subtract(const Duration(days: 20)),
        endDate: now.add(const Duration(days: 60)),
        usageLimitPerUser: 1,
        isActive: true,
        currentUsageCount: 85,
        userUsageCount: 0,
      ),
      VoucherModel(
        voucherCode: 'FLASH30',
        description: 'Flash sale giảm 30% trong 24h',
        voucherType: 'PERCENTAGE',
        discountValue: 30.0,
        maxDiscountAmount: 150000,
        minOrderValue: 200000,
        maxUsageCount: 100,
        startDate: now.subtract(const Duration(hours: 12)),
        endDate: now.add(const Duration(hours: 12)),
        usageLimitPerUser: 2,
        isActive: true,
        currentUsageCount: 67,
        userUsageCount: 0,
      ),
      VoucherModel(
        voucherCode: 'GREENWEEK',
        description: 'Tuần lễ xanh - Giảm 25% cho sản phẩm hữu cơ',
        voucherType: 'PERCENTAGE',
        discountValue: 25.0,
        maxDiscountAmount: 300000,
        minOrderValue: 600000,
        maxUsageCount: 800,
        startDate: now.subtract(const Duration(days: 3)),
        endDate: now.add(const Duration(days: 4)),
        usageLimitPerUser: 3,
        isActive: true,
        currentUsageCount: 234,
        userUsageCount: 0,
      ),
      VoucherModel(
        voucherCode: 'WEEKEND50',
        description: 'Giảm 50K cuối tuần',
        voucherType: 'FIXED_AMOUNT',
        discountValue: 50000,
        minOrderValue: 250000,
        maxUsageCount: 300,
        startDate: now.subtract(const Duration(days: 1)),
        endDate: now.add(const Duration(days: 2)),
        usageLimitPerUser: 2,
        isActive: true,
        currentUsageCount: 156,
        userUsageCount: 0,
      ),

      // Used vouchers
      VoucherModel(
        voucherCode: 'USED123',
        description: 'Voucher đã sử dụng - Giảm 15%',
        voucherType: 'PERCENTAGE',
        discountValue: 15.0,
        maxDiscountAmount: 100000,
        minOrderValue: 300000,
        maxUsageCount: 500,
        startDate: now.subtract(const Duration(days: 30)),
        endDate: now.add(const Duration(days: 10)),
        usageLimitPerUser: 2,
        isActive: true,
        currentUsageCount: 234,
        userUsageCount: 2,
      ),
      VoucherModel(
        voucherCode: 'USED456',
        description: 'Đã dùng - Giảm 40K',
        voucherType: 'FIXED_AMOUNT',
        discountValue: 40000,
        minOrderValue: 200000,
        maxUsageCount: 300,
        startDate: now.subtract(const Duration(days: 20)),
        endDate: now.add(const Duration(days: 5)),
        usageLimitPerUser: 3,
        isActive: true,
        currentUsageCount: 145,
        userUsageCount: 3,
      ),
      VoucherModel(
        voucherCode: 'USED789',
        description: 'Voucher đã dùng hết - Giảm 10%',
        voucherType: 'PERCENTAGE',
        discountValue: 10.0,
        minOrderValue: 150000,
        maxUsageCount: 200,
        startDate: now.subtract(const Duration(days: 15)),
        endDate: now.add(const Duration(days: 20)),
        usageLimitPerUser: 1,
        isActive: true,
        currentUsageCount: 89,
        userUsageCount: 1,
      ),

      // Expired vouchers
      VoucherModel(
        voucherCode: 'EXPIRED2024',
        description: 'Voucher đã hết hạn - Giảm 25%',
        voucherType: 'PERCENTAGE',
        discountValue: 25.0,
        maxDiscountAmount: 200000,
        minOrderValue: 400000,
        maxUsageCount: 1000,
        startDate: now.subtract(const Duration(days: 60)),
        endDate: now.subtract(const Duration(days: 10)),
        usageLimitPerUser: 3,
        isActive: false,
        currentUsageCount: 876,
        userUsageCount: 0,
      ),
      VoucherModel(
        voucherCode: 'OLD100',
        description: 'Hết hạn - Giảm 100K',
        voucherType: 'FIXED_AMOUNT',
        discountValue: 100000,
        minOrderValue: 500000,
        maxUsageCount: 500,
        startDate: now.subtract(const Duration(days: 90)),
        endDate: now.subtract(const Duration(days: 30)),
        usageLimitPerUser: 2,
        isActive: false,
        currentUsageCount: 456,
        userUsageCount: 1,
      ),
      VoucherModel(
        voucherCode: 'PAST50',
        description: 'Đã qua - Giảm 50K vận chuyển',
        voucherType: 'FIXED_AMOUNT',
        discountValue: 50000,
        minOrderValue: 100000,
        maxUsageCount: 800,
        startDate: now.subtract(const Duration(days: 45)),
        endDate: now.subtract(const Duration(days: 5)),
        usageLimitPerUser: 5,
        isActive: false,
        currentUsageCount: 678,
        userUsageCount: 0,
      ),
    ];
  }
}
