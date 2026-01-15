import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:green_connect/BLoCPattern/blocs/customer/customer_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/customer/customer_reponsitory.dart';
import 'package:green_connect/BLoCPattern/core/requests/customer/get_customers_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/customer/filter_customers_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart'
    as api_user;
import 'package:green_connect/BLoCPattern/core/requests/user/update_user_status_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/update_user_status_response.dart';

/// 🧹 Parse error message thành text thân thiện
String _parseErrorMessage(dynamic error) {
  if (error is DioException) {
    // 401 Unauthorized - Token hết hạn hoặc không hợp lệ
    if (error.response?.statusCode == 401) {
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
    }

    // 403 Forbidden - Không có quyền truy cập
    if (error.response?.statusCode == 403) {
      return 'Bạn không có quyền truy cập chức năng này.';
    }

    // Lấy message từ response body nếu có
    final responseData = error.response?.data;
    if (responseData is Map && responseData['message'] != null) {
      return responseData['message'].toString();
    }

    // Fallback: message ngắn gọn
    return 'Không thể tải dữ liệu. Vui lòng thử lại.';
  }

  // Lỗi khác - chỉ lấy dòng đầu tiên
  final errorStr = error.toString();
  final firstLine = errorStr.split('\n').first;
  return firstLine.length > 100
      ? '${firstLine.substring(0, 100)}...'
      : firstLine;
}

/// 👥 Customer Cubit - Quản lý state của danh sách khách hàng
///
/// Chức năng:
/// - Lấy danh sách khách hàng (CUSTOMER role)
/// - Lọc khách hàng theo: search, status, date range
/// - Phân trang
/// - Giữ lại filter state khi điều hướng
/// - SWR pattern (cache + revalidate)
class CustomerCubit extends Cubit<CustomerState> {
  final CustomerRepository _repository;

  CustomerCubit({required CustomerRepository repository})
    : _repository = repository,
      super(const CustomerInitial());

  /// 📋 Lấy danh sách khách hàng (CUSTOMER role)
  ///
  /// [page] Trang hiện tại (0-indexed)
  /// [pageSize] Số lượng items trên mỗi trang (default: 10)
  Future<void> getCustomers({int page = 0, int pageSize = 10}) async {
    try {
      // Nếu đang ở trạng thái loaded, emit refreshing
      if (state is CustomerLoaded) {
        final currentState = state as CustomerLoaded;
        emit(
          CustomerRefreshing(
            currentCustomers: currentState.customers,
            totalElements: currentState.totalElements,
            totalPages: currentState.totalPages,
            currentPage: currentState.currentPage,
            pageSize: currentState.pageSize,
            filterState: currentState.filterState,
          ),
        );
      } else {
        emit(const CustomerLoading());
      }

      final request = GetCustomersRequest(
        pageNumber: page,
        pageSize: pageSize,
        sort: 'createdAt',
        sortDirection: 'DESC',
      );

      final response = await _repository.getCustomers(
        request,
        onDataReceived: (response, {required bool isFromCache}) {
          final filterState = const CustomerFilterState();

          emit(
            CustomerLoaded(
              customers: response.customers,
              totalElements: response.totalElements,
              totalPages: response.totalPages,
              currentPage: response.currentPage,
              pageSize: response.pageSize,
              isLastPage: response.isLastPage,
              filterState: filterState,
            ),
          );
        },
      );

      // Emit final state từ response cuối cùng
      emit(
        CustomerLoaded(
          customers: response.customers,
          totalElements: response.totalElements,
          totalPages: response.totalPages,
          currentPage: response.currentPage,
          pageSize: response.pageSize,
          isLastPage: response.isLastPage,
          filterState: const CustomerFilterState(),
        ),
      );
    } catch (e) {
      emit(CustomerError(message: _parseErrorMessage(e)));
    }
  }

  /// 🔍 Lọc danh sách khách hàng với các tiêu chí
  ///
  /// [searchQuery] Tìm kiếm theo tên, email, số điện thoại
  /// [status] Trạng thái (English: ACTIVE, INACTIVE, BANNED, PENDING_ACTIVATION)
  /// [startDate] Ngày bắt đầu
  /// [endDate] Ngày kết thúc
  /// [page] Trang hiện tại (0-indexed)
  /// [pageSize] Số lượng items trên mỗi trang
  Future<void> filterCustomers({
    String? searchQuery,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    int page = 0,
    int pageSize = 10,
  }) async {
    try {
      // Nếu đang ở trạng thái loaded, emit refreshing
      if (state is CustomerLoaded) {
        final currentState = state as CustomerLoaded;
        emit(
          CustomerRefreshing(
            currentCustomers: currentState.customers,
            totalElements: currentState.totalElements,
            totalPages: currentState.totalPages,
            currentPage: currentState.currentPage,
            pageSize: currentState.pageSize,
            filterState: currentState.filterState,
          ),
        );
      } else {
        emit(const CustomerLoading());
      }

      // Tạo filter state
      final filterState = CustomerFilterState(
        searchQuery: searchQuery,
        status: status,
        startDate: startDate,
        endDate: endDate,
        sortBy: 'createdAt',
        sortDirection: 'DESC',
      );

      final request = FilterCustomersRequest(
        searchField: searchQuery,
        status: status,
        startDate: startDate,
        endDate: endDate,
        pageNumber: page,
        pageSize: pageSize,
        sortBy: 'createdAt',
        sortDirection: 'DESC',
      );

      final response = await _repository.filterCustomers(
        request,
        onDataReceived: (response, {required bool isFromCache}) {
          emit(
            CustomerLoaded(
              customers: response.customers,
              totalElements: response.totalElements,
              totalPages: response.totalPages,
              currentPage: response.currentPage,
              pageSize: response.pageSize,
              isLastPage: response.currentPage >= response.totalPages - 1,
              filterState: filterState,
            ),
          );
        },
      );

      // Emit final state từ response cuối cùng
      emit(
        CustomerLoaded(
          customers: response.customers,
          totalElements: response.totalElements,
          totalPages: response.totalPages,
          currentPage: response.currentPage,
          pageSize: response.pageSize,
          isLastPage: response.currentPage >= response.totalPages - 1,
          filterState: filterState,
        ),
      );
    } catch (e) {
      // Giữ lại filter state khi có lỗi
      final filterState = CustomerFilterState(
        searchQuery: searchQuery,
        status: status,
        startDate: startDate,
        endDate: endDate,
      );
      emit(
        CustomerError(message: _parseErrorMessage(e), filterState: filterState),
      );
    }
  }

  /// 🔄 Refresh danh sách (clear cache và load lại)
  ///
  /// [keepCurrentPage] - Nếu true, giữ lại trang hiện tại (điều chỉnh nếu vượt quá)
  ///                   - Nếu false, reset về trang 0
  Future<void> refresh({bool keepCurrentPage = false}) async {
    await _repository.clearCustomerCache();

    if (state is CustomerLoaded) {
      final currentState = state as CustomerLoaded;
      final filterState = currentState.filterState;
      int targetPage = keepCurrentPage ? currentState.currentPage : 0;

      if (filterState.hasActiveFilters) {
        await filterCustomers(
          searchQuery: filterState.searchQuery,
          status: filterState.status,
          startDate: filterState.startDate,
          endDate: filterState.endDate,
          page: targetPage,
          pageSize: currentState.pageSize,
        );
      } else {
        await getCustomers(page: targetPage, pageSize: currentState.pageSize);
      }
    } else {
      await getCustomers();
    }
  }

  /// 📄 Chuyển trang
  Future<void> goToPage(int page) async {
    if (state is CustomerLoaded) {
      final currentState = state as CustomerLoaded;
      final filterState = currentState.filterState;

      if (filterState.hasActiveFilters) {
        await filterCustomers(
          searchQuery: filterState.searchQuery,
          status: filterState.status,
          startDate: filterState.startDate,
          endDate: filterState.endDate,
          page: page,
          pageSize: currentState.pageSize,
        );
      } else {
        await getCustomers(page: page, pageSize: currentState.pageSize);
      }
    }
  }

  /// 🗑️ Xóa tất cả bộ lọc và load lại trang đầu
  Future<void> clearFilters() async {
    await getCustomers();
  }

  /// 💾 Giữ lại filter state hiện tại (để restore sau khi quay lại)
  CustomerFilterState? getSavedFilterState() {
    if (state is CustomerLoaded) {
      return (state as CustomerLoaded).filterState;
    }
    return null;
  }

  /// ⚡ Optimistic Update: Cập nhật customer trong state hiện tại
  /// Được dùng sau khi updateUserStatus thành công để tránh phải gọi API list lại
  void updateCustomerInCurrentState(api_user.UserModel updatedUser) {
    if (state is! CustomerLoaded) return;

    final currentState = state as CustomerLoaded;
    final updatedCustomers = currentState.customers.map((customer) {
      if (customer.id == updatedUser.id) {
        return updatedUser;
      }
      return customer;
    }).toList();

    emit(
      CustomerLoaded(
        customers: updatedCustomers,
        totalElements: currentState.totalElements,
        totalPages: currentState.totalPages,
        currentPage: currentState.currentPage,
        pageSize: currentState.pageSize,
        isLastPage: currentState.isLastPage,
        filterState: currentState.filterState,
      ),
    );
  }

  /// 🔄 Restore filter state đã lưu
  Future<void> restoreFilterState(CustomerFilterState filterState) async {
    if (filterState.hasActiveFilters) {
      await filterCustomers(
        searchQuery: filterState.searchQuery,
        status: filterState.status,
        startDate: filterState.startDate,
        endDate: filterState.endDate,
      );
    } else {
      await getCustomers();
    }
  }

  /// 🔧 Cập nhật trạng thái tài khoản khách hàng
  ///
  /// [email] Email của khách hàng
  /// [status] Trạng thái mới (English: ACTIVE, INACTIVE)
  /// [reason] Lý do thay đổi (optional)
  ///
  /// Returns: UpdateUserStatusResponse nếu thành công
  Future<UpdateUserStatusResponse> updateUserStatus({
    required String email,
    required String status,
    String? reason,
  }) async {
    try {
      final request = UpdateUserStatusRequest(status: status, reason: reason);

      final response = await _repository.updateUserStatus(email, request);

      // ⚡ OPTIMISTIC UPDATE: Cập nhật trực tiếp vào state thay vì refresh toàn bộ
      // Điều này tránh việc xóa cache và gọi API lại (gây delay 1-2s)
      updateCustomerInCurrentState(response.user);

      return response;
    } catch (e) {
      rethrow;
    }
  }
}
