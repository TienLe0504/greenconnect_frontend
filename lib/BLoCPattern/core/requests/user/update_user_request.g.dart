// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_user_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateUserRequest _$UpdateUserRequestFromJson(Map<String, dynamic> json) =>
    UpdateUserRequest(
      fullName: json['fullName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      oldPassword: json['oldPassword'] as String?,
      password: json['password'] as String?,
      nameAccountBank: json['nameAccountBank'] as String?,
      nameBank: json['nameBank'] as String?,
      accountNumberBank: json['accountNumberBank'] as String?,
      nameBankCode: json['nameBankCode'] as String?,
      preferredPaymentMethod: json['preferredPaymentMethod'] as String?,
      roles:
          (json['roles'] as List<dynamic>?)?.map((e) => e as String).toList(),
      loyaltyPoints: (json['loyaltyPoints'] as num?)?.toInt(),
      status: json['status'] as String?,
      totalPaymentAmount: (json['totalPaymentAmount'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$UpdateUserRequestToJson(UpdateUserRequest instance) =>
    <String, dynamic>{
      'fullName': instance.fullName,
      'phoneNumber': instance.phoneNumber,
      'avatarUrl': instance.avatarUrl,
      'oldPassword': instance.oldPassword,
      'password': instance.password,
      'nameAccountBank': instance.nameAccountBank,
      'nameBank': instance.nameBank,
      'accountNumberBank': instance.accountNumberBank,
      'nameBankCode': instance.nameBankCode,
      'preferredPaymentMethod': instance.preferredPaymentMethod,
      'roles': instance.roles,
      'loyaltyPoints': instance.loyaltyPoints,
      'status': instance.status,
      'totalPaymentAmount': instance.totalPaymentAmount,
    };
