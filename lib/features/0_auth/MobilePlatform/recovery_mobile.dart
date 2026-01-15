import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class RecoveryMobile extends StatefulWidget {
  final int currentStep;
  final bool isLoading;
  final VoidCallback onBackToLogin;

  final GlobalKey<FormState> formKeyStep1;
  final TextEditingController emailController;
  final TextEditingController codeController;
  final bool isCodeInputEnabled;
  final VoidCallback onVerifyEmail;
  final VoidCallback onContinue;

  final GlobalKey<FormState> formKeyStep2;
  final TextEditingController passwordController;
  final TextEditingController passwordAgainController;
  final bool isPassword1Obscured;
  final bool isPassword2Obscured;
  final VoidCallback onToggleObscure1;
  final VoidCallback onToggleObscure2;
  final VoidCallback onUpdatePassword;

  const RecoveryMobile({
    super.key,
    required this.currentStep,
    required this.isLoading,
    required this.onBackToLogin,
    required this.formKeyStep1,
    required this.emailController,
    required this.codeController,
    required this.isCodeInputEnabled,
    required this.onVerifyEmail,
    required this.onContinue,
    required this.formKeyStep2,
    required this.passwordController,
    required this.passwordAgainController,
    required this.isPassword1Obscured,
    required this.isPassword2Obscured,
    required this.onToggleObscure1,
    required this.onToggleObscure2,
    required this.onUpdatePassword,
  });

  @override
  State<RecoveryMobile> createState() => _RecoveryMobileState();
}

class _RecoveryMobileState extends State<RecoveryMobile> {
  @override
  void didUpdateWidget(RecoveryMobile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isCodeInputEnabled != widget.isCodeInputEnabled) {
      print(
        '🔄 RecoveryMobile: isCodeInputEnabled changed from ${oldWidget.isCodeInputEnabled} to ${widget.isCodeInputEnabled}',
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    print(
      '🏗️ RecoveryMobile build: isCodeInputEnabled = ${widget.isCodeInputEnabled}',
    );
    return widget.currentStep == 1
        ? _buildStep1(context)
        : _buildStep2(context);
  }

  Widget _buildStep1(BuildContext context) {
    return Form(
      key: widget.formKeyStep1,
      child: Column(
        key: ValueKey('recovery_step1_enabled_${widget.isCodeInputEnabled}'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStepper(step1Active: true),
          const SizedBox(height: 24),
          TextFormField(
            controller: widget.emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _buildInputDecoration(
              context,
              'Email',
              Icons.email_outlined,
            ),
            validator: (v) =>
                v == null || !v.contains('@') ? 'Email không hợp lệ' : null,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: widget.isLoading ? null : widget.onVerifyEmail,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 53, 86, 234),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Xác thực Email',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: widget.codeController,
            enabled: widget.isCodeInputEnabled,
            keyboardType: TextInputType.number,
            decoration: _buildInputDecoration(
              context,
              'Mã xác thực',
              Icons.password_outlined,
            ),
            validator: (v) {
              if (!widget.isCodeInputEnabled) {
                return null;
              }
              return v == null || v.isEmpty ? 'Vui lòng nhập mã' : null;
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: !widget.isCodeInputEnabled || widget.isLoading
                ? null
                : widget.onContinue,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 53, 86, 234),
              disabledBackgroundColor: Colors.grey.shade300,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: widget.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Tiếp tục',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          _buildBackToLoginButton(context),
        ],
      ),
    );
  }

  Widget _buildStep2(BuildContext context) {
    return Form(
      key: widget.formKeyStep2,
      child: Column(
        key: const ValueKey('step2'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStepper(step1Active: false),
          const SizedBox(height: 24),
          TextFormField(
            controller: widget.passwordController,
            obscureText: widget.isPassword1Obscured,
            decoration: _buildInputDecoration(
              context,
              'Mật khẩu mới',
              Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  widget.isPassword1Obscured
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade600,
                  size: 20,
                ),
                onPressed: widget.onToggleObscure1,
              ),
            ),
            validator: (v) => v == null || v.length < 6
                ? 'Mật khẩu phải có ít nhất 6 ký tự'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: widget.passwordAgainController,
            obscureText: widget.isPassword2Obscured,
            decoration: _buildInputDecoration(
              context,
              'Nhập lại mật khẩu',
              Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  widget.isPassword2Obscured
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade600,
                  size: 20,
                ),
                onPressed: widget.onToggleObscure2,
              ),
            ),
            validator: (v) =>
                v == null || v.isEmpty ? 'Vui lòng nhập lại mật khẩu' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: widget.isLoading ? null : widget.onUpdatePassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A90E2),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: widget.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Cập nhật',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          _buildBackToLoginButton(context),
        ],
      ),
    );
  }

  Widget _buildStepper({required bool step1Active}) {
    return Row(
      children: [
        _buildStepIndicator('1', 'Xác thực', isActive: step1Active),
        Expanded(
          child: Divider(
            color: Colors.grey.shade300,
            height: 2,
            indent: 8,
            endIndent: 8,
          ),
        ),
        _buildStepIndicator('2', 'Đổi mật khẩu', isActive: !step1Active),
      ],
    );
  }

  Widget _buildStepIndicator(
    String number,
    String title, {
    required bool isActive,
  }) {
    final activeColor = const Color.fromARGB(255, 53, 83, 234);
    final inactiveColor = Colors.grey.shade500;
    return Column(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: isActive ? activeColor : Colors.grey.shade300,
          child: Text(
            number,
            style: TextStyle(
              color: isActive ? Colors.white : inactiveColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            color: isActive ? activeColor : inactiveColor,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildBackToLoginButton(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Text.rich(
        TextSpan(
          text: 'Quay lại đăng nhập',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
          recognizer: TapGestureRecognizer()..onTap = widget.onBackToLogin,
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(
    BuildContext context,
    String label,
    IconData icon, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.grey.shade600, size: 20),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
    );
  }
}
