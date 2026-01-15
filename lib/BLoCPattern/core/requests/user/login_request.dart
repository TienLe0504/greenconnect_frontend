import 'package:json_annotation/json_annotation.dart';

part 'login_request.g.dart';

/// 📝 Login Request Model
/// Dữ liệu gửi lên server để đăng nhập
@JsonSerializable()
class LoginRequest {
  /// Email của người dùng
  @JsonKey(name: 'email')
  final String email;

  /// Mật khẩu
  @JsonKey(name: 'password')
  final String password;

  /// Thông tin thiết bị (Web browser info)
  @JsonKey(name: 'deviceInfo')
  final String deviceInfo;

  /// FCM Token cho push notifications (optional)
  @JsonKey(name: 'fcmToken')
  final String? fcmToken;

  /// Device type: ANDROID, IOS, WEB (optional)
  @JsonKey(name: 'deviceType')
  final String? deviceType;

  LoginRequest({
    required this.email,
    required this.password,
    required this.deviceInfo,
    this.fcmToken,
    this.deviceType,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);

  /// Convert from JSON
  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);

  /// Builder pattern
  LoginRequest copyWith({
    String? email,
    String? password,
    String? deviceInfo,
    String? fcmToken,
    String? deviceType,
  }) {
    return LoginRequest(
      email: email ?? this.email,
      password: password ?? this.password,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      fcmToken: fcmToken ?? this.fcmToken,
      deviceType: deviceType ?? this.deviceType,
    );
  }

  @override
  String toString() =>
      'LoginRequest(email: $email, password: ***, deviceInfo: $deviceInfo, deviceType: $deviceType)';
}
