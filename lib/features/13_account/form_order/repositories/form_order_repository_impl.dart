// lib/features/13_account/Profile/form_order/repositories/form_order_repository_impl.dart
import '../../../../BLoCPattern/core/repositories/orders/order_repository.dart';
import 'form_order_repository.dart';

/// 🔄 Adapter Implementation
///
/// Adapter để FormOrderRepository gọi đến OrderRepository thật
/// Điều này đảm bảo:
/// - Không phá vỡ UI customer hiện tại
/// - Tận dụng SWR cache từ OrderRepository
/// - Sử dụng API thật với filters mới
class FormOrderRepositoryImpl extends FormOrderRepository {
  final OrderRepository _realOrderRepository;

  FormOrderRepositoryImpl({required OrderRepository orderRepository})
    : _realOrderRepository = orderRepository;

  /// 🔄 Adapter method: Delegate to real OrderRepository with SWR
  @override
  Future<void> getOrders({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
    required OnFormOrdersDataReceived onDataReceived,
  }) async {
    print('🔄 [FormOrderRepoImpl] Adapter called with:');
    print('  dateFilter: $dateFilter, statusFilter: $statusFilter');
    print('  page: $page, size: $size');

    // 📡 Delegate to real repository
    await _realOrderRepository.getMyOrdersWithFilter(
      dateFilter: dateFilter,
      statusFilter: statusFilter,
      page: page,
      size: size,
      onDataReceived: (pageData, {required isFromCache}) {
        print('✅ [FormOrderRepoImpl] Callback received from OrderRepo');
        print('  Data keys: ${pageData.keys.join(", ")}');
        print('  isFromCache: $isFromCache');

        // 🔄 Forward callback to form layer
        onDataReceived(pageData, isFromCache: isFromCache);

        print('✅ [FormOrderRepoImpl] Callback forwarded to cubit');
      },
    );

    print('✅ [FormOrderRepoImpl] Repository call completed');
  }

  /// 🔄 Adapter method: Delegate to real OrderRepository with SWR for review orders
  @override
  Future<void> getMyOrdersByReviewStatus({
    required String reviewStatus,
    required String dateFilter,
    required int page,
    required int size,
    required OnFormOrdersReviewDataReceived onDataReceived,
  }) async {
    print('🔄 [FormOrderRepoImpl] Adapter called for review orders:');
    print('  reviewStatus: $reviewStatus, dateFilter: $dateFilter');
    print('  page: $page, size: $size');

    // 📡 Delegate to real repository
    await _realOrderRepository.getMyOrdersByReviewStatus(
      reviewStatus: reviewStatus,
      dateFilter: dateFilter,
      page: page,
      size: size,
      onDataReceived: (pageData, {required isFromCache}) {
        print('✅ [FormOrderRepoImpl] Review callback received from OrderRepo');
        print('  Data keys: ${pageData.keys.join(", ")}');
        print('  isFromCache: $isFromCache');

        // 🔄 Forward callback to form layer
        onDataReceived(pageData, isFromCache: isFromCache);

        print('✅ [FormOrderRepoImpl] Review callback forwarded to cubit');
      },
    );

    print('✅ [FormOrderRepoImpl] Review repository call completed');
  }

  /// 📄 Adapter method: Get order detail from real repository with cache
  Future<Map<String, dynamic>> getOrderDetail(String orderId) async {
    print('🔍 [FormOrderRepoImpl] Getting order detail for: $orderId');
    try {
      // ✅ Delegate to real repository (has SWR cache)
      final orderData = await _realOrderRepository.getOrderDetail(orderId);
      print(
        '✅ [FormOrderRepoImpl] Order detail received: ${orderData['orderCode']}',
      );
      return orderData;
    } catch (e) {
      print('❌ [FormOrderRepoImpl] Error getting order detail: $e');
      rethrow;
    }
  }

  /// 📊 Adapter method: Get order status history
  @override
  Future<List<dynamic>> getOrderStatusHistory(String orderId) async {
    print('🔍 [FormOrderRepoImpl] Getting status history for: $orderId');
    try {
      // ✅ Delegate to real repository
      final statusHistory = await _realOrderRepository.getOrderStatusHistory(orderId);
      print('✅ [FormOrderRepoImpl] Status history received: ${statusHistory.length} items');
      return statusHistory;
    } catch (e) {
      print('❌ [FormOrderRepoImpl] Error getting status history: $e');
      rethrow;
    }
  }
}
