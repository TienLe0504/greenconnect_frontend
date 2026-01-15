// lib/core/widgets/unified_user_avatar_widget.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/core/widgets/cached_image_widget.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_state.dart';

/// 🎯 Unified User Avatar Widget
///
/// Features:
/// - Listen to UserProfileCubit for real-time updates
/// - Use CachedImageWidget for image caching and performance
/// - Support XFile preview (local file before upload)
/// - Fallback to initials if no avatar
/// - Customizable size, border, online indicator
///
/// Use this widget everywhere: headers, profile, popups, etc.
class UnifiedUserAvatarWidget extends StatelessWidget {
  final double radius;
  final bool showOnlineIndicator;
  final VoidCallback? onTap;
  final Color? borderColor;
  final double borderWidth;

  const UnifiedUserAvatarWidget({
    Key? key,
    this.radius = 36,
    this.showOnlineIndicator = false,
    this.onTap,
    this.borderColor,
    this.borderWidth = 1.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserProfileCubit, UserProfileState>(
      // ✅ CHỈ REBUILD KHI AVATAR THAY ĐỔI (localFile hoặc avatarUrl)
      buildWhen: (previous, current) {
        // Luôn rebuild nếu chuyển từ non-loaded sang loaded hoặc uploading
        if (previous is! UserProfileLoaded &&
            (current is UserProfileLoaded || current is UserProfileUploading)) {
          return true;
        }
        // Rebuild khi đang upload (hiện loading indicator)
        if (current is UserProfileUploading) {
          return true;
        }
        // Chỉ rebuild khi avatar thay đổi
        if (previous is UserProfileLoaded && current is UserProfileLoaded) {
          return previous.user.avatarUrl != current.user.avatarUrl ||
              previous.localAvatarFile?.path != current.localAvatarFile?.path;
        }
        if (previous is UserProfileUploading && current is UserProfileLoaded) {
          return true; // Upload xong → rebuild để hiện ảnh mới
        }
        return false;
      },
      builder: (context, state) {
        Widget avatarContent;
        String initials = 'T';

        if (state is UserProfileLoaded) {
          final user = state.user;
          final localFile = state.localAvatarFile;
          initials = _getInitials(user.fullName);

          // ✅ Ưu tiên 1: Local file preview (XFile - đang upload hoặc chưa upload)
          if (localFile != null) {
            avatarContent = FutureBuilder<List<int>>(
              future: localFile.readAsBytes(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data != null) {
                  return Container(
                    width: radius * 2,
                    height: radius * 2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: borderColor ?? Colors.grey.shade300,
                        width: borderWidth,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.memory(
                        Uint8List.fromList(snapshot.data!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                }

                // Loading local file
                return _buildLoadingAvatar();
              },
            );
          }
          // ✅ Ưu tiên 2: Server URL (từ Cloudinary) - Dùng CachedImageWidget
          else if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
            avatarContent = Container(
              width: radius * 2,
              height: radius * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: borderColor ?? Colors.grey.shade300,
                  width: borderWidth,
                ),
              ),
              child: ClipOval(
                child: CachedImageWidget(
                  imageUrl: user.avatarUrl!,
                  width: radius * 2,
                  height: radius * 2,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(radius),
                  placeholder: _buildLoadingAvatar(),
                  errorWidget: _buildInitialsAvatar(initials),
                ),
              ),
            );
          }
          // ✅ Ưu tiên 3: Initials (không có ảnh)
          else {
            avatarContent = _buildInitialsAvatar(initials);
          }
        } else if (state is UserProfileUploading) {
          // Đang upload: hiển thị local file preview với loading overlay
          initials = _getInitials(state.user.fullName);
          final uploadingFile = state.avatarFile;

          avatarContent = Stack(
            children: [
              // Hiện local file preview thay vì initials
              FutureBuilder<List<int>>(
                future: uploadingFile.readAsBytes(),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data != null) {
                    return Container(
                      width: radius * 2,
                      height: radius * 2,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: borderColor ?? Colors.grey.shade300,
                          width: borderWidth,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.memory(
                          Uint8List.fromList(snapshot.data!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  }
                  // Fallback to initials while loading local file
                  return _buildInitialsAvatar(initials);
                },
              ),
              // Loading overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          );
        } else {
          // Loading or initial state
          avatarContent = _buildLoadingAvatar();
        }

        final avatar = Stack(
          children: [
            avatarContent,
            if (showOnlineIndicator)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300, width: 0.5),
                  ),
                  child: Container(
                    width: radius * 0.3,
                    height: radius * 0.3,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4CAF50),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        );

        if (onTap != null) {
          return InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(radius),
            child: avatar,
          );
        }

        return avatar;
      },
    );
  }

  Widget _buildLoadingAvatar() {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor ?? Colors.grey.shade300,
          width: borderWidth,
        ),
      ),
      child: Center(
        child: SizedBox(
          width: radius * 0.6,
          height: radius * 0.6,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade400),
          ),
        ),
      ),
    );
  }

  Widget _buildInitialsAvatar(String initials) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: const Color(0xFF5B73C4),
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor ?? Colors.grey.shade300,
          width: borderWidth,
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: radius * 0.8,
            fontWeight: FontWeight.w600,
            fontFamily: 'Montserrat',
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'T';
    final parts = name.trim().split(' ');
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return parts[0][0].toUpperCase() + parts.last[0].toUpperCase();
  }
}
