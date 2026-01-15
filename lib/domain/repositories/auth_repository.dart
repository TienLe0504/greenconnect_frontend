import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';

abstract class AuthRepository {
  /// Login with email/password. Returns a UserModel on success or throws.
  Future<UserModel> loginWithEmail(String email, String password);

  /// Register with email/password. Returns created UserModel.
  Future<UserModel> registerWithEmail(String email, String password);

  /// Login with Google (or other provider). Returns UserModel.
  Future<UserModel> loginWithGoogle();

  // ============================================
  // 📍 Address Management Methods
  // ============================================

  /// Get danh sách địa chỉ của user
  Future<List<dynamic>> getUserAddresses(String userId);

  /// Tạo địa chỉ mới
  Future<dynamic> createAddress(dynamic addressRequest);

  /// Cập nhật địa chỉ
  Future<dynamic> updateAddress(String addressId, dynamic addressRequest);

  /// Xóa địa chỉ
  Future<void> deleteAddress(String addressId);
}
