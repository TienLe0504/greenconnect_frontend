import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../cubit/user_profile_cubit.dart';
import '../cubit/user_profile_state.dart';
import 'package:green_connect/BLoCPattern/core/widgets/cached_image_widget.dart';

/// ✅ UPDATED: Widget avatar dùng CachedImageWidget và load từ Cloudinary
///
/// Widget avatar tập trung, tự động lắng nghe UserProfileCubit
/// Sử dụng ở mọi nơi cần hiển thị avatar: header, popup, profile, etc.
///
/// Flow:
/// 1. Listen UserProfileCubit
/// 2. Priority: Local XFile preview → Cloudinary URL → Initials
/// 3. Dùng CachedImageWidget cho URL từ server
class UserAvatarWidget extends StatelessWidget {
  final double radius;
  final bool showOnlineIndicator;
  final VoidCallback? onTap;

  const UserAvatarWidget({
    Key? key,
    this.radius = 36,
    this.showOnlineIndicator = false,
    this.onTap,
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
        XFile? localFile;
        String? cloudinaryUrl;

        if (state is UserProfileLoaded) {
          initials = _getInitials(state.user.fullName);
          localFile = state.localAvatarFile;
          cloudinaryUrl = state.user.avatarUrl;

          // ✅ Priority: Local preview → Cloudinary URL → Initials
          if (localFile != null) {
            // 1️⃣ Local file preview (đang upload hoặc vừa chọn)
            avatarContent = ClipOval(
              child: FutureBuilder<List<int>>(
                future: localFile.readAsBytes(),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return Image.memory(
                      Uint8List.fromList(snapshot.data!),
                      width: radius * 2,
                      height: radius * 2,
                      fit: BoxFit.cover,
                    );
                  }
                  return _buildInitialsAvatar(initials);
                },
              ),
            );
          } else if (cloudinaryUrl != null && cloudinaryUrl.isNotEmpty) {
            // 2️⃣ Cloudinary URL (from server) - Dùng CachedImageWidget
            avatarContent = ClipOval(
              child: CachedImageWidget(
                imageUrl: cloudinaryUrl,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                placeholder: _buildInitialsAvatar(initials),
                errorWidget: _buildInitialsAvatar(initials),
              ),
            );
          } else {
            // 3️⃣ Initials fallback
            avatarContent = _buildInitialsAvatar(initials);
          }
        } else if (state is UserProfileUploading) {
          // Show upload progress với local file preview
          initials = _getInitials(state.user.fullName);
          final uploadingFile = state.avatarFile;

          avatarContent = Stack(
            alignment: Alignment.center,
            children: [
              // Hiện local file preview thay vì initials
              ClipOval(
                child: FutureBuilder<List<int>>(
                  future: uploadingFile.readAsBytes(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return Image.memory(
                        Uint8List.fromList(snapshot.data!),
                        width: radius * 2,
                        height: radius * 2,
                        fit: BoxFit.cover,
                      );
                    }
                    return _buildInitialsAvatar(initials);
                  },
                ),
              ),
              // Loading overlay
              Container(
                width: radius * 2,
                height: radius * 2,
                decoration: BoxDecoration(
                  color: Colors.black38,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            ],
          );
        } else {
          // Loading hoặc chưa có state
          avatarContent = _buildInitialsAvatar(initials);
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
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Color.fromARGB(255, 21, 255, 0),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      'G',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: radius * 0.2,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Montserrat',
                      ),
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

  /// Helper: Build initials avatar
  Widget _buildInitialsAvatar(String initials) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFF5B73C4),
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.8,
          fontWeight: FontWeight.w600,
          fontFamily: 'Montserrat',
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
