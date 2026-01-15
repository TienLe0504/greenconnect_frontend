// lib/features/13_account/Profile/widgets/change_password_dialog.dart
import 'package:flutter/material.dart';

/// Dialog để thay đổi mật khẩu
/// Hiển thị 3 TextField: Mật khẩu hiện tại, Mật khẩu mới, Nhập lại mật khẩu mới
class ChangePasswordDialog extends StatefulWidget {
  final Function(String currentPassword, String newPassword) onSave;

  const ChangePasswordDialog({super.key, required this.onSave});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  late TextEditingController _currentPasswordController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;

  bool _isCurrentPasswordVisible = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isSaving = false;
  String? _currentPasswordError;
  String? _newPasswordError;
  String? _confirmPasswordError;

  @override
  void initState() {
    super.initState();
    _currentPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final currentPassword = _currentPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // Clear all error messages
    setState(() {
      _currentPasswordError = null;
      _newPasswordError = null;
      _confirmPasswordError = null;
    });

    // Validate mật khẩu hiện tại
    if (currentPassword.isEmpty) {
      setState(() {
        _currentPasswordError = 'Vui lòng nhập mật khẩu hiện tại';
      });
      return;
    }

    // Validate mật khẩu mới
    if (newPassword.isEmpty) {
      setState(() {
        _newPasswordError = 'Vui lòng nhập mật khẩu mới';
      });
      return;
    }

    // Validate độ dài mật khẩu mới (Backend yêu cầu >= 8 ký tự)
    if (newPassword.length < 8) {
      setState(() {
        _newPasswordError = 'Mật khẩu mới phải có ít nhất 8 ký tự';
      });
      return;
    }

    // Validate mật khẩu mới phải khác mật khẩu cũ
    if (currentPassword == newPassword) {
      setState(() {
        _newPasswordError = 'Mật khẩu mới phải khác mật khẩu hiện tại';
      });
      return;
    }

    // Validate xác nhận mật khẩu
    if (confirmPassword.isEmpty) {
      setState(() {
        _confirmPasswordError = 'Vui lòng nhập lại mật khẩu mới';
      });
      return;
    }

    // Validate mật khẩu mới và xác nhận phải giống nhau
    if (newPassword != confirmPassword) {
      setState(() {
        _confirmPasswordError = 'Mật khẩu mới và xác nhận mật khẩu không khớp';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _currentPasswordError = null;
      _newPasswordError = null;
      _confirmPasswordError = null;
    });

    try {
      // Gọi callback để save
      print('🔒 [ChangePasswordDialog] Calling onSave...');
      await widget.onSave(currentPassword, newPassword);
      print('✅ [ChangePasswordDialog] Password changed successfully');

      if (mounted) {
        // Đóng dialog
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('❌ [ChangePasswordDialog] Error: $e');
      if (mounted) {
        setState(() {
          _isSaving = false;
          // Parse error message để hiển thị đẹp hơn
          String errorMsg = e.toString();
          if (errorMsg.startsWith('Exception: ')) {
            errorMsg = errorMsg.replaceFirst('Exception: ', '');
          }
          // Xử lý các lỗi phổ biến - hiển thị ở trường mật khẩu hiện tại
          if (errorMsg.contains('401') ||
              errorMsg.contains('Unauthorized') ||
              errorMsg.contains('password') ||
              errorMsg.contains('mật khẩu')) {
            _currentPasswordError = 'Mật khẩu hiện tại không đúng';
          } else if (errorMsg.contains('403') ||
              errorMsg.contains('Forbidden')) {
            _currentPasswordError = 'Bạn không có quyền thực hiện thao tác này';
          } else {
            _currentPasswordError = errorMsg;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header với title và nút X
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Thay đổi mật khẩu',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
                // Nút X để đóng
                InkWell(
                  onTap: _isSaving ? null : () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close,
                      size: 24,
                      color: _isSaving ? Colors.grey : Colors.black54,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // TextField mật khẩu hiện tại
            _buildPasswordField(
              controller: _currentPasswordController,
              hintText: 'Mật khẩu hiện tại',
              isVisible: _isCurrentPasswordVisible,
              errorMessage: _currentPasswordError,
              onToggleVisibility: () {
                setState(() {
                  _isCurrentPasswordVisible = !_isCurrentPasswordVisible;
                });
              },
              onChanged: (_) {
                if (_currentPasswordError != null) {
                  setState(() {
                    _currentPasswordError = null;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            // TextField mật khẩu mới
            _buildPasswordField(
              controller: _newPasswordController,
              hintText: 'Mật khẩu mới',
              isVisible: _isNewPasswordVisible,
              errorMessage: _newPasswordError,
              onToggleVisibility: () {
                setState(() {
                  _isNewPasswordVisible = !_isNewPasswordVisible;
                });
              },
              onChanged: (_) {
                if (_newPasswordError != null) {
                  setState(() {
                    _newPasswordError = null;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            // TextField nhập lại mật khẩu mới
            _buildPasswordField(
              controller: _confirmPasswordController,
              hintText: 'Nhập lại mật khẩu mới',
              isVisible: _isConfirmPasswordVisible,
              errorMessage: _confirmPasswordError,
              onToggleVisibility: () {
                setState(() {
                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                });
              },
              onChanged: (_) {
                if (_confirmPasswordError != null) {
                  setState(() {
                    _confirmPasswordError = null;
                  });
                }
              },
              onSubmitted: _isSaving ? null : (_) => _handleSave(),
            ),

            const SizedBox(height: 24),

            // Nút Lưu
            ElevatedButton(
              onPressed: _isSaving ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0000CD), // Màu xanh đậm
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Lưu',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Montserrat',
                      ),
                    ),
            ),

            const SizedBox(height: 16),

            // Thông báo bảo mật
            Row(
              children: [
                Icon(Icons.lock, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Thông tin của bạn được bảo mật bằng mã hóa.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required bool isVisible,
    required VoidCallback onToggleVisibility,
    String? errorMessage,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          child: TextField(
            controller: controller,
            enabled: !_isSaving,
            obscureText: !isVisible,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              fontFamily: 'Montserrat',
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.normal,
                fontFamily: 'Montserrat',
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  isVisible ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey.shade600,
                  size: 20,
                ),
                onPressed: _isSaving ? null : onToggleVisibility,
              ),
            ),
            onChanged: onChanged,
            onSubmitted: onSubmitted,
          ),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            errorMessage,
            style: const TextStyle(
              color: Color(0xFFEF5350),
              fontSize: 13,
              fontWeight: FontWeight.w500,
              fontFamily: 'Montserrat',
            ),
          ),
        ],
      ],
    );
  }
}
