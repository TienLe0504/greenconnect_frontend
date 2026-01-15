// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_users_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FilterUsersRequest _$FilterUsersRequestFromJson(Map<String, dynamic> json) =>
    FilterUsersRequest(
      searchField: json['searchField'] as String?,
      status: json['status'] as String?,
      roles:
          (json['roles'] as List<dynamic>?)?.map((e) => e as String).toList(),
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      pageNumber: (json['pageNumber'] as num?)?.toInt() ?? 0,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? 2,
      sortBy: json['sortBy'] as String? ?? 'createdAt',
      sortDirection: json['sortDirection'] as String? ?? 'DESC',
    );

Map<String, dynamic> _$FilterUsersRequestToJson(FilterUsersRequest instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('searchField', instance.searchField);
  writeNotNull('status', instance.status);
  writeNotNull('roles', instance.roles);
  writeNotNull('startDate', instance.startDate);
  writeNotNull('endDate', instance.endDate);
  val['pageNumber'] = instance.pageNumber;
  val['pageSize'] = instance.pageSize;
  val['sortBy'] = instance.sortBy;
  val['sortDirection'] = instance.sortDirection;
  return val;
}
