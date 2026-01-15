import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/BLoCPattern/core/requests/user/login_initial_response.dart';
import 'package:green_connect/config/router/web_router.dart';
import 'package:green_connect/BLoCPattern/core/auth/auth_notifier.dart';

/// 🔐 OTP Input Screen - Nhập mã OTP từ Google Authenticator
///
/// User đã kích hoạt 2FA → nhập mã OTP 6 số
/// Sau khi xác thực thành công → chuyển sang admin dashboard
class OTPInputScreen extends StatefulWidget {
  final LoginInitialResponse loginInitialResponse;

  const OTPInputScreen({Key? key, required this.loginInitialResponse})
    : super(key: key);

  @override
  State<OTPInputScreen> createState() => _OTPInputScreenState();
}

class _OTPInputScreenState extends State<OTPInputScreen> {
  // Controllers cho 6 ô nhập OTP
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  // Focus nodes
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String _getOtpCode() {
    return _controllers.map((c) => c.text).join();
  }

  void _handleOtpSubmit() {
    final otpCode = _getOtpCode();

    if (otpCode.length != 6) {
      setState(() => _errorMessage = 'Vui lòng nhập đủ 6 số');
      return;
    }

    // Gọi AuthCubit để verify OTP
    context.read<AuthCubit>().verifyOtp(
      widget.loginInitialResponse.userId,
      otpCode,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
          } else if (state is AuthAuthenticated) {
            // ✅ Đăng nhập thành công
            setState(() => _isLoading = false);

            // 🔥 Quan trọng: Đánh dấu user đã xác thực VÀ lưu roles
            AuthNotifier.instance.setAuthenticated(
              true,
              roles: state.user.roles,
            );
            print('🔐 [OTPScreen] Set isAuthenticated = true');
            print('🎭 [OTPScreen] User roles: ${state.user.roles}');

            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '✅ Đăng nhập thành công!',
                  style: GoogleFonts.montserrat(),
                ),
                backgroundColor: AdminColors.success,
                duration: const Duration(seconds: 2),
              ),
            );

            // Delay để user thấy message rồi chuyển trang
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) {
                // ✅ Sử dụng trang mặc định theo role
                final defaultRoute = WebRouter.getDefaultManagementRoute();
                print('📍 [OTPScreen] Navigating to: $defaultRoute');
                context.go(defaultRoute);
              }
            });
          } else if (state is AuthOTPInvalid) {
            // ❌ OTP không hợp lệ
            setState(() {
              _isLoading = false;
              _errorMessage = state.message;
            });
            // Clear all OTP fields
            for (var controller in _controllers) {
              controller.clear();
            }
            _focusNodes[0].requestFocus();
          } else if (state is AuthLoginFailure) {
            // ❌ Lỗi khác
            setState(() {
              _isLoading = false;
              _errorMessage = state.message;
            });
          }
        },
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              width: 450,
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: AdminColors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AdminColors.cardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  if (_errorMessage != null) _buildErrorMessage(),
                  _buildOtpFields(),
                  const SizedBox(height: 32),
                  _buildSubmitButton(),
                  const SizedBox(height: 16),
                  _buildBackButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AdminColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.security, size: 44, color: AdminColors.white),
        ),
        const SizedBox(height: 20),
        Text(
          'Xác thực 2 yếu tố',
          style: GoogleFonts.montserrat(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AdminColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Nhập mã 6 số từ Google Authenticator',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            color: AdminColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          widget.loginInitialResponse.user.email,
          style: GoogleFonts.montserrat(
            fontSize: 13,
            color: AdminColors.primary,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AdminColors.error, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                color: AdminColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpFields() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 50,
          child: TextField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            enabled: !_isLoading,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 1,
            style: GoogleFonts.robotoMono(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AdminColors.textPrimary,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: AdminColors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AdminColors.border, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AdminColors.border, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AdminColors.primary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AdminColors.error, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) {
              if (value.isNotEmpty && index < 5) {
                // Move to next field
                _focusNodes[index + 1].requestFocus();
              } else if (value.isEmpty && index > 0) {
                // Move to previous field
                _focusNodes[index - 1].requestFocus();
              }

              // Auto submit when all fields filled
              if (index == 5 && value.isNotEmpty) {
                final otpCode = _getOtpCode();
                if (otpCode.length == 6) {
                  _handleOtpSubmit();
                }
              }
            },
          ),
        );
      }),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _handleOtpSubmit,
      style: ElevatedButton.styleFrom(
        backgroundColor: AdminColors.primary,
        foregroundColor: AdminColors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: _isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AdminColors.white),
              ),
            )
          : Text(
              'Xác thực',
              style: GoogleFonts.montserrat(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
  }

  Widget _buildBackButton() {
    return TextButton(
      onPressed: _isLoading
          ? null
          : () {
              context.go('/manage/login');
            },
      child: Text(
        'Quay lại đăng nhập',
        style: GoogleFonts.montserrat(
          fontSize: 13,
          color: AdminColors.textSecondary,
        ),
      ),
    );
  }
}
