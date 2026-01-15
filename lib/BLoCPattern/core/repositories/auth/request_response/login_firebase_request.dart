// lib/BLoCPattern/core/repositories/auth/request_response/login_firebase_request.dart

import 'package:equatable/equatable.dart';

/// Request DTO cho đăng nhập bằng Firebase/Google
/// Endpoint: POST /users/google-login
class LoginFirebaseRequest extends Equatable {
  final String email;
  final String providerId; // Firebase UID hoặc Google User ID
  final String? fullName; // Optional: để update profile nếu cần
  final String? photoURL; // Optional: để update profile nếu cần
  final String? deviceInfo; // Optional: "Web Browser/Chrome 120"
  final String? fcmToken; // Optional: FCM token cho push notifications
  final String? deviceType; // Optional: "WEB" | "ANDROID" | "IOS"

  const LoginFirebaseRequest({
    required this.email,
    required this.providerId,
    this.fullName,
    this.photoURL,
    this.deviceInfo,
    this.fcmToken,
    this.deviceType = 'WEB',
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'email': email,
      'providerId': providerId,
      'deviceType': deviceType,
    };

    // Chỉ thêm các field optional nếu có giá trị
    if (fullName != null) map['fullName'] = fullName;
    if (photoURL != null) map['photoURL'] = photoURL;
    if (deviceInfo != null) map['deviceInfo'] = deviceInfo;
    if (fcmToken != null) map['fcmToken'] = fcmToken;

    return map;
  }

  @override
  List<Object?> get props => [
    email,
    providerId,
    fullName,
    photoURL,
    deviceInfo,
    fcmToken,
    deviceType,
  ];
}
