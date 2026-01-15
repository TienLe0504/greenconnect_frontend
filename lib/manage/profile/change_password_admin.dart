import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';

/// Dialog để Admin thay đổi mật khẩu
/// Yêu cầu nhập: Mật khẩu hiện tại, Mật khẩu mới, Xác nhận mật khẩu mới
class ChangePasswordAdminDialog extends StatefulWidget {
  final Future<void> Function(String currentPassword, String newPassword)
  onSave;

  const ChangePasswordAdminDialog({Key? key, required this.onSave})
    : super(key: key);

  @override
  State<ChangePasswordAdminDialog> createState() =>
      _ChangePasswordAdminDialogState();
}

class _ChangePasswordAdminDialogState extends State<ChangePasswordAdminDialog> {
  late TextEditingController _currentPasswordController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;
  final _formKey = GlobalKey<FormState>();

  bool _isCurrentPasswordVisible = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isSaving = false;
  String? _backendErrorMessage;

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
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final currentPassword = _currentPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();

    setState(() {
      _isSaving = true;
      _backendErrorMessage = null; // Clear previous error
    });

    try {
      // Gọi callback để save
      await widget.onSave(currentPassword, newPassword);

      if (mounted) {
        // Đóng dialog
        Navigator.of(context).pop();

        // Hiển thị thông báo thành công
        _showSuccessDialog(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _backendErrorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        // Auto dismiss after 2 seconds
        Future.delayed(const Duration(seconds: 2), () {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        });

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AdminColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AdminColors.success.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AdminColors.success,
                    size: 50,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Thành công!',
                  style: GoogleFonts.montserrat(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AdminColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mật khẩu đã được thay đổi',
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    color: AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AdminColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Đổi mật khẩu',
                    style: GoogleFonts.montserrat(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                ),
                // Close button
                InkWell(
                  onTap: _isSaving ? null : () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close,
                      size: 24,
                      color: _isSaving
                          ? AdminColors.disabled
                          : AdminColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Description
            Text(
              'Vui lòng nhập mật khẩu hiện tại và mật khẩu mới để xác thực',
              style: GoogleFonts.montserrat(
                fontSize: 13,
                color: AdminColors.textSecondary,
              ),
            ),

            // Backend Error Message
            if (_backendErrorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AdminColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AdminColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AdminColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _backendErrorMessage!,
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          color: AdminColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Form với validation
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Current Password Field
                  _buildPasswordField(
                    label: 'Mật khẩu hiện tại',
                    controller: _currentPasswordController,
                    isVisible: _isCurrentPasswordVisible,
                    onToggleVisibility: () {
                      setState(
                        () => _isCurrentPasswordVisible =
                            !_isCurrentPasswordVisible,
                      );
                    },
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập mật khẩu hiện tại';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // New Password Field
                  _buildPasswordField(
                    label: 'Mật khẩu mới',
                    controller: _newPasswordController,
                    isVisible: _isNewPasswordVisible,
                    onToggleVisibility: () {
                      setState(
                        () => _isNewPasswordVisible = !_isNewPasswordVisible,
                      );
                    },
                    helperText: 'Ít nhất 8 ký tự, có chữ hoa, chữ thường và số',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập mật khẩu mới';
                      }
                      if (value.length < 8) {
                        return 'Mật khẩu mới phải có ít nhất 8 ký tự';
                      }
                      final hasUpperCase = value.contains(RegExp(r'[A-Z]'));
                      final hasLowerCase = value.contains(RegExp(r'[a-z]'));
                      final hasDigit = value.contains(RegExp(r'[0-9]'));
                      if (!hasUpperCase || !hasLowerCase || !hasDigit) {
                        return 'Mật khẩu phải chứa chữ hoa, chữ thường và số';
                      }
                      final currentPassword = _currentPasswordController.text
                          .trim();
                      if (currentPassword == value) {
                        return 'Mật khẩu mới phải khác mật khẩu hiện tại';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Confirm Password Field
                  _buildPasswordField(
                    label: 'Xác nhận mật khẩu mới',
                    controller: _confirmPasswordController,
                    isVisible: _isConfirmPasswordVisible,
                    onToggleVisibility: () {
                      setState(
                        () => _isConfirmPasswordVisible =
                            !_isConfirmPasswordVisible,
                      );
                    },
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập lại mật khẩu mới';
                      }
                      final newPassword = _newPasswordController.text.trim();
                      if (newPassword != value) {
                        return 'Mật khẩu mới và xác nhận mật khẩu không khớp';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: AdminColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Hủy',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AdminColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AdminColors.white,
                            ),
                          )
                        : Text(
                            'Đổi mật khẩu',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AdminColors.white,
                            ),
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
    required String label,
    required TextEditingController controller,
    required bool isVisible,
    required VoidCallback onToggleVisibility,
    String? helperText,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AdminColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: !isVisible,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            prefixIcon: const Icon(
              Icons.lock_outline,
              size: 20,
              color: AdminColors.textSecondary,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                isVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
                color: AdminColors.textSecondary,
              ),
              onPressed: onToggleVisibility,
            ),
            filled: true,
            fillColor: AdminColors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AdminColors.error),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            helperText: helperText,
            helperStyle: GoogleFonts.montserrat(
              fontSize: 11,
              color: AdminColors.textHint,
            ),
          ),
          style: GoogleFonts.montserrat(fontSize: 14),
        ),
      ],
    );
  }
}
