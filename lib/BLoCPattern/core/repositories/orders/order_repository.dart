/// 📝 Order Repository Interface

/// Callback type for receiving admin orders data
typedef OnAdminOrdersDataReceived =
    void Function(Map<String, dynamic> pageData, {required bool isFromCache});

/// Callback type for receiving customer orders data
typedef OnMyOrdersDataReceived =
    void Function(Map<String, dynamic> pageData, {required bool isFromCache});

/// ⭐ Callback type for receiving customer review orders data
typedef OnMyOrdersReviewDataReceived =
    void Function(Map<String, dynamic> pageData, {required bool isFromCache});

abstract class OrderRepository {
  /// Get user's orders with filters
  Future<List<dynamic>> getOrders({
    String? status,
    int? daysFilter,
    int page = 1,
    int limit = 20,
  });

  /// 📊 Get admin orders with pagination and filters (SWR)
  Future<void> getAdminOrders({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
    required OnAdminOrdersDataReceived onDataReceived,
  });

  /// 🔍 Search admin orders with pagination and filters (SWR)
  Future<void> searchAdminOrders({
    required String keyword,
    required String tab,
    required String dateFilter,
    required int page,
    required int size,
    required OnAdminOrdersDataReceived onDataReceived,
  });

  /// 📱 Get customer orders with date and status filters (SWR)
  Future<void> getMyOrdersWithFilter({
    required String dateFilter,
    required String statusFilter,
    required int page,
    required int size,
    required OnMyOrdersDataReceived onDataReceived,
  });

  /// ⭐ Get customer orders by review status (SWR)
  Future<void> getMyOrdersByReviewStatus({
    required String reviewStatus,
    required String dateFilter,
    required int page,
    required int size,
    required OnMyOrdersReviewDataReceived onDataReceived,
  });

  /// Get single order detail by ID
  Future<dynamic> getOrderById(String orderId);

  /// 📄 Get order detail for both admin and customer
  Future<Map<String, dynamic>> getOrderDetail(String orderId);

  /// Get order details (items, timeline, etc.)
  Future<Map<String, dynamic>> getOrderDetails(String orderId);

  /// Cancel order
  Future<void> cancelOrder(String orderId, String reason);

  /// ✅ Confirm order received (User xác nhận đã nhận hàng)
  Future<Map<String, dynamic>> confirmOrderReceived(String orderId);

  /// Track order (get status history)
  Future<List<dynamic>> getOrderStatusHistory(String orderId);

  /// Create new order
  Future<dynamic> createOrder(Map<String, dynamic> orderData);

  /// Update order status (for admin/seller)
  Future<void> updateOrderStatus(String orderId, String status);

  /// 🔄 Update order status with cashback (Admin)
  Future<Map<String, dynamic>> updateOrderStatusWithCashback({
    required String orderId,
    required String newStatus,
    String? note,
  });

  /// 💳 Update payment status (Admin)
  Future<Map<String, dynamic>> updateOrderPaymentStatus({
    required String orderId,
    required String newPaymentStatus,
    String? note,
  });

  /// Refresh orders
  Future<void> refreshOrders();

  /// Clear cache
  Future<void> clearAllCache();
}
