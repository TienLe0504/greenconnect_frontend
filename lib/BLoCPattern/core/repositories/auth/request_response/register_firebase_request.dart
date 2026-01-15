// lib/BLoCPattern/core/repositories/auth/request_response/register_firebase_request.dart

import 'package:equatable/equatable.dart';

/// Request DTO cho đăng ký bằng Firebase/Google
/// Endpoint: POST /users/google-register
class RegisterFirebaseRequest extends Equatable {
  final String email;
  final String fullName;
  final String? photoURL;
  final String providerId; // Firebase UID hoặc Google User ID
  final String? fcmToken;
  final String? deviceType;

  const RegisterFirebaseRequest({
    required this.email,
    required this.fullName,
    this.photoURL,
    required this.providerId,
    this.fcmToken,
    this.deviceType,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'fullName': fullName,
      'photoURL': photoURL,
      'providerId': providerId,
      if (fcmToken != null) 'fcmToken': fcmToken,
      if (deviceType != null) 'deviceType': deviceType,
    };
  }

  @override
  List<Object?> get props => [
    email,
    fullName,
    photoURL,
    providerId,
    fcmToken,
    deviceType,
  ];
}
