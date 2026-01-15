// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_user_status_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateUserStatusResponse _$UpdateUserStatusResponseFromJson(
        Map<String, dynamic> json) =>
    UpdateUserStatusResponse(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      previousStatus: json['previousStatus'] as String,
      newStatus: json['newStatus'] as String,
      reason: json['reason'] as String?,
      updatedAt: json['updatedAt'] as String,
      updatedBy: json['updatedBy'] as String,
    );

Map<String, dynamic> _$UpdateUserStatusResponseToJson(
        UpdateUserStatusResponse instance) =>
    <String, dynamic>{
      'user': instance.user,
      'previousStatus': instance.previousStatus,
      'newStatus': instance.newStatus,
      'reason': instance.reason,
      'updatedAt': instance.updatedAt,
      'updatedBy': instance.updatedBy,
    };
