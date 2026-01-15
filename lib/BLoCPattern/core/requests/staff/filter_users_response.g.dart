// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_users_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FilterUsersResponse _$FilterUsersResponseFromJson(Map<String, dynamic> json) =>
    FilterUsersResponse(
      users: (json['users'] as List<dynamic>)
          .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalElements: (json['totalElements'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      currentPage: (json['currentPage'] as num).toInt(),
      pageSize: (json['pageSize'] as num).toInt(),
    );

Map<String, dynamic> _$FilterUsersResponseToJson(
        FilterUsersResponse instance) =>
    <String, dynamic>{
      'users': instance.users,
      'totalElements': instance.totalElements,
      'totalPages': instance.totalPages,
      'currentPage': instance.currentPage,
      'pageSize': instance.pageSize,
    };
