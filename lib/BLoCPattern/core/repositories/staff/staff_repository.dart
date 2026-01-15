import 'package:green_connect/BLoCPattern/core/requests/staff/get_non_customer_users_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/get_non_customer_users_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/filter_users_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/filter_users_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/update_user_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/invite_user_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/invite_user_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/staff/resend_activation_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

/// Callback để emit state từ repository về Cubit khi có dữ liệu mới
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnNonCustomerUsersDataReceived =
    void Function(
      GetNonCustomerUsersResponse response, {
      required bool isFromCache,
    });

/// Callback để emit filter state từ repository về Cubit khi có dữ liệu mới
/// isFromCache: true nếu data từ cache, false nếu từ API
typedef OnFilterUsersDataReceived =
    void Function(FilterUsersResponse response, {required bool isFromCache});

/// 👥 Staff Repository Interface
///
/// Định nghĩa các method để quản lý nhân viên (non-customer users)
abstract class StaffRepository {
  /// 📋 Lấy danh sách users không phải CUSTOMER role
  ///
  /// [request] chứa pageNumber, pageSize, sort, sortDirection
  /// [onDataReceived] callback để emit state về Cubit khi có data từ cache hoặc API
  /// Trả về [GetNonCustomerUsersResponse] chứa danh sách users và thông tin phân trang
  Future<GetNonCustomerUsersResponse> getNonCustomerUsers(
    GetNonCustomerUsersRequest request, {
    OnNonCustomerUsersDataReceived? onDataReceived,
  });

  /// 🔍 Lọc danh sách users với các tiêu chí nâng cao
  ///
  /// [request] chứa searchField, status, roles, startDate, endDate,
  ///          pageNumber, pageSize, sortBy, sortDirection
  /// [onDataReceived] callback để emit state về Cubit khi có data từ cache hoặc API
  /// Trả về [FilterUsersResponse] chứa danh sách users đã lọc và thông tin phân trang
  Future<FilterUsersResponse> filterUsers(
    FilterUsersRequest request, {
    OnFilterUsersDataReceived? onDataReceived,
  });

  /// ✏️ Cập nhật thông tin user (chỉ status và roles)
  ///
  /// [request] chứa email, status (optional), roles (optional)
  /// Chỉ update field nào khác null
  /// Trả về [UserModel] đã được cập nhật
  Future<UserModel> updateUser(UpdateUserRequest request);

  /// 📨 Mời user mới (admin only)
  ///
  /// [request] chứa email và roles
  /// fullName để trống - backend tự động lấy từ email
  /// Trả về [InvitationResponse] chứa thông tin lời mời
  Future<InvitationResponse> inviteUser(InviteUserRequest request);

  /// � Gửi lại email kích hoạt (admin only)
  ///
  /// [request] chứa email của user cần gửi lại
  /// Trả về [InvitationResponse] chứa thông tin gửi lại
  Future<InvitationResponse> resendActivation(ResendActivationRequest request);

  /// 🔐 Reset 2FA của user (admin only)
  ///
  /// [email] Email của user cần reset 2FA
  /// Trả về [UserModel] đã được cập nhật (is2FAActivated = false)
  Future<UserModel> reset2FA(String email);

  /// �🗑️ Xóa cache của danh sách staff
  Future<void> clearStaffCache();
}
