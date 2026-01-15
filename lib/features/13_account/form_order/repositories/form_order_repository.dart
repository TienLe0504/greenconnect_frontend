// lib/features/13_account/Profile/form_order/repositories/form_order_repository.dart

/// 🔄 Adapter callback for SWR pattern
typedef OnFormOrdersDataReceived =
    void Function(Map<String, dynamic> pageData, {required bool isFromCache});

/// 🔄 Adapter callback for review orders with SWR pattern
typedef OnFormOrdersReviewDataReceived =
    void Function(Map<String, dynamic> pageData, {required bool isFromCache});

/// 📝 Form Order Repository Interface (Adapter Pattern)
///
/// Định nghĩa interface để adapter gọi đến OrderRepository thật
abstract class FormOrderRepository {
  /// 📊 Get customer orders with SWR pattern
  ///
  /// dateFilter: 'all', 'today', 'this_week', 'this_month'
  /// statusFilter: 'all', 'DANG_CHO', 'DA_XAC_NHAN', 'DANG_GIAO', 'DA_GIAO', 'DA_HUY'
  Future<void> getOrders({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
    required OnFormOrdersDataReceived onDataReceived,
  });

  /// 📝 Get customer orders by review status with SWR pattern
  ///
  /// reviewStatus: 'CHUA_DANH_GIA' (delivered but not reviewed), 'DA_DANH_GIA' (has reviews)
  /// dateFilter: 'all', 'today', 'this_week', 'this_month'
  Future<void> getMyOrdersByReviewStatus({
    required String reviewStatus,
    required String dateFilter,
    required int page,
    required int size,
    required OnFormOrdersReviewDataReceived onDataReceived,
  });

  /// 📄 Get order detail with cache (SWR pattern)
  Future<Map<String, dynamic>> getOrderDetail(String orderId);

  /// 📊 Get order status history
  Future<List<dynamic>> getOrderStatusHistory(String orderId);
}
