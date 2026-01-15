import 'package:green_connect/BLoCPattern/core/repositories/voucher/model/voucher_model.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_update.dart';
import 'package:green_connect/BLoCPattern/core/repositories/voucher/request_response.dart/voucher_page.dart';

/// Callback để nhận data từ SWR pattern (paginated)
typedef OnPaginatedVouchersDataReceived =
    void Function(PageVoucherResponse data, {required bool isFromCache});

/// Callback để nhận data từ SWR pattern (paginated with usage)
typedef OnPaginatedVouchersWithUsageDataReceived =
    void Function(
      PageVoucherWithUsageResponse data, {
      required bool isFromCache,
    });

/// Voucher Repository Interface - SWR Pattern
abstract class VoucherRepository {
  /// Get paginated vouchers với SWR (Cache-first strategy)
  Future<PageVoucherResponse> getVouchersWithCacheFirst({
    required String filter, // 'all', 'active', 'inactive'
    required int page,
    required int size,
    required OnPaginatedVouchersDataReceived onDataReceived,
  });

  /// Search vouchers với SWR
  Future<PageVoucherResponse> searchVouchersWithCacheFirst({
    required String keyword,
    required String filter,
    required int page,
    required int size,
    required OnPaginatedVouchersDataReceived onDataReceived,
  });

  /// Get vouchers with user usage status (SWR strategy)
  Future<PageVoucherWithUsageResponse> getVouchersWithUserUsageWithCacheFirst({
    required String userId,
    required int page,
    required int size,
    required OnPaginatedVouchersWithUsageDataReceived onDataReceived,
  });

  /// Get single voucher by ID (trả về trực tiếp, không qua callback)
  Future<VoucherModel> getVoucherById(String voucherId);

  /// Create voucher
  Future<VoucherModel> createVoucher(VoucherCreateRequest request);

  /// Update voucher
  Future<VoucherModel> updateVoucher(
    String voucherId,
    VoucherUpdateRequest request,
  );

  /// Delete voucher
  Future<void> deleteVoucher(String voucherId);

  /// Toggle voucher status
  Future<VoucherModel> toggleVoucherStatus(String voucherId, bool isActive);

  /// Xóa voucher khỏi cache của filter hiện tại (tất cả pages/sizes)
  ///
  /// Dùng khi toggle status: xóa item khỏi cache của tab active/inactive
  /// Loop qua các page 0-9 và size 10/20/50 để tìm và xóa item
  Future<void> removeItemFromCache({
    required String filter,
    required String voucherId,
  });

  /// Cập nhật voucher trong cache (dùng cho tab 'all')
  ///
  /// Tìm voucher trong cache và update isActive status
  Future<void> updateVoucherInCache({
    required String filter,
    required String voucherId,
    required bool newIsActive,
  });

  /// Clear all voucher cache
  Future<void> clearCache();

  /// Clear cache for specific filter
  Future<void> clearCacheForFilter(String filter);
}
