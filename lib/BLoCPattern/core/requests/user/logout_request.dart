import 'package:json_annotation/json_annotation.dart';

part 'logout_request.g.dart';

/// 🚪 Logout Request Model
/// Dữ liệu gửi lên server để đăng xuất
@JsonSerializable()
class LogoutRequest {
  /// Refresh token (bắt buộc)
  @JsonKey(name: 'refreshToken')
  final String refreshToken;

  /// Thông tin thiết bị (tùy chọn - dùng cho logging)
  @JsonKey(name: 'deviceInfo')
  final String? deviceInfo;

  /// FCM token của thiết bị (tùy chọn - để server xóa khỏi database)
  @JsonKey(name: 'fcmToken')
  final String? fcmToken;

  LogoutRequest({required this.refreshToken, this.deviceInfo, this.fcmToken});

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$LogoutRequestToJson(this);

  /// Convert from JSON
  factory LogoutRequest.fromJson(Map<String, dynamic> json) =>
      _$LogoutRequestFromJson(json);

  @override
  String toString() =>
      'LogoutRequest(refreshToken: ${refreshToken.substring(0, 10)}..., deviceInfo: $deviceInfo, fcmToken: ${fcmToken != null ? fcmToken!.substring(0, 10) + "..." : "null"})';
}
