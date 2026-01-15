import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:green_connect/BLoCPattern/blocs/staff/staff_state.dart';
import 'package:green_connect/BLoCPattern/core/repositories/staff/staff_repository.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/get_non_customer_users_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/filter_users_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/update_user_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/invite_user_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/invite_user_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/resend_activation_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

/// 👥 Staff Cubit - Quản lý state của danh sách nhân viên
///
/// Chức năng:
/// - Lấy danh sách nhân viên (non-customer users)
/// - Lọc nhân viên theo: search, status, roles, date range
/// - Phân trang
/// - Giữ lại filter state khi điều hướng
/// - SWR pattern (cache + revalidate)
class StaffCubit extends Cubit<StaffState> {
  final StaffRepository _repository;

  StaffCubit({required StaffRepository repository})
    : _repository = repository,
      super(const StaffInitial());

  /// 📋 Lấy danh sách nhân viên (không phải CUSTOMER)
  ///
  /// [page] Trang hiện tại (0-indexed)
  /// [pageSize] Số lượng items trên mỗi trang (default: 10)
  Future<void> getNonCustomerUsers({int page = 0, int pageSize = 10}) async {
    try {
      // Hiện loading nếu đang ở initial state
      if (state is StaffInitial) {
        emit(const StaffLoading());
      } else if (state is StaffLoaded) {
        // Nếu đã có dữ liệu, hiện refreshing để giữ UI + pagination
        final currentState = state as StaffLoaded;
        emit(
          StaffRefreshing(
            currentStaff: currentState.staff,
            totalElements: currentState.totalElements,
            totalPages: currentState.totalPages,
            currentPage: currentState.currentPage,
            pageSize: currentState.pageSize,
            filterState: currentState.filterState,
          ),
        );
      }

      final request = GetNonCustomerUsersRequest(
        pageNumber: page,
        pageSize: pageSize,
        sort: 'createdAt',
        sortDirection: 'DESC',
      );

      // 🔥 Gọi repository với callback để nhận cập nhật real-time
      await _repository.getNonCustomerUsers(
        request,
        onDataReceived: (response, {required bool isFromCache}) {
          // ✅ Kiểm tra và điều chỉnh currentPage nếu vượt quá totalPages
          int adjustedPage = response.currentPage;
          if (response.currentPage >= response.totalPages &&
              response.totalPages > 0) {
            adjustedPage = response.totalPages - 1;

            // Nếu cần điều chỉnh, gọi lại với page đúng (chỉ gọi 1 lần)
            if (adjustedPage != response.currentPage && !isFromCache) {
              getNonCustomerUsers(
                page: adjustedPage,
                pageSize: request.pageSize,
              );
              return;
            }
          }

          // Emit state mới mỗi khi nhận được dữ liệu (cache hoặc server)
          emit(
            StaffLoaded(
              staff: response.users,
              totalElements: response.totalElements,
              totalPages: response.totalPages,
              currentPage: adjustedPage,
              pageSize: response.pageSize,
              isLastPage: response.isLastPage,
              filterState: const StaffFilterState(), // No filters
            ),
          );
        },
      );
    } catch (e) {
      emit(StaffError(message: e.toString()));
    }
  }

  /// 🔍 Lọc danh sách nhân viên với các tiêu chí
  ///
  /// [searchQuery] Tìm kiếm theo tên, email, số điện thoại
  /// [status] Trạng thái (English: ACTIVE, INACTIVE, BANNED, PENDING_ACTIVATION)
  /// [roles] Danh sách vai trò (English: ADMIN, ORDER_MANAGER, etc.)
  /// [startDate] Ngày bắt đầu
  /// [endDate] Ngày kết thúc
  /// [page] Trang hiện tại (0-indexed)
  /// [pageSize] Số lượng items trên mỗi trang (default: 10)
  Future<void> filterUsers({
    String? searchQuery,
    String? status,
    List<String>? roles,
    DateTime? startDate,
    DateTime? endDate,
    int page = 0,
    int pageSize = 10,
  }) async {
    try {
      // Tạo filter state mới
      final filterState = StaffFilterState(
        searchQuery: searchQuery,
        status: status,
        roles: roles,
        startDate: startDate,
        endDate: endDate,
        sortBy: 'createdAt',
        sortDirection: 'DESC',
      );

      // Hiện loading nếu đang ở initial state
      if (state is StaffInitial) {
        emit(const StaffLoading());
      } else if (state is StaffLoaded) {
        // Nếu đã có dữ liệu, hiện refreshing để giữ UI + pagination
        final currentState = state as StaffLoaded;
        emit(
          StaffRefreshing(
            currentStaff: currentState.staff,
            totalElements: currentState.totalElements,
            totalPages: currentState.totalPages,
            currentPage: currentState.currentPage,
            pageSize: currentState.pageSize,
            filterState: filterState,
          ),
        );
      }

      // Convert DateTime to String (yyyy-MM-dd)
      String? startDateStr;
      String? endDateStr;
      if (startDate != null) {
        startDateStr = DateFormat('yyyy-MM-dd').format(startDate);
      }
      if (endDate != null) {
        endDateStr = DateFormat('yyyy-MM-dd').format(endDate);
      }

      final request = FilterUsersRequest(
        searchField: searchQuery,
        status: status,
        roles: roles,
        startDate: startDateStr,
        endDate: endDateStr,
        pageNumber: page,
        pageSize: pageSize,
        sortBy: 'createdAt',
        sortDirection: 'DESC',
      );

      // 🔥 Gọi repository với callback để nhận cập nhật real-time
      await _repository.filterUsers(
        request,
        onDataReceived: (response, {required bool isFromCache}) {
          // ✅ Kiểm tra và điều chỉnh currentPage nếu vượt quá totalPages
          int adjustedPage = response.currentPage;
          if (response.currentPage >= response.totalPages &&
              response.totalPages > 0) {
            adjustedPage = response.totalPages - 1;

            // Nếu cần điều chỉnh, gọi lại với page đúng (chỉ gọi 1 lần)
            if (adjustedPage != response.currentPage && !isFromCache) {
              filterUsers(
                searchQuery: searchQuery,
                status: status,
                roles: roles,
                startDate: startDate,
                endDate: endDate,
                page: adjustedPage,
                pageSize: pageSize,
              );
              return;
            }
          }

          // Emit state mới mỗi khi nhận được dữ liệu (cache hoặc server)
          emit(
            StaffLoaded(
              staff: response.users,
              totalElements: response.totalElements,
              totalPages: response.totalPages,
              currentPage: adjustedPage,
              pageSize: response.pageSize,
              isLastPage: false, // FilterUsersResponse doesn't have isLastPage
              filterState: filterState,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        StaffError(
          message: e.toString(),
          filterState: StaffFilterState(
            searchQuery: searchQuery,
            status: status,
            roles: roles,
            startDate: startDate,
            endDate: endDate,
          ),
        ),
      );
    }
  }

  /// 🔄 Refresh danh sách (clear cache và load lại)
  ///
  /// [keepCurrentPage] - Nếu true, giữ lại trang hiện tại (điều chỉnh nếu vượt quá)
  ///                   - Nếu false, reset về trang 0
  Future<void> refresh({bool keepCurrentPage = false}) async {
    if (state is StaffLoaded) {
      final currentState = state as StaffLoaded;
      final filterState = currentState.filterState;

      // Clear cache
      await _repository.clearStaffCache();

      // Xác định trang cần load
      int targetPage = keepCurrentPage ? currentState.currentPage : 0;

      // Reload với filter state hiện tại
      if (filterState.hasActiveFilters) {
        await filterUsers(
          searchQuery: filterState.searchQuery,
          status: filterState.status,
          roles: filterState.roles,
          startDate: filterState.startDate,
          endDate: filterState.endDate,
          page: targetPage,
          pageSize: currentState.pageSize,
        );
      } else {
        await getNonCustomerUsers(
          page: targetPage,
          pageSize: currentState.pageSize,
        );
      }
    } else {
      // Nếu chưa có dữ liệu, load trang đầu
      await getNonCustomerUsers();
    }
  }

  /// 📄 Chuyển trang
  Future<void> goToPage(int page) async {
    if (state is StaffLoaded) {
      final currentState = state as StaffLoaded;
      final filterState = currentState.filterState;

      // ✅ Kiểm tra xem page có hợp lệ không (không vượt quá totalPages)
      final validPage = page.clamp(0, currentState.totalPages - 1);

      if (filterState.hasActiveFilters) {
        await filterUsers(
          searchQuery: filterState.searchQuery,
          status: filterState.status,
          roles: filterState.roles,
          startDate: filterState.startDate,
          endDate: filterState.endDate,
          page: validPage,
          pageSize: currentState.pageSize,
        );
      } else {
        await getNonCustomerUsers(
          page: validPage,
          pageSize: currentState.pageSize,
        );
      }
    }
  }

  /// 🗑️ Xóa tất cả bộ lọc và load lại trang đầu
  Future<void> clearFilters() async {
    // ✅ Gọi getNonCustomerUsers với pageSize mặc định (10)
    await getNonCustomerUsers(page: 0, pageSize: 10);
  }

  /// 💾 Giữ lại filter state hiện tại (để restore sau khi quay lại)
  StaffFilterState? getSavedFilterState() {
    if (state is StaffLoaded) {
      return (state as StaffLoaded).filterState;
    }
    return null;
  }

  /// 🔄 Restore filter state đã lưu
  Future<void> restoreFilterState(StaffFilterState filterState) async {
    if (filterState.hasActiveFilters) {
      await filterUsers(
        searchQuery: filterState.searchQuery,
        status: filterState.status,
        roles: filterState.roles,
        startDate: filterState.startDate,
        endDate: filterState.endDate,
      );
    } else {
      await getNonCustomerUsers();
    }
  }

  /// ✏️ Update user (status and/or roles)
  ///
  /// [email] Email của user cần update (required)
  /// [status] Trạng thái mới (English: ACTIVE, INACTIVE, PENDING_ACTIVATION) - nullable
  /// [roles] Danh sách vai trò mới (English) - nullable
  ///
  /// Note: Chỉ gửi các trường thay đổi (null = không thay đổi)
  /// Returns: UserModel đã được cập nhật từ server
  Future<UserModel> updateUser({
    required String email,
    String? status,
    List<String>? roles,
  }) async {
    try {
      // Emit refreshing state nếu đang ở StaffLoaded
      if (state is StaffLoaded) {
        final currentState = state as StaffLoaded;
        emit(
          StaffRefreshing(
            currentStaff: currentState.staff,
            totalElements: currentState.totalElements,
            totalPages: currentState.totalPages,
            currentPage: currentState.currentPage,
            pageSize: currentState.pageSize,
            filterState: currentState.filterState,
          ),
        );
      }

      // Tạo request với chỉ các trường thay đổi
      final request = UpdateUserRequest(
        email: email,
        status: status,
        roles: roles,
      );

      // Gọi repository để update - nhận về UserModel đã cập nhật
      final updatedUser = await _repository.updateUser(request);

      // Refresh danh sách sau khi update thành công
      await refresh();

      // Trả về UserModel đã cập nhật từ server
      return updatedUser;
    } catch (e) {
      // Preserve filter state nếu có lỗi
      StaffFilterState? filterState;
      if (state is StaffLoaded) {
        filterState = (state as StaffLoaded).filterState;
      } else if (state is StaffRefreshing) {
        filterState = (state as StaffRefreshing).filterState;
      }

      emit(StaffError(message: e.toString(), filterState: filterState));
      rethrow; // Ném lỗi để UI có thể catch
    }
  }

  /// 📨 Mời user mới (admin only)
  ///
  /// [email] Email của user cần mời (required)
  /// [roles] Danh sách vai trò (English) - required
  ///
  /// Note: fullName để trống, backend tự động lấy từ email
  /// Returns: InvitationResponse từ server (tokenSent = false nếu lỗi)
  Future<InvitationResponse> inviteUser({
    required String email,
    required List<String> roles,
  }) async {
    // Tạo request
    final request = InviteUserRequest(email: email, roles: roles);

    // Gọi repository để invite (không bao giờ throw exception)
    final invitationResponse = await _repository.inviteUser(request);

    // ✅ CHỈ refresh khi gửi thành công
    if (invitationResponse.tokenSent) {
      // Refresh danh sách sau khi invite thành công
      // Không keepCurrentPage vì user mới sẽ xuất hiện ở trang đầu tiên
      await refresh(keepCurrentPage: false);
    }
    // ⚠️ Nếu thất bại (tokenSent = false), KHÔNG refresh để giữ nguyên state

    // Trả về response (success hoặc error)
    return invitationResponse;
  }

  /// 🔄 Gửi lại email kích hoạt (admin only)
  ///
  /// [email] Email của user cần gửi lại
  ///
  /// Returns: InvitationResponse từ server (tokenSent = false nếu lỗi)
  Future<InvitationResponse> resendActivation({required String email}) async {
    // Tạo request
    final request = ResendActivationRequest(email: email);

    // Gọi repository để resend (không bao giờ throw exception)
    final invitationResponse = await _repository.resendActivation(request);

    // ℹ️ KHÔNG refresh vì resend không thay đổi dữ liệu user trong danh sách
    // Chỉ cần thông báo thành công/thất bại cho user

    // Trả về response (success hoặc error)
    return invitationResponse;
  }

  /// 🔐 Reset 2FA của user (admin only)
  ///
  /// [email] Email của user cần reset 2FA
  ///
  /// Returns: UserModel đã được cập nhật từ server
  Future<UserModel> reset2FA({required String email}) async {
    try {
      // Gọi repository để reset 2FA
      final updatedUser = await _repository.reset2FA(email);

      // ℹ️ KHÔNG refresh vì reset 2FA chỉ thay đổi is2FAActivated field
      // UI sẽ tự cập nhật local state với updatedUser

      // Trả về UserModel đã cập nhật từ server
      return updatedUser;
    } catch (e) {
      // Preserve filter state nếu có lỗi
      StaffFilterState? filterState;
      if (state is StaffLoaded) {
        filterState = (state as StaffLoaded).filterState;
      } else if (state is StaffRefreshing) {
        filterState = (state as StaffRefreshing).filterState;
      }

      emit(StaffError(message: e.toString(), filterState: filterState));
      rethrow; // Ném lỗi để UI có thể catch
    }
  }
}
