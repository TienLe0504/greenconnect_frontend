import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'auth_state.dart';
import 'package:green_connect/domain/repositories/auth_repository.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';
import 'package:green_connect/features/22_chat_with_ai/cubit/ai_chat_cubit.dart';
import 'package:green_connect/features/22_chat_with_ai/popup_chat_ai.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;

  AuthCubit(this._authRepository) : super(AuthInitial());

  Future<void> loginWithEmail(String email, String password) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.loginWithEmail(email, password);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> registerWithEmail(String email, String password) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.registerWithEmail(email, password);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> loginWithGoogle() async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.loginWithGoogle();
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  /// Update user info (for profile changes like avatar, name, etc.)
  void updateUser(UserModel updatedUser) {
    if (state is AuthAuthenticated) {
      emit(AuthAuthenticated(updatedUser));
    }
  }

  /// Update avatar URL
  void updateAvatarUrl(String avatarUrl) {
    if (state is AuthAuthenticated) {
      final currentUser = (state as AuthAuthenticated).user;
      final updatedUser = currentUser.copyWith(avatarUrl: avatarUrl);
      emit(AuthAuthenticated(updatedUser));
    }
  }

  /// ✅ Update addresses cache
  void updateAddresses(List<dynamic> addresses) {
    if (state is AuthAuthenticated) {
      final currentUser = (state as AuthAuthenticated).user;
      final updatedUser = currentUser.copyWith(addresses: addresses);
      emit(AuthAuthenticated(updatedUser));
      print('✅ [AuthCubit] Addresses cache updated: ${addresses.length} items');
    }
  }

  /// 🚪 Logout - Đăng xuất
  Future<void> logout() async {
    emit(AuthLoading());
    try {
      // TODO: Gọi API logout từ repository nếu cần
      // await _authRepository.logout();

      // Clear AI Chat cache
      getGlobalAiChatCubit().clearCache();

      // Xóa trạng thái đăng nhập
      emit(AuthInitial());
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }
}
