import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/repositories/profile/profile_repository.dart';
import 'package:green_connect/BLoCPattern/core/services/logger_service.dart';
import 'profile_state.dart';

/// 👤 Profile Cubit - Quản lý state của profile user
///
/// Sử dụng cơ chế SWR (Stale-While-Revalidate):
/// - Hiển thị cache ngay lập tức
/// - Gọi API để cập nhật dữ liệu mới
/// - Tự động refresh UI nếu có thay đổi
class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository _repository;
  final LoggerService _logger = LoggerService();

  ProfileCubit({required ProfileRepository repository})
    : _repository = repository,
      super(const ProfileInitial());

  /// 👤 Lấy profile user theo email với SWR pattern
  ///
  /// Flow:
  /// 1. Emit ProfileLoading
  /// 2. Lấy cache (nếu có) -> Emit ProfileLoaded(isFromCache: true)
  /// 3. Gọi API server -> Emit ProfileLoaded(isFromCache: false)
  /// 4. Nếu lỗi -> Emit ProfileError (với cache nếu có)
  Future<void> getProfileByEmail(String email) async {
    try {
      _logger.info('👤 [ProfileCubit] Lấy profile cho: $email', 'PROFILE');

      // 1. Emit loading state
      emit(const ProfileLoading('Đang tải thông tin người dùng...'));

      // 2. Lấy cache trước (STALE)
      final cachedProfile = await _repository.getCachedProfile();

      if (cachedProfile != null &&
          cachedProfile.email.toLowerCase() == email.toLowerCase()) {
        _logger.success('✅ [SWR-Stale] Hiển thị cache ngay lập tức', 'PROFILE');
        emit(ProfileLoaded(profile: cachedProfile, isFromCache: true));

        // Chuyển sang state revalidating
        emit(ProfileRevalidating(cachedProfile));
      }

      // 3. Gọi API để lấy dữ liệu mới (REVALIDATE)
      final serverProfile = await _repository.getProfileByEmail(email);

      // 4. Emit profile từ server
      _logger.success('✅ [SWR-Revalidate] Cập nhật từ server', 'PROFILE');
      emit(ProfileLoaded(profile: serverProfile, isFromCache: false));
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [ProfileCubit] Lỗi khi lấy profile',
        e,
        stackTrace,
        'PROFILE',
      );

      // Nếu có cache, vẫn hiển thị kèm thông báo lỗi
      final cachedProfile = await _repository.getCachedProfile();
      if (cachedProfile != null &&
          cachedProfile.email.toLowerCase() == email.toLowerCase()) {
        _logger.warning('⚠️ Lỗi API, hiển thị cache', 'PROFILE');
        emit(
          ProfileError(
            message: 'Không thể cập nhật dữ liệu mới. Hiển thị dữ liệu cũ.',
            cachedProfile: cachedProfile,
          ),
        );
      } else {
        emit(
          ProfileError(
            message: 'Không thể tải thông tin người dùng: ${e.toString()}',
          ),
        );
      }
    }
  }

  /// 🔄 Force refresh profile (bỏ qua cache)
  Future<void> refreshProfile(String email) async {
    try {
      _logger.info('🔄 [ProfileCubit] Force refresh profile', 'PROFILE');

      emit(const ProfileLoading('Đang làm mới thông tin...'));

      final profile = await _repository.refreshProfile(email);

      emit(ProfileLoaded(profile: profile, isFromCache: false));
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [ProfileCubit] Lỗi khi refresh profile',
        e,
        stackTrace,
        'PROFILE',
      );

      emit(
        ProfileError(message: 'Không thể làm mới thông tin: ${e.toString()}'),
      );
    }
  }

  /// 📥 Lấy profile từ cache (không gọi API)
  Future<void> getCachedProfile() async {
    try {
      _logger.info('📥 [ProfileCubit] Lấy profile từ cache', 'PROFILE');

      final cachedProfile = await _repository.getCachedProfile();

      if (cachedProfile != null) {
        emit(ProfileLoaded(profile: cachedProfile, isFromCache: true));
      } else {
        emit(const ProfileError(message: 'Không có dữ liệu cache'));
      }
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [ProfileCubit] Lỗi khi lấy cache',
        e,
        stackTrace,
        'PROFILE',
      );
      emit(ProfileError(message: 'Lỗi khi lấy cache: ${e.toString()}'));
    }
  }

  /// 🗑️ Xóa profile cache
  Future<void> clearProfile() async {
    try {
      _logger.info('🗑️ [ProfileCubit] Xóa profile', 'PROFILE');

      await _repository.clearProfileCache();
      emit(const ProfileInitial());
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [ProfileCubit] Lỗi khi xóa profile',
        e,
        stackTrace,
        'PROFILE',
      );
    }
  }

  /// 🔄 Reset về trạng thái ban đầu
  void reset() {
    emit(const ProfileInitial());
  }

  /// 📝 Cập nhật profile user
  ///
  /// Flow:
  /// 1. Emit ProfileLoading
  /// 2. Gọi API updateProfile qua repository
  /// 3. Emit ProfileLoaded với dữ liệu mới
  /// 4. Return updatedProfile để caller có thể sync với AuthCubit
  ///
  /// [userId] ID của user cần cập nhật
  /// [fullName] Họ tên mới (optional)
  /// [phoneNumber] Số điện thoại mới (optional)
  /// [avatarUrl] URL avatar mới (optional)
  Future<void> updateProfile({
    required String userId,
    String? fullName,
    String? phoneNumber,
    String? avatarUrl,
  }) async {
    try {
      _logger.info('📝 [ProfileCubit] Cập nhật profile', 'PROFILE');

      // 1️⃣ Emit loading state
      emit(const ProfileLoading('Đang cập nhật thông tin...'));

      // 2️⃣ Gọi API cập nhật
      final updatedProfile = await _repository.updateProfile(
        userId: userId,
        fullName: fullName,
        phoneNumber: phoneNumber,
        avatarUrl: avatarUrl,
      );

      // 3️⃣ Emit success state
      _logger.success('✅ Cập nhật profile thành công', 'PROFILE');
      emit(ProfileLoaded(profile: updatedProfile, isFromCache: false));

      // Note: Caller phải tự sync với AuthCubit
      // vì ProfileCubit không có dependency với AuthCubit
    } catch (e, stackTrace) {
      _logger.error(
        '❌ [ProfileCubit] Lỗi khi cập nhật profile',
        e,
        stackTrace,
        'PROFILE',
      );

      // Nếu có cache, vẫn hiển thị kèm thông báo lỗi
      final cachedProfile = await _repository.getCachedProfile();
      if (cachedProfile != null) {
        emit(
          ProfileError(
            message: 'Không thể cập nhật thông tin. Vui lòng thử lại.',
            cachedProfile: cachedProfile,
          ),
        );
      } else {
        emit(
          ProfileError(
            message: 'Không thể cập nhật thông tin: ${e.toString()}',
          ),
        );
      }
    }
  }
}
