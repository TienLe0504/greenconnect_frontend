// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_non_customer_users_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetNonCustomerUsersRequest _$GetNonCustomerUsersRequestFromJson(
        Map<String, dynamic> json) =>
    GetNonCustomerUsersRequest(
      pageNumber: (json['pageNumber'] as num?)?.toInt() ?? 0,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 2,
      sort: json['sort'] as String? ?? 'createdAt',
      sortDirection: json['sortDirection'] as String? ?? 'DESC',
    );

Map<String, dynamic> _$GetNonCustomerUsersRequestToJson(
        GetNonCustomerUsersRequest instance) =>
    <String, dynamic>{
      'pageNumber': instance.pageNumber,
      'pageSize': instance.pageSize,
      'sort': instance.sort,
      'sortDirection': instance.sortDirection,
    };
