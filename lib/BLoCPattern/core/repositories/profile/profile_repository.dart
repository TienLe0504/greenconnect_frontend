import 'package:green_connect/BLoCPattern/core/responses/user/user_response.dart';

/// 📦 Profile Repository Interface
/// Định nghĩa các phương thức xử lý profile
abstract class ProfileRepository {
  /// 👤 Lấy profile user theo email
  ///
  /// Cơ chế SWR (Stale-While-Revalidate):
  /// 1. Trả về cache ngay lập tức (stale data)
  /// 2. Gọi API server để lấy dữ liệu mới (revalidate)
  /// 3. So sánh và cập nhật cache nếu có thay đổi
  Future<UserResponse> getProfileByEmail(
    String email, {
    bool forceRefresh = false,
  });

  /// 📥 Lấy profile từ cache
  Future<UserResponse?> getCachedProfile();

  /// 🗑️ Xóa profile cache
  Future<void> clearProfileCache();

  /// 🔄 Refresh profile (force reload từ server)
  Future<UserResponse> refreshProfile(String email);

  /// 📝 Cập nhật profile user
  ///
  /// [userId] ID của user cần cập nhật
  /// [fullName] Họ tên mới (optional)
  /// [phoneNumber] Số điện thoại mới (optional)
  /// [avatarUrl] URL avatar mới (optional)
  ///
  /// Returns: UserResponse sau khi cập nhật
  Future<UserResponse> updateProfile({
    required String userId,
    String? fullName,
    String? phoneNumber,
    String? avatarUrl,
  });
}
