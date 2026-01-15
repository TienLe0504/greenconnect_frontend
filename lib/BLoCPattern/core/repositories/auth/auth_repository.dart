import 'package:green_connect/BLoCPattern/core/requests/user/login_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_initial_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/verify_otp_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/activate_account_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_firebase_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/register_google_manage_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/logout_request.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/logout_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/register_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/register_response.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/register_firebase_request.dart';
import 'package:green_connect/BLoCPattern/core/repositories/auth/request_response/login_firebase_request.dart'
    as new_firebase;

/// 📋 Auth Repository Interface
/// Định nghĩa các method cho xác thực người dùng
abstract class AuthRepository {
  /// 🔐 Đăng nhập Admin với 2FA (Bước 1 - Email/Password)
  ///
  /// [loginRequest] chứa email, password, deviceInfo
  /// Trả về [LoginInitialResponse] chứa:
  /// - is2FAActivated = true → yêu cầu nhập OTP
  /// - is2FAActivated = false → hiển thị QR code
  Future<LoginInitialResponse> adminLogin(LoginRequest loginRequest);

  /// 🔐 Đăng nhập Admin bằng Google (Bước 1)
  ///
  /// [loginFirebaseRequest] chứa email, providerId, fullName, photoURL, deviceInfo
  /// Trả về [LoginInitialResponse] chứa:
  /// - is2FAActivated = true → yêu cầu nhập OTP
  /// - is2FAActivated = false → hiển thị QR code
  Future<LoginInitialResponse> adminGoogleLogin(
    LoginFirebaseRequest loginFirebaseRequest,
  );

  /// 🔐 Kích hoạt tài khoản Admin/Staff (Bước 1 - Password)
  ///
  /// [activateAccountRequest] chứa token, password, confirmPassword
  /// Trả về [LoginInitialResponse] chứa:
  /// - is2FAActivated = false → hiển thị QR code (lần đầu kích hoạt)
  /// - is2FAActivated = true → yêu cầu nhập OTP (đã kích hoạt trước đó)
  Future<LoginInitialResponse> activateAccount(
    ActivateAccountRequest activateAccountRequest,
  );

  /// 🔐 Kích hoạt tài khoản Admin bằng Google (Bước 1)
  ///
  /// [request] chứa token, providerId, fullName, photoURL
  /// Trả về [LoginInitialResponse] chứa:
  /// - is2FAActivated = false → hiển thị QR code (lần đầu kích hoạt)
  /// - is2FAActivated = true → yêu cầu nhập OTP (đã kích hoạt trước đó)
  Future<LoginInitialResponse> activateAccountGoogle(
    RegisterGoogleManageRequest request,
  );

  /// 🔐 Xác thực OTP (Bước 2 - Verify OTP)
  ///
  /// [verifyOtpRequest] chứa userId và otpCode
  /// Trả về [LoginResponse] chứa user và tokens (access + refresh)
  Future<LoginResponse> verifyOtp(VerifyOtpRequest verifyOtpRequest);

  /// Đăng nhập với email và mật khẩu (User thường - không có 2FA)
  ///
  /// [loginRequest] chứa email, password, deviceInfo
  /// Trả về [LoginResponse] chứa user và tokens
  Future<LoginResponse> login(LoginRequest loginRequest);

  /// � Đăng nhập Customer với email và mật khẩu (chỉ cho phép role CUSTOMER)
  ///
  /// [loginRequest] chứa email, password, deviceInfo
  /// Trả về [LoginResponse] nếu role = CUSTOMER, ngược lại trả về lỗi
  Future<LoginResponse> customerLogin(LoginRequest loginRequest);

  /// 🔐 Đăng nhập Customer bằng Google (chỉ cho phép role CUSTOMER)
  ///
  /// [loginFirebaseRequest] chứa email, providerId, fullName, photoURL, deviceInfo
  /// Trả về [LoginResponse] nếu role = CUSTOMER, ngược lại trả về lỗi
  Future<LoginResponse> customerGoogleLogin(
    LoginFirebaseRequest loginFirebaseRequest,
  );

  /// �🔄 Làm mới token bằng refresh token
  ///
  /// [refreshToken] refresh token hiện tại
  /// Trả về [LoginResponse] chứa access token mới và refresh token mới
  Future<LoginResponse> refreshToken(String refreshToken);

  /// Kiểm tra xem người dùng đã đăng nhập chưa
  Future<bool> isLoggedIn();

  /// Lấy thông tin người dùng hiện tại từ cache
  Future<LoginResponse?> getCachedLoginData();

  /// Xóa dữ liệu đăng nhập
  Future<void> clearLoginData();

  /// 🚪 Đăng xuất người dùng
  ///
  /// [logoutRequest] chứa refreshToken và deviceInfo
  /// Trả về [LogoutResponse] chứa kết quả đăng xuất từ server
  Future<LogoutResponse> logout(LogoutRequest logoutRequest);

  // ============================================
  // ✅ NEW: Customer Registration & Google Auth
  // ============================================

  /// 📝 Đăng ký Customer bằng email và mật khẩu
  ///
  /// [registerRequest] chứa email, password, confirmPassword
  /// Trả về [RegisterResponse] chứa status, statusCode, message
  /// Sau khi đăng ký thành công, customer phải đăng nhập
  Future<RegisterResponse> customerRegister(RegisterRequest registerRequest);

  /// 📝 Đăng ký Customer bằng Google (hoặc đăng nhập nếu đã tồn tại)
  ///
  /// [registerFirebaseRequest] chứa email, fullName, photoURL, providerId
  /// Trả về [RegisterResponse] chứa status, statusCode, message
  /// Backend sẽ tự động tạo user mới nếu chưa tồn tại
  Future<RegisterResponse> customerGoogleRegister(
    RegisterFirebaseRequest registerFirebaseRequest,
  );

  /// 🔐 Đăng nhập Customer bằng Google (cho user đã tồn tại)
  ///
  /// [loginFirebaseRequest] chứa email, providerId (fullName, photoURL optional)
  /// Trả về [LoginResponse] chứa user và tokens
  /// Khác với register: không tạo user mới, chỉ đăng nhập
  Future<LoginResponse> customerGoogleLoginNew(
    new_firebase.LoginFirebaseRequest loginFirebaseRequest,
  );

  // ============================================
  // 🔐 Forgot Password Flow
  // ============================================

  /// 📧 Gửi OTP đến email người dùng (Bước 1)
  ///
  /// [email] Email của user cần reset password
  /// Trả về [ForgotPasswordResponse] chứa status và message
  /// Rate limiting: 3 phút giữa các lần gửi OTP
  Future<dynamic> sendOtpForForgotPassword(String email);

  /// ✅ Xác thực OTP (Bước 2)
  ///
  /// [email] Email của user
  /// [otp] Mã OTP 6 chữ số
  /// Trả về [ResetPasswordResponse] chứa:
  /// - success = true → OTP hợp lệ, cho phép đổi mật khẩu
  /// - success = false → OTP không hợp lệ hoặc hết hạn
  Future<dynamic> verifyOtpForForgotPassword(String email, String otp);

  /// 🔐 Đặt lại mật khẩu (Bước 3)
  ///
  /// [email] Email của user
  /// [otp] Mã OTP đã xác thực
  /// [newPassword] Mật khẩu mới
  /// Trả về [ResetPasswordResponse] chứa status và message
  Future<dynamic> resetPasswordWithOtp(
    String email,
    String otp,
    String newPassword,
  );

  // ============================================
  // 👤 User Profile Update
  // ============================================

  /// ✏️ Cập nhật thông tin profile của user
  ///
  /// [userId] ID của user (UUID)
  /// [request] UpdateUserRequest chứa các field cần update
  /// Trả về [UserModel] đã được cập nhật
  ///
  /// Backend validation:
  /// - Nếu update password: bắt buộc phải có oldPassword
  /// - Password mới phải >= 8 ký tự
  /// - Customer chỉ update được: fullName, phoneNumber, avatarUrl, password, banking info, preferredPaymentMethod
  /// - Admin có thể update thêm: roles, loyaltyPoints, status, totalPaymentAmount
  Future<dynamic> updateUserProfile(String userId, dynamic request);

  // ============================================
  // 📍 User Address Management
  // ============================================

  /// 📍 Lấy danh sách địa chỉ của user
  ///
  /// [userId] ID của user (UUID)
  /// Trả về List<AddressResponse>
  ///
  /// Backend endpoint: GET /users/{userId}/addresses
  Future<List<dynamic>> getUserAddresses(String userId);

  /// 📍 Thêm địa chỉ mới
  ///
  /// [request] AddressRequest chứa thông tin địa chỉ
  /// Trả về AddressResponse
  ///
  /// Backend endpoint: POST /users/addresses
  /// Note: Nếu request.userId không có, backend sẽ dùng current authenticated user
  Future<dynamic> createAddress(dynamic request);

  /// 📍 Cập nhật địa chỉ
  ///
  /// [addressId] ID của địa chỉ (UUID)
  /// [request] AddressRequest chứa thông tin cập nhật
  /// Trả về AddressResponse
  ///
  /// Backend endpoint: PUT /users/addresses/{addressId}
  Future<dynamic> updateAddress(String addressId, dynamic request);

  /// 📍 Xóa địa chỉ
  ///
  /// [addressId] ID của địa chỉ (UUID)
  /// Trả về message xác nhận
  ///
  /// Backend endpoint: DELETE /users/addresses/{addressId}
  Future<void> deleteAddress(String addressId);

  // ============================================
  // 💖 Favorite Management
  // ============================================

  /// 💖 Thêm sản phẩm vào danh sách yêu thích
  ///
  /// [userId] ID của user (UUID)
  /// [productId] ID của sản phẩm (UUID)
  /// Trả về message xác nhận
  ///
  /// Backend endpoint: POST /users/{userId}/favorites/{productId}
  /// Giới hạn: Tối đa 20 sản phẩm yêu thích cho mỗi user
  Future<dynamic> addFavorite(String userId, String productId);

  /// 💖 Xóa sản phẩm khỏi danh sách yêu thích
  ///
  /// [userId] ID của user (UUID)
  /// [productId] ID của sản phẩm (UUID)
  /// Trả về message xác nhận
  ///
  /// Backend endpoint: DELETE /users/{userId}/favorites/{productId}
  Future<dynamic> removeFavorite(String userId, String productId);

  /// 💖 Lấy danh sách sản phẩm yêu thích (có phân trang)
  ///
  /// [userId] ID của user (UUID)
  /// [page] Số trang (default: 0)
  /// [size] Số items mỗi trang (default: 20)
  /// Trả về PageResponse<ProductResponse> chứa danh sách sản phẩm
  ///
  /// Backend endpoint: GET /users/{userId}/favorites?page={page}&size={size}
  Future<dynamic> getFavoriteProducts({
    required String userId,
    int page = 0,
    int size = 20,
  });

  /// 💖 Lấy danh sách IDs sản phẩm yêu thích (không phân trang - nhẹ hơn)
  ///
  /// [userId] ID của user (UUID)
  /// Trả về List<FavoriteResponse> chỉ chứa id và productId
  ///
  /// Backend endpoint: GET /users/{userId}/favorites/list
  /// Response: {code: 1000, data: [{id: "...", productId: "..."}]}
  Future<dynamic> getFavoriteIds(String userId);

  /// 💖 Lấy thông tin sản phẩm với trạng thái yêu thích
  ///
  /// [productId] ID của sản phẩm (UUID)
  /// [userId] ID của user (UUID) - optional
  /// Trả về ProductResponse với trường isFavorited = true/false
  ///
  /// Backend endpoint: GET /users/products/{productId}?userId={userId}
  /// Note: Nếu không truyền userId, isFavorited sẽ là null
  Future<dynamic> getProductWithFavoriteStatus(
    String productId, {
    String? userId,
  });
}
