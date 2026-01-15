// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vip_customer_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VipCustomerPageResponse _$VipCustomerPageResponseFromJson(
        Map<String, dynamic> json) =>
    VipCustomerPageResponse(
      content: (json['content'] as List<dynamic>)
          .map((e) => VipCustomerData.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalElements: (json['totalElements'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      number: (json['number'] as num).toInt(),
      numberOfElements: (json['numberOfElements'] as num).toInt(),
      first: json['first'] as bool,
      last: json['last'] as bool,
      empty: json['empty'] as bool,
    );

Map<String, dynamic> _$VipCustomerPageResponseToJson(
        VipCustomerPageResponse instance) =>
    <String, dynamic>{
      'content': instance.content.map((e) => e.toJson()).toList(),
      'totalElements': instance.totalElements,
      'totalPages': instance.totalPages,
      'size': instance.size,
      'number': instance.number,
      'numberOfElements': instance.numberOfElements,
      'first': instance.first,
      'last': instance.last,
      'empty': instance.empty,
    };

VipCustomerData _$VipCustomerDataFromJson(Map<String, dynamic> json) =>
    VipCustomerData(
      customerId: json['customerId'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      totalSpent: (json['totalSpent'] as num).toDouble(),
      orderCount: (json['orderCount'] as num).toInt(),
      averageRating: (json['averageRating'] as num).toDouble(),
    );

Map<String, dynamic> _$VipCustomerDataToJson(VipCustomerData instance) =>
    <String, dynamic>{
      'customerId': instance.customerId,
      'name': instance.name,
      'email': instance.email,
      'totalSpent': instance.totalSpent,
      'orderCount': instance.orderCount,
      'averageRating': instance.averageRating,
    };
