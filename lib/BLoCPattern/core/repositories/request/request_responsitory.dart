import 'model/request_model.dart';
import 'model/request_response.dart';
import 'model/request_page_response.dart';

/// Callback khi nhận được data từ cache/API
typedef OnRequestDataReceived =
    void Function(OrderRequestModel data, bool isFromCache);

/// Callback khi nhận được page data từ cache/API
typedef OnRequestPageDataReceived =
    void Function(OrderRequestPageResponse data, bool isFromCache);

/// Order Request Repository Interface
abstract class OrderRequestRepository {
  /// Create new order request
  Future<OrderRequestModel> createOrderRequest(CreateRequestRequest request);

  /// Update existing order request
  Future<OrderRequestModel> updateOrderRequest(
    String id,
    UpdateRequestRequest request,
  );

  /// Get order request by ID
  Future<OrderRequestModel> getOrderRequestById(
    String id, {
    OnRequestDataReceived? onDataReceived,
  });

  /// Get paginated order requests by user ID and status (SWR pattern)
  /// - userId: User ID to filter requests
  /// - status: Request status filter (null = all statuses)
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<OrderRequestPageResponse> getOrderRequestsByUser({
    required String userId,
    String? status,
    int page = 0,
    int size = 20,
    OnRequestPageDataReceived? onDataReceived,
  });

  /// Get all order requests with filter (Admin/Customer Support only)
  /// - filter: Filter type (all, DANG_XU_LY, HOAN_THANH)
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<OrderRequestPageResponse> getAllOrderRequests({
    String filter = 'all',
    int page = 0,
    int size = 20,
    OnRequestPageDataReceived? onDataReceived,
  });

  /// Search order requests by keyword (Admin/Customer Support only)
  /// - keyword: Search keyword (searches in reason, email, phone, orderCode, requestId)
  /// - filter: Filter type (all, DANG_XU_LY, HOAN_THANH)
  /// - page: Page number (default 0)
  /// - size: Page size (default 20)
  Future<OrderRequestPageResponse> searchOrderRequests({
    required String keyword,
    String filter = 'all',
    int page = 0,
    int size = 20,
    OnRequestPageDataReceived? onDataReceived,
  });
}
