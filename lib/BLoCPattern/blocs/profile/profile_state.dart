import 'package:green_connect/BLoCPattern/core/responses/user/user_response.dart';

/// 📊 Profile State - Trạng thái của profile user
abstract class ProfileState {
  const ProfileState();
}

/// ⏳ Profile Initial - Trạng thái ban đầu
class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

/// 🔄 Profile Loading - Đang tải profile
class ProfileLoading extends ProfileState {
  final String? message;

  const ProfileLoading([this.message]);
}

/// ✅ Profile Loaded - Đã tải profile thành công
class ProfileLoaded extends ProfileState {
  final UserResponse profile;
  final bool isFromCache; // true = từ cache, false = từ server

  const ProfileLoaded({required this.profile, this.isFromCache = false});

  /// Copy with
  ProfileLoaded copyWith({UserResponse? profile, bool? isFromCache}) {
    return ProfileLoaded(
      profile: profile ?? this.profile,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}

/// 🔄 Profile Revalidating - Đang revalidate (có cache)
/// State này được dùng khi đã có dữ liệu cache hiển thị,
/// nhưng đang gọi API để lấy dữ liệu mới (SWR pattern)
class ProfileRevalidating extends ProfileState {
  final UserResponse cachedProfile; // Dữ liệu cache đang hiển thị

  const ProfileRevalidating(this.cachedProfile);
}

/// ❌ Profile Error - Lỗi khi tải profile
class ProfileError extends ProfileState {
  final String message;
  final int? errorCode;
  final UserResponse? cachedProfile; // Nếu có cache, vẫn hiển thị

  const ProfileError({
    required this.message,
    this.errorCode,
    this.cachedProfile,
  });

  /// Có cache để hiển thị không?
  bool get hasCachedData => cachedProfile != null;
}
