import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

/// 📦 Login Initial Response
/// Response cho bước đầu tiên của đăng nhập (trước khi verify OTP)
///
/// Không chứa access token và refresh token
/// Chỉ thông báo cho client biết cần quét QR hay nhập OTP
class LoginInitialResponse {
  final String userId;
  final bool is2FAActivated;
  final String? qrCodeUrl;
  final String? secretKey;
  final String message;
  final UserModel user;

  LoginInitialResponse({
    required this.userId,
    required this.is2FAActivated,
    this.qrCodeUrl,
    this.secretKey,
    required this.message,
    required this.user,
  });

  /// ✅ Parse JSON từ server
  factory LoginInitialResponse.fromJson(Map<String, dynamic> json) {
    return LoginInitialResponse(
      userId: json['userId'] as String,
      is2FAActivated: json['is2FAActivated'] as bool,
      qrCodeUrl: json['qrCodeUrl'] as String?,
      secretKey: json['secretKey'] as String?,
      message: json['message'] as String? ?? '',
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  /// 📤 Convert sang JSON
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'is2FAActivated': is2FAActivated,
      'qrCodeUrl': qrCodeUrl,
      'secretKey': secretKey,
      'message': message,
      'user': user.toJson(),
    };
  }

  @override
  String toString() {
    return 'LoginInitialResponse{userId: $userId, is2FAActivated: $is2FAActivated, message: $message}';
  }
}
