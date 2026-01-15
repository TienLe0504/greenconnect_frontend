import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_cubit.dart';
import 'package:green_connect/BLoCPattern/blocs/auth/auth_state.dart';
import 'package:green_connect/features/0_auth/widgets/form_login.dart';
import 'package:green_connect/features/0_auth/widgets/form_register.dart';
import 'package:green_connect/features/0_auth/widgets/form_recovery_password.dart';

// Enum để quản lý các màn hình khác nhau
enum AuthView { login, register, recovery }

class ScreenAuthMobile extends StatefulWidget {
  const ScreenAuthMobile({super.key});

  @override
  State<ScreenAuthMobile> createState() => _ScreenAuthMobileState();
}

class _ScreenAuthMobileState extends State<ScreenAuthMobile> {
  // --- STATE TỔNG ---
  AuthView _currentView = AuthView.login;
  bool _isLoading = false;

  // --- State cho Form Login ---
  late GlobalKey<FormState> _loginFormKey;
  late TextEditingController _loginEmailController;
  late TextEditingController _loginPasswordController;
  bool _obscureLoginPassword = true;

  // --- State cho Form Register ---
  late GlobalKey<FormState> _registerFormKey;
  late TextEditingController _registerEmailController;
  late TextEditingController _registerPasswordController;
  late TextEditingController _registerPasswordAgainController;
  bool _obscureRegisterPassword1 = true;
  bool _obscureRegisterPassword2 = true;

  // --- State cho Form Recovery ---
  late GlobalKey<FormState> _recoveryFormKeyStep1;
  late GlobalKey<FormState> _recoveryFormKeyStep2;
  late GlobalKey<FormRecoveryPasswordState>
  _recoveryFormWidgetKey; // ✅ Key để gọi method của widget
  late TextEditingController _recoveryEmailController;
  late TextEditingController _recoveryCodeController;
  late TextEditingController _recoveryPasswordController;
  late TextEditingController _recoveryPasswordAgainController;
  int _recoveryStep = 1;
  bool _isCodeInputEnabled = false;
  bool _obscureRecoveryPassword1 = true;
  bool _obscureRecoveryPassword2 = true;

  @override
  void initState() {
    super.initState();
    // Khởi tạo tất cả state
    _loginFormKey = GlobalKey<FormState>();
    _loginEmailController = TextEditingController();
    _loginPasswordController = TextEditingController();

    _registerFormKey = GlobalKey<FormState>();
    _registerEmailController = TextEditingController();
    _registerPasswordController = TextEditingController();
    _registerPasswordAgainController = TextEditingController();

    _recoveryFormKeyStep1 = GlobalKey<FormState>();
    _recoveryFormKeyStep2 = GlobalKey<FormState>();
    _recoveryFormWidgetKey =
        GlobalKey<FormRecoveryPasswordState>(); // ✅ Khởi tạo widget key
    _recoveryEmailController = TextEditingController();
    _recoveryCodeController = TextEditingController();
    _recoveryPasswordController = TextEditingController();
    _recoveryPasswordAgainController = TextEditingController();
  }

  @override
  void dispose() {
    // Huỷ tất cả controller
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerPasswordAgainController.dispose();
    _recoveryEmailController.dispose();
    _recoveryCodeController.dispose();
    _recoveryPasswordController.dispose();
    _recoveryPasswordAgainController.dispose();
    super.dispose();
  }

  // --- CÁC HÀM ĐIỀU HƯỚNG VÀ XỬ LÝ LOGIC ---

  void _navigateTo(AuthView view) {
    setState(() {
      _currentView = view;
      _isLoading = false;
      if (view == AuthView.recovery) {
        _recoveryStep = 1;
        _isCodeInputEnabled = false;
      }
    });
  }

  Future<void> _submitLogin() async {
    if (!_loginFormKey.currentState!.validate()) return;

    try {
      // ✅ Lấy thông tin thiết bị
      final deviceInfo = 'Mobile - ${Theme.of(context).platform.toString()}';

      // ✅ Gọi AuthCubit customerLogin
      await context.read<AuthCubit>().customerLogin(
        _loginEmailController.text.trim(),
        _loginPasswordController.text,
        deviceInfo,
      );

      // ✅ BlocListener sẽ tự động xử lý state changes
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitRegister() async {
    if (!_registerFormKey.currentState!.validate()) return;
    if (_registerPasswordController.text !=
        _registerPasswordAgainController.text) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Mật khẩu không khớp!')));
      }
      return;
    }

    // ✅ Gọi customerRegister từ AuthCubit
    final authCubit = context.read<AuthCubit>();
    await authCubit.customerRegister(
      _registerEmailController.text.trim(),
      _registerPasswordController.text,
      _registerPasswordAgainController.text, // ✅ Thêm confirmPassword
    );
  }

  Future<void> _submitVerifyEmail() async {
    if (_recoveryFormKeyStep1.currentState == null) {
      return;
    }

    if (!_recoveryFormKeyStep1.currentState!.validate()) {
      return;
    }

    // ✅ Gọi AuthCubit để gửi OTP
    final authCubit = context.read<AuthCubit>();
    await authCubit.sendOtpForForgotPassword(
      _recoveryEmailController.text.trim(),
    );
  }

  Future<void> _submitContinueToStep2() async {
    if (!_recoveryFormKeyStep1.currentState!.validate()) return;

    // ✅ Gọi AuthCubit để verify OTP trước khi chuyển step
    final authCubit = context.read<AuthCubit>();
    await authCubit.verifyOtpForForgotPassword(
      _recoveryEmailController.text.trim(),
      _recoveryCodeController.text.trim(),
    );

    // Note: Chuyển sang bước 2 sẽ được xử lý trong BlocListener
    // khi nhận được AuthForgotPasswordOtpVerified state
  }

  Future<void> _submitUpdatePassword() async {
    if (!_recoveryFormKeyStep2.currentState!.validate()) return;
    if (_recoveryPasswordController.text !=
        _recoveryPasswordAgainController.text) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Mật khẩu không khớp!')));
      }
      return;
    }

    // ✅ Gọi AuthCubit để reset password với OTP
    final authCubit = context.read<AuthCubit>();
    await authCubit.resetPasswordWithOtp(
      _recoveryEmailController.text.trim(),
      _recoveryCodeController.text.trim(),
      _recoveryPasswordController.text,
    );
  }

  // ✅ MOBILE: Đăng nhập với Google
  Future<void> _loginWithGoogle() async {
    // ✅ Gọi customerLoginWithGoogle từ AuthCubit
    final authCubit = context.read<AuthCubit>();
    await authCubit.customerLoginWithGoogle();
  }

  // ✅ MOBILE: Đăng ký với Google
  Future<void> _registerWithGoogle() async {
    // ✅ Gọi customerRegisterWithGoogle từ AuthCubit
    final authCubit = context.read<AuthCubit>();
    await authCubit.customerRegisterWithGoogle();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // ✅ Lắng nghe state changes từ AuthCubit
        if (state is AuthLoading ||
            state is AuthRegisterLoading ||
            state is AuthGoogleAuthLoading ||
            state is AuthForgotPasswordLoading) {
          // Đang xử lý - hiển thị loading
          setState(() => _isLoading = true);
        } else if (state is AuthForgotPasswordOtpSent) {
          // ✅ Gửi OTP thành công - mở khóa ô nhập OTP VÀ start cooldown timer
          setState(() {
            _isLoading = false;
            _isCodeInputEnabled = true;
          });

          // ✅ GỌI method của FormRecoveryPassword để start cooldown CHỈ KHI API THÀNH CÔNG
          if (_recoveryFormWidgetKey.currentState != null) {
            _recoveryFormWidgetKey.currentState?.startCooldownTimer();
          } else {
            // Nếu currentState null, đợi 1 frame rồi thử lại
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _recoveryFormWidgetKey.currentState?.startCooldownTimer();
            });
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is AuthForgotPasswordOtpVerified) {
          // ✅ Xác thực OTP thành công - chuyển sang bước 2 (đổi mật khẩu)
          setState(() {
            _isLoading = false;
            _recoveryStep = 2; // Chuyển sang step 2
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is AuthForgotPasswordSuccess) {
          // ✅ Reset password thành công - chuyển sang login
          setState(() {
            _isLoading = false;
            _currentView = AuthView.login;
            _loginEmailController.text = _recoveryEmailController.text;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is AuthForgotPasswordFailure) {
          // ❌ Lỗi forgot password
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        } else if (state is AuthAuthenticated) {
          // ✅ Đăng nhập thành công
          setState(() => _isLoading = false);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng nhập thành công!'),
              backgroundColor: Colors.green,
            ),
          );

          // Đóng màn hình auth
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              Navigator.pop(context);
            }
          });
        } else if (state is AuthRegisterSuccess) {
          // ✅ Đăng ký thành công - chuyển sang login và auto-fill email
          setState(() {
            _isLoading = false;
            _currentView = AuthView.login;
            _loginEmailController.text = state.email ?? ''; // Auto-fill email
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng ký thành công! Vui lòng đăng nhập.'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is AuthGoogleRegisterSuccess) {
          // ✅ Đăng ký Google thành công - chuyển sang login
          setState(() {
            _isLoading = false;
            _currentView = AuthView.login;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng ký Google thành công! Vui lòng đăng nhập.'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is AuthLoginFailure) {
          // Đăng nhập thất bại - hiển thị lỗi
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        } else if (state is AuthRegisterFailure) {
          // ✅ Đăng ký thất bại - hiển thị lỗi
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        } else if (state is AuthGoogleAuthFailure) {
          // ✅ Google auth thất bại - hiển thị lỗi
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF0A34D8)),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ✅ Logo và Header
                _buildHeader(),
                const SizedBox(height: 32),

                // ✅ Nội dung form (Login/Register/Recovery)
                _buildCurrentAuthView(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Widget Header với Logo ---
  Widget _buildHeader() {
    return Column(
      children: [
        // ✅ Logo GreenConnect - Mobile: Green (xanh dương) + Connect (xanh lá)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Green',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0A34D8), // ✅ Xanh dương
                letterSpacing: 1.0,
                fontStyle: FontStyle.italic,
                fontFamily: 'Montserrat',
              ),
            ),
            Text(
              'Connect!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF10B981), // ✅ Xanh lá
                letterSpacing: 1.0,
                fontStyle: FontStyle.italic,
                fontFamily: 'Montserrat',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // ✅ Subtitle
        Text(
          'Cửa hàng thực phẩm sạch online',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 13,
            color: Colors.grey.shade600,
            fontFamily: 'Montserrat',
          ),
        ),
      ],
    );
  }

  // --- Widget hiển thị form hiện tại ---
  Widget _buildCurrentAuthView() {
    switch (_currentView) {
      case AuthView.login:
        return FormLogin(
          key: const ValueKey('login'),
          onToggle: () => _navigateTo(AuthView.register),
          onForgotPassword: () => _navigateTo(AuthView.recovery),
          formKey: _loginFormKey,
          emailController: _loginEmailController,
          passwordController: _loginPasswordController,
          isLoading: _isLoading,
          isPasswordObscured: _obscureLoginPassword,
          onSubmit: _submitLogin,
          onToggleObscure: () {
            setState(() => _obscureLoginPassword = !_obscureLoginPassword);
          },
          onLoginWithGoogle: _loginWithGoogle, // ✅ MOBILE: Thêm Google callback
        );

      case AuthView.register:
        return FormRegister(
          key: const ValueKey('register'),
          onToggle: () => _navigateTo(AuthView.login),
          formKey: _registerFormKey,
          emailController: _registerEmailController,
          passwordController: _registerPasswordController,
          passwordAgainController: _registerPasswordAgainController,
          isLoading: _isLoading,
          isPassword1Obscured: _obscureRegisterPassword1,
          isPassword2Obscured: _obscureRegisterPassword2,
          onSubmit: _submitRegister,
          onToggleObscure1: () {
            setState(
              () => _obscureRegisterPassword1 = !_obscureRegisterPassword1,
            );
          },
          onToggleObscure2: () {
            setState(
              () => _obscureRegisterPassword2 = !_obscureRegisterPassword2,
            );
          },
          onRegisterWithGoogle:
              _registerWithGoogle, // ✅ MOBILE: Thêm Google callback
        );

      case AuthView.recovery:
        return FormRecoveryPassword(
          key:
              _recoveryFormWidgetKey, // ✅ Sử dụng widget key để gọi startCooldownTimer()
          currentStep: _recoveryStep,
          isLoading: _isLoading,
          onBackToLogin: () => _navigateTo(AuthView.login),
          formKeyStep1: _recoveryFormKeyStep1,
          emailController: _recoveryEmailController,
          codeController: _recoveryCodeController,
          isCodeInputEnabled: _isCodeInputEnabled,
          onVerifyEmail: _submitVerifyEmail,
          onContinue: _submitContinueToStep2,
          formKeyStep2: _recoveryFormKeyStep2,
          passwordController: _recoveryPasswordController,
          passwordAgainController: _recoveryPasswordAgainController,
          isPassword1Obscured: _obscureRecoveryPassword1,
          isPassword2Obscured: _obscureRecoveryPassword2,
          onToggleObscure1: () {
            setState(
              () => _obscureRecoveryPassword1 = !_obscureRecoveryPassword1,
            );
          },
          onToggleObscure2: () {
            setState(
              () => _obscureRecoveryPassword2 = !_obscureRecoveryPassword2,
            );
          },
          onUpdatePassword: _submitUpdatePassword,
        );
    }
  }
}
