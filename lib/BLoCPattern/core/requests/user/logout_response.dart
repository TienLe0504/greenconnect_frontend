import 'package:json_annotation/json_annotation.dart';

part 'logout_response.g.dart';

/// 🚪 Logout Response Model
/// Dữ liệu trả về từ server sau khi đăng xuất
@JsonSerializable()
class LogoutResponse {
  /// Mã trạng thái (1000 = success)
  @JsonKey(name: 'code')
  final int code;

  /// Thông báo
  @JsonKey(name: 'message')
  final String message;

  /// Dữ liệu (thông điệp success) - nullable để handle error response
  @JsonKey(name: 'data')
  final String? data;

  LogoutResponse({required this.code, required this.message, this.data});

  /// Kiểm tra xem đăng xuất có thành công không
  bool get isSuccess => code == 1000;

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$LogoutResponseToJson(this);

  /// Convert from JSON
  factory LogoutResponse.fromJson(Map<String, dynamic> json) =>
      _$LogoutResponseFromJson(json);

  @override
  String toString() => 'LogoutResponse(code: $code, message: $message)';
}
