import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:green_connect/BLoCPattern/core/services/forgot_password_cooldown_service.dart';

class FormRecoveryPassword extends StatefulWidget {
  // --- THAM SỐ CHUNG ---
  final int currentStep; // 1 hoặc 2 để quyết định hiển thị giao diện nào
  final bool isLoading;
  final VoidCallback onBackToLogin;
  final String? errorMessage; // ✅ Hiển thị lỗi từ API
  final VoidCallback? onErrorDismiss; // ✅ Clear error khi user type

  // --- THAM SỐ CHO BƯỚC 1: XÁC THỰC ---
  final GlobalKey<FormState> formKeyStep1;
  final TextEditingController emailController;
  final TextEditingController codeController;
  final bool isCodeInputEnabled; // Điều khiển việc bật/tắt ô nhập mã
  final VoidCallback onVerifyEmail; // Hàm xử lý khi nhấn "Xác thực Email"
  final VoidCallback onContinue; // Hàm xử lý khi nhấn "Tiếp tục"

  // --- THAM SỐ CHO BƯỚC 2: ĐỔI MẬT KHẨU ---
  final GlobalKey<FormState> formKeyStep2;
  final TextEditingController passwordController;
  final TextEditingController passwordAgainController;
  final bool isPassword1Obscured;
  final bool isPassword2Obscured;
  final VoidCallback onToggleObscure1;
  final VoidCallback onToggleObscure2;
  final VoidCallback onUpdatePassword; // Hàm xử lý khi nhấn "Cập nhật"

  const FormRecoveryPassword({
    super.key,
    required this.currentStep,
    required this.isLoading,
    required this.onBackToLogin,
    this.errorMessage, // ✅ Lỗi từ API
    this.onErrorDismiss, // ✅ Clear error callback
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
  State<FormRecoveryPassword> createState() => FormRecoveryPasswordState();
}

// ✅ Public state class để parent có thể reference qua GlobalKey
class FormRecoveryPasswordState extends State<FormRecoveryPassword> {
  // ⏱️ Rate limiting service (singleton - persist across navigations)
  final _cooldownService = ForgotPasswordCooldownService();
  Timer? _cooldownTimer;
  int _cooldownSeconds = 0;

  // 🎯 FocusNode cho Step 2 để xử lý Enter
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _passwordAgainFocusNode = FocusNode();

  /// ✅ Kiểm tra xem ô nhập mã có nên được enable không
  /// Logic:
  /// - Nếu đã gửi OTP (có lastOtpSentTime) → Mở khóa ô nhập mã
  /// - HOẶC parent đã set isCodeInputEnabled = true → Mở khóa
  bool get _shouldEnableCodeInput {
    final lastSentTime = _cooldownService.getLastOtpSentTime();
    final result = lastSentTime != null || widget.isCodeInputEnabled;

    print('🔍 [FormRecovery] _shouldEnableCodeInput check:');
    print('   lastSentTime: $lastSentTime');
    print('   widget.isCodeInputEnabled: ${widget.isCodeInputEnabled}');
    print('   => Result: $result');

    return result;
  }

  @override
  void initState() {
    super.initState();
    _checkCooldownStatus();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _passwordFocusNode.dispose();
    _passwordAgainFocusNode.dispose();
    super.dispose();
  }

  /// Kiểm tra xem có thể gửi OTP không (cooldown 3 phút)
  bool get _canSendOtp => _cooldownService.canSendOtp();

  /// Tính toán số giây còn lại của cooldown
  int get _remainingCooldownSeconds =>
      _cooldownService.getRemainingCooldownSeconds();

  /// ✅ PUBLIC METHOD: Bắt đầu cooldown timer (parent gọi trong callback sau khi API success)
  void startCooldownTimer() {
    print('⏰ [FormRecovery] startCooldownTimer() ĐƯỢC GỌI!');

    _cooldownService.saveLastOtpSentTime(); // Lưu thời gian vào singleton
    print('💾 [FormRecovery] Đã lưu timestamp vào singleton');

    // Khởi động timer ngay lập tức
    _updateCooldownTime();
    print('⏱️ [FormRecovery] Cooldown seconds: $_cooldownSeconds');

    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _updateCooldownTime();
        if (_cooldownSeconds <= 0) {
          timer.cancel();
          print('✅ [FormRecovery] Cooldown timer HOÀN THÀNH');
        }
      } else {
        timer.cancel();
      }
    });

    // Force rebuild để update UI
    setState(() {
      print('🔄 [FormRecovery] Force setState sau khi start timer');
    });
  }

  /// Cập nhật thời gian cooldown (tính real-time từ timestamp)
  void _updateCooldownTime() {
    setState(() {
      _cooldownSeconds = _remainingCooldownSeconds;
    });
  }

  /// Kiểm tra cooldown status khi widget khởi tạo
  void _checkCooldownStatus() {
    if (!_canSendOtp) {
      // Tính thời gian còn lại từ timestamp đã lưu
      _updateCooldownTime();

      // Khởi động timer để cập nhật UI mỗi giây
      _cooldownTimer?.cancel();
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          _updateCooldownTime();
          if (_cooldownSeconds <= 0) {
            timer.cancel();
          }
        } else {
          timer.cancel();
        }
      });
    }
  }

  /// Format cooldown time (MM:SS)
  String get _cooldownTimeText =>
      _cooldownService.formatCooldownTime(_cooldownSeconds);

  @override
  void didUpdateWidget(FormRecoveryPassword oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Khi isCodeInputEnabled thay đổi từ parent, force rebuild
    if (oldWidget.isCodeInputEnabled != widget.isCodeInputEnabled) {
      print(
        '🔄 FormRecovery: isCodeInputEnabled changed from ${oldWidget.isCodeInputEnabled} to ${widget.isCodeInputEnabled}',
      );
      setState(() {
        // Trigger rebuild khi isCodeInputEnabled thay đổi
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print(
      '🏗️ FormRecovery build: isCodeInputEnabled = ${widget.isCodeInputEnabled}',
    );
    // AnimatedSwitcher giúp chuyển đổi mượt mà giữa 2 bước
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: widget.currentStep == 1
          ? _buildStep1(context)
          : _buildStep2(context),
    );
  }

  // --- GIAO DIỆN BƯỚC 1: XÁC THỰC ---
  Widget _buildStep1(BuildContext context) {
    return Form(
      key: widget.formKeyStep1,
      autovalidateMode: AutovalidateMode.disabled, // ✅ Chỉ validate khi bấm nút
      child: Column(
        // ValueKey động để trigger rebuild khi isCodeInputEnabled thay đổi
        key: ValueKey('recovery_step1_enabled_${widget.isCodeInputEnabled}'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStepper(step1Active: true),
          const SizedBox(height: 24),
          TextFormField(
            controller: widget.emailController,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => widget.onErrorDismiss?.call(), // ✅ Clear error
            decoration: _buildInputDecoration(
              context,
              'Email',
              Icons.email_outlined,
            ),
            validator: (v) =>
                v == null || !v.contains('@') ? 'Email không hợp lệ' : null,
            // ✅ Xử lý Enter - gọi xác thực email nếu không đang loading và đã hết cooldown
            onFieldSubmitted: (_) {
              if (!widget.isLoading && _canSendOtp) {
                widget.onVerifyEmail();
              }
            },
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: widget.isLoading || !_canSendOtp
                ? null
                : () {
                    // ✅ GỌI callback từ parent - Parent sẽ validate và xử lý logic
                    widget.onVerifyEmail();
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 53, 86, 234),
              disabledBackgroundColor: Colors.grey.shade300,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              _canSendOtp
                  ? 'Xác thực Email'
                  : 'Vui lòng đợi ${_cooldownTimeText}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _canSendOtp ? Colors.white : Colors.grey.shade600,
              ),
            ),
          ),
          if (!_canSendOtp) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  'Gửi lại mã sau ${_cooldownTimeText}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          TextFormField(
            controller: widget.codeController,
            enabled: _shouldEnableCodeInput, // ✅ Tự động enable nếu đã gửi OTP
            keyboardType: TextInputType.number,
            maxLength: 6, // OTP thường là 6 chữ số
            // ✅ CHỈ CHO NHẬP SỐ
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: _buildInputDecoration(
              context,
              'Mã xác thực (6 chữ số)',
              Icons.password_outlined,
            ),
            // ✅ Auto-update button state khi user gõ OTP
            onChanged: (value) {
              widget.onErrorDismiss?.call(); // ✅ Clear error khi user type
              setState(() {
                // Trigger rebuild để update trạng thái nút "Tiếp tục"
              });
            },
            validator: (v) {
              // Chỉ validate khi code field đã được unlock (enabled)
              if (!_shouldEnableCodeInput) {
                return null; // Bỏ qua validation khi chưa unlock
              }
              if (v == null || v.isEmpty) {
                return 'Vui lòng nhập mã xác thực';
              }
              if (v.length != 6) {
                return 'Mã OTP phải có 6 chữ số';
              }
              return null;
            },
            // ✅ Xử lý Enter - gọi tiếp tục nếu đủ điều kiện
            onFieldSubmitted: (_) {
              if (_shouldEnableCodeInput && !widget.isLoading) {
                widget.onContinue();
              }
            },
          ),
          // ✅ Hiển thị thông báo lỗi màu đỏ DƯỚI ô mã OTP
          if (widget.errorMessage != null && widget.errorMessage!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                widget.errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),
          const SizedBox(height: 20),
          ElevatedButton(
            // ✅ Nút bị vô hiệu hóa khi:
            // 1. Chưa gửi OTP (OTP field bị lock)
            // 2. Đang loading
            // 3. Chưa nhập mã OTP
            onPressed:
                !_shouldEnableCodeInput ||
                    widget.isLoading ||
                    widget.codeController.text.trim().isEmpty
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

  // --- GIAO DIỆN BƯỚC 2: ĐỔI MẬT KHẨU ---
  Widget _buildStep2(BuildContext context) {
    return Form(
      key: widget.formKeyStep2,
      autovalidateMode: AutovalidateMode.disabled, // ✅ Chỉ validate khi bấm nút
      child: Column(
        key: const ValueKey('step2'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStepper(step1Active: false),
          const SizedBox(height: 24),
          TextFormField(
            controller: widget.passwordController,
            focusNode: _passwordFocusNode,
            obscureText: widget.isPassword1Obscured,
            onChanged: (_) => widget.onErrorDismiss?.call(), // ✅ Clear error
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
            // ✅ Xử lý Enter - chuyển focus sang ô nhập lại mật khẩu
            textInputAction: TextInputAction.next,
            onFieldSubmitted: (_) {
              // Chuyển focus sang ô nhập lại mật khẩu
              FocusScope.of(context).requestFocus(_passwordAgainFocusNode);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: widget.passwordAgainController,
            focusNode: _passwordAgainFocusNode,
            obscureText: widget.isPassword2Obscured,
            onChanged: (_) => widget.onErrorDismiss?.call(), // ✅ Clear error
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
            // ✅ Xử lý Enter - gọi cập nhật mật khẩu nếu không loading
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) {
              if (!widget.isLoading) {
                widget.onUpdatePassword();
              }
            },
          ),
          // ✅ Hiển thị thông báo lỗi màu đỏ DƯỚI Ô NHẬP LẠI MẬT KHẨU (cuối cùng trước button)
          if (widget.errorMessage != null && widget.errorMessage!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                widget.errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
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

  // --- WIDGETS HELPER ---

  // Widget hiển thị thanh trạng thái các bước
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

  // Widget cho một bước trong stepper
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

  // Nút quay lại đăng nhập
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

  // Style cho các ô input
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
