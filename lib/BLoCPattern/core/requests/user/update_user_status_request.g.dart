// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_user_status_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateUserStatusRequest _$UpdateUserStatusRequestFromJson(
        Map<String, dynamic> json) =>
    UpdateUserStatusRequest(
      status: json['status'] as String,
      reason: json['reason'] as String?,
    );

Map<String, dynamic> _$UpdateUserStatusRequestToJson(
        UpdateUserStatusRequest instance) =>
    <String, dynamic>{
      'status': instance.status,
      'reason': instance.reason,
    };
