// lib/features/13_account/Profile/widgets/bank_account_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';

/// Dialog để nhập/cập nhật thông tin tài khoản ngân hàng
///
/// Tích hợp với UserProfileCubit để:
/// - Load thông tin ngân hàng hiện tại từ user profile
/// - Update thông tin ngân hàng qua API
/// - Broadcast changes qua state và sync với AuthCubit
class BankAccountDialog extends StatefulWidget {
  const BankAccountDialog({super.key});

  @override
  State<BankAccountDialog> createState() => _BankAccountDialogState();
}

class _BankAccountDialogState extends State<BankAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _accountHolderNameController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _bankCodeController = TextEditingController();

  bool _isSaving = false;
  String? _errorMessage;

  // ✅ Error states cho từng field
  String? _accountHolderNameError;
  String? _bankNameError;
  String? _accountNumberError;
  String? _bankCodeError;

  @override
  void initState() {
    super.initState();
    // ✅ Không load thông tin cũ - để các trường input trống
    // _loadCurrentBankInfo(); // Đã comment out
  }

  @override
  void dispose() {
    _accountHolderNameController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _bankCodeController.dispose();
    super.dispose();
  }

  /// ✅ Validate và update thông tin ngân hàng qua UserProfileCubit
  Future<void> _handleSave() async {
    // Clear all errors
    setState(() {
      _errorMessage = null;
      _accountHolderNameError = null;
      _bankNameError = null;
      _accountNumberError = null;
      _bankCodeError = null;
    });

    // ✅ Manual validation cho từng field
    bool hasError = false;

    if (_accountHolderNameController.text.trim().isEmpty) {
      setState(
        () => _accountHolderNameError = 'Vui lòng nhập tên chủ tài khoản',
      );
      hasError = true;
    } else if (_accountHolderNameController.text.trim().length > 255) {
      setState(
        () => _accountHolderNameError =
            'Tên chủ tài khoản không được vượt quá 255 ký tự',
      );
      hasError = true;
    }

    if (_bankNameController.text.trim().isEmpty) {
      setState(() => _bankNameError = 'Vui lòng nhập tên ngân hàng');
      hasError = true;
    } else if (_bankNameController.text.trim().length > 255) {
      setState(
        () => _bankNameError = 'Tên ngân hàng không được vượt quá 255 ký tự',
      );
      hasError = true;
    }

    if (_accountNumberController.text.trim().isEmpty) {
      setState(() => _accountNumberError = 'Vui lòng nhập số tài khoản');
      hasError = true;
    } else if (_accountNumberController.text.trim().length < 6) {
      setState(
        () => _accountNumberError = 'Số tài khoản phải có ít nhất 6 chữ số',
      );
      hasError = true;
    } else if (_accountNumberController.text.trim().length > 20) {
      setState(
        () =>
            _accountNumberError = 'Số tài khoản không được vượt quá 20 chữ số',
      );
      hasError = true;
    }

    if (_bankCodeController.text.trim().isEmpty) {
      setState(() => _bankCodeError = 'Vui lòng nhập mã ngân hàng');
      hasError = true;
    } else if (_bankCodeController.text.trim().length > 255) {
      setState(
        () => _bankCodeError = 'Mã ngân hàng không được vượt quá 255 ký tự',
      );
      hasError = true;
    }

    if (hasError) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Parse account number (nullable)
      final accountNumberText = _accountNumberController.text.trim();
      final accountNumber = accountNumberText.isEmpty
          ? null
          : int.tryParse(accountNumberText);

      // Validate account number if provided
      if (accountNumberText.isNotEmpty && accountNumber == null) {
        setState(() {
          _isSaving = false;
          _accountNumberError = 'Số tài khoản không hợp lệ';
        });
        return;
      }

      // ✅ Gọi UserProfileCubit để update
      await context.read<UserProfileCubit>().updateBankAccount(
        nameAccountBank: _accountHolderNameController.text.trim().isEmpty
            ? null
            : _accountHolderNameController.text.trim(),
        nameBank: _bankNameController.text.trim().isEmpty
            ? null
            : _bankNameController.text.trim(),
        accountNumberBank: accountNumber,
        nameBankCode: _bankCodeController.text.trim().isEmpty
            ? null
            : _bankCodeController.text.trim(),
      );

      if (mounted) {
        // Đóng dialog
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        final errorMsg = e.toString().replaceAll('Exception: ', '');
        setState(() {
          _isSaving = false;
          // ✅ Hiển thị lỗi chung nếu không xác định được field cụ thể
          _errorMessage = errorMsg;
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
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Tài khoản ngân hàng',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                    // Nút X
                    InkWell(
                      onTap: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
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

                const SizedBox(height: 8),

                // Subtitle
                Text(
                  'Thông tin tài khoản dùng để nhận hoàn tiền khi trả hàng',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    fontFamily: 'Montserrat',
                  ),
                ),

                const SizedBox(height: 24),

                // Tên chủ tài khoản
                _buildTextField(
                  controller: _accountHolderNameController,
                  label: 'Tên chủ tài khoản',
                  hint: 'VD: NGUYEN VAN A',
                  icon: Icons.person_outline,
                  errorText: _accountHolderNameError,
                  onChanged: (value) {
                    if (_accountHolderNameError != null ||
                        _errorMessage != null) {
                      setState(() {
                        _accountHolderNameError = null;
                        _errorMessage = null;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                // Tên ngân hàng
                _buildTextField(
                  controller: _bankNameController,
                  label: 'Tên ngân hàng',
                  hint: 'VD: Ngân hàng TMCP Đầu tư và Phát triển Việt Nam',
                  icon: Icons.account_balance_outlined,
                  errorText: _bankNameError,
                  onChanged: (value) {
                    if (_bankNameError != null || _errorMessage != null) {
                      setState(() {
                        _bankNameError = null;
                        _errorMessage = null;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                // Số tài khoản
                _buildTextField(
                  controller: _accountNumberController,
                  label: 'Số tài khoản',
                  hint: 'VD: 1234567890',
                  icon: Icons.credit_card_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  errorText: _accountNumberError,
                  onChanged: (value) {
                    if (_accountNumberError != null || _errorMessage != null) {
                      setState(() {
                        _accountNumberError = null;
                        _errorMessage = null;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                // Mã ngân hàng
                _buildTextField(
                  controller: _bankCodeController,
                  label: 'Mã ngân hàng',
                  hint: 'VD: BIDV, VIETCOMBANK, TECHCOMBANK',
                  icon: Icons.qr_code_outlined,
                  errorText: _bankCodeError,
                  onChanged: (value) {
                    if (_bankCodeError != null || _errorMessage != null) {
                      setState(() {
                        _bankCodeError = null;
                        _errorMessage = null;
                      });
                    }
                  },
                ),

                // Error message
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFEF5350),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Color(0xFFEF5350),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFFEF5350),
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Nút Lưu
                ElevatedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0000CD),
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
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Lưu thông tin',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                ),

                const SizedBox(height: 16),

                // Security message
                Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Thông tin tài khoản của bạn được bảo mật và mã hóa',
                        style: TextStyle(
                          fontSize: 12,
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
        ),
      ),
    );
  }

  /// ✅ Custom text field widget with error display below
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? errorText,
    ValueChanged<String>? onChanged,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          enabled: !_isSaving,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.grey.shade300,
                width: errorText != null ? 1.5 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : const Color(0xFF0000CD),
                width: 2,
              ),
            ),
          ),
        ),
        // ✅ Hiển thị error message màu đỏ bên dưới field
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
                fontFamily: 'Montserrat',
              ),
            ),
          ),
      ],
    );
  }
}
