// lib/features/13_account/Profile/widgets/profile_header_card.dart
import 'package:flutter/material.dart';
import 'package:green_connect/core/widgets/unified_user_avatar_widget.dart';

/// ✅ Simplified ProfileHeaderCard - Dùng UnifiedUserAvatarWidget
///
/// Widget này không còn cần:
/// - avatarUrl, avatarFile parameters (get from UserProfileCubit)
/// - _cachedBytes, _cachedPath state (handled by UnifiedUserAvatarWidget)
/// - Image loading logic (handled by CachedImageWidget)
class ProfileHeaderCard extends StatelessWidget {
  final String? displayName;
  final String? userId;
  final String? phoneNumber;
  final String? email;
  final bool isPhoneVerified;
  final bool isEmailVerified;
  final VoidCallback? onEditAvatar;
  final VoidCallback? onEditName;
  final VoidCallback? onVerifyPhone;
  final VoidCallback? onEditEmail;

  const ProfileHeaderCard({
    super.key,
    this.displayName,
    this.userId,
    this.phoneNumber,
    this.email,
    this.isPhoneVerified = false,
    this.isEmailVerified = false,
    this.onEditAvatar,
    this.onEditName,
    this.onVerifyPhone,
    this.onEditEmail,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: RepaintBoundary(
        child: isSmallScreen
            ? Column(
                children: [
                  _buildAvatar(),
                  const SizedBox(height: 24),
                  _buildInfoSection(),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAvatar(),
                  const SizedBox(width: 32),
                  Expanded(child: _buildInfoSection()),
                ],
              ),
      ),
    );
  }

  /// ✅ Avatar widget - Dùng UnifiedUserAvatarWidget (listen UserProfileCubit)
  Widget _buildAvatar() {
    return Stack(
      children: [
        // ✅ Unified avatar widget với CachedImageWidget và UserProfileCubit
        const UnifiedUserAvatarWidget(
          radius: 50,
          borderColor: Colors.grey,
          borderWidth: 2,
        ),

        // Edit button overlay
        Positioned(
          bottom: 0,
          right: 0,
          child: InkWell(
            onTap: onEditAvatar,
            borderRadius: BorderRadius.circular(50),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt,
                size: 16,
                color: Colors.black87,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Column(
      children: [
        _buildInfoRow(
          onTap: onEditName,
          // Đã đổi "Biệt hiệu" -> "Tên"
          leftWidget: const Text('Tên'),
          rightWidget: Text(
            displayName ?? 'Chưa cập nhật',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 20),
        _buildInfoRow(
          leftWidget: const Text('ID'),
          rightWidget: Text(userId ?? 'N/A', overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(height: 20),
        _buildInfoRow(
          onTap: onVerifyPhone,
          leftWidget: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Điện thoại'),
              const SizedBox(width: 8),
              if (!isPhoneVerified)
                _buildStatusBadge(
                  text: 'Chưa kết nối',
                  icon: Icons.cancel,
                  backgroundColor: Colors.red.shade50,
                  textColor: Colors.red.shade700,
                ),
            ],
          ),
          rightWidget: isPhoneVerified
              ? Text(phoneNumber ?? '', overflow: TextOverflow.ellipsis)
              : null,
        ),
        const SizedBox(height: 20),
        _buildInfoRow(
          onTap: onEditEmail,
          leftWidget: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Email'),
              const SizedBox(width: 8),
              if (isEmailVerified)
                _buildStatusBadge(
                  text: 'Đã xác minh',
                  icon: Icons.check_circle,
                  backgroundColor: Colors.green.shade50,
                  textColor: Colors.green.shade700,
                ),
            ],
          ),
          rightWidget: Text(
            _maskEmail(email ?? 'Chưa cập nhật'),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required Widget leftWidget,
    Widget? rightWidget,
    VoidCallback? onTap,
  }) {
    const rightTextStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Colors.black,
      fontFamily: 'Montserrat',
    );

    // ✅ SỬA LỖI TẠI ĐÂY: Chỉnh lại style cho các label
    const leftTextStyle = TextStyle(
      fontSize: 13,
      color: Colors.black, // Đổi thành màu đen
      fontWeight: FontWeight.w700, // Đổi thành in đậm w900
      fontFamily: 'Montserrat',
    );

    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Phần bên trái
          DefaultTextStyle(style: leftTextStyle, child: leftWidget),
          // Phần bên phải, chiếm hết không gian còn lại và đẩy con sang phải
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (rightWidget != null)
                  Flexible(
                    child: DefaultTextStyle(
                      style: rightTextStyle,
                      textAlign: TextAlign.end,
                      child: rightWidget,
                    ),
                  ),
                if (onTap != null) const SizedBox(width: 4),
                if (onTap != null)
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.black87,
                    size: 20,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge({
    required String text,
    required IconData icon,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: textColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: textColor,
              fontWeight: FontWeight.w500,
              fontFamily: 'Montserrat',
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ Mask email for privacy
  String _maskEmail(String email) {
    if (!email.contains('@')) return email;
    final parts = email.split('@');
    final username = parts[0];
    if (username.length <= 2) return email;
    final masked =
        username.substring(0, 1) +
        '*' * (username.length - 2) +
        username.substring(username.length - 1);
    return '$masked@${parts[1]}';
  }
}
