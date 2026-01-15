// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginRequest _$LoginRequestFromJson(Map<String, dynamic> json) => LoginRequest(
      email: json['email'] as String,
      password: json['password'] as String,
      deviceInfo: json['deviceInfo'] as String,
      fcmToken: json['fcmToken'] as String?,
      deviceType: json['deviceType'] as String?,
    );

Map<String, dynamic> _$LoginRequestToJson(LoginRequest instance) =>
    <String, dynamic>{
      'email': instance.email,
      'password': instance.password,
      'deviceInfo': instance.deviceInfo,
      'fcmToken': instance.fcmToken,
      'deviceType': instance.deviceType,
    };
