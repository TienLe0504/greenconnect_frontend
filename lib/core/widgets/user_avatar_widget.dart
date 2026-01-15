// lib/core/widgets/user_avatar_widget.dart
import 'package:flutter/material.dart';

/// ✅ Widget hiển thị avatar người dùng với fallback cho network URL và Cloudinary
/// Tự động xử lý lỗi và hiển thị icon mặc định nếu không load được
class UserAvatarWidget extends StatelessWidget {
  final String? avatarUrl;
  final double size;
  final Color? borderColor;
  final double borderWidth;

  const UserAvatarWidget({
    Key? key,
    this.avatarUrl,
    this.size = 30.0,
    this.borderColor,
    this.borderWidth = 1.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor ?? Colors.grey.shade300,
          width: borderWidth,
        ),
      ),
      child: _buildAvatarContent(),
    );
  }

  Widget _buildAvatarContent() {
    // Nếu không có URL, hiển thị icon mặc định
    if (avatarUrl == null || avatarUrl!.isEmpty) {
      return _buildDefaultIcon();
    }

    // Kiểm tra xem URL có phải từ Cloudinary không
    final isCloudinary = avatarUrl!.contains('cloudinary.com');

    return ClipOval(
      child: Image.network(
        avatarUrl!,
        width: size - (borderWidth * 2),
        height: size - (borderWidth * 2),
        fit: BoxFit.cover,
        // ✅ Thêm headers nếu là Cloudinary
        headers: isCloudinary ? {'Accept': 'image/*'} : null,
        // ✅ Loading placeholder
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: size * 0.5,
              height: size * 0.5,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        // ✅ Error fallback
        errorBuilder: (context, error, stackTrace) {
          print('❌ [UserAvatar] Failed to load: $avatarUrl');
          print('   Error: $error');
          return _buildDefaultIcon();
        },
      ),
    );
  }

  Widget _buildDefaultIcon() {
    return Icon(Icons.person, size: size * 0.6, color: Colors.grey);
  }
}
