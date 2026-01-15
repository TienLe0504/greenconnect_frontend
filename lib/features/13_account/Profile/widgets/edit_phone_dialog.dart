// lib/features/13_account/Profile/widgets/edit_phone_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Dialog để chỉnh sửa số điện thoại
/// Hiển thị dưới dạng popup với TextField mã quốc gia, số điện thoại, và nút Kết nối
class EditPhoneDialog extends StatefulWidget {
  final String? currentPhone;
  final Function(String) onSave;

  const EditPhoneDialog({super.key, this.currentPhone, required this.onSave});

  @override
  State<EditPhoneDialog> createState() => _EditPhoneDialogState();
}

class _EditPhoneDialogState extends State<EditPhoneDialog> {
  late TextEditingController _phoneController;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.currentPhone ?? '');
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final phone = _phoneController.text.trim();

    // Clear error message
    setState(() {
      _errorMessage = null;
    });

    // Validate
    if (phone.isEmpty) {
      setState(() {
        _errorMessage = 'Số điện thoại không được để trống';
      });
      return;
    }

    // Validate số điện thoại Việt Nam: bắt đầu bằng 0, có 10 chữ số
    if (!RegExp(r'^0[0-9]{9}$').hasMatch(phone)) {
      setState(() {
        _errorMessage = 'Số điện thoại phải bắt đầu bằng 0 và có 10 chữ số';
      });
      return;
    }

    if (phone == widget.currentPhone) {
      // Không có thay đổi, đóng dialog
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      // Gọi callback để save (chỉ số điện thoại, không có mã quốc gia)
      await widget.onSave(phone);

      if (mounted) {
        // Đóng dialog
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorMessage = e.toString();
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
                    'Số điện thoại',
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

            // TextField số điện thoại
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300, width: 1),
              ),
              child: TextField(
                controller: _phoneController,
                enabled: !_isSaving,
                autofocus: true,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontFamily: 'Montserrat',
                ),
                decoration: InputDecoration(
                  hintText: 'Số điện thoại',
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
                ),
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() {
                      _errorMessage = null;
                    });
                  }
                },
                onSubmitted: _isSaving ? null : (_) => _handleSave(),
              ),
            ),

            // Error message
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: Color(0xFFEF5350),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Montserrat',
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Nút Kết nối
            ElevatedButton(
              onPressed: _isSaving ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0000CD),
                foregroundColor: const Color.fromARGB(221, 255, 255, 255),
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
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.black54,
                        ),
                      ),
                    )
                  : const Text(
                      'Kết nối',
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
}
