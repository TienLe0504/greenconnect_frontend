import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_connect/manage/common/admin_colors.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/0_auth/widgets/form_recovery_password.dart';

/// Màn hình đăng nhập cho Admin
/// Yêu cầu nhập email và mật khẩu
class LoginAdminScreen extends StatefulWidget {
  const LoginAdminScreen({Key? key}) : super(key: key);

  @override
  State<LoginAdminScreen> createState() => _LoginAdminScreenState();
}

class _LoginAdminScreenState extends State<LoginAdminScreen> {
  // Form key và controllers
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  // State
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  String? _errorMessage;

  // State cho Forgot Password Popup
  late GlobalKey<FormState> _recoveryFormKeyStep1;
  late GlobalKey<FormState> _recoveryFormKeyStep2;
  late GlobalKey<FormRecoveryPasswordState> _recoveryFormWidgetKey;
  late TextEditingController _recoveryEmailController;
  late TextEditingController _recoveryCodeController;
  late TextEditingController _recoveryPasswordController;
  late TextEditingController _recoveryPasswordAgainController;
  int _recoveryStep = 1;
  bool _isCodeInputEnabled = false;
  bool _obscureRecoveryPassword1 = true;
  bool _obscureRecoveryPassword2 = true;
  String?
  _recoveryErrorMessage; // ✅ Lưu lỗi forgot password để hiển thị trên popup

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();

    // Khởi tạo controllers cho Forgot Password
    _recoveryFormKeyStep1 = GlobalKey<FormState>();
    _recoveryFormKeyStep2 = GlobalKey<FormState>();
    _recoveryFormWidgetKey = GlobalKey<FormRecoveryPasswordState>();
    _recoveryEmailController = TextEditingController();
    _recoveryCodeController = TextEditingController();
    _recoveryPasswordController = TextEditingController();
    _recoveryPasswordAgainController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    // Dispose controllers cho Forgot Password
    _recoveryEmailController.dispose();
    _recoveryCodeController.dispose();
    _recoveryPasswordController.dispose();
    _recoveryPasswordAgainController.dispose();

    super.dispose();
  }

  /// 🌐 Helper function để convert error message sang tiếng Việt
  String _translateErrorMessage(String errorMessage) {
    // Convert sang lowercase để so sánh dễ hơn
    final lowerError = errorMessage.toLowerCase();

    // Map các error message thông dụng
    if (lowerError.contains('validation failed')) {
      return 'Đăng nhập không thành công. Vui lòng kiểm tra lại email và mật khẩu.';
    } else if (lowerError.contains('popup_closed') ||
        lowerError.contains('popup closed')) {
      return 'Đã hủy đăng nhập bằng Google. Vui lòng thử lại.';
    } else if (lowerError.contains('invalid email')) {
      return 'Email không hợp lệ.';
    } else if (lowerError.contains('invalid password')) {
      return 'Mật khẩu không đúng.';
    } else if (lowerError.contains('user not found')) {
      return 'Không tìm thấy tài khoản với email này.';
    } else if (lowerError.contains('network')) {
      return 'Lỗi kết nối mạng. Vui lòng kiểm tra kết nối internet.';
    } else if (lowerError.contains('timeout')) {
      return 'Hết thời gian chờ. Vui lòng thử lại.';
    } else if (lowerError.contains('unauthorized')) {
      return 'Email hoặc mật khẩu không chính xác.';
    } else if (lowerError.contains('forbidden')) {
      return 'Tài khoản không có quyền truy cập hệ thống quản trị.';
    } else if (lowerError.contains('account locked') ||
        lowerError.contains('account disabled')) {
      return 'Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.';
    }

    // Nếu không match, trả về message gốc
    return errorMessage;
  }

  Future<void> _handleLogin() async {
    // Reset error message
    setState(() => _errorMessage = null);

    // Validate form
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // 🔐 Gọi AuthCubit để đăng nhập admin với 2FA
    if (mounted) {
      context.read<AuthCubit>().adminLogin(
        email,
        password,
        'Web Chrome 119.0.0.0 - Windows 11',
      );
    }
  }

  void _handleForgotPassword() {
    // Reset state
    setState(() {
      _recoveryStep = 1;
      _isCodeInputEnabled = false;
      // ✅ KHÔNG xóa email - giữ lại để user không phải nhập lại
      // _recoveryEmailController.clear();
      _recoveryCodeController.clear();
      _recoveryPasswordController.clear();
      _recoveryPasswordAgainController.clear();
    });

    // Hiển thị popup quên mật khẩu
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _buildForgotPasswordDialog(dialogContext),
    );
  }

  Future<void> _handleGoogleSignIn() async {
    // Gọi AuthCubit để đăng nhập admin bằng Google với 2FA
    if (mounted) {
      context.read<AuthCubit>().adminGoogleLogin();
    }
  }

  // --- FORGOT PASSWORD HELPERS ---
  Future<void> _submitVerifyEmail(
    BuildContext dialogContext,
    StateSetter setDialogState,
  ) async {
    // ✅ Xóa lỗi cũ ngay khi bấm nút
    setDialogState(() {
      _recoveryErrorMessage = null;
    });
    setState(() {
      _recoveryErrorMessage = null;
    });

    if (!_recoveryFormKeyStep1.currentState!.validate()) return;

    final authCubit = context.read<AuthCubit>();
    await authCubit.sendOtpForForgotPassword(
      _recoveryEmailController.text.trim(),
    );
  }

  Future<void> _submitContinueToStep2(
    BuildContext dialogContext,
    StateSetter setDialogState,
  ) async {
    print('🔵 [LoginAdmin] _submitContinueToStep2 called!');

    // ✅ Xóa lỗi cũ ngay khi bấm nút
    setDialogState(() {
      _recoveryErrorMessage = null;
    });
    setState(() {
      _recoveryErrorMessage = null;
    });

    if (!_recoveryFormKeyStep1.currentState!.validate()) {
      print('❌ Validation failed!');
      return;
    }

    print('📧 Email: ${_recoveryEmailController.text}');
    print('🔑 OTP: ${_recoveryCodeController.text}');

    final authCubit = context.read<AuthCubit>();
    await authCubit.verifyOtpForForgotPassword(
      _recoveryEmailController.text.trim(),
      _recoveryCodeController.text.trim(),
    );

    print('✅ [LoginAdmin] verifyOtpForForgotPassword completed');
  }

  Future<void> _submitUpdatePassword(
    BuildContext dialogContext,
    StateSetter setDialogState,
  ) async {
    // ✅ Xóa lỗi cũ ngay khi bấm nút
    setDialogState(() {
      _recoveryErrorMessage = null;
    });
    setState(() {
      _recoveryErrorMessage = null;
    });

    if (!_recoveryFormKeyStep2.currentState!.validate()) return;

    // ✅ Kiểm tra 2 mật khẩu có khớp không TRƯỚC KHI GỌI API
    if (_recoveryPasswordController.text !=
        _recoveryPasswordAgainController.text) {
      // ✅ Hiển thị lỗi trên popup - dùng setDialogState để hiện ngay lập tức
      setDialogState(() {
        _recoveryErrorMessage = 'Mật khẩu không khớp!';
      });
      setState(() {
        _recoveryErrorMessage = 'Mật khẩu không khớp!';
      });
      return;
    }

    final authCubit = context.read<AuthCubit>();
    await authCubit.resetPasswordWithOtp(
      _recoveryEmailController.text.trim(),
      _recoveryCodeController.text.trim(),
      _recoveryPasswordController.text,
    );
  }

  // Build Forgot Password Dialog
  Widget _buildForgotPasswordDialog(BuildContext dialogContext) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        print('🎯 [LoginAdmin Dialog Listener] State: ${state.runtimeType}');

        if (state is AuthForgotPasswordLoading) {
          print('⏳ Loading...');
          if (mounted) setState(() => _isLoading = true);
        } else if (state is AuthForgotPasswordOtpSent) {
          // ✅ Gửi OTP thành công - mở khóa ô nhập OTP VÀ start cooldown timer
          print('📧 [LoginAdmin] AuthForgotPasswordOtpSent received!');

          if (mounted) {
            setState(() {
              _isLoading = false;
              _isCodeInputEnabled = true;
              _recoveryErrorMessage = null; // ✅ Clear error
            });
          }

          print(
            '🔑 [LoginAdmin] Widget key currentState: ${_recoveryFormWidgetKey.currentState}',
          );

          // ✅ GỌI method của FormRecoveryPassword để start cooldown CHỈ KHI API THÀNH CÔNG
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_recoveryFormWidgetKey.currentState != null) {
              print('✅ [LoginAdmin] Gọi startCooldownTimer()...');
              _recoveryFormWidgetKey.currentState?.startCooldownTimer();
            } else {
              print('❌ [LoginAdmin] ERROR: currentState is NULL!');
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is AuthForgotPasswordOtpVerified) {
          // ✅ Xác thực OTP thành công - chuyển sang bước 2 (đổi mật khẩu)
          print(
            '✅✅✅ [LoginAdmin] AuthForgotPasswordOtpVerified - Chuyển sang step 2',
          );
          print('📍 Current step before: $_recoveryStep');

          if (mounted) {
            setState(() {
              _isLoading = false;
              _recoveryStep = 2; // ✅ CHUYỂN SANG STEP 2
              _recoveryErrorMessage = null; // ✅ Clear error
            });
          }

          print('📍 Current step after setState: $_recoveryStep');

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is AuthForgotPasswordSuccess) {
          // ✅ Reset password thành công - đóng dialog
          print('✅ Password reset success!');
          if (mounted) {
            setState(() {
              _isLoading = false;
              _recoveryErrorMessage = null; // ✅ Clear error
            });
          }
          Navigator.of(dialogContext).pop(); // Đóng dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is AuthForgotPasswordFailure) {
          // ❌ Lỗi forgot password - LƯU VÀO STATE để hiển thị trên popup
          print('❌ Error: ${state.message}');
          if (mounted) {
            setState(() {
              _isLoading = false;
              _recoveryErrorMessage =
                  state.message; // ✅ LƯU LỖI để hiển thị trên popup
            });
          }
        }
      },
      builder: (context, state) {
        print(
          '🏗️ [LoginAdmin Dialog Builder] Building with step: $_recoveryStep',
        );

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(32),
            child: StatefulBuilder(
              // ✅ Wrap với StatefulBuilder để Dialog có state riêng
              builder: (dialogContext, setDialogState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Khôi phục mật khẩu',
                          style: GoogleFonts.montserrat(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AdminColors.textPrimary,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    FormRecoveryPassword(
                      key: _recoveryFormWidgetKey,
                      currentStep: _recoveryStep,
                      isLoading: _isLoading,
                      errorMessage: _recoveryErrorMessage, // ✅ Truyền error vào
                      onErrorDismiss: () {
                        // ✅ Clear error khi user type - update cả 2 state
                        setState(() => _recoveryErrorMessage = null);
                        setDialogState(() => _recoveryErrorMessage = null);
                      },
                      onBackToLogin: () => Navigator.of(dialogContext).pop(),
                      formKeyStep1: _recoveryFormKeyStep1,
                      emailController: _recoveryEmailController,
                      codeController: _recoveryCodeController,
                      isCodeInputEnabled: _isCodeInputEnabled,
                      onVerifyEmail: () =>
                          _submitVerifyEmail(dialogContext, setDialogState),
                      onContinue: () =>
                          _submitContinueToStep2(dialogContext, setDialogState),
                      formKeyStep2: _recoveryFormKeyStep2,
                      passwordController: _recoveryPasswordController,
                      passwordAgainController: _recoveryPasswordAgainController,
                      isPassword1Obscured: _obscureRecoveryPassword1,
                      isPassword2Obscured: _obscureRecoveryPassword2,
                      onToggleObscure1: () {
                        // ✅ Update state trong Dialog context
                        setDialogState(() {
                          _obscureRecoveryPassword1 =
                              !_obscureRecoveryPassword1;
                        });
                      },
                      onToggleObscure2: () {
                        // ✅ Update state trong Dialog context
                        setDialogState(() {
                          _obscureRecoveryPassword2 =
                              !_obscureRecoveryPassword2;
                        });
                      },
                      onUpdatePassword: () =>
                          _submitUpdatePassword(dialogContext, setDialogState),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ✅ Đổi thành màu trắng
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          print(
            '[LoginAdmin] BlocListener received state: ${state.runtimeType}',
          );

          // ⏳ Đang đăng nhập
          if (state is AuthLoading) {
            print('[LoginAdmin] State: AuthLoading - "${state.message}"');
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
          }
          // 📱 Cần hiển thị QR Code (chưa kích hoạt 2FA)
          else if (state is AuthNeedQRCode) {
            print(
              '[LoginAdmin] State: AuthNeedQRCode - Navigating to /manage/qr',
            );
            setState(() => _isLoading = false);
            context.go('/manage/qr', extra: state.loginInitialResponse);
          }
          // 🔐 Cần nhập OTP (đã kích hoạt 2FA)
          else if (state is AuthNeedOTP) {
            print(
              '[LoginAdmin] State: AuthNeedOTP - Navigating to /manage/otp',
            );
            setState(() => _isLoading = false);
            context.go('/manage/otp', extra: state.loginInitialResponse);
          }
          // ✅ Đăng nhập thành công (trường hợp user thường - không có 2FA)
          else if (state is AuthLoginSuccess) {
            print(
              '[LoginAdmin] State: AuthLoginSuccess - Navigating to dashboard',
            );
            setState(() => _isLoading = false);
            context.go('/manage/authenticated');
          }
          // ❌ Đăng nhập thất bại
          else if (state is AuthLoginFailure) {
            print('[LoginAdmin] State: AuthLoginFailure - "${state.message}"');
            setState(() {
              _isLoading = false;
              // ✅ Translate error message sang tiếng Việt
              _errorMessage = _translateErrorMessage(state.message);
            });

            // ✅ Log error message đã được translate
            print('[LoginAdmin] Translated error: "$_errorMessage"');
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
                  _buildLoginForm(),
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
        // Logo/Icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AdminColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.admin_panel_settings,
            size: 44,
            color: AdminColors.white,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Quản Trị Viên',
          style: GoogleFonts.montserrat(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AdminColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Đăng nhập vào hệ thống quản lý',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            color: AdminColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Error Message
          if (_errorMessage != null)
            Container(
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
            ),

          // Email Field
          Text(
            'Email',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            enabled: !_isLoading,
            decoration: _buildInputDecoration(
              hintText: 'admin@system.vn',
              prefixIcon: Icons.email_outlined,
            ),
            style: GoogleFonts.montserrat(fontSize: 14),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập email';
              }
              if (!value.contains('@')) {
                return 'Email không hợp lệ';
              }
              return null;
            },
          ),

          const SizedBox(height: 20),

          // Password Field
          Text(
            'Mật khẩu',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AdminColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            enabled: !_isLoading,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) {
              if (!_isLoading) _handleLogin();
            },
            decoration: _buildInputDecoration(
              hintText: '••••••••',
              prefixIcon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                  size: 20,
                  color: AdminColors.textSecondary,
                ),
                onPressed: () {
                  setState(() => _isPasswordVisible = !_isPasswordVisible);
                },
              ),
            ),
            style: GoogleFonts.montserrat(fontSize: 14),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập mật khẩu';
              }
              return null;
            },
          ),

          const SizedBox(height: 12),

          // Forgot Password Link
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _isLoading ? null : _handleForgotPassword,
              child: Text(
                'Quên mật khẩu?',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.primary,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Login Button
          ElevatedButton(
            onPressed: _isLoading ? null : _handleLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              foregroundColor: AdminColors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AdminColors.white,
                      ),
                    ),
                  )
                : Text(
                    'Đăng nhập',
                    style: GoogleFonts.montserrat(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),

          const SizedBox(height: 24),

          // Divider
          Row(
            children: [
              Expanded(child: Divider(color: AdminColors.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Hoặc đăng nhập với',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: AdminColors.textSecondary,
                  ),
                ),
              ),
              Expanded(child: Divider(color: AdminColors.border)),
            ],
          ),

          const SizedBox(height: 24),

          // Google Sign In Button
          _buildGoogleSignInButton(),

          // const SizedBox(height: 24),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(prefixIcon, size: 20, color: AdminColors.textSecondary),
      suffixIcon: suffixIcon,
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
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AdminColors.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Widget _buildGoogleSignInButton() {
    return OutlinedButton(
      onPressed: _isLoading ? null : _handleGoogleSignIn,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: AdminColors.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        backgroundColor: AdminColors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Google Icon (Circle with blue background)
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF4285F4), // Google Blue
            ),
            child: Center(
              child: Text(
                'G',
                style: GoogleFonts.roboto(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Đăng nhập với Google',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AdminColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
