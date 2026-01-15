// lib/BLoCPattern/core/repositories/auth/request_response/register_request.dart

import 'package:equatable/equatable.dart';

/// Request DTO cho đăng ký bình thường (email + password)
/// Endpoint: POST /users/register
class RegisterRequest extends Equatable {
  final String email;
  final String password;
  final String confirmPassword;
  final String? fcmToken;
  final String? deviceType;

  const RegisterRequest({
    required this.email,
    required this.password,
    required this.confirmPassword,
    this.fcmToken,
    this.deviceType,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'confirmPassword': confirmPassword,
      if (fcmToken != null) 'fcmToken': fcmToken,
      if (deviceType != null) 'deviceType': deviceType,
    };
  }

  @override
  List<Object?> get props => [
    email,
    password,
    confirmPassword,
    fcmToken,
    deviceType,
  ];
}
