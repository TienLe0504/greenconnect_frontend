// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LogoutRequest _$LogoutRequestFromJson(Map<String, dynamic> json) =>
    LogoutRequest(
      refreshToken: json['refreshToken'] as String,
      deviceInfo: json['deviceInfo'] as String?,
      fcmToken: json['fcmToken'] as String?,
    );

Map<String, dynamic> _$LogoutRequestToJson(LogoutRequest instance) =>
    <String, dynamic>{
      'refreshToken': instance.refreshToken,
      'deviceInfo': instance.deviceInfo,
      'fcmToken': instance.fcmToken,
    };
