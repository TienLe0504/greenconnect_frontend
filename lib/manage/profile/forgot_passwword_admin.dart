import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';

/// Màn hình Quên Mật Khẩu cho Admin
/// Có 2 bước: 1. Xác thực email và mã OTP, 2. Đặt lại mật khẩu mới
class ForgotPasswordAdminScreen extends StatefulWidget {
  const ForgotPasswordAdminScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordAdminScreen> createState() =>
      _ForgotPasswordAdminScreenState();
}

class _ForgotPasswordAdminScreenState extends State<ForgotPasswordAdminScreen> {
  // Form keys
  final GlobalKey<FormState> _formKeyStep1 = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKeyStep2 = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _emailController;
  late TextEditingController _codeController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  // State
  int _currentStep = 1; // 1 = Xác thực, 2 = Đặt lại mật khẩu
  bool _isLoadingSendEmail = false; // Loading cho nút gửi email
  bool _isLoadingVerifyCode = false; // Loading cho nút tiếp tục
  bool _isLoadingUpdatePassword = false; // Loading cho nút cập nhật mật khẩu
  bool _isCodeInputEnabled = false; // Bật sau khi gửi email thành công
  bool _isPassword1Obscured = true;
  bool _isPassword2Obscured = true;
  String? _errorMessage;

  // Countdown timer cho nút gửi lại email
  int _countdown = 0;
  bool _canResendEmail = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _codeController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleVerifyEmail() async {
    if (!_formKeyStep1.currentState!.validate()) return;

    setState(() {
      _isLoadingSendEmail = true;
      _errorMessage = null;
    });

    // Giả lập gửi email
    await Future.delayed(const Duration(seconds: 1));

    // TODO: Implement API call để gửi mã xác thực
    // Trong thực tế, kiểm tra email có tồn tại không
    final email = _emailController.text.trim();
    print('📧 Sending verification code to: $email');

    setState(() {
      _isLoadingSendEmail = false;
      _isCodeInputEnabled = true; // Bật ô nhập mã
      _canResendEmail = false; // Disable nút gửi lại
      _countdown = 60; // Bắt đầu đếm ngược 60 giây
    });

    // Bắt đầu timer đếm ngược
    _startCountdown();

    // Hiển thị thông báo thành công
    _showSuccessSnackBar('Mã xác thực đã được gửi đến email của bạn');
  }

  void _startCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (_countdown > 0 && mounted) {
        setState(() {
          _countdown--;
        });
        _startCountdown();
      } else if (_countdown == 0 && mounted) {
        setState(() {
          _canResendEmail = true;
        });
      }
    });
  }

  Future<void> _handleContinue() async {
    if (!_formKeyStep1.currentState!.validate()) return;

    setState(() {
      _isLoadingVerifyCode = true;
      _errorMessage = null;
    });

    // Giả lập xác thực mã
    await Future.delayed(const Duration(seconds: 1));

    // TODO: Implement API call để xác thực mã OTP
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    print('🔑 Verifying code: $code for email: $email');

    // TEST MODE: Cho phép bất kỳ 6 số nào cũng đúng
    // Mã đúng - chuyển sang bước 2
    setState(() {
      _isLoadingVerifyCode = false;
      _currentStep = 2;
    });
  }

  Future<void> _handleUpdatePassword() async {
    if (!_formKeyStep2.currentState!.validate()) return;

    final newPassword = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // Validate mật khẩu khớp
    if (newPassword != confirmPassword) {
      setState(() {
        _errorMessage = 'Mật khẩu và xác nhận mật khẩu không khớp';
      });
      return;
    }

    // Validate độ phức tạp mật khẩu
    if (newPassword.length < 8) {
      setState(() {
        _errorMessage = 'Mật khẩu phải có ít nhất 8 ký tự';
      });
      return;
    }

    final hasUpperCase = newPassword.contains(RegExp(r'[A-Z]'));
    final hasLowerCase = newPassword.contains(RegExp(r'[a-z]'));
    final hasDigit = newPassword.contains(RegExp(r'[0-9]'));

    if (!hasUpperCase || !hasLowerCase || !hasDigit) {
      setState(() {
        _errorMessage = 'Mật khẩu phải chứa chữ hoa, chữ thường và số';
      });
      return;
    }

    setState(() {
      _isLoadingUpdatePassword = true;
      _errorMessage = null;
    });

    // Giả lập cập nhật mật khẩu
    await Future.delayed(const Duration(seconds: 1));

    // TODO: Implement API call để cập nhật mật khẩu
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    print('🔐 Updating password for email: $email with code: $code');

    setState(() => _isLoadingUpdatePassword = false);

    // Hiển thị dialog thành công
    _showSuccessDialog();
  }

  void _handleBackToLogin() {
    context.go('/manage/login');
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AdminColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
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
                  'Mật khẩu đã được đặt lại',
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    color: AdminColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Đóng dialog
                    Navigator.of(context).pop(); // Quay lại trang login
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Đăng nhập',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.white,
                    ),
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
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 500,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AdminColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AdminColors.border),
              boxShadow: AdminColors.cardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                _buildHeader(),

                const SizedBox(height: 32),

                // Stepper
                _buildStepper(),

                const SizedBox(height: 32),

                // Content based on current step
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _currentStep == 1 ? _buildStep1() : _buildStep2(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Logo/Icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AdminColors.primaryLight,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.lock_reset,
            size: 40,
            color: AdminColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Quên mật khẩu',
          style: GoogleFonts.montserrat(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AdminColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _currentStep == 1
              ? 'Nhập email để nhận mã xác thực'
              : 'Đặt lại mật khẩu mới cho tài khoản',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            color: AdminColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStepper() {
    return Row(
      children: [
        _buildStepIndicator(1, 'Xác thực', isActive: _currentStep == 1),
        Expanded(
          child: Divider(
            color: _currentStep == 2 ? AdminColors.primary : AdminColors.border,
            height: 2,
            indent: 8,
            endIndent: 8,
            thickness: 2,
          ),
        ),
        _buildStepIndicator(2, 'Đặt lại', isActive: _currentStep == 2),
      ],
    );
  }

  Widget _buildStepIndicator(int step, String title, {required bool isActive}) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isActive ? AdminColors.primary : AdminColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? AdminColors.primary : AdminColors.border,
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              step.toString(),
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isActive ? AdminColors.white : AdminColors.textSecondary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            color: isActive ? AdminColors.primary : AdminColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStep1() {
    return Form(
      key: _formKeyStep1,
      child: Column(
        key: const ValueKey('step1'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Error Message
          if (_errorMessage != null && _currentStep == 1)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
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
            ),

          // Email Field
          Text(
            'Email',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _buildInputDecoration(
              'admin@system.vn',
              Icons.email_outlined,
            ),
            validator: (v) =>
                v == null || !v.contains('@') ? 'Email không hợp lệ' : null,
          ),

          const SizedBox(height: 16),

          // Verify Email Button
          ElevatedButton(
            onPressed: _isLoadingSendEmail || !_canResendEmail
                ? null
                : _handleVerifyEmail,
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              disabledBackgroundColor: AdminColors.disabled,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _isLoadingSendEmail
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AdminColors.white,
                    ),
                  )
                : Text(
                    _canResendEmail
                        ? 'Gửi mã xác thực'
                        : 'Gửi lại sau $_countdown giây',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.white,
                    ),
                  ),
          ),

          const SizedBox(height: 24),

          // Code Field
          Text(
            'Mã xác thực',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _codeController,
            enabled: _isCodeInputEnabled,
            keyboardType: TextInputType.number,
            decoration: _buildInputDecoration(
              'Nhập mã 6 chữ số',
              Icons.password_outlined,
            ),
            validator: (v) {
              if (!_isCodeInputEnabled) return null;
              return v == null || v.isEmpty ? 'Vui lòng nhập mã' : null;
            },
          ),

          const SizedBox(height: 24),

          // Continue Button
          ElevatedButton(
            onPressed: !_isCodeInputEnabled || _isLoadingVerifyCode
                ? null
                : _handleContinue,
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              disabledBackgroundColor: AdminColors.disabled,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _isLoadingVerifyCode
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AdminColors.white,
                    ),
                  )
                : Text(
                    'Tiếp tục',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.white,
                    ),
                  ),
          ),

          const SizedBox(height: 16),

          // Back to Login
          _buildBackToLoginButton(),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Form(
      key: _formKeyStep2,
      child: Column(
        key: const ValueKey('step2'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Error Message
          if (_errorMessage != null && _currentStep == 2)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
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
            ),

          // New Password Field
          _buildPasswordField(
            label: 'Mật khẩu mới',
            controller: _passwordController,
            isVisible: !_isPassword1Obscured,
            onToggleVisibility: () {
              setState(() => _isPassword1Obscured = !_isPassword1Obscured);
            },
            helperText: 'Ít nhất 8 ký tự, có chữ hoa, chữ thường và số',
          ),

          const SizedBox(height: 16),

          // Confirm Password Field
          _buildPasswordField(
            label: 'Xác nhận mật khẩu mới',
            controller: _confirmPasswordController,
            isVisible: !_isPassword2Obscured,
            onToggleVisibility: () {
              setState(() => _isPassword2Obscured = !_isPassword2Obscured);
            },
          ),

          const SizedBox(height: 24),

          // Update Password Button
          ElevatedButton(
            onPressed: _isLoadingUpdatePassword ? null : _handleUpdatePassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _isLoadingUpdatePassword
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AdminColors.white,
                    ),
                  )
                : Text(
                    'Cập nhật mật khẩu',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.white,
                    ),
                  ),
          ),

          const SizedBox(height: 16),

          // Back to Login
          _buildBackToLoginButton(),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool isVisible,
    required VoidCallback onToggleVisibility,
    String? helperText,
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
          validator: (v) =>
              v == null || v.isEmpty ? 'Vui lòng nhập mật khẩu' : null,
        ),
      ],
    );
  }

  Widget _buildBackToLoginButton() {
    return TextButton(
      onPressed: _handleBackToLogin,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.arrow_back, size: 16),
          const SizedBox(width: 8),
          Text(
            'Quay lại đăng nhập',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AdminColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.montserrat(
        fontSize: 14,
        color: AdminColors.textHint,
      ),
      prefixIcon: Icon(icon, size: 20, color: AdminColors.textSecondary),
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
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AdminColors.disabled),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
