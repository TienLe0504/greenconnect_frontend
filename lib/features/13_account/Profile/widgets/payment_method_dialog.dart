// lib/features/13_account/Profile/widgets/payment_method_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/core/enums/payment_method.dart';
import 'package:green_connect/features/13_account/Profile/cubit/user_profile_cubit.dart';

/// Dialog để chọn phương thức thanh toán
///
/// Tích hợp với UserProfileCubit để:
/// - Load payment method hiện tại từ user profile
/// - Update payment method qua API
/// - Broadcast changes qua state
class PaymentMethodDialog extends StatefulWidget {
  const PaymentMethodDialog({super.key});

  @override
  State<PaymentMethodDialog> createState() => _PaymentMethodDialogState();
}

class _PaymentMethodDialogState extends State<PaymentMethodDialog> {
  PaymentMethod? _selectedMethod;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCurrentPaymentMethod();
  }

  /// ✅ Load payment method hiện tại từ UserProfileCubit
  void _loadCurrentPaymentMethod() {
    final cubit = context.read<UserProfileCubit>();
    final currentUser = cubit.getCurrentUser();

    if (currentUser != null && currentUser.preferredPaymentMethod != null) {
      setState(() {
        _selectedMethod = PaymentMethod.fromString(
          currentUser.preferredPaymentMethod!,
        );
      });
    } else {
      // Default: COD
      setState(() {
        _selectedMethod = PaymentMethod.cod;
      });
    }
  }

  /// ✅ Update payment method qua UserProfileCubit
  Future<void> _handleSave() async {
    // Clear error message
    setState(() {
      _errorMessage = null;
    });

    if (_selectedMethod == null) {
      setState(() {
        _errorMessage = 'Vui lòng chọn phương thức thanh toán';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      // ✅ Gọi UserProfileCubit để update
      await context.read<UserProfileCubit>().updatePaymentMethod(
        _selectedMethod!.toBackendValue(),
      );

      if (mounted) {
        // Đóng dialog
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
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
                    'Phương thức thanh toán',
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

            // Subtitle
            Text(
              'Chọn phương thức thanh toán mặc định',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontFamily: 'Montserrat',
              ),
            ),

            const SizedBox(height: 24),

            // Option 1: VNPAY
            _buildPaymentOption(
              method: PaymentMethod.vnpay,
              icon: Icons.account_balance_wallet_outlined,
              iconColor: const Color(0xFF0088CC),
              title: PaymentMethod.vnpay.displayName,
              subtitle: PaymentMethod.vnpay.description,
            ),

            const SizedBox(height: 12),

            // Option 2: COD (Tiền mặt)
            _buildPaymentOption(
              method: PaymentMethod.cod,
              icon: Icons.payments_outlined,
              iconColor: const Color(0xFF4CAF50),
              title: PaymentMethod.cod.displayName,
              subtitle: PaymentMethod.cod.description,
            ),

            // Error message
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFEF5350), width: 1),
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
                          color: Color(0xFFEF5350),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Nút Lưu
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
                      'Lưu',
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
                Icon(Icons.lock_outline, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Thông tin của bạn được bảo mật và mã hóa',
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
    );
  }

  Widget _buildPaymentOption({
    required PaymentMethod method,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selectedMethod == method;

    return InkWell(
      onTap: _isSaving
          ? null
          : () {
              setState(() {
                _selectedMethod = method;
              });
            },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE3F2FD) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF0000CD) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Icon(icon, size: 28, color: iconColor),
            ),

            const SizedBox(width: 16),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? const Color(0xFF0000CD)
                          : Colors.black87,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  const SizedBox(height: 4),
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

            // Radio indicator
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF0000CD)
                      : Colors.grey.shade400,
                  width: 2,
                ),
                color: isSelected
                    ? const Color(0xFF0000CD)
                    : Colors.transparent,
              ),
              child: isSelected
                  ? const Center(
                      child: Icon(Icons.check, size: 16, color: Colors.white),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
