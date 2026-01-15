// import 'dart:async';
// import 'package:uuid/uuid.dart';
// import 'package:green_connect/domain/entities/user.dart';
// import 'package:green_connect/domain/repositories/auth_repository.dart';

// /// Simple in-memory implementation for development and testing.
// class AuthRepositoryImpl implements AuthRepository {
//   final Map<String, Map<String, String>> _users =
//       {}; // email -> {id, passwordHash, fullName}
//   final _uuid = const Uuid();

//   AuthRepositoryImpl() {
//     // seed a demo user: demo@green.com / password: demo123
//     final id = _uuid.v4();
//     _users['demo@green.com'] = {
//       'id': id,
//       'password': 'demo123',
//       'fullName': 'Demo User',
//     };
//   }

//   @override
//   Future<User> loginWithEmail(String email, String password) async {
//     await Future<void>.delayed(const Duration(milliseconds: 400));
//     final record = _users[email.toLowerCase()];
//     if (record == null) throw Exception('User not found');
//     if (record['password'] != password) throw Exception('Invalid credentials');
//     return User(
//       id: record['id']!,
//       email: email,
//       fullName: record['fullName']!,
//       provider: 'LOCAL',
//     );
//   }

//   @override
//   Future<User> registerWithEmail(String email, String password) async {
//     await Future<void>.delayed(const Duration(milliseconds: 500));
//     final lower = email.toLowerCase();
//     if (_users.containsKey(lower)) throw Exception('Email already exists');
//     final id = _uuid.v4();
//     _users[lower] = {
//       'id': id,
//       'password': password,
//       'fullName': email.split('@').first,
//     };
//     return User(
//       id: id,
//       email: email,
//       fullName: email.split('@').first,
//       provider: 'LOCAL',
//     );
//   }

//   @override
//   Future<User> loginWithGoogle() async {
//     await Future<void>.delayed(const Duration(milliseconds: 600));
//     // In a real impl, this would use google_sign_in to get user info.
//     final id = _uuid.v4();
//     final email = 'google_user@example.com';
//     _users[email] = {'id': id, 'password': '', 'fullName': 'Google User'};
//     return User(
//       id: id,
//       email: email,
//       fullName: 'Google User',
//       provider: 'GOOGLE',
//     );
//   }
// }
