// lib/features/13_account/Profile/services/avatar_picker_service.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Service để xử lý việc chọn và chỉnh sửa ảnh đại diện
class AvatarPickerService {
  final ImagePicker _picker = ImagePicker();

  /// Hiển thị dialog popup cho phép user chọn nguồn ảnh (Camera hoặc Thư viện)
  /// Trả về XFile thay vì File để tương thích với Flutter Web
  Future<XFile?> showImageSourceSelector(BuildContext context) async {
    // Hiển thị dialog để user chọn nguồn; dialog chỉ trả về lựa chọn dưới dạng string
    final String? choice = await showDialog<String?>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header với title và nút X
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Chọn ảnh đại diện',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      // Nút X để đóng
                      IconButton(
                        onPressed: () => Navigator.pop(context, null),
                        icon: const Icon(Icons.close, size: 24),
                        color: Colors.grey.shade600,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        splashRadius: 20,
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                // Camera option -> đóng dialog và trả về token 'camera'
                _buildOption(
                  context: context,
                  icon: Icons.camera_alt,
                  iconColor: const Color(0xFF5B73C4),
                  title: 'Chụp ảnh',
                  subtitle: 'Sử dụng camera để chụp ảnh mới',
                  onTap: () => Navigator.pop(context, 'camera'),
                ),

                const Divider(height: 1),

                // Gallery option -> đóng dialog và trả về token 'gallery'
                _buildOption(
                  context: context,
                  icon: Icons.photo_library,
                  iconColor: Colors.green.shade600,
                  title: 'Chọn từ thư viện',
                  subtitle: 'Chọn ảnh có sẵn từ thư viện',
                  onTap: () => Navigator.pop(context, 'gallery'),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );

    // Sau khi dialog đóng, gọi picker tương ứng. Nếu camera thất bại/không có camera, pickImageFromCamera
    // đã fallback vào gallery.
    if (choice == 'camera') {
      return await pickImageFromCamera();
    }
    if (choice == 'gallery') {
      return await pickImageFromGallery();
    }
    return null;
  }

  /// Widget cho mỗi option trong dialog
  Widget _buildOption({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            // Icon với background
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 24, color: iconColor),
            ),

            const SizedBox(width: 16),

            // Title + Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ),
            ),

            // Arrow icon
            Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20),
          ],
        ),
      ),
    );
  }

  /// Chọn ảnh từ camera
  Future<XFile?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        return image;
      }

      // Nếu camera trả về null (user huỷ hoặc camera không khả dụng), thử gallery
      return await pickImageFromGallery();
    } catch (e) {
      debugPrint(
        'Error picking image from camera, falling back to gallery: $e',
      );
      return await pickImageFromGallery();
    }
  }

  /// Chọn ảnh từ thư viện
  Future<XFile?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        return image;
      }
      return null;
    } catch (e) {
      debugPrint('Error picking image from gallery: $e');
      return null;
    }
  }

  /// Hiển thị dialog xác nhận trước khi xóa ảnh
  Future<bool> showDeleteConfirmation(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Xóa ảnh đại diện'),
              content: const Text(
                'Bạn có chắc chắn muốn xóa ảnh đại diện hiện tại không?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Hủy'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('Xóa'),
                ),
              ],
            );
          },
        ) ??
        false;
  }
}
