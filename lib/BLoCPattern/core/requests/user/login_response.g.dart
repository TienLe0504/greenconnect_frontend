// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    LoginResponse(
      code: (json['code'] as num).toInt(),
      message: json['message'] as String,
      data: LoginData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LoginResponseToJson(LoginResponse instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'data': instance.data,
    };

LoginData _$LoginDataFromJson(Map<String, dynamic> json) => LoginData(
      userId: json['userId'] as String,
      accessToken: json['accessToken'] as String,
      accessTokenExpiresIn: (json['accessTokenExpiresIn'] as num).toInt(),
      refreshToken: json['refreshToken'] as String,
      refreshTokenExpiresIn: (json['refreshTokenExpiresIn'] as num).toInt(),
      tokenType: json['tokenType'] as String,
      issuedAt: json['issuedAt'] as String,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      addresses: json['addresses'] as List<dynamic>?,
      favorites: json['favorites'] as List<dynamic>?,
    );

Map<String, dynamic> _$LoginDataToJson(LoginData instance) => <String, dynamic>{
      'userId': instance.userId,
      'accessToken': instance.accessToken,
      'accessTokenExpiresIn': instance.accessTokenExpiresIn,
      'refreshToken': instance.refreshToken,
      'refreshTokenExpiresIn': instance.refreshTokenExpiresIn,
      'tokenType': instance.tokenType,
      'issuedAt': instance.issuedAt,
      'user': instance.user,
      'addresses': instance.addresses,
      'favorites': instance.favorites,
    };
