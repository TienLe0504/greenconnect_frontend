import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';

/// Màn hình xác thực 2 yếu tố (2FA) cho Admin
/// Yêu cầu nhập 6 chữ số OTP sau khi đăng nhập
class AuthenticatedScreen extends StatefulWidget {
  const AuthenticatedScreen({Key? key}) : super(key: key);

  @override
  State<AuthenticatedScreen> createState() => _AuthenticatedScreenState();
}

class _AuthenticatedScreenState extends State<AuthenticatedScreen> {
  // 6 controllers cho 6 ô input
  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(),
  );

  // 6 FocusNode để quản lý focus
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  // State
  bool _isVerifying = false;
  bool _isError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    // Focus vào ô đầu tiên khi màn hình load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value, int index) {
    setState(() {
      _isError = false;
      _errorMessage = '';
    });

    if (value.isNotEmpty) {
      // Di chuyển đến ô tiếp theo nếu có
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        // Đã nhập đủ 6 ô, tự động kiểm tra
        _focusNodes[index].unfocus();
        _verifyOTP();
      }
    }
  }

  void _onKeyPressed(RawKeyEvent event, int index) {
    if (event is RawKeyDownEvent) {
      // Nếu nhấn Backspace và ô hiện tại rỗng, quay lại ô trước
      if (event.logicalKey == LogicalKeyboardKey.backspace &&
          _controllers[index].text.isEmpty &&
          index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }
  }

  Future<void> _verifyOTP() async {
    // Lấy mã OTP đã nhập
    final enteredOTP = _controllers.map((c) => c.text).join();

    // Kiểm tra xem đã nhập đủ 6 số chưa
    if (enteredOTP.length != 6) {
      return;
    }

    setState(() => _isVerifying = true);

    // Giả lập API call
    await Future.delayed(const Duration(milliseconds: 800));

    // TODO: Implement API call để xác thực OTP
    print('🔑 Verifying OTP: $enteredOTP');

    // TEST MODE: Cho phép bất kỳ 6 số nào cũng vào được
    // OTP đúng - chuyển sang trang profile
    setState(() => _isVerifying = false);
    if (mounted) {
      context.go('/manage/profile');
    }
  }

  void _handleResendOTP() async {
    // Reset error state
    setState(() {
      _isError = false;
      _errorMessage = '';
    });

    // Xóa tất cả các ô
    for (var controller in _controllers) {
      controller.clear();
    }

    // TODO: Implement API call để gửi lại OTP
    print('📧 Resending OTP...');

    // Giả lập gửi lại OTP
    await Future.delayed(const Duration(milliseconds: 500));

    // Hiển thị thông báo
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Mã xác thực mới đã được gửi đến email của bạn'),
              ),
            ],
          ),
          backgroundColor: AdminColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }

    // Focus lại ô đầu tiên
    _focusNodes[0].requestFocus();
  }

  void _handleBackToLogin() {
    context.go('/manage/login');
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
                const SizedBox(height: 40),
                _buildOTPInputs(),
                if (_isError) ...[
                  const SizedBox(height: 20),
                  _buildErrorMessage(),
                ],
                const SizedBox(height: 32),
                _buildResendButton(),
                const SizedBox(height: 16),
                _buildBackToLoginButton(),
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
        // Icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AdminColors.primaryLight,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.verified_user,
            size: 40,
            color: AdminColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Xác Thực Hai Yếu Tố',
          style: GoogleFonts.montserrat(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AdminColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Nhập mã 6 chữ số đã được gửi đến email của bạn',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            color: AdminColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'admin@system.vn',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AdminColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildOTPInputs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (index) {
        return _buildOTPBox(index);
      }),
    );
  }

  Widget _buildOTPBox(int index) {
    return Container(
      width: 60,
      height: 70,
      decoration: BoxDecoration(
        color: AdminColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isError
              ? AdminColors.error
              : (_controllers[index].text.isNotEmpty
                    ? AdminColors.primary
                    : AdminColors.border),
          width: _controllers[index].text.isNotEmpty ? 2 : 1,
        ),
        boxShadow: _controllers[index].text.isNotEmpty
            ? [
                BoxShadow(
                  color: AdminColors.primary.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: RawKeyboardListener(
        focusNode: FocusNode(),
        onKey: (event) => _onKeyPressed(event, index),
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          enabled: !_isVerifying,
          style: GoogleFonts.montserrat(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AdminColors.textPrimary,
          ),
          decoration: InputDecoration(
            counterText: '',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) => _onChanged(value, index),
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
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
              _errorMessage,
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

  Widget _buildResendButton() {
    return Column(
      children: [
        Text(
          'Không nhận được mã?',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            color: AdminColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _isVerifying ? null : _handleResendOTP,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.refresh, size: 18),
              const SizedBox(width: 8),
              Text(
                'Gửi lại mã xác thực',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBackToLoginButton() {
    return TextButton(
      onPressed: _isVerifying ? null : _handleBackToLogin,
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
              color: AdminColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
