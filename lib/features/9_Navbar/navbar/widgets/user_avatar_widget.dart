// lib/features/9_Navbar/navbar/widgets/user_avatar_widget.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Widget chung để hiển thị avatar của user
/// Tự động xử lý XFile local, URL từ server, hoặc ảnh mặc định
class UserAvatarWidget extends StatefulWidget {
  final dynamic avatarSource; // XFile hoặc String URL
  final double size;

  const UserAvatarWidget({
    super.key,
    required this.avatarSource,
    this.size = 24,
  });

  @override
  State<UserAvatarWidget> createState() => _UserAvatarWidgetState();
}

class _UserAvatarWidgetState extends State<UserAvatarWidget> {
  Uint8List? _cachedBytes;
  String? _cachedPath;

  @override
  void didUpdateWidget(UserAvatarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Nếu avatarSource thay đổi, reset cache
    if (widget.avatarSource != oldWidget.avatarSource) {
      _cachedBytes = null;
      _cachedPath = null;
      _loadImageIfNeeded();
    }
  }

  @override
  void initState() {
    super.initState();
    _loadImageIfNeeded();
  }

  void _loadImageIfNeeded() {
    if (widget.avatarSource is XFile) {
      final xfile = widget.avatarSource as XFile;
      // Chỉ load nếu path khác cache hiện tại
      if (_cachedPath != xfile.path) {
        xfile.readAsBytes().then((bytes) {
          if (mounted) {
            setState(() {
              _cachedBytes = bytes;
              _cachedPath = xfile.path;
            });
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: _buildAvatarImage(),
      ),
    );
  }

  /// Xây dựng widget hiển thị avatar
  /// Ưu tiên: Local XFile > Network URL > Default Asset
  Widget _buildAvatarImage() {
    // Ưu tiên 1: XFile local (ảnh vừa chọn từ máy)
    if (widget.avatarSource is XFile) {
      // Nếu đã có cache, hiển thị ngay lập tức (không có skeleton)
      if (_cachedBytes != null) {
        return Image.memory(
          _cachedBytes!,
          fit: BoxFit.cover,
          width: widget.size,
          height: widget.size,
          gaplessPlayback: true, // Ngăn flash khi rebuild
        );
      }
      // Trường hợp đang load lần đầu, hiển thị ảnh mặc định thay vì skeleton
      return Image.asset(
        'lib/Image/default_avatar.png',
        fit: BoxFit.cover,
        width: widget.size,
        height: widget.size,
      );
    }

    // Ưu tiên 2: URL từ server (sau khi upload)
    if (widget.avatarSource is String && widget.avatarSource.isNotEmpty) {
      return Image.network(
        widget.avatarSource,
        fit: BoxFit.cover,
        width: widget.size,
        height: widget.size,
        gaplessPlayback: true, // ✅ Ngăn flash khi rebuild
        // ✅ XÓA loadingBuilder - Không hiển thị skeleton spinner
        // Hiển thị trắng trong lúc load tốt hơn spinner (nhanh hơn)
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(
            'lib/Image/default_avatar.png',
            fit: BoxFit.cover,
            width: widget.size,
            height: widget.size,
          );
        },
      );
    }

    // Ưu tiên 3: Ảnh mặc định
    return Image.asset(
      'lib/Image/default_avatar.png',
      fit: BoxFit.cover,
      width: widget.size,
      height: widget.size,
    );
  }
}
