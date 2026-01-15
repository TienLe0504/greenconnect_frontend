import 'package:green_connect/BLoCPattern/core/requests/customer/get_customers_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/customer/get_customers_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/customer/filter_customers_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/customer/filter_customers_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/update_user_status_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/update_user_status_response.dart';

/// Callback để emit state từ repository về Cubit khi có dữ liệu mới
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnCustomersDataReceived =
    void Function(GetCustomersResponse response, {required bool isFromCache});

/// Callback để emit filter state từ repository về Cubit khi có dữ liệu mới
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnFilterCustomersDataReceived =
    void Function(
      FilterCustomersResponse response, {
      required bool isFromCache,
    });

/// 👥 Customer Repository Interface
///
/// Định nghĩa các method để quản lý khách hàng (CUSTOMER role)
abstract class CustomerRepository {
  /// 📋 Lấy danh sách khách hàng (CUSTOMER role)
  ///
  /// [request] chứa pageNumber, pageSize, sort, sortDirection
  /// [onDataReceived] callback để emit state về Cubit khi có data từ cache hoặc API
  /// Trả về [GetCustomersResponse] chứa danh sách customers và thông tin phân trang
  Future<GetCustomersResponse> getCustomers(
    GetCustomersRequest request, {
    OnCustomersDataReceived? onDataReceived,
  });

  /// 🔍 Lọc danh sách khách hàng với các tiêu chí nâng cao
  ///
  /// [request] chứa searchField, status, startDate, endDate,
  ///          pageNumber, pageSize, sortBy, sortDirection
  /// [onDataReceived] callback để emit state về Cubit khi có data từ cache hoặc API
  /// Trả về [FilterCustomersResponse] chứa danh sách customers đã lọc và thông tin phân trang
  Future<FilterCustomersResponse> filterCustomers(
    FilterCustomersRequest request, {
    OnFilterCustomersDataReceived? onDataReceived,
  });

  /// � Cập nhật trạng thái tài khoản khách hàng
  ///
  /// [email] Email của khách hàng
  /// [request] chứa status và reason
  /// Trả về [UpdateUserStatusResponse] với thông tin cập nhật
  Future<UpdateUserStatusResponse> updateUserStatus(
    String email,
    UpdateUserStatusRequest request,
  );

  /// �🗑️ Xóa cache của danh sách customers
  Future<void> clearCustomerCache();
}
