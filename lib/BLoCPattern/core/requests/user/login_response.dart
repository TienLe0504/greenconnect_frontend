import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'login_response.g.dart';

/// 📤 Login Response - Dữ liệu trả về từ server sau khi đăng nhập
@JsonSerializable()
class LoginResponse {
  /// Mã trạng thái (1000 = success, 200 equivalent)
  @JsonKey(name: 'code')
  final int code;

  /// Thông báo
  @JsonKey(name: 'message')
  final String message;

  /// Dữ liệu chính
  @JsonKey(name: 'data')
  final LoginData data;

  LoginResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  /// Kiểm tra xem đăng nhập có thành công không
  bool get isSuccess => code == 1000;

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);

  /// Convert from JSON
  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);

  @override
  String toString() => 'LoginResponse(code: $code, message: $message)';
}

/// 🔐 Login Data - Chi tiết dữ liệu từ response
@JsonSerializable()
class LoginData {
  /// ID của người dùng
  @JsonKey(name: 'userId')
  final String userId;

  /// Access Token (JWT)
  @JsonKey(name: 'accessToken')
  final String accessToken;

  /// Thời gian hết hạn của access token (giây)
  @JsonKey(name: 'accessTokenExpiresIn')
  final int accessTokenExpiresIn;

  /// Refresh Token (JWT)
  @JsonKey(name: 'refreshToken')
  final String refreshToken;

  /// Thời gian hết hạn của refresh token (giây)
  @JsonKey(name: 'refreshTokenExpiresIn')
  final int refreshTokenExpiresIn;

  /// Loại token (Bearer)
  @JsonKey(name: 'tokenType')
  final String tokenType;

  /// Thời gian phát hành token
  @JsonKey(name: 'issuedAt')
  final String issuedAt;

  /// Thông tin người dùng
  @JsonKey(name: 'user')
  final UserModel user;

  /// ✅ Danh sách địa chỉ của user (trả về khi login)
  @JsonKey(name: 'addresses')
  final List<dynamic>? addresses;

  /// 💖 Danh sách sản phẩm yêu thích của user (trả về khi login)
  @JsonKey(name: 'favorites')
  final List<dynamic>? favorites;

  LoginData({
    required this.userId,
    required this.accessToken,
    required this.accessTokenExpiresIn,
    required this.refreshToken,
    required this.refreshTokenExpiresIn,
    required this.tokenType,
    required this.issuedAt,
    required this.user,
    this.addresses, // ✅ Optional - có thể null
    this.favorites, // 💖 Optional - có thể null
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$LoginDataToJson(this);

  /// Convert from JSON
  factory LoginData.fromJson(Map<String, dynamic> json) =>
      _$LoginDataFromJson(json);

  @override
  String toString() =>
      'LoginData(userId: $userId, accessToken: ***..., tokenType: $tokenType)';
}
