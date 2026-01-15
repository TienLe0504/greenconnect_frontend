import 'package:equatable/equatable.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/user_model.dart';
import 'package:image_picker/image_picker.dart';

/// Base state cho UserProfile
abstract class UserProfileState extends Equatable {
  const UserProfileState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class UserProfileInitial extends UserProfileState {
  const UserProfileInitial();
}

/// Loaded state - chứa user info và avatar file local (nếu có)
class UserProfileLoaded extends UserProfileState {
  final UserModel user;
  final XFile? localAvatarFile; // XFile ảnh local chưa upload (tương thích Web)

  const UserProfileLoaded({required this.user, this.localAvatarFile});

  @override
  List<Object?> get props => [user, localAvatarFile?.path];

  UserProfileLoaded copyWith({
    UserModel? user,
    Object? localAvatarFile = _undefined,
  }) {
    return UserProfileLoaded(
      user: user ?? this.user,
      localAvatarFile: localAvatarFile == _undefined
          ? this.localAvatarFile
          : localAvatarFile as XFile?,
    );
  }

  /// Lấy avatar để hiển thị: ưu tiên local file > server URL > null
  dynamic getAvatarSource() {
    if (localAvatarFile != null) {
      return localAvatarFile; // XFile object
    }
    if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
      return user.avatarUrl; // String URL
    }
    return null;
  }
}

// Sentinel value để distinguish giữa null và không truyền
const Object _undefined = Object();

/// Uploading avatar state
class UserProfileUploading extends UserProfileState {
  final UserModel user;
  final XFile avatarFile;

  const UserProfileUploading(this.user, this.avatarFile);

  @override
  List<Object?> get props => [user, avatarFile.path];
}

/// Upload success state
class UserProfileUploadSuccess extends UserProfileState {
  final UserModel user;
  final XFile avatarFile;

  const UserProfileUploadSuccess(this.user, this.avatarFile);

  @override
  List<Object?> get props => [user, avatarFile.path];
}

/// Upload failure state
class UserProfileUploadFailure extends UserProfileState {
  final UserModel user;
  final XFile avatarFile;
  final String errorMessage;

  const UserProfileUploadFailure(this.user, this.avatarFile, this.errorMessage);

  @override
  List<Object?> get props => [user, avatarFile.path, errorMessage];
}
