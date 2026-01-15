// import 'package:flutter/foundation.dart';
// import 'package:green_connect/domain/entities/user.dart';
// import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';

// /// Mock UserProfileCubit for development/testing
// /// Provides fake user data without needing real API or AuthCubit
// class MockUserProfileCubit extends UserProfileCubit {
//   MockUserProfileCubit() {
//     // Auto-load mock user data
//     _loadMockUser();
//   }

//   void _loadMockUser() {
//     if (kDebugMode) {
//       print('📱 [MockUserProfileCubit] Loading mock user data...');
//     }

//     final mockUser = User(
//       id: 'USR123456',
//       fullName: 'Nguyễn Văn Demo',
//       email: 'demo@greenconnect.com',
//       phoneNumber: '0912345678',
//       avatarUrl: null, // Will use default avatar
//       provider: 'LOCAL',
//     );

//     //loadUserProfile(mockUser);

//     if (kDebugMode) {
//       print('📱 [MockUserProfileCubit] Mock user loaded: ${mockUser.fullName}');
//     }
//   }
// }
