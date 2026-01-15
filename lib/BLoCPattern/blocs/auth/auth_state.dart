import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_initial_response.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

/// 📋 Auth State - Các trạng thái của xác thực
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// ⏳ Initial State
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// ⏳ Loading State
class AuthLoading extends AuthState {
  final String message;

  const AuthLoading({this.message = 'Đang xử lý...'});

  @override
  List<Object?> get props => [message];
}

/// 🔐 2FA - Cần hiển thị QR Code (chưa kích hoạt 2FA)
class AuthNeedQRCode extends AuthState {
  final LoginInitialResponse loginInitialResponse;

  const AuthNeedQRCode({required this.loginInitialResponse});

  @override
  List<Object?> get props => [loginInitialResponse];
}

/// 🔐 2FA - Cần nhập OTP (đã kích hoạt 2FA)
class AuthNeedOTP extends AuthState {
  final LoginInitialResponse loginInitialResponse;

  const AuthNeedOTP({required this.loginInitialResponse});

  @override
  List<Object?> get props => [loginInitialResponse];
}

/// ❌ 2FA - OTP không hợp lệ
class AuthOTPInvalid extends AuthState {
  final String message;
  final int? errorCode;

  const AuthOTPInvalid({required this.message, this.errorCode});

  @override
  List<Object?> get props => [message, errorCode];
}

/// ✅ Login Success State
class AuthLoginSuccess extends AuthState {
  final LoginResponse loginResponse;
  final UserModel user;

  const AuthLoginSuccess({required this.loginResponse, required this.user});

  @override
  List<Object?> get props => [loginResponse, user];
}

/// ❌ Login Failure State
class AuthLoginFailure extends AuthState {
  final String message;
  final int? errorCode;

  const AuthLoginFailure({required this.message, this.errorCode});

  @override
  List<Object?> get props => [message, errorCode];
}

/// ✅ Authenticated State - Người dùng đã đăng nhập
class AuthAuthenticated extends AuthState {
  final UserModel user;
  final String accessToken;

  const AuthAuthenticated({required this.user, required this.accessToken});

  @override
  List<Object?> get props => [user, accessToken];
}

/// ❌ Unauthenticated State - Người dùng chưa đăng nhập
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// ⏳ Check Auth State - Đang kiểm tra trạng thái đăng nhập
class AuthCheckingStatus extends AuthState {
  const AuthCheckingStatus();
}

/// ✅ Logout Success State
class AuthLogoutSuccess extends AuthState {
  const AuthLogoutSuccess();
}

/// ❌ Logout Failure State
class AuthLogoutFailure extends AuthState {
  final String message;

  const AuthLogoutFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

/// 🔄 Refresh Token Success State
class AuthRefreshTokenSuccess extends AuthState {
  final String newAccessToken;

  const AuthRefreshTokenSuccess({required this.newAccessToken});

  @override
  List<Object?> get props => [newAccessToken];
}

/// ❌ Refresh Token Failure State
class AuthRefreshTokenFailure extends AuthState {
  final String message;

  const AuthRefreshTokenFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

// ============================================
// ✅ NEW: Customer Registration States
// ============================================

/// ⏳ Register Loading State - Đang xử lý đăng ký
class AuthRegisterLoading extends AuthState {
  final String message;

  const AuthRegisterLoading({this.message = 'Đang đăng ký...'});

  @override
  List<Object?> get props => [message];
}

/// ✅ Register Success State - Đăng ký thành công
class AuthRegisterSuccess extends AuthState {
  final String message;
  final String? email; // Email để tự động điền vào form login

  const AuthRegisterSuccess({required this.message, this.email});

  @override
  List<Object?> get props => [message, email];
}

/// ❌ Register Failure State - Đăng ký thất bại
class AuthRegisterFailure extends AuthState {
  final String message;
  final int? errorCode;

  const AuthRegisterFailure({required this.message, this.errorCode});

  @override
  List<Object?> get props => [message, errorCode];
}

/// ⏳ Google Auth Loading State - Đang xử lý Google authentication
class AuthGoogleAuthLoading extends AuthState {
  final String message;

  const AuthGoogleAuthLoading({
    this.message = 'Đang xử lý đăng nhập Google...',
  });

  @override
  List<Object?> get props => [message];
}

/// ✅ Google Register Success State - Đăng ký Google thành công
class AuthGoogleRegisterSuccess extends AuthState {
  final String message;
  final String email;

  const AuthGoogleRegisterSuccess({required this.message, required this.email});

  @override
  List<Object?> get props => [message, email];
}

/// ❌ Google Auth Failure State - Google authentication thất bại
class AuthGoogleAuthFailure extends AuthState {
  final String message;
  final int? errorCode;

  const AuthGoogleAuthFailure({required this.message, this.errorCode});

  @override
  List<Object?> get props => [message, errorCode];
}

// ============================================
// 🔐 Forgot Password States
// ============================================

/// ⏳ Forgot Password Loading State - Đang xử lý quên mật khẩu
class AuthForgotPasswordLoading extends AuthState {
  final String message;

  const AuthForgotPasswordLoading({this.message = 'Đang xử lý...'});

  @override
  List<Object?> get props => [message];
}

/// ✅ OTP Sent Success State - Gửi OTP thành công
class AuthForgotPasswordOtpSent extends AuthState {
  final String email;
  final String message;

  const AuthForgotPasswordOtpSent({required this.email, required this.message});

  @override
  List<Object?> get props => [email, message];
}

/// ✅ OTP Verified Success State - Xác thực OTP thành công
class AuthForgotPasswordOtpVerified extends AuthState {
  final String email;
  final String message;

  const AuthForgotPasswordOtpVerified({
    required this.email,
    required this.message,
  });

  @override
  List<Object?> get props => [email, message];
}

/// ✅ Reset Password Success State - Đặt lại mật khẩu thành công
class AuthForgotPasswordSuccess extends AuthState {
  final String message;

  const AuthForgotPasswordSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

/// ❌ Forgot Password Failure State - Quên mật khẩu thất bại
class AuthForgotPasswordFailure extends AuthState {
  final String message;
  final int? errorCode;

  const AuthForgotPasswordFailure({required this.message, this.errorCode});

  @override
  List<Object?> get props => [message, errorCode];
}
