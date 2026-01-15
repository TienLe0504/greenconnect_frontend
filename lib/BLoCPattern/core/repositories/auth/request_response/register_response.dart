// lib/BLoCPattern/core/repositories/auth/request_response/register_response.dart

import 'package:equatable/equatable.dart';

/// Response DTO cho đăng ký (/users/register)
/// Chỉ trả về status, không trả về token (phải login sau khi register)
class RegisterResponse extends Equatable {
  final String status; // "SUCCESS" | "PENDING_VERIFICATION" | "ERROR"
  final int statusCode; // 200, 201, 400, 500...
  final String message; // "Đăng ký thành công. Vui lòng đăng nhập..."

  const RegisterResponse({
    required this.status,
    required this.statusCode,
    required this.message,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      status: json['status'] as String? ?? 'ERROR',
      statusCode: json['statusCode'] as int? ?? 500,
      message: json['message'] as String? ?? 'Unknown error',
    );
  }

  @override
  List<Object?> get props => [status, statusCode, message];
}
