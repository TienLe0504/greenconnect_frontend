// class User {
//   final String id;
//   final String email;
//   final String fullName;
//   final String? phoneNumber;
//   final String? avatarUrl;
//   final String provider; // e.g. 'LOCAL', 'GOOGLE'
//   final String? preferredPaymentMethod; // COD, VNPAY, MOMO, VIETQR
//   final List<dynamic>? addresses; // ✅ Cache danh sách địa chỉ

//   User({
//     required this.id,
//     required this.email,
//     required this.fullName,
//     this.phoneNumber,
//     this.avatarUrl,
//     this.provider = 'LOCAL',
//     this.preferredPaymentMethod,
//     this.addresses,
//   });

//   User copyWith({
//     String? id,
//     String? email,
//     String? fullName,
//     String? phoneNumber,
//     String? avatarUrl,
//     String? provider,
//     String? preferredPaymentMethod,
//     List<dynamic>? addresses,
//   }) {
//     return User(
//       id: id ?? this.id,
//       email: email ?? this.email,
//       fullName: fullName ?? this.fullName,
//       phoneNumber: phoneNumber ?? this.phoneNumber,
//       avatarUrl: avatarUrl ?? this.avatarUrl,
//       provider: provider ?? this.provider,
//       preferredPaymentMethod:
//           preferredPaymentMethod ?? this.preferredPaymentMethod,
//       addresses: addresses ?? this.addresses,
//     );
//   }

//   Map<String, dynamic> toJson() => {
//     'id': id,
//     'email': email,
//     'fullName': fullName,
//     'phoneNumber': phoneNumber,
//     'avatarUrl': avatarUrl,
//     'provider': provider,
//     'preferredPaymentMethod': preferredPaymentMethod,
//   };

//   factory User.fromJson(Map<String, dynamic> json) => User(
//     id: json['id'] as String,
//     email: json['email'] as String,
//     fullName: json['fullName'] as String,
//     phoneNumber: json['phoneNumber'] as String?,
//     avatarUrl: json['avatarUrl'] as String?,
//     provider: json['provider'] as String? ?? 'LOCAL',
//     preferredPaymentMethod: json['preferredPaymentMethod'] as String?,
//   );
// }
