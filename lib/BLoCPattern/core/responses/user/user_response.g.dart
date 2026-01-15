// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiResponse<T> _$ApiResponseFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    ApiResponse<T>(
      code: (json['code'] as num).toInt(),
      message: json['message'] as String,
      data: _$nullableGenericFromJson(json['data'], fromJsonT),
    );

Map<String, dynamic> _$ApiResponseToJson<T>(
  ApiResponse<T> instance,
  Object? Function(T value) toJsonT,
) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'data': _$nullableGenericToJson(instance.data, toJsonT),
    };

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) =>
    input == null ? null : fromJson(input);

Object? _$nullableGenericToJson<T>(
  T? input,
  Object? Function(T value) toJson,
) =>
    input == null ? null : toJson(input);

UserResponse _$UserResponseFromJson(Map<String, dynamic> json) => UserResponse(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['fullName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      provider: json['provider'] as String,
      roles: (json['roles'] as List<dynamic>).map((e) => e as String).toList(),
      primaryRole: json['primaryRole'] as String,
      status: json['status'] as String,
      totpEnabled: json['totpEnabled'] as bool?,
      userCode: (json['userCode'] as num?)?.toInt(),
      loyaltyPoints: (json['loyaltyPoints'] as num?)?.toDouble(),
      totalPaymentAmount: (json['totalPaymentAmount'] as num?)?.toDouble(),
      nameAccountBank: json['nameAccountBank'] as String?,
      nameBank: json['nameBank'] as String?,
      accountNumberBank: (json['accountNumberBank'] as num?)?.toInt(),
      nameBankCode: json['nameBankCode'] as String?,
      preferredPaymentMethod: json['preferredPaymentMethod'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$UserResponseToJson(UserResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'fullName': instance.fullName,
      'phoneNumber': instance.phoneNumber,
      'avatarUrl': instance.avatarUrl,
      'provider': instance.provider,
      'roles': instance.roles,
      'primaryRole': instance.primaryRole,
      'status': instance.status,
      'totpEnabled': instance.totpEnabled,
      'userCode': instance.userCode,
      'loyaltyPoints': instance.loyaltyPoints,
      'totalPaymentAmount': instance.totalPaymentAmount,
      'nameAccountBank': instance.nameAccountBank,
      'nameBank': instance.nameBank,
      'accountNumberBank': instance.accountNumberBank,
      'nameBankCode': instance.nameBankCode,
      'preferredPaymentMethod': instance.preferredPaymentMethod,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };
