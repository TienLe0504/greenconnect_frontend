// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      provider: json['provider'] as String? ?? 'LOCAL',
      roles: (json['roles'] as List<dynamic>).map((e) => e as String).toList(),
      primaryRole: json['primaryRole'] as String,
      status: json['status'] as String,
      userCode: json['userCode'],
      loyaltyPoints: (json['loyaltyPoints'] as num?)?.toDouble() ?? 0.0,
      totalPaymentAmount: (json['totalPaymentAmount'] as num?)?.toDouble(),
      nameAccountBank: json['nameAccountBank'] as String?,
      nameBank: json['nameBank'] as String?,
      accountNumberBank: json['accountNumberBank'],
      nameBankCode: json['nameBankCode'] as String?,
      preferredPaymentMethod: json['preferredPaymentMethod'] as String?,
      defaultAddress: UserModel._addressFromJson(
          json['defaultAddress'] as Map<String, dynamic>?),
      addresses: json['addresses'] as List<dynamic>?,
      favorites: json['favorites'] as List<dynamic>?,
      secretKey: json['secretKey2FA'] as String?,
      totpEnabled: json['totpEnabled'] as bool? ?? false,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
    );

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'fullName': instance.fullName,
      'phoneNumber': instance.phoneNumber,
      'avatarUrl': instance.avatarUrl,
      'provider': instance.provider,
      'roles': instance.roles,
      'primaryRole': instance.primaryRole,
      'status': instance.status,
      'userCode': instance.userCode,
      'loyaltyPoints': instance.loyaltyPoints,
      'totalPaymentAmount': instance.totalPaymentAmount,
      'nameAccountBank': instance.nameAccountBank,
      'nameBank': instance.nameBank,
      'accountNumberBank': instance.accountNumberBank,
      'nameBankCode': instance.nameBankCode,
      'preferredPaymentMethod': instance.preferredPaymentMethod,
      'defaultAddress': UserModel._addressToJson(instance.defaultAddress),
      'addresses': instance.addresses,
      'favorites': instance.favorites,
      'secretKey2FA': instance.secretKey,
      'totpEnabled': instance.totpEnabled,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };
