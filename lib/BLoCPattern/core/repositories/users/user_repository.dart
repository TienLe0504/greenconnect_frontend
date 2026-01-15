/// 👤 User Repository Interface

abstract class UserRepository {
  // Auth operations
  Future<dynamic> login(String email, String password);
  Future<dynamic> loginWithGoogle();
  Future<dynamic> register(Map<String, dynamic> userData);
  Future<void> logout();

  // User profile
  Future<dynamic> getCurrentUser();
  Future<dynamic> getUserById(String userId);
  Future<dynamic> updateProfile(Map<String, dynamic> data);
  Future<String> uploadAvatar(String filePath);

  // Password management
  Future<void> changePassword(String oldPassword, String newPassword);
  Future<void> resetPassword(String email);

  // OTP
  Future<void> sendOtp(String email);
  Future<bool> verifyOtp(String email, String otpCode);

  // Cache
  Future<void> clearUserCache();
  Future<void> refresh();
}
