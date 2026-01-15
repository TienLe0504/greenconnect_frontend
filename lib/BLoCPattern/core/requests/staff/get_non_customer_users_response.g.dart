// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_non_customer_users_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetNonCustomerUsersResponse _$GetNonCustomerUsersResponseFromJson(
        Map<String, dynamic> json) =>
    GetNonCustomerUsersResponse(
      users: (json['users'] as List<dynamic>)
          .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalElements: (json['totalElements'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      currentPage: (json['currentPage'] as num).toInt(),
      pageSize: (json['pageSize'] as num).toInt(),
      isLastPage: json['isLastPage'] as bool,
    );

Map<String, dynamic> _$GetNonCustomerUsersResponseToJson(
        GetNonCustomerUsersResponse instance) =>
    <String, dynamic>{
      'users': instance.users,
      'totalElements': instance.totalElements,
      'totalPages': instance.totalPages,
      'currentPage': instance.currentPage,
      'pageSize': instance.pageSize,
      'isLastPage': instance.isLastPage,
    };
